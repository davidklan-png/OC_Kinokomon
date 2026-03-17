# Task: Incorporate VS Code 1.111 Agent Controls Into Kinokomon

## Background

Visual Studio Code 1.111 introduced four agent-facing ideas worth porting into
the Kinokomon OpenClaw setup:

- **Agent permissions**: session-level control over how much authority the agent
  has during a run
- **Autopilot (Preview)**: allow the agent to keep iterating until the bounded
  task is complete
- **Agent-scoped hooks (Preview)**: attach logic to one agent without affecting
  every other chat flow
- **Agent troubleshooting**: capture debug snapshots that explain what the agent
  saw and what it did

Reference:
- VS Code 1.111 release notes: `https://code.visualstudio.com/updates/v1_111`

## Constraint In This Repo

This repository does **not** track the live runtime surfaces where Kinokomon is
actually configured:

- `openclaw.json` is ignored in `.gitignore`
- `vault` is a symlink to `/mnt/c/Users/david/vault`
- the Kinokomon bootstrap docs and custom workspace hook therefore live outside
  this repo's tracked git surface

Because of that, the safe version-control move here is to commit:

- a clear rollout document
- redacted template snippets
- a reusable workspace hook template

## Recommended Mapping

### 1. Agent permissions → session defaults + owner-gated elevated exec

Use OpenClaw session defaults and sender-gated elevation to express
permissions:

- `agents.defaults.thinkingDefault`
- `agents.defaults.verboseDefault`
- `agents.defaults.elevatedDefault`
- `tools.elevated.allowFrom`

Recommended Kinokomon baseline:

- default mode: **balanced**
- `thinkingDefault`: `medium`
- `verboseDefault`: `off`
- `elevatedDefault`: `off`
- only the owner can enable elevated host exec per session

### 2. Autopilot → bounded autonomous mode

Autopilot should be treated as an **operating mode**, not a new unrestricted
capability.

Good Kinokomon autopilot targets:

- `#monitoring`
- `#briefing`
- bounded vault maintenance
- scheduled Kinokomon page updates
- diagnostics with clear stop conditions

Autopilot should still stop for:

- external posts outside approved flows
- destructive cross-workspace changes
- identity/routing/credential edits

### 3. Agent-scoped hooks → workspace hooks

OpenClaw already supports workspace hooks under:

```text
<workspace>/hooks/
```

That is already agent-scoped in practice because discovery happens per
workspace. Kinokomon can use a dedicated workspace hook for:

- bootstrap snapshots
- command tracing
- preprocessed message snapshots
- outbound delivery summaries

### 4. Agent troubleshooting → compact JSONL snapshots

Use a lightweight hook to emit compact JSONL records instead of enabling
full verbose logging for every turn.

Recommended capture points:

- `agent:bootstrap`
- `command`
- `message:preprocessed`
- `message:sent`

Recommended fields:

- timestamp
- session key
- channel/account/conversation identifiers
- bootstrap file list
- compact preview of the body seen by the agent

## Safe Rollout Checklist

1. Apply the redacted config template in `templates/kinokomon-agent/`
2. Add the workspace hook template under the real Kinokomon workspace
3. Restart the gateway
4. Run:

```bash
openclaw hooks list
openclaw hooks info kinokomon-debug-snapshot
openclaw sandbox explain --agent main
```

5. Confirm the snapshot file is being written during a real agent turn

## Expected Outcome

After rollout, Kinokomon should have:

- explicit session-level permission defaults
- a documented balanced/supervised/autopilot operating model
- a workspace-only debug hook
- a repeatable troubleshooting path that does not require full transcript
  spelunking first
