---
name: ping-me
description: "One-shot reminders via natural language. Say 'remind me...' and get pinged when it's time. Works with any channel: QQ, Telegram, Discord, WhatsApp, etc."
metadata: {"openclaw":{"emoji":"⏰","requires":{"bins":["openclaw","python3"]}}}
---

# ping-me ⏰

Set one-shot reminders through natural language. The reminder fires once, delivers to the user's active chat channel, then auto-deletes.

## How It Works

User says something like:
- "Remind me in 30 minutes to take a break"
- "提醒我明天下午3点交作业"
- "Rappelle-moi dans 2 heures d'appeler le médecin"
- "2時間後にミーティングをリマインドして"

You parse the **time** and **message**, then call the script.

## Commands

### Set a reminder

```bash
bash {baseDir}/scripts/ping-me.sh <time> <message>
```

**Time formats:**

| User says | You convert to |
|-----------|---------------|
| "in 30 minutes" / "30分钟后" | `30m` |
| "in 2 hours" / "2小时后" | `2h` |
| "tomorrow" / "明天" | `1d` |
| "tomorrow at 3pm" / "明天下午3点" | `2026-03-11T15:00+0800` (calculate the actual ISO date) |
| "Friday 8pm" / "周五晚上8点" | Calculate the actual ISO date with user's timezone |

**Options:**
- `--tz Asia/Shanghai` — timezone (default: system timezone)
- `--channel telegram` — override delivery channel (default: last active, i.e. where the user is chatting)
- `--emoji 🔔` — custom emoji prefix (default: ⏰)

**Examples:**
```bash
bash {baseDir}/scripts/ping-me.sh 30m "Take a break"
bash {baseDir}/scripts/ping-me.sh 2h "Team meeting"
bash {baseDir}/scripts/ping-me.sh --tz Asia/Shanghai "2026-03-11T15:00+0800" "Submit homework"
bash {baseDir}/scripts/ping-me.sh --channel telegram 1d "Renew subscription"
```

### List active reminders

```bash
bash {baseDir}/scripts/ping-me-list.sh
```

### Cancel a reminder

```bash
bash {baseDir}/scripts/ping-me-cancel.sh <job-id>
```

## Your Job (Agent Instructions)

1. Detect reminder intent in **any language** (English, Chinese, Japanese, French, etc.)
2. Extract the **time** and **message** from the user's natural language
3. Convert time to either relative (`30m`, `2h`, `1d`) or absolute ISO 8601 with timezone offset
4. Call `ping-me.sh` with the parsed values
5. Reply with a **short** confirmation. Examples:
   - "⏰ Got it, I'll ping you in 30 minutes to take a break."
   - "⏰ 好的，明天下午3点提醒你交作业。"
6. **Do NOT** dump your reasoning process. Just confirm.

### Listing & Cancelling

- If user asks "what reminders do I have" / "我有哪些提醒", run `ping-me-list.sh`
- If user asks to cancel a reminder, run `ping-me-cancel.sh <id>` (get the ID from list first)

## Notes

- Reminders auto-delete after firing (`--delete-after-run`)
- Delivery goes to the channel where the user is chatting (QQ, Telegram, Discord, etc.)
- No API keys or external services needed — uses `openclaw cron` internally
- The reminder message is delivered by OpenClaw's announce mode, which sends a summary to the chat
