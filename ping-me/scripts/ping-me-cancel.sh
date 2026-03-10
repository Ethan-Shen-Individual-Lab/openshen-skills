#!/bin/bash
# Cancel a ping-me reminder by job ID
# Usage: ping-me-cancel.sh <job-id>
set -euo pipefail

JOB_ID="${1:-}"
if [ -z "$JOB_ID" ]; then
  echo "Usage: ping-me-cancel.sh <job-id>"
  exit 1
fi

OPENCLAW=$(which openclaw 2>/dev/null || echo "openclaw")
RESULT=$("$OPENCLAW" cron rm "$JOB_ID" 2>&1)

if echo "$RESULT" | grep -q '"removed": true'; then
  echo "✅ Reminder cancelled (ID: ${JOB_ID})"
else
  echo "❌ Failed to cancel reminder"
  echo "$RESULT"
  exit 1
fi
