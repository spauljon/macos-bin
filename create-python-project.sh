#!/usr/bin/env bash
set -x

set -euo pipefail

# -----------------------------
# Config / defaults
# -----------------------------
PY_VER="3.13.7"            # Which Python to install into the venv
DESC=""
AUTHOR="${AUTHOR:-Your Name}"
YEAR="$(date +%Y)"
INIT_GIT=false
MAKE_CLI=false
PROJECT=""
UV_DIR=".tools/uv"       # uv will be installed here (per-project)
UV_BIN="$UV_DIR/bin/uv"  # uv binary path after install

usage() {
  cat <<EOF
Usage: $0 <project_name> [--git] [--cli]

Examples:
  $0 my_project
  $0 my_project --git --cli

This script requires only: bash + curl. (git is optional)
It will:
  • Download a local copy of 'uv' into .tools/uv
  • Use uv to download Python ${PY_VER} and create .venv
  • Scaffold a modern src-layout project with tests and dev tooling
EOF
}

if [[ $# -lt 1 ]]; then usage; exit 1; fi
PROJECT="$1"; shift || true

while [[ $# -gt 0 ]]; do
  case "$1" in
    --python) PY_VER="$2"; shift 2 ;;
    --desc)   DESC="$2"; shift 2 ;;
    --author) AUTHOR="$2"; shift 2 ;;
    --git)    INIT_GIT=true; shift ;;
    --cli)    MAKE_CLI=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

PKG_NAME="${PROJECT//-/_}"
CONSOLE_NAME="${PROJECT//_/-}"

require() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: '$1' is required but not found on PATH." >&2
    exit 1
  fi
}

# Only hard requirements: curl + bash/sh
require curl

echo "==> Creating project structure: ${PROJECT}"
mkdir -p "${PROJECT}"/{src/${PKG_NAME},tests,.tools}
cd "${PROJECT}"

# -----------------------------
# Install uv locally (no host deps)
# -----------------------------
install_uv() {
  if [[ -x "$UV_BIN" ]]; then
    echo "==> uv already present at $UV_BIN"
    return
  fi
  echo "==> Installing uv locally into $UV_DIR ..."
  mkdir -p "$UV_DIR"
  # The installer honors UV_INSTALL_DIR for target location.
  # It downloads a single static binary for your OS/arch.
  UV_INSTALL_DIR="$UV_DIR" curl -fsSL https://astral.sh/uv/install.sh | sh
  if [[ ! -x "$UV_BIN" ]]; then
    echo "Failed to install uv." >&2
    exit 1
  fi
  echo "==> uv installed: $($UV_BIN --version)"
}

export UV_INSTALL_DIR='.tools/uv/bin'

install_uv

# -----------------------------
# Minimal files
# -----------------------------
cat > .gitignore <<'EOF'
__pycache__/
*.py[cod]
*.pyo
.venv/
build/
dist/
*.egg-info/
.pytest_cache/
.mypy_cache/
.coverage
htmlcov/
.vscode/
.idea/
.tools/
EOF

cat > README.md <<EOF
# ${PROJECT}

${DESC}

## Quick start

\`\`\`bash
# activate venv
source .venv/bin/activate   # (Windows Git Bash: source .venv/Scripts/activate)

# run tests
pytest -q

# format, lint, type-check
make fmt lint type
\`\`\`
EOF

cat > LICENSE <<EOF
MIT License

Copyright (c) ${YEAR} ${AUTHOR}

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF

cat > "src/${PKG_NAME}/__init__.py" <<EOF
__all__ = ["__version__"]
__version__ = "0.1.0"
EOF

if $MAKE_CLI; then
  cat > "src/${PKG_NAME}/cli.py" <<'EOF'
def main():
    print("Hello from CLI!")
EOF
fi

cat > "src/${PKG_NAME}/core.py" <<'EOF'
def add(a: int, b: int) -> int:
    return a + b
EOF

cat > tests/test_core.py <<EOF
from ${PKG_NAME}.core import add

def test_add():
    assert add(2, 2) == 4
EOF

# -----------------------------
# pyproject + tooling
# -----------------------------
cat > pyproject.toml <<EOF
[build-system]
requires = ["setuptools>=68", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "${PROJECT}"
version = "0.1.0"
description = "${DESC}"
readme = "README.md"
requires-python = ">=${PY_VER}"
license = { file = "LICENSE" }
authors = [{ name = "${AUTHOR}" }]
dependencies = []

[project.optional-dependencies]
dev = [
  "pytest>=8",
  "coverage[toml]>=7",
  "black>=24",
  "isort>=5",
  "flake8>=7",
  "mypy>=1.10",
  "pre-commit>=3.7"
]
EOF

if $MAKE_CLI; then
cat >> pyproject.toml <<EOF
[project.scripts]
${CONSOLE_NAME} = "${PKG_NAME}.cli:main"
EOF
fi

cat >> pyproject.toml <<'EOF'

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "-q"

[tool.coverage.run]
source = ["src"]
branch = true

[tool.coverage.report]
show_missing = true
skip_covered = true

[tool.black]
line-length = 100
target-version = ["py312","py311","py310"]

[tool.isort]
profile = "black"
line_length = 100
src_paths = ["src","tests"]

[tool.mypy]
python_version = "3.12"
strict = true
pretty = true
warn_unused_ignores = true
warn_redundant_casts = true
disallow_untyped_defs = true
plugins = []
EOF

cat > .pre-commit-config.yaml <<'EOF'
repos:
  - repo: https://github.com/psf/black
    rev: 24.8.0
    hooks: [{ id: black }]

  - repo: https://github.com/pycqa/isort
    rev: 5.13.2
    hooks: [{ id: isort }]

  - repo: https://github.com/pycqa/flake8
    rev: 7.1.1
    hooks: [{ id: flake8 }]

  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.6.0
    hooks:
      - id: check-merge-conflict
      - id: check-yaml
      - id: end-of-file-fixer
      - id: trailing-whitespace
EOF

cat > .editorconfig <<'EOF'
root = true
[*]
indent_style = space
indent_size = 4
end_of_line = lf
charset = utf-8
trim_trailing_whitespace = true
insert_final_newline = true
EOF

cat > Makefile <<'EOF'
.PHONY: venv install dev test fmt lint type cov precommit

# All commands use the project-local uv (in .tools/uv/bin/uv)

venv:
	@if [ ! -d .venv ]; then .tools/uv/bin/uv venv .venv --python "$(PY_VER)"; fi
	@echo "Activate with: source .venv/bin/activate"

install:
	.tools/uv/bin/uv pip install -e ".[dev]"

dev: venv install precommit
	@echo "Dev environment ready."

test:
	pytest

fmt:
	black .
	isort .

lint:
	flake8 .

type:
	mypy src

cov:
	coverage run -m pytest
	coverage report

precommit:
	pre-commit install
EOF

# Replace placeholder for PY_VER in Makefile header
sed -i.bak "1s;^;PY_VER=${PY_VER}\n; " Makefile && rm -f Makefile.bak

# -----------------------------
# Create venv and install deps (with uv-managed Python)
# -----------------------------
echo "==> Installing Python ${PY_VER} and creating .venv via uv ..."
"$UV_BIN" python install "${PY_VER}"
"$UV_BIN" venv .venv --python "${PY_VER}"
ln -s "$(pwd)/.tools/uv/bin/uv" .venv/bin/

# Activate and install dev deps using uv's pip
ACTIVATE="source .venv/bin/activate"
if [[ -f ".venv/Scripts/activate" ]]; then
  ACTIVATE="source .venv/Scripts/activate"
fi

bash -c "${ACTIVATE} && $UV_BIN pip install -e '.[dev]'"

# -----------------------------
# Git (optional)
# -----------------------------
if $INIT_GIT; then
  if command -v git >/dev/null 2>&1; then
    git init -q
    git add .
    git commit -m "chore: initial scaffold (no host python)" >/dev/null 2>&1 || true
    bash -c "${ACTIVATE} && pre-commit install"
  else
    echo "(!) git not found; skipping repo init."
  fi
fi

echo
echo "✅ Project '${PROJECT}' ready with zero host Python."
echo "Next steps:"
echo "  1) ${ACTIVATE}"
echo "  2) make dev"
echo "  3) make test"
if $MAKE_CLI; then
  echo "  4) Try your CLI: '${CONSOLE_NAME}'"
fi
