# tmux-recarm

Save and restore tmux sessions across reboots. No plugins required — just bash scripts.

Saves session names, window names, pane working directories, pane layouts, and running commands. Snapshots are stored in `~/.tmux-recarm/` (configurable via `TMUX_RECARM_DIR`).

## Quick start

```bash
# Save current tmux sessions
bash save-session.sh

# Restore after a reboot
bash restore-session.sh
tmux attach
```

## Automatic periodic saves

Install a cron job that saves every 15 minutes (default):

```bash
bash setup.sh        # every 15 min
bash setup.sh 5      # every 5 min
```

Remove it with `crontab -e` and delete the `# tmux-recarm` line.

## Restore from a specific snapshot

Snapshots are timestamped in `~/.tmux-recarm/`:

```bash
ls ~/.tmux-recarm/snapshot-*.txt
bash restore-session.sh ~/.tmux-recarm/snapshot-20260326-143000.txt
```

By default, `restore-session.sh` uses the latest snapshot.

## What gets saved

| Saved                  | Not saved             |
|------------------------|-----------------------|
| Session names          | Shell history         |
| Window names & indices | Scroll-back buffer    |
| Pane working dirs      | Environment variables |
| Pane layouts (splits)  | Running process state |
| Active pane/window     |                       |

## Configuration

| Variable           | Default             | Description                  |
|--------------------|---------------------|------------------------------|
| `TMUX_RECARM_DIR`  | `~/.tmux-recarm`    | Where snapshots are stored   |

Old snapshots are automatically pruned to keep the 50 most recent.
