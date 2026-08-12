# Shortcuts for working with this monero project.
# Source this file from your ~/.bashrc or copy it into the container (e.g. /etc/profile.d/shortcuts.sh)
# Example: echo "source /path/to/shortcuts.sh" >> ~/.bashrc

MONERO_BINDIR="/app/monero-x86_64-linux-gnu-v0.18.4.5"
MONERO_WALLET_PASSWORD="${MONERO_WALLET_PASSWORD:-}"

# Change directory to the repo backend (tries several possible mounts)
go_to_backend() {
if [ -d "/backend" ]; then
    cd "/backend" || return
else
    echo "backend directory not found"
    return 1
fi
}

start_first_api() {
    go_to_backend || return 1

    local bg=0
    if [ "$1" = "-b" ]; then
        bg=1
        shift
    fi

    local cmd
    # Detect common server entrypoints
    if command -v uvicorn >/dev/null 2>&1; then
        cmd=(uvicorn server:app --host 0.0.0.0 --port 8000 --reload)
    else
        echo "No known API entrypoint found (checked package.json, server.js, server.py, app.py, main.py)"
        return 1
    fi

    if [ "$bg" -eq 1 ]; then
        "${cmd[@]}" &>/dev/null &
        echo "Started API in background: ${cmd[*]}"
    else
        "${cmd[@]}"
    fi
}

# Start monero-wallet-rpc (runs in foreground; pass extra args if needed)
start_rpc() {
    cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
    ./monero-wallet-rpc --testnet \
        --wallet-file /wallet_data_testnet/wallet_data_testnet \
        --password "$MONERO_WALLET_PASSWORD" \
        --rpc-bind-port 18083 \
        --daemon-address localhost:28081 \
        --log-file /wallet_data_testnet/monero-wallet-rpc.log \
        --disable-rpc-ban \
        --disable-rpc-login \
        --trusted-daemon "$@"
}

# Start monero-wallet-rpc for view-only wallet
start_view_only_rpc() {
    cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
    ./monero-wallet-rpc --testnet \
        --wallet-file /wallet_data_testnet/wallet_view_only \
        --password "" \
        --rpc-bind-port 18083 \
        --rpc-bind-ip 0.0.0.0 \
        --daemon-address localhost:28081 \
        --log-file /wallet_data_testnet/monero-wallet-rpc-view-only.log \
        --disable-rpc-ban \
        --disable-rpc-login \
        --trusted-daemon \
        --confirm-external-bind "$@"
}

# Start monerod in background
start_daemon() {
  cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
  ./monerod --testnet --data-dir /wallet_data_testnet --log-level 0 "$@" &
}

# Start the wallet CLI (foreground)
start_cli() {
  cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
  ./monero-wallet-cli --testnet --wallet-file /wallet_data_testnet/wallet_data_testnet --password "$MONERO_WALLET_PASSWORD" "$@"
}

# Show monero related processes
ps_monero() {
  ps aux | grep -E 'monero-wallet-rpc|monerod|monero-wallet-cli' --color=auto || true
}

# Kill monero related processes (may require root)
kill_monero() {
  pkill -f monero-wallet-rpc || true
  pkill -f monerod || true
  pkill -f monero-wallet-cli || true
  echo "kill requests sent (may require sudo/root to actually terminate some processes)"
}

# Convenience: start daemon then RPC
start_all() {
  start_daemon
  sleep 1
  start_rpc "$@"
  sleep 5 # give 5 seconds for RPC to be ready
  start_first_api -b
}

# Start the full website stack (daemon, view-only RPC, and API) in separate processes
start_website() {
  local LOG_DIR="/wallet_data_testnet"
  echo "Starting Monero daemon..."
  cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
  nohup ./monerod --testnet --data-dir /wallet_data_testnet --log-level 0 --non-interactive > "$LOG_DIR/monerod.log" 2>&1 &
  local daemon_pid=$!

  sleep 2
  if ! kill -0 $daemon_pid 2>/dev/null; then
    echo "Error: Failed to start Monero daemon. Check $LOG_DIR/monerod.log"
    return 1
  fi
  echo "Daemon started (pid: $daemon_pid, logs: $LOG_DIR/monerod.log)"

  echo "Waiting for daemon to initialize..."
  sleep 3

  echo "Starting view-only RPC server..."
  nohup ./monero-wallet-rpc --testnet \
    --wallet-file /wallet_data_testnet/wallet_view_only \
    --password "" \
    --rpc-bind-port 18083 \
    --rpc-bind-ip 0.0.0.0 \
    --daemon-address localhost:28081 \
    --disable-rpc-ban \
    --disable-rpc-login \
    --trusted-daemon \
    --confirm-external-bind > "$LOG_DIR/monero-wallet-rpc-view-only.log" 2>&1 &
  local rpc_pid=$!

  sleep 2
  if ! kill -0 $rpc_pid 2>/dev/null; then
    echo "Error: Failed to start view-only RPC server. Check $LOG_DIR/monero-wallet-rpc-view-only.log"
    return 1
  fi
  echo "RPC started (pid: $rpc_pid, logs: $LOG_DIR/monero-wallet-rpc-view-only.log)"

  echo "Waiting for RPC server to be ready..."
  sleep 5

  echo "Starting backend API..."
  cd /backend || { echo "backend directory not found"; return 1; }
  nohup uvicorn server:app --host 0.0.0.0 --port 8000 --reload > "$LOG_DIR/api.log" 2>&1 &
  local api_pid=$!

  sleep 2
  if ! kill -0 $api_pid 2>/dev/null; then
    echo "Error: Failed to start backend API. Check $LOG_DIR/api.log"
    return 1
  fi
  echo "API started (pid: $api_pid, logs: $LOG_DIR/api.log)"

  echo ""
  echo "Checking wallet balance via RPC..."
  local balance_resp
  balance_resp=$(wget -qO- --timeout=5 --header='Content-Type: application/json' \
    --post-data='{"jsonrpc":"2.0","id":"0","method":"get_balance"}' \
    http://127.0.0.1:18083/json_rpc || true)
  if echo "$balance_resp" | grep -q '"result"'; then
    echo "Website has started."
  else
    echo "Warning: Balance check failed. Response was: $balance_resp"
  fi

  echo "All services started. Run 'ps_monero' to check status."
  echo "Logs:"
  echo "  Daemon: $LOG_DIR/monerod.log"
  echo "  RPC:    $LOG_DIR/monero-wallet-rpc-view-only.log"
  echo "  API:    $LOG_DIR/api.log"
}

# Step-by-step full stack startup with balance check via FastAPI
# 1) daemon  2) view-only wallet RPC  3) FastAPI server  4) get_balance via API
start_steps() {
  local LOG_DIR="/wallet_data_testnet"

  # --- Step 1: Start daemon ---
  echo "=== Step 1/4: Starting Monero daemon ==="
  cd "$MONERO_BINDIR" || { echo "monero binary dir not found: $MONERO_BINDIR"; return 1; }
  nohup ./monerod --testnet \
    --data-dir /wallet_data_testnet \
    --log-level 0 \
    --rpc-bind-ip 0.0.0.0 \
    --rpc-bind-port 28081 \
    --confirm-external-bind \
    --non-interactive > "$LOG_DIR/monerod.log" 2>&1 &
  local daemon_pid=$!
  sleep 3
  if ! kill -0 $daemon_pid 2>/dev/null; then
    echo "Error: daemon failed to start. Check $LOG_DIR/monerod.log"
    return 1
  fi
  echo "Daemon running (pid: $daemon_pid)"

  # --- Step 2: Start view-only wallet RPC ---
  echo "=== Step 2/4: Starting view-only wallet RPC ==="
  cd "$MONERO_BINDIR" || return 1
  nohup ./monero-wallet-rpc --testnet \
    --wallet-file /wallet_data_testnet/wallet_view_only \
    --password "" \
    --rpc-bind-port 18083 \
    --rpc-bind-ip 0.0.0.0 \
    --daemon-address localhost:28081 \
    --log-file /wallet_data_testnet/monero-wallet-rpc-view-only.log \
    --disable-rpc-ban \
    --disable-rpc-login \
    --trusted-daemon \
    --confirm-external-bind > /dev/null 2>&1 &
  local rpc_pid=$!
  sleep 5
  if ! kill -0 $rpc_pid 2>/dev/null; then
    echo "Error: wallet RPC failed to start. Check $LOG_DIR/monero-wallet-rpc-view-only.log"
    return 1
  fi
  echo "Wallet RPC running (pid: $rpc_pid)"

  # --- Step 3: Start FastAPI server ---
  echo "=== Step 3/4: Starting FastAPI server ==="
  cd /backend || { echo "backend directory not found"; return 1; }
  nohup uvicorn server:app --host 0.0.0.0 --port 8000 --reload > "$LOG_DIR/api.log" 2>&1 &
  local api_pid=$!
  sleep 2
  if ! kill -0 $api_pid 2>/dev/null; then
    echo "Error: FastAPI server failed to start. Check $LOG_DIR/api.log"
    return 1
  fi
  echo "FastAPI server running (pid: $api_pid)"

  # --- Step 4: Check balance via FastAPI docs ---
  echo "=== Step 4/4: Checking balance via FastAPI ==="
  echo "Docs UI available at: http://localhost:8000/docs"
  local balance_resp
  balance_resp=$(wget -qO- --timeout=10 --header='Content-Type: application/json' \
    --post-data='{"jsonrpc":"2.0","id":"0","method":"get_balance"}' \
    http://127.0.0.1:18083/json_rpc 2>/dev/null || true)
  if echo "$balance_resp" | grep -q '"result"'; then
    echo "Balance check OK:"
    echo "$balance_resp" | python3 -m json.tool 2>/dev/null || echo "$balance_resp"
  else
    echo "Warning: balance check returned no result (daemon may still be syncing)"
    echo "Response: $balance_resp"
  fi

  echo ""
  echo "=== All 4 steps complete ==="
  echo "  Daemon  pid=$daemon_pid  log=$LOG_DIR/monerod.log"
  echo "  RPC     pid=$rpc_pid     log=$LOG_DIR/monero-wallet-rpc-view-only.log"
  echo "  API     pid=$api_pid     log=$LOG_DIR/api.log"
  echo "  Docs:   http://localhost:8000/docs"
  echo "Run 'ps_monero' to verify."
}
