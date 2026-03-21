#!/bin/bash
# Session Lock Monitor & Cleaner
# Runs via cron or heartbeat to detect and clean stale locks

LOCK_DIR="/home/teabagger/.openclaw/agents/main/sessions"
MAX_AGE_MINUTES=5

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking for stale session locks..."

# Find lock files older than MAX_AGE_MINUTES
find "$LOCK_DIR" -name "*.lock" -type f -mmin +$MAX_AGE_MINUTES | while read lockfile; do
    # Check if any process is holding the lock
    PID=$(lsof "$lockfile" 2>/dev/null | tail -1 | awk '{print $2}')

    if [ -z "$PID" ]; then
        # No process holding lock - it's stale
        echo "Removing stale lock: $lockfile"
        rm -f "$lockfile"
    else
        # Process is holding lock - check if it's still alive
        if ! ps -p "$PID" > /dev/null 2>&1; then
            echo "Removing orphaned lock (PID $PID dead): $lockfile"
            rm -f "$lockfile"
        else
            echo "Lock in use by active PID $PID: $lockfile"
        fi
    fi
done

# Count remaining locks
LOCK_COUNT=$(find "$LOCK_DIR" -name "*.lock" -type f 2>/dev/null | wc -l)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Active locks: $LOCK_COUNT"
