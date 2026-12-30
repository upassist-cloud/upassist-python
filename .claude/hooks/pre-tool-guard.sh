#!/usr/bin/env bash
set -euo pipefail

# Deterministic PreToolUse guard for AI coding agents (Claude Code / compatible).
# Reads tool invocation JSON from stdin and exits with code 2 to block unsafe actions.

PAYLOAD="$(cat)"

CMD="$(python3 -c '
import json, sys
try:
    data = json.loads(sys.argv[1])
    tool_input = data.get("tool_input") or {}
    print(tool_input.get("command") or "")
except Exception:
    print("")
' "$PAYLOAD" 2>/dev/null || true)"

if [ -z "$CMD" ]; then
  exit 0
fi

block() {
  echo "BLOCKED by upassist PreToolUse guard: $1" >&2
  exit 2
}

# 1. Never push directly to main/master or force-push main
if echo "$CMD" | grep -Eq 'git[[:space:]]+push([^;&|]*[[:space:]](main|master)([[:space:]]|$)|[^;&|]*--force[^;&|]*(main|master))'; then
  block "Direct push to main/master is forbidden (main triggers Coolify auto-deploy). Open a PR instead."
fi

# 2. Never bypass git hooks
if echo "$CMD" | grep -Eq 'git[[:space:]]+(commit|push)[^;&|]*--no-verify'; then
  block "--no-verify is forbidden. Fix the failing check instead."
fi

# 3. Never print or leak .env secrets
if echo "$CMD" | grep -Eq '(^|[;&|[:space:]])(cat|head|tail|less|more|grep|rg)[[:space:]]+[^;&|]*(\.env|prod\.env|dev\.env)([[:space:]]|$)'; then
  block "Reading .env files via shell is blocked to prevent secret leakage."
fi

# 4. Strict read-only guard for production host 188.246.224.24
if echo "$CMD" | grep -Eq '188\.246\.224\.24'; then
  if echo "$CMD" | grep -Eiq '(docker[[:space:]]+(restart|stop|rm|kill|compose|exec)|rm[[:space:]]+-|git[[:space:]]+(pull|checkout|reset|commit|push|clean)|sed[[:space:]]+-i|\btee\b|>>?|[[:space:]](INSERT|UPDATE|DELETE|DROP|ALTER|TRUNCATE)[[:space:]])'; then
    block "Production server 188.246.224.24 is STRICTLY READ-ONLY for AI agents."
  fi
fi

exit 0
