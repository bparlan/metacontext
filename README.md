# OhMyPi (OMP) Spec-Driven Development Framework

> **Production-Grade Autonomous AI Engineering Infrastructure**

**Status:** Under Development · 2026–Present

---

## 1. The Problem: Agentic Chaos in Production

AI coding agents are powerful but notoriously fragile:

- **Context drift** after long sessions
- **Overwritten state** with no audit trail
- **Infinite loops** from self-referential fixes
- **No verification** that code actually satisfies requirements

OMP solves this with **Spec-Driven Development (SDD)**: artifacts, not conversations, are the source of truth.

---

## 2. Core Architecture

OMP applies three engineering principles directly to agent orchestration:

| Principle | Rule |
|-----------|------|
| **One Transform at a Time** | Each skill performs exactly one specialized transformation |
| **Deterministic Outputs** | Agents parse/read state before writing; pure functions |
| **Artifact Persistence** | Every SDD step serialized into versioned Markdown artifacts |

---

## 3. Substrate Plane (Instant Bootstrap)

`metacontext` includes the minimal substrate to deploy OMP infra on any fresh computer:

| File | Purpose |
|------|---------|
| `.mise.toml` | Pins `python 3.12`, `uv latest`, `just latest` |
| `justfile` | Universal command contract: `setup`, `check`, `fix`, `gate`, `graph-*` |
| `scripts/deploy-skills.sh` | Deploys repo `skills/` → `~/.omp/agent/skills/` |
| `scripts/patch-config.py` | Merges default config into `~/.omp/agent/config.yml` |
| `AGENTS.md` | Global instructions: caveman + ponytail |

**Bootstrap on any machine:**

```bash
git clone https://github.com/bparlan/metacontext.git
cd metacontext
mise install
just setup
```

---

## 4. Repo Layout

```
metacontext/
├── .mise.toml          # Substrate versions
├── justfile            # Command contract
├── AGENTS.md           # Global agent instructions
├── README.md           # This spec
├── scripts/
│   ├── deploy-skills.sh   # Repo → ~/.omp/agent/skills/
│   └── patch-config.py   # Default config merge
├── skills/             # Source-of-truth skills (deployed to ~/.omp)
├── agents/             # Agent definitions
├── templates/          # Milestone/spec artifact templates
└── docs/               # Architecture & design docs
```

---

## 5. Key Design Decisions

### Repo is Source of Truth
The old `gitcopyscript` copied *from* `~/.omp/agent` *to* the repo (backup direction). `metacontext` reverses this: the repo deploys *to* `~/.omp/agent`. On fresh pull, skills and config come from git.

### Runtime State Separation
`~/.omp/agent/` contains SQLite dbs, `blobs/`, `sessions/` — ephemeral runtime state. Nothing from that directory is tracked in git. The repo only carries source code, skills, and substrate.

### Config Merge, Not Overwrite
`patch-config.py` merges defaults into existing `config.yml` without destroying user customizations.

---

## 6. Roadmap

- [x] Substrate plane: `.mise.toml` + `justfile`
- [x] Skills deployment script
- [x] Config patcher
- [ ] Ladybug graph integration (`lbug`)
- [ ] `lbug` install recipe in `justfile`
- [ ] State plane: `run_state.json` / `work_ledger.json` (manual for now)
