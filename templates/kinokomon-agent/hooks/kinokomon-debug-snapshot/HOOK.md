---
name: kinokomon-debug-snapshot
description: "Capture compact Kinokomon debug snapshots for bootstrap, commands, and message flow"
metadata:
  {
    "openclaw":
      {
        "emoji": "🧭",
        "events":
          ["agent:bootstrap", "command", "message:preprocessed", "message:sent"],
      },
  }
---

# Kinokomon Debug Snapshot

Workspace-scoped hook template for Kinokomon.

## Purpose

- record injected bootstrap files
- trace command and message lifecycle
- capture compact previews of the agent-visible body
- provide a first-stop troubleshooting trail

## Default Output

- `.openclaw/debug/kinokomon-agent-events.jsonl`
