#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SAVE_SCRIPT="$SCRIPT_DIR/save-session.sh"
INTERVAL="${1:-15}"

if ! command -v crontab &>/dev/null; then
    echo "crontab not available on this system." >&2
    echo "You can run save-session.sh manually or set up a systemd timer instead." >&2
    exit 1
fi

CRON_LINE="*/${INTERVAL} * * * * /bin/bash ${SAVE_SCRIPT}"
MARKER="# tmux-recarm"

EXISTING=$(crontab -l 2>/dev/null || true)

if echo "$EXISTING" | grep -qF "$MARKER"; then
    echo "Replacing existing tmux-recarm cron entry..."
    UPDATED=$(echo "$EXISTING" | grep -vF "$MARKER")
    echo "${UPDATED}
${CRON_LINE} ${MARKER}" | crontab -
else
    echo "${EXISTING}
${CRON_LINE} ${MARKER}" | crontab -
fi

echo "Installed cron job: save tmux sessions every ${INTERVAL} minutes."
echo "View with: crontab -l"
