#!/bin/bash
# OpenClaw Auto-Heal — kills orphaned gateways and clears stale locks
# Designed to run every heartbeat cycle

# 1. Kill orphaned gateway processes (keep only the one on port 18789)
ACTIVE_PID=$(lsof -i :18789 -t 2>/dev/null | head -1)
for pid in $(pgrep -f 'openclaw-gateway$' 2>/dev/null); do
  if [ "$pid" != "$ACTIVE_PID" ]; then
    kill -9 "$pid" 2>/dev/null
  fi
done

# 2. Clear ALL session lock files (safe — gateway recreates them on demand)
find /home/teabagger/.openclaw/agents -name "*.lock" -type f -delete 2>/dev/null

# 3. Report status
GW=$(pgrep -c -f 'openclaw-gateway$' 2>/dev/null || echo "0")
LK=$(find /home/teabagger/.openclaw/agents -name "*.lock" -type f 2>/dev/null | wc -l)
echo "autoheal: gateways=$GW locks=$LK"
