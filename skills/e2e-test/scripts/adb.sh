#!/usr/bin/env bash
set -euo pipefail

SELF=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")
ADB=${E2E_ADB:-adb}

usage() {
  cat >&2 <<'U'
usage:
  adb.sh devices
  adb.sh install <apk>
  adb.sh launch <package> [activity]
  adb.sh stop <package>
  adb.sh link <url> [package]
  adb.sh ui
  adb.sh tap <query>|@x,y
  adb.sh type <text>
  adb.sh key <back|home|enter|tab|del|menu|app_switch|esc>
  adb.sh swipe <up|down|left|right>
  adb.sh wait <query> [seconds=10]
  adb.sh absent <query>
  adb.sh shot <name>
  adb.sh set dark <on|off>
  adb.sh set font <scale>
  adb.sh set locale <package> [tag]
  adb.sh logmark
  adb.sh lognew <since> [package]
  adb.sh run <flow-file>
query: exact text, exact content-desc, resource-id (full or after :id/), then substring of text or desc
ui columns: text, desc, resource-id, class, cx,cy, flags (clickable,disabled,focused,checked,selected)
flow file: one step per line: launch stop link tap type key swipe wait shot sleep expect absent
env:
  E2E_SERIAL   device serial passed as adb -s (optional)
  E2E_ADB      adb binary, default adb
  E2E_SHOTS    screenshot directory, else $E2E_DIR/screenshots
U
}

die() { echo "adb.sh: $*" >&2; exit 1; }

bad() { echo "adb.sh: $*" >&2; usage; exit 1; }

A() { "$ADB" ${E2E_SERIAL:+-s "$E2E_SERIAL"} "$@" </dev/null; }

q() {
  local s=$1 sq="'"
  printf "'%s'" "${s//$sq/$sq\\$sq$sq}"
}

PY_ROWS='
import re, sys
import xml.etree.ElementTree as ET
sys.stdin.reconfigure(encoding="utf-8")
sys.stdout.reconfigure(encoding="utf-8")
s = sys.stdin.read()
i = s.find("<hierarchy")
j = s.rfind("</hierarchy>")
if i < 0 or j < 0:
    sys.exit("no hierarchy in uiautomator output: " + s[:200])
root = ET.fromstring(s[i:j + 12])
def clean(v):
    return re.sub(r"[\t\r\n]+", " ", v)
for n in root.iter("node"):
    t, d, r = n.get("text", ""), n.get("content-desc", ""), n.get("resource-id", "")
    if not (t or d or r):
        continue
    m = re.fullmatch(r"\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]", n.get("bounds", ""))
    if not m:
        sys.exit("bad bounds: " + n.get("bounds", ""))
    x1, y1, x2, y2 = map(int, m.groups())
    flags = []
    if n.get("clickable") == "true": flags.append("clickable")
    if n.get("enabled") == "false": flags.append("disabled")
    for k in ("focused", "checked", "selected"):
        if n.get(k) == "true": flags.append(k)
    print("\t".join([clean(t), clean(d), clean(r), clean(n.get("class", "")), "%d,%d" % ((x1 + x2) // 2, (y1 + y2) // 2), ",".join(flags)]))
'

PY_FIND='
import sys
sys.stdin.reconfigure(encoding="utf-8")
q = sys.argv[1]
rows = [l.split("\t") for l in sys.stdin.read().split("\n") if l]
ql = q.lower()
tiers = [
    lambda r: r[0] == q,
    lambda r: r[1] == q,
    lambda r: r[2] != "" and q in (r[2], r[2].split(":id/", 1)[-1]),
    lambda r: ql in r[0].lower() or ql in r[1].lower(),
]
for k, t in enumerate(tiers):
    hits = [r for r in rows if t(r)]
    if hits:
        if len(hits) > 1 and k < 3:
            sys.stderr.write("%d exact matches for %r, using the first\n" % (len(hits), q))
        print(hits[0][4])
        sys.exit(0)
vis = [r[0] or r[1] for r in rows if r[0] or r[1]]
sys.stderr.write("no match for %r; visible: %s\n" % (q, " | ".join(vis)))
sys.exit(3)
'

ui_rows() {
  local raw
  raw=$(A exec-out uiautomator dump /dev/tty) || die "uiautomator dump failed"
  printf '%s' "$raw" | python3 -I -c "$PY_ROWS"
}

match() {
  local rows
  rows=$(ui_rows) || exit 1
  printf '%s\n' "$rows" | python3 -I -c "$PY_FIND" "$1"
}

check_launch() {
  local out=$1
  if grep -qiE 'error|no activities found' <<<"$out"; then die "$out"; fi
  echo "$out"
}

cmd_devices() {
  local list s model ver
  list=$("$ADB" devices) || die "adb devices failed"
  list=$(printf '%s\n' "$list" | awk 'NR > 1 && $2 == "device" {print $1}')
  [[ -n "$list" ]] || die "no devices attached"
  while read -r s; do
    model=$("$ADB" -s "$s" shell getprop ro.product.model </dev/null | tr -d '\r') || die "getprop failed for $s"
    ver=$("$ADB" -s "$s" shell getprop ro.build.version.release </dev/null | tr -d '\r') || die "getprop failed for $s"
    printf '%s\t%s\tandroid %s\n' "$s" "$model" "$ver"
  done <<<"$list"
}

cmd_install() {
  [[ $# -eq 1 ]] || bad "install needs <apk>"
  [[ -f "$1" ]] || die "apk not found: $1"
  A install -r "$1" || die "install failed"
}

cmd_launch() {
  [[ $# -ge 1 ]] || bad "launch needs <package> [activity]"
  local out
  if [[ $# -ge 2 ]]; then
    out=$(A shell am start -n "$1/$2" 2>&1) || die "launch failed: $out"
  else
    out=$(A shell monkey -p "$1" -c android.intent.category.LAUNCHER 1 2>&1) || die "launch failed: $out"
  fi
  check_launch "$out"
}

cmd_stop() {
  [[ $# -eq 1 ]] || bad "stop needs <package>"
  A shell am force-stop "$1" || die "stop failed"
  echo "stopped $1"
}

cmd_link() {
  [[ $# -ge 1 ]] || bad "link needs <url> [package]"
  local out
  out=$(A shell "am start -a android.intent.action.VIEW -d $(q "$1")${2:+ -p $(q "$2")}" 2>&1) || die "link failed: $out"
  check_launch "$out"
}

cmd_ui() {
  ui_rows
}

cmd_tap() {
  [[ $# -eq 1 && -n "$1" ]] || bad "tap needs <query>"
  local xy
  if [[ "$1" == @* ]]; then
    [[ "$1" =~ ^@[0-9]+,[0-9]+$ ]] || die "bad coordinates: $1 (use @x,y)"
    xy=${1#@}
  else
    xy=$(match "$1") || exit 1
  fi
  A shell input tap "${xy%,*}" "${xy#*,}" || die "tap failed"
  echo "tapped $1 at $xy"
}

cmd_type() {
  [[ $# -eq 1 && -n "$1" ]] || bad "type needs <text>"
  if printf '%s' "$1" | LC_ALL=C grep -q '[^ -~]'; then
    die "non-ASCII text cannot be typed with input text: $1"
  fi
  A shell "input text $(q "${1// /%s}")" || die "type failed"
  echo "typed"
}

cmd_key() {
  [[ $# -eq 1 ]] || bad "key needs a key name"
  local code
  case "$1" in
    back) code=4 ;;
    home) code=3 ;;
    enter) code=66 ;;
    tab) code=61 ;;
    del) code=67 ;;
    menu) code=82 ;;
    app_switch) code=187 ;;
    esc) code=111 ;;
    *) bad "unknown key: $1" ;;
  esac
  A shell input keyevent "$code" || die "key failed"
  echo "key $1"
}

cmd_swipe() {
  [[ $# -eq 1 ]] || bad "swipe needs <up|down|left|right>"
  local size dims w h x1 y1 x2 y2
  size=$(A shell wm size) || die "wm size failed"
  dims=$(printf '%s\n' "$size" | tr -d '\r' | grep -Eo '[0-9]+x[0-9]+' | tail -n 1) || die "cannot parse wm size: $size"
  w=${dims%x*}
  h=${dims#*x}
  x1=$((w / 2)) x2=$((w / 2)) y1=$((h / 2)) y2=$((h / 2))
  case "$1" in
    up) y1=$((h * 3 / 4)) y2=$((h / 4)) ;;
    down) y1=$((h / 4)) y2=$((h * 3 / 4)) ;;
    left) x1=$((w * 4 / 5)) x2=$((w / 5)) ;;
    right) x1=$((w / 5)) x2=$((w * 4 / 5)) ;;
    *) bad "unknown direction: $1" ;;
  esac
  A shell input swipe "$x1" "$y1" "$x2" "$y2" 300 || die "swipe failed"
  echo "swiped $1"
}

cmd_wait() {
  [[ $# -ge 1 && -n "$1" ]] || bad "wait needs <query> [seconds]"
  local secs=${2:-10} end out rc
  [[ "$secs" =~ ^[0-9]+$ ]] || bad "seconds must be an integer: $secs"
  end=$((SECONDS + secs))
  while :; do
    rc=0
    out=$(match "$1" 2>&1) || rc=$?
    if [[ $rc -eq 0 ]]; then echo "found $1"; return 0; fi
    [[ $rc -eq 3 ]] || die "$out"
    [[ $SECONDS -lt $end ]] || die "timeout after ${secs}s waiting for: $1"
    sleep 0.5
  done
}

cmd_absent() {
  [[ $# -eq 1 && -n "$1" ]] || bad "absent needs <query>"
  local out rc=0
  out=$(match "$1" 2>&1) || rc=$?
  [[ $rc -ne 0 ]] || die "still visible: $1"
  [[ $rc -eq 3 ]] || die "$out"
  echo "absent $1"
}

cmd_shot() {
  [[ $# -eq 1 && -n "$1" ]] || bad "shot needs <name>"
  [[ "$1" != */* ]] || die "shot name must not contain /"
  local dir file
  if [[ -n "${E2E_SHOTS:-}" ]]; then
    dir=$E2E_SHOTS
  elif [[ -n "${E2E_DIR:-}" ]]; then
    dir=$E2E_DIR/screenshots
  else
    die "set E2E_SHOTS or E2E_DIR"
  fi
  mkdir -p "$dir"
  file=$dir/$1.png
  A exec-out screencap -p >"$file" || die "screencap failed"
  [[ -s "$file" ]] || { rm -f "$file"; die "screenshot is empty: $file"; }
  echo "$file"
}

cmd_set() {
  [[ $# -ge 1 ]] || bad "set needs dark|font|locale"
  local what=$1 prev
  shift
  case "$what" in
    dark)
      [[ $# -eq 1 && ( "$1" == on || "$1" == off ) ]] || bad "set dark needs on|off"
      prev=$(A shell cmd uimode night | tr -d '\r') || die "reading night mode failed"
      echo "was: ${prev#Night mode: }"
      A shell cmd uimode night "$([[ "$1" == on ]] && echo yes || echo no)" >/dev/null || die "set dark failed"
      ;;
    font)
      [[ $# -eq 1 && "$1" =~ ^[0-9]+(\.[0-9]+)?$ ]] || bad "set font needs a numeric scale"
      prev=$(A shell settings get system font_scale | tr -d '\r') || die "reading font_scale failed"
      echo "was: $prev"
      A shell settings put system font_scale "$1" || die "set font failed"
      ;;
    locale)
      [[ $# -ge 1 ]] || bad "set locale needs <package> [tag]"
      prev=$(A shell cmd locale get-app-locales "$1" | tr -d '\r') || die "reading app locales failed"
      echo "was: $(printf '%s' "$prev" | sed 's/.*\[\(.*\)\].*/\1/')"
      A shell "cmd locale set-app-locales $(q "$1") --locales $(q "${2-}")" || die "set locale failed"
      ;;
    *) bad "unknown set target: $what" ;;
  esac
}

cmd_logmark() {
  local t
  t=$(A shell "date '+%m-%d %H:%M:%S.000'" | tr -d '\r') || die "date failed"
  echo "$t"
}

cmd_lognew() {
  [[ $# -ge 1 && -n "$1" ]] || bad "lognew needs <since> [package]"
  local since=$1 pkg=${2-} main crash out pids=""
  main=$(A shell "logcat -d -T $(q "$since") '*:E'" | tr -d '\r') || die "logcat failed"
  crash=$(A shell "logcat -d -b crash -T $(q "$since")" | tr -d '\r') || die "logcat crash buffer failed"
  out=$(printf '%s\n%s\n' "$main" "$crash" | grep -v -e '^--------- beginning' -e '^$' || true)
  if [[ -n "$pkg" && -n "$out" ]]; then
    pids=$(A shell pidof "$pkg" | tr -d '\r' || true)
    out=$(printf '%s\n' "$out" | awk -v pids="$pids" -v pkg="$pkg" '
      BEGIN { n = split(pids, a, " "); for (i = 1; i <= n; i++) p[a[i]] = 1 }
      /FATAL EXCEPTION|ANR in/ || index($0, pkg) || ($3 in p)')
  fi
  if [[ -n "$out" ]]; then printf '%s\n' "$out"; else echo "NO NEW ERRORS"; fi
}

json_step() {
  python3 -I -c '
import json, sys
print(json.dumps({"n": int(sys.argv[1]), "step": sys.argv[2], "ok": sys.argv[3] == "true", "detail": sys.argv[4]}))
' "$@"
}

cmd_run() {
  [[ $# -eq 1 ]] || bad "run needs <flow-file>"
  [[ -f "$1" ]] || die "flow file not found: $1"
  local n=0 failed=0 line verb arg out rc ok
  while IFS= read -r line || [[ -n "$line" ]]; do
    line=${line%$'\r'}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [[ -n "$line" ]] || continue
    n=$((n + 1))
    verb=${line%%[[:space:]]*}
    arg=${line#"$verb"}
    arg=${arg#"${arg%%[![:space:]]*}"}
    rc=0
    case "$verb" in
      tap | type | wait | absent) out=$(bash "$SELF" "$verb" "$arg" 2>&1 </dev/null) || rc=$? ;;
      expect) out=$(bash "$SELF" wait "$arg" 5 2>&1 </dev/null) || rc=$? ;;
      launch | stop | link | key | swipe | shot) out=$(bash "$SELF" "$verb" $arg 2>&1 </dev/null) || rc=$? ;;
      sleep) out=$(sleep "$arg" 2>&1) || rc=$? ;;
      *) out="unknown step: $verb"; rc=1 ;;
    esac
    out=${out//$'\n'/ }
    ok=true
    [[ $rc -eq 0 ]] || { ok=false; failed=1; }
    json_step "$n" "$line" "$ok" "${out:0:300}"
    if [[ "$ok" == false && "$verb" != expect && "$verb" != absent ]]; then break; fi
  done <"$1"
  exit "$failed"
}

[[ $# -ge 1 ]] || { usage; exit 1; }
command -v "$ADB" >/dev/null 2>&1 || die "adb not found: $ADB"
command -v python3 >/dev/null 2>&1 || die "missing tool: python3"
SUB=$1
shift
case "$SUB" in
  devices) cmd_devices "$@" ;;
  install) cmd_install "$@" ;;
  launch) cmd_launch "$@" ;;
  stop) cmd_stop "$@" ;;
  link) cmd_link "$@" ;;
  ui) cmd_ui "$@" ;;
  tap) cmd_tap "$@" ;;
  type) cmd_type "$@" ;;
  key) cmd_key "$@" ;;
  swipe) cmd_swipe "$@" ;;
  wait) cmd_wait "$@" ;;
  absent) cmd_absent "$@" ;;
  shot) cmd_shot "$@" ;;
  set) cmd_set "$@" ;;
  logmark) cmd_logmark "$@" ;;
  lognew) cmd_lognew "$@" ;;
  run) cmd_run "$@" ;;
  *) bad "unknown subcommand: $SUB" ;;
esac
