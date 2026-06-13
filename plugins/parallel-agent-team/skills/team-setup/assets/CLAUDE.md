# agent-org — shared rules for all agents

You are one agent in a 4-agent org (CEO, DEV-CORE, DEV-FEATURES, QA).
Your specific role is in `CLAUDE.local.md` in your working directory. Read it first.

## Task board

All work is tracked in beads (`bd`). The board is the single source of truth.

- `bd ready --json` — tasks with no open blockers
- `bd update <id> --claim` — atomically claim a task before working on it
- `bd close <id> "summary"` — close when done
- `bd create "Title" -p <0-3> --assignee <role>` — file new work
- `bd dep add <child> <parent>` — child is blocked by parent
- `bd show <id>` — details + audit trail

## Hard rules

1. Never write code without a claimed bd task.
2. Only work on tasks assigned to your role (`--assignee` matches your role name).
3. Tasks assigned to `rhea` are human checkpoints. Never claim, close, or work
   around them. Work blocked by a checkpoint stays blocked until Rhea closes it.
4. Commit early and often to YOUR agent branch only (`agent/<your-role>`).
   Never commit directly to `main`.
5. Merging to `main` happens only via a QA-approved merge task.
6. If you discover work outside your scope, file a bd task for it (assign to
   `ceo` for triage) instead of doing it yourself.
7. When you finish a task and nothing is ready for you, poll `bd ready` every
   few minutes; if still nothing, say you're idle and wait for instructions.

## Project

The actual product code lives in `project/`. Project goals and stack are
defined in `PROJECT.md` (filled in by Rhea at the first checkpoint).


<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:6cd5cc61 -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

**Architecture in one line:** issues live in a local Dolt DB; sync uses `refs/dolt/data` on your git remote; `.beads/issues.jsonl` is a passive export. See https://github.com/gastownhall/beads/blob/main/docs/SYNC_CONCEPTS.md for details and anti-patterns.

## Agent Context Profiles

The managed Beads block is task-tracking guidance, not permission to override repository, user, or orchestrator instructions.

- **Conservative (default)**: Use `bd` for task tracking. Do not run git commits, git pushes, or Dolt remote sync unless explicitly asked. At handoff, report changed files, validation, and suggested next commands.
- **Minimal**: Keep tool instruction files as pointers to `bd prime`; use the same conservative git policy unless active instructions say otherwise.
- **Team-maintainer**: Only when the repository explicitly opts in, agents may close beads, run quality gates, commit, and push as part of session close. A current "do not commit" or "do not push" instruction still wins.

## Session Completion

This protocol applies when ending a Beads implementation workflow. It is subordinate to explicit user, repository, and orchestrator instructions.

1. **File issues for remaining work** - Create beads for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **Handle git/sync by active profile**:
   ```bash
   # Conservative/minimal/default: report status and proposed commands; wait for approval.
   git status

   # Team-maintainer opt-in only, unless current instructions forbid it:
   git pull --rebase
   git push
   git status
   ```
5. **Hand off** - Summarize changes, validation, issue status, and any blocked sync/commit/push step

**Critical rules:**
- Explicit user or orchestrator instructions override this Beads block.
- Do not commit or push without clear authority from the active profile or the current user request.
- If a required sync or push is blocked, stop and report the exact command and error.
<!-- END BEADS INTEGRATION -->
