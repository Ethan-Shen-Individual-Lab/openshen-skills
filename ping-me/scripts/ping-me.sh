#!/bin/bash
# ping-me: Create a one-shot reminder via openclaw cron.
# Works with any channel (QQ, Telegram, Discord, WhatsApp, etc.)
#
# Usage:
#   ping-me.sh <time> <message>
#
# Time formats:
#   Relative:  30m, 2h, 1d
#   Absolute:  2026-03-11T15:00+0800  (ISO 8601 with timezone)
#
# Examples:
#   ping-me.sh 30m "Pick up package"
#   ping-me.sh 2h "Team meeting"
#   ping-me.sh 2026-03-11T15:00+0800 "Submit homework"

set -euo pipefail

show_help() {
  cat << 'EOF'
ping-me — Set a one-shot reminder

Usage: ping-me.sh [options] <time> <message>

Arguments:
  time       When to remind. Relative (30m, 2h, 1d) or ISO 8601 (2026-03-11T15:00+0800)
  message    What to remind about

Options:
  --tz <tz>        Timezone (IANA, default: from system or UTC)
  --channel <ch>   Delivery channel override (default: last active channel)
  --emoji <e>      Custom emoji prefix (default: ⏰)
  -h, --help       Show this help

Examples:
  ping-me.sh 30m "Take a break"
  ping-me.sh 2h "Call mom"
  ping-me.sh --tz America/New_York 2026-03-11T15:00 "Flight departs"
  ping-me.sh --channel telegram 1d "Renew subscription"
EOF
  exit 0
}

# Defaults
TZ_OPT=""
CHANNEL="last"
EMOJI="⏰"

# Parse options
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) show_help ;;
    --tz) TZ_OPT="$2"; shift 2 ;;
    --channel) CHANNEL="$2"; shift 2 ;;
    --emoji) EMOJI="$2"; shift 2 ;;
    -*) echo "Unknown option: $1"; exit 1 ;;
    *) break ;;
  esac
done

AT="${1:-}"
shift 2>/dev/null || true
MSG="$*"

if [ -z "$AT" ] || [ -z "$MSG" ]; then
  echo "Error: both <time> and <message> are required."
  echo "Run with --help for usage."
  exit 1
fi

# Find openclaw binary
OPENCLAW=$(which openclaw 2>/dev/null || echo "openclaw")

# Build cron add command
CMD=("$OPENCLAW" cron add \
  --name "ping-me" \
  --description "${MSG}" \
  --at "$AT" \
  --message "${EMOJI} ${MSG}" \
  --channel "$CHANNEL" \
  --announce \
  --timeout-seconds 30 \
  --delete-after-run \
  --json)

# Add timezone if specified
if [ -n "$TZ_OPT" ]; then
  CMD+=(--tz "$TZ_OPT")
fi

# Execute
RESULT=$("${CMD[@]}" 2>&1)

# Parse result
JOB_ID=$(echo "$RESULT" | python3 -c 'import sys,json; print(json.load(sys.stdin)["id"])' 2>/dev/null) || JOB_ID=""

if [ -n "$JOB_ID" ]; then
  echo "✅ Reminder set (ID: ${JOB_ID})"
  echo "${EMOJI} Time: ${AT}"
  echo "📝 Message: ${MSG}"
else
  echo "❌ Failed to create reminder"
  echo "$RESULT"
  exit 1
fi
