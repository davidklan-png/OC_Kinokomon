# Task: Configure Multi-Account Discord — Kinokomon + Bountymon

## Background

Your previous analysis concluded that OpenClaw does NOT support multiple Discord bot tokens and that the only option is a single bot (Option A1). **This is incorrect.**

OpenClaw v2026.3.8 supports **named accounts** under `channels.discord.accounts.<name>`. Per the official documentation at `https://docs.openclaw.ai/channels/discord`:

- **Named accounts**: Configured via `channels.discord.accounts.<accountId>`, each with its own `token`
- **Per-account guilds**: Each account has independent guild configuration
- **Per-account policies**: Separate `allowFrom`, `dmPolicy`, `mediaMaxMb` per account
- **Routing bindings**: Connect specific guilds/accounts to specific agents via `bindings`
- The `--account <id>` flag on CLI commands routes operations to specific bot instances

The Slack channel config in `openclaw.json.bak.1` already uses this pattern — note the `"accounts": {}` field under `channels.slack`.

## What You Need To Do

### Step 1: Migrate Discord config from legacy to multi-account schema

The current `channels.discord` config uses the legacy single-account format:

```json
"discord": {
  "enabled": true,
  "botToken": "<TOKEN>",
  "guildId": "<GUILD_ID>",
  ...
}
```

Migrate it to the multi-account format:

```json
"channels": {
  "discord": {
    "enabled": true,
    "accounts": {
      "kinokomon": {
        "token": "<KINOKOMON_BOT_TOKEN_1475109888353898709>",
        "guilds": {
          "1475119306885828870": {
            "channels": {
              "general":    "<channel-id>",
              "summaries":  "<channel-id>",
              "moltbook":   "<channel-id>",
              "biz_ideas":  "<channel-id>",
              "monitoring": "<channel-id>",
              "briefing":   "<channel-id>"
            },
            "postOnlyChannels": ["monitoring", "briefing"]
          }
        },
        "dmPolicy": "allowlist",
        "allowFrom": ["<OWNER_DISCORD_USER_ID>"]
      },
      "bountymon": {
        "token": "<BOUNTYMON_BOT_TOKEN_1480187322577195059>",
        "guilds": {
          "1480183575407231091": {
            "channels": {
              "general": "<bountymon-general-channel-id>"
            }
          }
        },
        "dmPolicy": "allowlist",
        "allowFrom": ["<OWNER_DISCORD_USER_ID>"]
      }
    }
  }
}
```

### Step 2: Configure separate agent routing via bindings

Add a `bindings` array at the top level of `openclaw.json` to route each server to a separate agent for complete isolation:

```json
"bindings": [
  {
    "agentId": "main",
    "match": {
      "channel": "discord",
      "accountId": "kinokomon",
      "guildId": "1475119306885828870"
    }
  },
  {
    "agentId": "bountymon",
    "match": {
      "channel": "discord",
      "accountId": "bountymon",
      "guildId": "1480183575407231091"
    }
  }
]
```

### Step 3: Create the bountymon agent

Create an agent definition for bountymon under the `agents` config or create a workspace at `agents/bountymon/` with its own BOOTSTRAP.md and personality. This ensures Bountymon has its own sessions, context, and personality completely separate from Kinokomon.

### Step 4: Restart and verify

```bash
systemctl --user restart openclaw
```

Then verify:

```bash
openclaw channels status --probe
tail -f /tmp/openclaw/openclaw-*.log | grep "channels resolved"
```

Expected output:

```
discord channels resolved: guild:1475119306885828870 (Kinokomon) [account:kinokomon]
discord channels resolved: guild:1480183575407231091 (Bountymon) [account:bountymon]
```

## Key Benefits Over Option A1

| | Option A1 (Single Bot) | Multi-Account (This Approach) |
|---|---|---|
| Identity | Kinokomon bot name appears in Bountymon server | Each server sees its own bot name/avatar |
| Isolation | Shared sessions, risk of cross-contamination | Separate agents with independent sessions |
| Permissions | Same bot permissions everywhere | Per-account guild-level permissions |
| Branding | Confusing for Bountymon community | Clean, professional separation |

## Key Requirements Met

- **Complete identity separation**: Each bot has its own token, name, and avatar in Discord
- **Session isolation**: Bountymon agent has its own sessions — no cross-contamination with Kinokomon
- **Separate permissions**: Each account has independent `allowFrom` and `dmPolicy`
- **Single gateway instance**: Both bots run from one OpenClaw process — no need for duplicate installations

## CLI Quick Reference

```bash
# Add bountymon account via CLI
openclaw channels add --channel discord --account bountymon --token <BOUNTYMON_TOKEN>

# Check capabilities per account
openclaw channels capabilities --channel discord --account kinokomon
openclaw channels capabilities --channel discord --account bountymon

# Check status
openclaw channels status --probe
```

## Reference

- Docs: https://docs.openclaw.ai/channels/discord
- Config reference: https://docs.openclaw.ai/gateway/configuration-reference
- Multi-agent routing: https://docs.openclaw.ai/concepts/multi-agent

## Bot IDs for Reference

| Bot | Application ID | Server (Guild) ID |
|-----|---------------|-------------------|
| Kinokomon | 1475109888353898709 | 1475119306885828870 |
| Bountymon | 1480187322577195059 | 1480183575407231091 |
