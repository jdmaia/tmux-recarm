#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${TMUX_RECARM_DIR:-$HOME/.tmux-recarm}"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +%Y%m%d-%H%M%S)
SNAPSHOT="$BACKUP_DIR/snapshot-${TIMESTAMP}.txt"
LATEST="$BACKUP_DIR/latest.txt"

if ! tmux info &>/dev/null; then
    echo "tmux server not running, nothing to save." >&2
    exit 0
fi

SESSION_COUNT=0

tmux list-sessions -F '#{session_name}' 2>/dev/null | while read -r session; do
    tmux list-windows -t "$session" -F '#{session_name}	#{window_index}	#{window_name}	#{window_layout}	#{window_active}' 2>/dev/null | while read -r wline; do
        IFS=$'\t' read -r sname widx wname wlayout wactive <<< "$wline"
        tmux list-panes -t "${sname}:${widx}" -F '#{pane_index}	#{pane_current_path}	#{pane_current_command}	#{pane_active}' 2>/dev/null | while read -r pline; do
            IFS=$'\t' read -r pidx ppath pcmd pactive <<< "$pline"
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                "$sname" "$widx" "$wname" "$wlayout" "$wactive" \
                "$pidx" "$ppath" "$pcmd" "$pactive"
        done
    done
    SESSION_COUNT=$((SESSION_COUNT + 1))
done > "$SNAPSHOT"

if [[ ! -s "$SNAPSHOT" ]]; then
    rm -f "$SNAPSHOT"
    echo "No sessions to save." >&2
    exit 0
fi

cp "$SNAPSHOT" "$LATEST"

# Prune old snapshots, keep the 50 most recent
ls -1t "$BACKUP_DIR"/snapshot-*.txt 2>/dev/null | tail -n +51 | xargs -r rm -f

echo "Saved tmux sessions to $SNAPSHOT"
