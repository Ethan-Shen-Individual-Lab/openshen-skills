#!/bin/bash
# List active ping-me reminders
set -euo pipefail

OPENCLAW=$(which openclaw 2>/dev/null || echo "openclaw")

# Get cron list as text and filter for ping-me jobs
OUTPUT=$("$OPENCLAW" cron list 2>&1)

if echo "$OUTPUT" | grep -q "ping-me"; then
  echo "📋 Active reminders:"
  echo "$OUTPUT" | grep -A0 "ping-me"
else
  echo "📋 No active reminders."
fi
