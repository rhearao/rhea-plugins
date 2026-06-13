#!/usr/bin/env bash
# Launch the agent org: one tmux window per agent, each running Claude Code.
# Usage: ./launch.sh            (then: tmux attach -t agent-org)
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(pwd)"
SESSION="agent-org"

# All agents share ONE beads database (the main checkout's), so the board is
# consistent across worktrees.
export BEADS_DIR="$ROOT/.beads"

# Extra flags for every agent's claude invocation, e.g.:
#   AGENT_FLAGS="--permission-mode acceptEdits" ./launch.sh
AGENT_FLAGS="${AGENT_FLAGS:-}"

KICKOFF='Read CLAUDE.local.md (your role) and CLAUDE.md (org rules). Then run `bd ready --assignee <your-role> --json` and start your work loop. If nothing is ready for you, report the board state and wait.'

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Session '$SESSION' already running. Attach with: tmux attach -t $SESSION"
  exit 0
fi

tmux new-session -d -s "$SESSION" -n ceo -c "$ROOT/worktrees/ceo"
tmux new-window  -t "$SESSION" -n dev-core     -c "$ROOT/worktrees/dev-core"
tmux new-window  -t "$SESSION" -n dev-features -c "$ROOT/worktrees/dev-features"
tmux new-window  -t "$SESSION" -n qa           -c "$ROOT/worktrees/qa"

for w in ceo dev-core dev-features qa; do
  tmux send-keys -t "$SESSION:$w" \
    "export BEADS_DIR='$BEADS_DIR'; claude $AGENT_FLAGS \"$KICKOFF\"" Enter
done

tmux select-window -t "$SESSION:ceo"
echo "Org launched: 4 agents in tmux session '$SESSION'"
echo "  watch them:   tmux attach -t $SESSION   (Ctrl-b n = next agent)"
echo "  board status: BEADS_DIR=$BEADS_DIR bd list"
echo "  shut down:    tmux kill-session -t $SESSION"
