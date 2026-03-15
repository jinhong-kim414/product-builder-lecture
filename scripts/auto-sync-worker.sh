#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCK_DIR="$ROOT_DIR/.git/.auto-sync.lock"
LOG_FILE="$ROOT_DIR/.git/auto-sync.log"
INTERVAL="${AUTO_SYNC_INTERVAL:-15}"
BRANCH="${AUTO_SYNC_BRANCH:-main}"
REMOTE="${AUTO_SYNC_REMOTE:-origin}"

cd "$ROOT_DIR"

mkdir -p "$(dirname "$LOG_FILE")"

if ! mkdir "$LOCK_DIR" 2>/dev/null; then
  echo "auto-sync is already running" >&2
  exit 1
fi

cleanup() {
  rmdir "$LOCK_DIR" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

while true; do
  if ! git diff --quiet || ! git diff --cached --quiet || [[ -n "$(git ls-files --others --exclude-standard)" ]]; then
    git add -A
    if ! git diff --cached --quiet; then
      git commit -m "Auto sync $(date -u +%Y-%m-%dT%H:%M:%SZ)" >>"$LOG_FILE" 2>&1 || true
      env GIT_TERMINAL_PROMPT=0 git push "$REMOTE" "$BRANCH" >>"$LOG_FILE" 2>&1 || true
    fi
  fi
  sleep "$INTERVAL"
done
