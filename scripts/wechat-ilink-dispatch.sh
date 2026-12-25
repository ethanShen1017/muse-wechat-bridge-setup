#!/usr/bin/env bash
# Wrapper for the upstream ilink-dispatch.sh maintenance dispatcher.
# Runs the dispatcher and wakes the agent only when there is
# something to act on (DUE lines or alerts). Adjust paths first.
set -uo pipefail
source "$HATCH_HOOK_RUNTIME"
export PATH="<BRIDGE_DIR>/.venv/bin:$PATH"
export ILINK_DATA_DIR="<BRIDGE_DIR>/data"
export ILINK_CLIENT="<BRIDGE_DIR>/ilink.py"
export ILINK_BRIDGE_DIR="<BRIDGE_DIR>/data"
export ILINK_HOOK_STATE_DIR="<HOOK_STATE_DIR>"
if [ "${HATCH_HOOK_DRY_RUN:-0}" = "1" ]; then
  silent "dry-run: dispatcher not run" '{}'
  exit 0
fi
out=$(bash "<HOOK_SCRIPTS_DIR>/ilink-dispatch.sh" 2>&1 || true)
filtered=$(printf '%s\n' "$out" | grep -vE '^(WARM_TYPING_OK|ROTATE_OK|KEEPER_OK|PENDING_OK)' | grep -v '^$' || true)
if [ -n "$filtered" ]; then
  payload=$(jq -n --arg output "$filtered" '{output:$output}')
  wake "ilink dispatch output" "$payload"
else
  silent "dispatch quiet" '{}'
fi
