#!/usr/bin/env bash
# Compatibility wrapper. Prefer: python3 workflow.py utils [dirs...]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
exec python3 "$ROOT/workflow.py" utils "$@"
