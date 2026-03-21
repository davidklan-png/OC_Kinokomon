#!/bin/bash
# Gateway Health Monitor
# Detects multiple gateway processes and kills orphans

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking gateway health..."

# Count gateway processes
GATEWAY_COUNT=$(pgrep -c openclaw-gateway 2>/dev/null || echo "0")

if [ "$GATEWAY_COUNT" -gt 1 ]; then
    echo "⚠️  WARNING: Multiple gateway processes detected ($GATEWAY_COUNT)"

    # Find the one listening on port 18789 (the active one)
    ACTIVE_PID=$(lsof -i :18789 -t 2>/dev/null | head -1)

    if [ -n "$ACTIVE_PID" ]; then
        echo "Active gateway PID: $ACTIVE_PID"

        # Kill all other gateway processes
        pgrep openclaw-gateway | while read PID; do
            if [ "$PID" != "$ACTIVE_PID" ]; then
                echo "Killing orphaned gateway PID: $PID"
                kill "$PID" 2>/dev/null
            fi
        done

        sleep 2

        # Verify only one remains
        REMAINING=$(pgrep -c openclaw-gateway 2>/dev/null || echo "0")
        echo "Gateway processes after cleanup: $REMAINING"
    else
        echo "ERROR: No active gateway found on port 18789"
        echo "Manual intervention required"
    fi
elif [ "$GATEWAY_COUNT" -eq 1 ]; then
    echo "✅ Gateway health OK (1 process running)"
else
    echo "❌ ERROR: No gateway processes running!"
    echo "Starting gateway..."
    systemctl --user start openclaw
fi
