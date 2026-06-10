#!/usr/bin/env bash
# Launch training inside a detached tmux session so closing your shell does
# NOT kill the run. Re-run this script and it just attaches to the session.
#
#   ./run_tmux.sh                # start (or attach)
#   ./run_tmux.sh resume         # resume the wandb run id below
#   tmux attach -t tunix         # reattach manually
#   tmux kill-session -t tunix   # stop everything

set -euo pipefail

SESSION=tunix
REPO=/home/ext_elinajin2004_gmail_com/tpu-2026
VENV=/home/ext_elinajin2004_gmail_com/venvs/tunix
WANDB_RUN_ID="${WANDB_RUN_ID:-}"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Session '$SESSION' already exists — attaching."
  exec tmux attach -t "$SESSION"
fi

LOG="$REPO/outputs/logs/train_$(git -C "$REPO" rev-parse --short HEAD)_$(date +%Y%m%d_%H%M%S).log"

INNER="cd $REPO/scripts && source $VENV/bin/activate && python -u train.py"
if [[ "${1:-}" == "resume" && -n "$WANDB_RUN_ID" ]]; then
  INNER="cd $REPO/scripts && source $VENV/bin/activate && WANDB_RUN_ID=$WANDB_RUN_ID python -u train.py --wandb-run-id $WANDB_RUN_ID"
fi

CMD="bash -lc '$INNER 2>&1 | tee -a $LOG; echo; echo \"--- process exited (\$?) at \$(date) ---\"; exec bash'"

tmux new-session -d -s "$SESSION" "$CMD"
echo "Started tmux session '$SESSION'. Attach with: tmux attach -t $SESSION"
echo "Log file: tail -f $LOG"
