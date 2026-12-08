set shell := ["bash", "-cu"]
set dotenv-load := true

default:
    @just --list

# --- Substrate Plane: Self-bootstrap on fresh computer ---

setup:
    @echo "==> Installing lbug (LadybugDB)..."
    @just install-lbug
    @echo "==> Deploying skills to ~/.omp/agent/skills/ ..."
    @bash scripts/deploy-skills.sh
    @echo "==> Patching ~/.omp/agent/config.yml ..."
    @just config-patch
    @echo "==> Setup complete."

install-lbug:
    @if command -v lbug >/dev/null 2>&1; then \
        echo "lbug already installed ($(lbug version 2>&1 | head -1))"; \
    else \
        echo "lbug not found. Install via: brew install lbug or download from https://github.com/ladybugdb/ladybug/releases"; \
        echo "Proceeding without lbug. Graph Plane will be unavailable until installed."; \
    fi

# --- Plane 1: Command Contract ---

check:
    @uvx ruff check

fix:
    @uvx ruff check --fix
    @uvx ruff format

# --- Plane 3: Scope Plane ---

graph-init:
    @python3 bin/init-graph

graph-query:
    @if [ -z "{{query}}" ]; then echo "Usage: just graph-query '<cypher>'"; exit 1; fi
    @python3 bin/verify-scope.py --graph-path=.omp/graph/metacontext.lbug --graph --query="{{query}}"

test-collect:
    @if [ -z "{{path}}" ]; then echo "Usage: just test-collect <path>"; exit 1; fi
    @uv run pytest --collect-only -q "{{path}}"

graph-scope-check:
    @if [ -z "{{scope}}" ]; then echo "Usage: just graph-scope-check 'file1.py,src/dir/'"; exit 1; fi
    @python3 bin/verify-scope.py --scope="{{scope}}" --graph-path=.omp/graph/metacontext.lbug --graph

gate:
    @just check
    @just test-collect "."
    @just graph-scope-check "{{scope}}"

# --- State Plane ---

config-patch:
    @echo "Patching config.yml (default settings)..."
    @python3 scripts/patch-config.py ~/.omp/agent/config.yml

# --- Help ---

help-foundation:
    @echo "Foundation recipes:"
    @echo "  setup         - Bootstrap infra on fresh computer (lbug + skills + config)"
    @echo "  check / fix   - Lint and format via uvx ruff"
    @echo "  gate          - Full verification gate (check + test-collect + graph-scope-check)"
    @echo "  graph-init    - Initialize Ladybug graph for this project"
    @echo "  graph-query   - Run raw Cypher query against project graph"
