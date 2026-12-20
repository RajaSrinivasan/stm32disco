#!/usr/bin/env bash
# Compatibility wrapper for the historic per-project helper.
# Prefer: python3 workflow.py codemd <project>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$(basename "$PWD")"
exec python3 "$ROOT/workflow.py" codemd "$PROJECT"
