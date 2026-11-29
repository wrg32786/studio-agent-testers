#!/usr/bin/env bash
# Start Talking Head Studio on this machine at http://127.0.0.1:4790
# (Studio only answers on localhost, which is what the phone-browser testers need
# when they run on the same GitHub-hosted Linux runner).
# Does not modify the aigent-talking-head repo; it only clones or reuses a checkout.
set -euo pipefail
PORT="${STUDIO_PORT:-4790}"
REPO="${STUDIO_REPO:-wrg32786/aigent-talking-head}"
DEST="${STUDIO_DIR:-${RUNNER_TEMP:-/tmp}/aigent-talking-head}"
REF="${STUDIO_REF:-}"
LOG="${STUDIO_LOG:-${RUNNER_TEMP:-/tmp}/studio-serve.log}"

if [ ! -f "$DEST/kit/studio/server.mjs" ]; then
  if [ -n "$REF" ]; then
    git clone --depth 1 --branch "$REF" "https://github.com/${REPO}.git" "$DEST"
  else
    git clone --depth 1 "https://github.com/${REPO}.git" "$DEST"
  fi
fi

cd "$DEST"
if [ -f package-lock.json ]; then
  npm ci --no-audit --no-fund || npm install --no-audit --no-fund
else
  npm install --no-audit --no-fund
fi

# Already up?
if curl -fsS "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
  echo "Studio already answering at http://127.0.0.1:${PORT}"
  exit 0
fi

node kit/studio/server.mjs --port "$PORT" --no-open >"$LOG" 2>&1 &
echo $! > "${LOG}.pid"

for _ in $(seq 1 60); do
  if curl -fsS "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
    echo "Studio is up at http://127.0.0.1:${PORT}"
    exit 0
  fi
  sleep 2
done

echo "Studio failed to start on port ${PORT}. Last log lines:" >&2
tail -n 80 "$LOG" >&2 || true
exit 1
