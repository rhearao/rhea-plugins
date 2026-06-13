---
name: team-setup
description: Scaffold a multi-agent Claude Code "org" on any repo — a beads (bd) task board with DAG dependencies and human checkpoints, one git worktree per agent, role-specific agent instructions, and a tmux launcher so every agent runs as its own Claude Code session (visible in the Claude mobile app). Use this whenever the user wants multiple Claude/AI agents working in parallel on a codebase, mentions an "agent org", "AI company", "agent team", "CEO agent", "multi-agent setup", beads/bd task boards for agents, git-worktree-per-agent workflows, or wants to recreate a "Taylor-style" parallel Claude Code setup — even if they don't name these tools explicitly.
---

# Agent Org Setup

Scaffold an organization of parallel Claude Code agents around a git repo:
a shared beads task board (DAG + human checkpoints), one git worktree + branch
per agent, per-role instructions, and a tmux launcher.

## Architecture (why each piece exists)

- **beads (`bd`)** — the coordination layer. Tasks form a dependency DAG;
  `bd ready` surfaces only unblocked tasks, so agents self-schedule without
  talking to each other. Atomic claiming prevents two agents grabbing one task.
- **One git worktree per agent** — parallel checkouts of the same repo, each
  on its own branch (`agent/<role>`), so agents never clobber each other.
- **`CLAUDE.local.md` per worktree** — gitignored, so each worktree carries a
  different role identity while sharing all committed files (`CLAUDE.md` holds
  the org-wide rules every agent reads).
- **Human checkpoints** — tasks assigned to the human block downstream work
  until the human closes them. This is the approval gate; never let agents
  claim or close them.
- **tmux launcher** — one window per agent running `claude`; sessions appear
  in the Claude mobile app's Code tab for remote monitoring.

## Workflow

### 1. Gather parameters (ask only what's missing)

**Default to the barebone, project-agnostic scaffold.** Do not invent
project-specific content: PROJECT.md stays an empty fill-in template, role
files stay generic, and the seed DAG's first task is the human defining the
project. The org is infrastructure; the project gets defined later, by the
human, at checkpoint #1. Only tailor roles or content when the user
explicitly describes their project or asks for custom roles.

- **Target**: new folder (default), or existing repo? (If existing: scaffold
  goes in the repo root; never overwrite an existing CLAUDE.md — merge the
  org rules into it instead.)
- **Team**: default `ceo` (dispatcher, writes no code), `dev-core`
  (architecture/backend), `dev-features` (UI/features), `qa` (quality gate,
  sole merger to main). If the user names custom roles, use theirs — but
  always include exactly one dispatcher and one QA unless they opt out;
  without a QA gate, agents merge unreviewed code to main.
- **Human's name**: the checkpoint assignee (ask, or use the obvious name from
  context).

### 2. Generate the scaffold

Copy templates from this skill's `assets/` directory and adapt:

```
<repo>/
├── CLAUDE.md          # org rules (assets/CLAUDE.md) — update the role list
├── PROJECT.md         # goal template (assets/PROJECT.md)
├── README.md          # write fresh: team table, setup + launch instructions
├── .gitignore         # must include: worktrees/  CLAUDE.local.md
├── roles/<ROLE>.md    # one per role (adapt assets/roles/*.md)
├── setup.sh           # assets/setup.sh — edit the AGENTS=() array
└── launch.sh          # assets/launch.sh — edit the window list
```

Role files: keep the claim → work → close loop structure from the templates.
Each role needs: scope (what it owns), its loop, and what to do when blocked
(file a task for the dispatcher, never guess).

When customizing scripts, keep these invariants:
- `setup.sh` is idempotent (safe to re-run; guards on `.git`, `.beads`,
  existing worktrees, `.beads/.seeded`).
- The seed DAG starts with a human checkpoint ("define PROJECT.md") that
  blocks the dispatcher's planning task — agents must not start before the
  human defines the goal.
- `launch.sh` exports a single shared `BEADS_DIR` (the main checkout's
  `.beads`) so all worktrees see one board.
- Role names in `AGENTS=()`, role filenames, branch names, and tmux windows
  must match exactly (lowercase role on the board, `ROLES/<UPPERCASE>.md`).

### 3. Verify before handing over

Run `bash -n setup.sh launch.sh` and, where possible, a dry run of setup.sh
in a temp directory with `bd`/`claude`/`tmux` stubbed (see the templates'
structure — the worktree and role-file logic is testable without real tools).
Confirm: worktrees on correct branches, each `CLAUDE.local.md` has the right
role, seed tasks created with the checkpoint dependency.

### 4. Hand over

Tell the user the three commands and the flow:

```
./setup.sh                 # once: repo + board + worktrees
# fill PROJECT.md, bd close <checkpoint-id> "defined"
./launch.sh                # tmux session, one window per agent
```

Flow: human defines goals → dispatcher builds DAG → devs build in parallel
worktrees → QA gates merges to main → checkpoints pause for the human.
Warn about token burn: N agents ≈ N parallel Claude Code sessions; suggest
launching only agents with ready work.
