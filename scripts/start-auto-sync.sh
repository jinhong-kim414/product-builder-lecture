#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PID_FILE="$ROOT_DIR/.git/auto-sync.pid"
LOG_FILE="$ROOT_DIR/.git/auto-sync.log"

cd "$ROOT_DIR"

if [[ -f "$PID_FILE" ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "auto-sync already running with PID $(cat "$PID_FILE")"
  exit 0
fi

nohup "$ROOT_DIR/scripts/auto-sync-worker.sh" >>"$LOG_FILE" 2>&1 &
echo $! >"$PID_FILE"
echo "started auto-sync with PID $(cat "$PID_FILE")"
