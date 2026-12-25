#!/usr/bin/env bash
# Wrapper for the upstream ilink-watch.sh hook script.
# Adjust the three paths below to your deployment.
set -euo pipefail
export PATH="<BRIDGE_DIR>/.venv/bin:$PATH"
export ILINK_DATA_DIR="<BRIDGE_DIR>/data"
export ILINK_CLIENT="<BRIDGE_DIR>/ilink.py"
export ILINK_HOOK_STATE_DIR="<HOOK_STATE_DIR>"
exec bash "<HOOK_SCRIPTS_DIR>/ilink-watch.sh"
