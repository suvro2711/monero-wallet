#!/usr/bin/env bash
# Start the Monero wallet stack from the local (host) system.
# Usage: ./start.sh
set -euo pipefail

CONTAINER="current"
TIMEOUT=30

green()  { printf '\033[1;32m%s\033[0m\n' "$*"; }
red()    { printf '\033[1;31m%s\033[0m\n' "$*"; }
yellow() { printf '\033[1;33m%s\033[0m\n' "$*"; }

# ── Step 1: Start the Docker container ──────────────────────────────
echo ""
green "=== Step 1/4: Starting Docker container '$CONTAINER' ==="

if ! docker info &>/dev/null; then
  red "Error: Docker daemon is not running. Start Docker first."
  exit 1
fi

if [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null)" = "true" ]; then
  yellow "Container '$CONTAINER' is already running."
else
  docker start "$CONTAINER"
  echo "Container '$CONTAINER' started."
fi

# ── Step 2: Run start_steps inside the container ────────────────────
green "=== Step 2/4: Running start_steps inside container ==="
echo "(starts daemon, view-only wallet RPC, FastAPI server, and checks balance)"
echo ""

docker exec -it "$CONTAINER" bash -lc "source /usr/local/bin/shortcuts.sh && start_steps"

# ── Step 3: Verify from host ────────────────────────────────────────
green "=== Step 3/4: Verifying from host ==="

echo "Waiting for API to become reachable on localhost:8000 ..."
elapsed=0
while ! curl -s --max-time 2 http://localhost:8000/wallet/balance &>/dev/null; do
  sleep 2
  elapsed=$((elapsed + 2))
  if [ "$elapsed" -ge "$TIMEOUT" ]; then
    red "Timed out after ${TIMEOUT}s waiting for API. Check container logs."
    exit 1
  fi
done

echo ""
yellow "Waiting 60 seconds for daemon sync and services to stabilize..."
for i in $(seq 60 -1 1); do
  printf "\r  %2d seconds remaining..." "$i"
  sleep 1
done
printf "\r                              \r"

green "Wallet balance:"
curl -s http://localhost:8000/wallet/balance | python3 -m json.tool

# ── Step 4: Start the React frontend ────────────────────────────────
echo ""
green "=== Step 4/4: Starting React frontend ==="

FRONTEND_DIR="$(cd "$(dirname "$0")" && pwd)/frontend"

if [ ! -d "$FRONTEND_DIR" ]; then
  red "Error: frontend directory not found at $FRONTEND_DIR"
  exit 1
fi

cd "$FRONTEND_DIR"

# Install dependencies if node_modules looks stale
if [ ! -d "node_modules" ] || [ "package.json" -nt "node_modules" ]; then
  echo "Installing frontend dependencies..."
  npm install
fi

echo "Starting Vite dev server in background..."
npm run dev &
FRONTEND_PID=$!
sleep 3

if ! kill -0 $FRONTEND_PID 2>/dev/null; then
  red "Error: Frontend failed to start."
  exit 1
fi
echo "Frontend running (pid: $FRONTEND_PID)"

echo ""
green "=== All services are up ==="
echo "  API + Docs : http://localhost:8000/docs"
echo "  Daemon RPC : http://localhost:28081"
echo "  Wallet RPC : http://localhost:18083"
echo "  Frontend   : http://localhost:5173"
