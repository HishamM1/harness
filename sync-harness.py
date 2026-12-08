import json
import os
import re
import shutil
import stat
import sys
from pathlib import Path

import tomllib

H = Path.home()
CLAUDE = H / ".claude"
CODEX = H / ".codex"
OPENCODE = H / ".config" / "opencode"
GEMINI = H / ".gemini"
SKIP_MCP = {"laravel-boost"}
STATE = H / ".agents" / ".harness-sync.json"

RULE_SUBS = [
    (
        "Never mention Claude, Anthropic, or any AI assistant in anything published or",
        "Never mention an AI assistant or provider in anything published or",
    ),
    (
        'Never add `Co-Authored-By` trailers or "Generated with Claude Code" lines unless',
        "Never add `Co-Authored-By` trailers or AI-generated attribution lines unless",
    ),
    (
        "Watch it yourself in the main session with the Monitor tool, not a subagent:",
        "Watch it yourself in the main session using the available command and wait tools, not a subagent:",
    ),
    (
        "   If none exists yet, wait for one with Monitor instead of `sleep`.",
        "   If none exists yet, wait for one using the available wait tool.",
    ),
    (
        "2. Start Monitor with an until-loop that polls",
        "2. Start a bounded polling loop that checks",
    ),
    (
        "   Watch every run for the commit, not only the first.\n",
        "   Watch every run for the commit, not only the first. Keep each wait under 60 seconds so progress can be reported.\n",
    ),
    (
        "launch 2\u20134 agents in one message so they run in parallel",
        "launch up to 3 agents so they run in parallel",
    ),
    (
        "For ad-hoc agents: haiku for lookups and summaries, sonnet for routine analysis, inherit for design and review.",
        "For ad-hoc agents: inherit the parent model unless a task or skill requires a specific model.",
    ),
    (
        "Subagents don't get your auto memory or this conversation (log-triager keeps its own memory).",
        "Subagent context depends on the spawn configuration; include all required context explicitly.",
    ),
    ("project CLAUDE.md", "project AGENTS.md"),
]

AGENT_SUBS = [
    (
        "Do not read the diff as text. Use the LSP tool: go to definition, find\nreferences, read the actual type. Text-level review",
        (
            "Resolve symbols using the LSP tool when available: go to definition, find\nreferences, read the actual type. If LSP is unavailable, trace definitions and\n"
            "references with code search and read the deciding source; report unresolved types. Text-level review"
        ),
    ),
    (
        "a claude.ai artifact link (Artifact `read`)",
        "an accessible design reference (use an available connected tool)",
    ),
    (
        (
            "- Web (Playwright): screenshots at 375\u00d7812 and 1440\u00d7900, in light and dark (`browser_emulate_media`)."
        ),
        (
            "- Web: use the available browser automation tools or browser skill to capture screenshots at 375 x 812 and 1440 x 900 "
            "in light and dark; report checks the available tooling cannot perform."
        ),
    ),
    (
        "(from `browser_snapshot` / the view hierarchy)",
        "(from the available accessibility tree or view hierarchy)",
    ),
    (
        "has an ID, otherwise WebFetch.",
        "has an ID, otherwise fetch the official page with the available web tool.",
    ),
    (
        "1. Search with WebSearch, then fetch the 2 to 5 most relevant pages with WebFetch.",
        "1. Search with the available web search tool, then fetch the 2 to 5 most relevant pages with its open or fetch capability.",
    ),
    ("2. If WebFetch fails,", "2. If fetching fails,"),
    ("following CLAUDE.md", "following AGENTS.md"),
    (
        "~/.claude/skills/api-design",
        "~/.agents/skills/api-design",
    ),
]

EXPLORE = {"codex": "explorer", "opencode": "explore", "agy": "research"}
CODEX_MODEL = {"haiku": "gpt-6-luna", "sonnet": "gpt-6.1-sol"}
AGY_MODEL = {"haiku": "flash"}

unmatched = {old for old, _ in RULE_SUBS + AGENT_SUBS}


def apply(text, subs):
    for old, new in subs:
        if old in text:
            unmatched.discard(old)
            text = text.replace(old, new)
    return text


def read(path):
    return path.read_text(encoding="utf-8")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or read(path) != text:
        path.write_text(text, encoding="utf-8", newline="\n")
        print("wrote", path)


def load_state():
    return json.loads(read(STATE)) if STATE.is_file() else {"agents": [], "mcp": {}}


def drop_toml_tables(text, table, names):
    out, skip = [], False
    for line in text.splitlines(keepends=True):
        header = re.match(r"\[([^\[\]]+)\]\s*$", line)
        if header:
            path = header.group(1).replace('"', "").split(".")
            skip = path[0] == table and len(path) > 1 and path[1] in names
            if skip and len(path) == 2:
                print(f"codex - [{table}.{path[1]}]")
        if not skip:
            out.append(line)
    result = "".join(out)
    tomllib.loads(result)
    return result


def frontmatter(text):
    if not text.startswith("---"):
        return {}, text.strip()
    _, head, body = text.split("---", 2)
    meta = {}
    for line in head.strip().splitlines():
        if ":" in line and not line.startswith((" ", "-")):
            key, value = line.split(":", 1)
            meta[key.strip()] = value.strip()
    return meta, body.strip()


def rules_text():
    rules = sorted((CLAUDE / "rules").glob("*.md"))
    context7 = next(rule for rule in rules if rule.stem == "context7")
    parts = [
        "# Context7 rule\n\n" + frontmatter(read(context7))[1],
        "# Working agreements\n\n" + read(CLAUDE / "CLAUDE.md").strip(),
    ]
    for rule in rules:
        if rule == context7:
            continue
        text = read(rule)
        paths = (
            re.findall(r'-\s*"([^"]+)"', text.split("---", 2)[1])
            if text.startswith("---")
            else []
        )
        section = f"# {rule.stem.replace('-', ' ').title()} rule\n\n"
        if paths:
            section += (
                "Apply this section only when working in a matching project or file ("
                + ", ".join(f"`{p}`" for p in paths)
                + ").\n\n"
            )
        parts.append(section + frontmatter(text)[1])
    return apply("\n\n".join(parts) + "\n", RULE_SUBS)


def sync_rules():
    base = rules_text()
    for tool, path in (
        ("codex", CODEX / "AGENTS.md"),
        ("opencode", OPENCODE / "AGENTS.md"),
        ("agy", GEMINI / "GEMINI.md"),
    ):
        write(path, base.replace("| Explore |", f"| {EXPLORE[tool]} |"))


def agents():
    for file in sorted((CLAUDE / "agents").glob("*.md")):
        meta, body = frontmatter(read(file))
        tools = meta.get("tools", "")
        yield {
            "name": meta.get("name", file.stem),
            "description": meta["description"],
            "model": meta.get("model", "inherit"),
            "writes": bool(re.search(r"\b(?:Edit|Write)\b", tools)),
            "body": apply(body, AGENT_SUBS),
        }


def prune_agents(previous, current):
    stale = set(previous) - current
    for name in sorted(stale):
        for path in (
            CODEX / "agents" / f"{name}.toml",
            OPENCODE / "agents" / f"{name}.md",
            GEMINI / "config" / "agents" / f"{name}.md",
        ):
            if path.exists():
                path.unlink()
                print("removed", path)
    if stale:
        config = read(CODEX / "config.toml")
        write(CODEX / "config.toml", drop_toml_tables(config, "agents", stale))


def sync_agents(state):
    names = {agent["name"] for agent in agents()}
    prune_agents(state["agents"], names)
    state["agents"] = sorted(names)
    config = read(CODEX / "config.toml")
    registered = set(tomllib.loads(config).get("agents", {}))
    additions = ""
    for agent in agents():
        name, body = agent["name"], agent["body"]
        target = CODEX / "agents" / f"{name}.toml"
        old = tomllib.loads(read(target)) if target.exists() else {}
        model = old.get("model") or CODEX_MODEL.get(agent["model"])
        sandbox = old.get("sandbox_mode") or (
            "workspace-write" if agent["writes"] else "read-only"
        )
        if "'''" in body:
            sys.exit(
                f"{name}: body contains ''' and cannot be written as a TOML literal string"
            )
        lines = [
            f"name = {json.dumps(name)}",
            f"description = {json.dumps(agent['description'])}",
        ]
        if model:
            lines.append(f"model = {json.dumps(model)}")
        lines.append(f"sandbox_mode = {json.dumps(sandbox)}")
        write(
            target,
            "\n".join(lines) + f"\n\ndeveloper_instructions = '''\n{body}\n'''\n",
        )
        if name not in registered:
            additions += f'\n[agents.{name}]\ndescription = {json.dumps(agent["description"])}\nconfig_file = "agents/{name}.toml"\n'

        head = [f"description: {json.dumps(agent['description'])}", "mode: subagent"]
        if not agent["writes"]:
            head += ["permission:", "  edit: deny"]
        write(
            OPENCODE / "agents" / f"{name}.md",
            "---\n" + "\n".join(head) + f"\n---\n\n{body}\n",
        )

        head = [
            f"name: {name}",
            f"description: {json.dumps(agent['description'])}",
            "mainAgent: false",
            f"model: {AGY_MODEL.get(agent['model'], 'inherit')}",
        ]
        write(
            GEMINI / "config" / "agents" / f"{name}.md",
            "---\n" + "\n".join(head) + f"\n---\n\n{body}\n",
        )
    if additions:
        write(CODEX / "config.toml", config.rstrip("\n") + "\n" + additions)


def sync_dotagents():
    for kind in ("agents", "rules"):
        sources = {file.name: file for file in (CLAUDE / kind).glob("*.md")}
        target = H / ".agents" / kind
        for stale in target.glob("*.md"):
            if stale.name not in sources:
                stale.unlink()
                print("removed", stale)
        for name, file in sorted(sources.items()):
            write(target / name, read(file))


def remove_tree(path):
    shutil.rmtree(
        path,
        onexc=lambda func, path, _: (os.chmod(path, stat.S_IWRITE), func(path)),
    )


def sync_skills(state):
    copied = set()
    for skill in sorted((CLAUDE / "skills").iterdir()):
        if not (skill / "SKILL.md").is_file():
            continue
        duplicate = CODEX / "skills" / skill.name
        if duplicate.exists() or duplicate.is_symlink() or duplicate.is_junction():
            print(
                f"warning: {duplicate} shadows ~/.agents/skills/{skill.name} in Codex; remove it",
                file=sys.stderr,
            )
        target = H / ".agents" / "skills" / skill.name
        if (
            target.is_symlink()
            or target.is_junction()
            or target.resolve() == skill.resolve()
        ):
            continue
        if target.exists():
            remove_tree(target)
        shutil.copytree(skill, target)
        copied.add(skill.name)
        print("copied skill", skill.name)
    for name in sorted(set(state.get("skills", [])) - copied):
        target = H / ".agents" / "skills" / name
        if target.is_dir() and not target.is_symlink() and not (CLAUDE / "skills" / name).exists():
            remove_tree(target)
            print("removed skill", name)
    state["skills"] = sorted(copied)


def claude_mcp():
    settings = json.loads(read(CLAUDE / "settings.json"))
    enabled = {
        plugin for plugin, on in settings.get("enabledPlugins", {}).items() if on
    }
    installed = json.loads(read(CLAUDE / "plugins" / "installed_plugins.json"))[
        "plugins"
    ]
    servers = {}
    for plugin, records in installed.items():
        if plugin not in enabled:
            continue
        root = Path(records[0]["installPath"])
        sources = [root / ".mcp.json"]
        manifest = root / ".claude-plugin" / "plugin.json"
        if manifest.is_file():
            declared = json.loads(read(manifest)).get("mcpServers")
            if isinstance(declared, dict):
                servers.update(declared)
            elif isinstance(declared, str):
                sources.append(root / declared)
        for source in sources:
            if source.is_file():
                data = json.loads(read(source))
                servers.update(data.get("mcpServers", data))
    servers.update(json.loads(read(H / ".claude.json")).get("mcpServers", {}))
    unique, urls = {}, set()
    for name, server in servers.items():
        key = server.get("url") or " ".join(
            [server.get("command", "")] + server.get("args", [])
        )
        key = key.split("?")[0].rstrip("/")
        if name in SKIP_MCP or key in urls:
            continue
        urls.add(key)
        unique[name] = server
    return unique


def known(existing):
    names = {name.lower() for name in existing}
    urls = {
        (server.get("url") or server.get("serverUrl") or "").split("?")[0].rstrip("/")
        for server in existing.values()
    }
    return lambda name, server: (
        name.lower() in names
        or (server.get("url", "").split("?")[0].rstrip("/") in urls - {""})
    )


def claimed(servers, current):
    names = {name.lower() for name in current}
    return sorted(name for name in servers if name.lower() in names)


def sync_mcp(state):
    servers = claude_mcp()
    previous = state["mcp"]

    config = read(CODEX / "config.toml")
    stale = set(previous.get("codex", [])) - set(servers)
    if stale:
        config = drop_toml_tables(config, "mcp_servers", stale)
        write(CODEX / "config.toml", config)
    exists = known(tomllib.loads(config).get("mcp_servers", {}))
    block = ""
    for name, server in servers.items():
        if exists(name, server):
            continue
        block += f"\n[mcp_servers.{json.dumps(name)}]\n"
        if "url" in server:
            block += f"url = {json.dumps(server['url'])}\n"
            if server.get("headers"):
                block += (
                    "http_headers = { "
                    + ", ".join(
                        f"{json.dumps(k)} = {json.dumps(v)}"
                        for k, v in server["headers"].items()
                    )
                    + " }\n"
                )
        else:
            block += f"command = {json.dumps(server['command'])}\nargs = {json.dumps(server.get('args', []))}\n"
            if server.get("env"):
                block += (
                    "env = { "
                    + ", ".join(
                        f"{json.dumps(k)} = {json.dumps(v)}"
                        for k, v in server["env"].items()
                    )
                    + " }\n"
                )
        print("codex mcp +", name)
    if block:
        write(CODEX / "config.toml", config.rstrip("\n") + "\n" + block)
    previous["codex"] = claimed(
        servers, tomllib.loads(read(CODEX / "config.toml")).get("mcp_servers", {})
    )

    path = OPENCODE / "opencode.jsonc"
    data = json.loads(read(path))
    current = data.setdefault("mcp", {})
    for name in set(previous.get("opencode", [])) - set(servers):
        if current.pop(name, None) is not None:
            print("opencode mcp -", name)
    exists = known(current)
    for name, server in servers.items():
        if exists(name, server):
            continue
        if "url" in server:
            entry = {"type": "remote", "url": server["url"], "enabled": True}
            if server.get("headers"):
                entry["headers"] = server["headers"]
        else:
            entry = {
                "type": "local",
                "command": [server["command"], *server.get("args", [])],
                "enabled": True,
            }
            if server.get("env"):
                entry["environment"] = server["env"]
        current[name] = entry
        print("opencode mcp +", name)
    previous["opencode"] = claimed(servers, current)
    write(path, json.dumps(data, indent=2) + "\n")

    path = GEMINI / "config" / "mcp_config.json"
    data = json.loads(read(path))
    current = data.setdefault("mcpServers", {})
    for name in set(previous.get("agy", [])) - set(servers):
        if current.pop(name, None) is not None:
            print("agy mcp -", name)
    exists = known(current)
    for name, server in servers.items():
        if exists(name, server):
            continue
        if "url" in server:
            entry = {"serverUrl": server["url"]}
            if server.get("headers"):
                entry["headers"] = server["headers"]
        else:
            entry = {"command": server["command"], "args": server.get("args", [])}
            if server.get("env"):
                entry["env"] = server["env"]
        current[name] = entry
        print("agy mcp +", name)
    previous["agy"] = claimed(servers, current)
    write(path, json.dumps(data, indent=2) + "\n")


def main():
    state = load_state()
    sync_rules()
    sync_agents(state)
    sync_dotagents()
    sync_skills(state)
    sync_mcp(state)
    write(STATE, json.dumps(state, indent=2) + "\n")
    if unmatched:
        print(
            "substitutions that matched nothing (update the tables):",
            *sorted(unmatched),
            sep="\n  ",
            file=sys.stderr,
        )
        sys.exit(1)


if __name__ == "__main__":
    main()
