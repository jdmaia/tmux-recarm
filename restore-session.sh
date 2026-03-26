#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${TMUX_RECARM_DIR:-$HOME/.tmux-recarm}"
SNAPSHOT="${1:-$BACKUP_DIR/latest.txt}"

if [[ ! -f "$SNAPSHOT" ]]; then
    echo "No snapshot found at $SNAPSHOT" >&2
    echo "Usage: $0 [snapshot-file]" >&2
    exit 1
fi

if [[ ! -s "$SNAPSHOT" ]]; then
    echo "Snapshot file is empty: $SNAPSHOT" >&2
    exit 1
fi

RESTORED_SESSIONS=()
RESTORED_WINDOWS=0

while IFS=$'\t' read -r sname widx wname wlayout _ pidx ppath pcmd _; do
    [[ -z "$sname" ]] && continue

    if ! tmux has-session -t "$sname" 2>/dev/null; then
        tmux new-session -d -s "$sname" -n "$wname" -c "$ppath" 2>/dev/null || continue
        RESTORED_SESSIONS+=("$sname")
        RESTORED_WINDOWS=$((RESTORED_WINDOWS + 1))

        # Apply layout to the first window after creation
        tmux select-layout -t "${sname}:${wname}" "$wlayout" 2>/dev/null || true
        continue
    fi

    # Session exists — check if this window index already exists
    if tmux list-windows -t "$sname" -F '#{window_index}' 2>/dev/null | grep -qx "$widx"; then
        # Window exists; for additional panes, split
        if [[ "$pidx" -gt 0 ]]; then
            tmux split-window -t "${sname}:${widx}" -c "$ppath" 2>/dev/null || true
        fi
    else
        tmux new-window -t "${sname}" -n "$wname" -c "$ppath" 2>/dev/null || continue
        RESTORED_WINDOWS=$((RESTORED_WINDOWS + 1))
    fi
done < "$SNAPSHOT"

# Apply saved layouts per window
declare -A SEEN_LAYOUTS
while IFS=$'\t' read -r sname widx _ wlayout _ _ _ _ _; do
    key="${sname}:${widx}"
    if [[ -z "${SEEN_LAYOUTS[$key]:-}" ]]; then
        tmux select-layout -t "$key" "$wlayout" 2>/dev/null || true
        SEEN_LAYOUTS[$key]=1
    fi
done < "$SNAPSHOT"

echo "Restored ${#RESTORED_SESSIONS[@]} session(s), ${RESTORED_WINDOWS} window(s) from $SNAPSHOT"
echo "Attach with: tmux attach"
