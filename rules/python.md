---
paths:
  - "**/*.py"
  - "**/*.pyi"
  - "**/*.ipynb"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
  - "**/uv.lock"
  - "**/poetry.lock"
  - "**/Pipfile"
---

# Python

- Use the project's env/dependency tool: `uv.lock` → `uv add`, `poetry.lock` → `poetry add`, `Pipfile` → `pipenv install`; otherwise pip inside the project venv (and update `requirements.txt` by hand). Never install globally.
- Use framework generators where they exist (`django-admin startapp`, `manage.py makemigrations`, `alembic revision --autogenerate`).
- Type hints on public functions; run the project's checker (mypy / pyright) and linter (ruff) if configured.
- Catch specific exceptions; never bare `except:` or `except Exception: pass`.
- No mutable default arguments (`def f(x=[])`); use `None` and create inside.
- Open files, connections, and locks with `with`.
