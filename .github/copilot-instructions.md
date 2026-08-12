# Monero Wallet Codebase Guide

## Project Overview
A multi-platform Monero wallet application with:
- **Backend**: Python FastAPI server managing wallet RPC operations
- **Frontend**: React web UI and Flutter mobile app
- **Docker**: Containerized environment with Monero daemon and CLI tools
- **Core function**: Expose Monero wallet RPC operations via REST API with view-only wallet mode

## Architecture & Data Flow

### Backend (FastAPI Server)
Located at `backend/server.py`:
- Routes registered: `monero_wallet_rpc`, `wallet_routes`, `process_routes`
- Central exception handler catches all RPC connectivity issues
- **Key workflow**: HTTP request → Route handler → `monero_wallet_rpc_starter.py` → Subprocess manages wallet RPC
- **Critical**: Uses `subprocess.Popen` with working directory `WALLET_DIR` to launch `monero-wallet-rpc` binary

### Wallet RPC Management (`backend/utils/wallet_utils/monero_wallet_rpc_starter.py`)
- **Purpose**: Handles starting/checking `monero-wallet-rpc` process
- **Key function**: `start_monero_wallet_rpc()` checks if already running, validates wallet file exists, then spawns process
- **Process check**: Uses `psutil` to detect running processes by name
- **Important config**:
  ```bash
  ./monero-wallet-rpc --testnet --wallet-file /wallet_data_testnet/wallet_view_only 
  --password "" --rpc-bind-port 18083 --rpc-bind-ip 0.0.0.0 
  --daemon-address localhost:28081 --disable-rpc-login --disable-rpc-ban 
  --trusted-daemon --confirm-external-bind
  ```

### Docker Environment
- **Base**: Python 3.11-slim
- **Monero binary**: Downloaded at build time (v0.18.4.5), added to PATH
- **Exposed ports**: 8000 (FastAPI), 28081 (daemon RPC), 18083 (wallet RPC)
- **Key volumes**: `/wallet_data_testnet` (persistent wallet data), `/backend` (live code editing)
- **Startup**: Default runs `src/main.py` but typically overridden to run server

## Critical Development Patterns

### Exception Handling
`backend/utils/exception_handlers/exception_handlers.py` intercepts RPC connection failures and attempts auto-recovery via `handle_rpc_connection_error()`. Always propagate exceptions through this global handler.

### Wallet File Structure
- **Location**: `/wallet_data_testnet/`
- **View-only wallet**: `wallet_view_only` (used in production, no password)
- **Contains**: `.keys` file (encrypted keys), `.address.txt` (public address), `.log` files
- **Permission issue**: If wallet started with sudo, files become root-owned. Use `sudo chown -R $USER:$USER /wallet_data_testnet/` to fix access

### RPC Access Pattern
Monero daemon and wallet RPC must both be running:
1. Daemon: `monerod --testnet --rpc-bind-ip 0.0.0.0 --rpc-bind-port 28081`
2. Wallet RPC: Started via FastAPI endpoint (see above config)
3. Both require `--confirm-external-bind` when binding to `0.0.0.0`

## Typical Workflows

### Local Development
```bash
# Start Docker container (mounts wallet data and backend code)
docker run -it --name current -p 8000:8000 -p 28081:28081 -p 18083:18083 \
  -v /path/wallet_data_testnet:/wallet_data_testnet \
  -v /path/backend:/backend \
  monero_wallet bash

# Inside container:
cd /backend && python -m uvicorn server:app --host 0.0.0.0 --port 8000

# In separate terminal, connect to same container:
docker exec -it current bash
```

### Testing Connectivity
```bash
# Check if wallet RPC is listening (inside container):
curl http://localhost:18083/json_rpc -d '{"jsonrpc":"2.0","id":"0","method":"get_balance"}' \
  -H 'Content-Type: application/json'

# From host machine:
curl http://localhost:18083/json_rpc -d '...' -H 'Content-Type: application/json'
```

## Cross-Component Integration Points

### View-Only Wallet Mode
- Designed for security: no private keys in RPC server, only query capability
- Wallet file: `wallet_view_only` (created separately from main wallet)
- Password: empty string (required by Monero for RPC operation)
- Use case: Public balance queries without exposure of spending keys

### Frontend Communication
React/Flutter apps connect to `http://localhost:8000` (or host IP from outside container) to reach FastAPI endpoints. Backend abstracts JSON-RPC complexity of Monero protocols.

## Project-Specific Conventions

1. **Monero version lock**: v0.18.4.5 specified in Dockerfile; update carefully as RPC API may change
2. **Testnet only**: All configuration uses `--testnet` flag; mainnet support would require parallel infrastructure
3. **Default ports**: Daemon RPC=28081, Wallet RPC=18083, Backend API=8000
4. **View-only mode**: Non-negotiable for this use case; never expose full wallet in RPC

## Key Files to Reference
- [server.py](server.py) - Route definitions
- [monero_wallet_rpc_starter.py](backend/utils/wallet_utils/monero_wallet_rpc_starter.py) - Process lifecycle
- [exception_handlers.py](backend/utils/exception_handlers/exception_handlers.py) - Error handling patterns
- [Dockerfile](Dockerfile) - Environment setup
- [problems_and_solutions.md](docs/problems_and_solutions.md) - Known issues and fixes
- [web_app_architecture.md](docs/web_app_architecture.md) - High-level design

## Known Issues & Fixes
- **Wallet startup hung at "starting"**: Often caused by daemon not reachable. Verify daemon is running with `ps aux | grep monerod`
- **"Unauthorized" RPC errors**: Happens when `--disable-rpc-login` not set or daemon rejecting wallet address
- **File permission errors after wallet restart**: Use `sudo chown $USER:$USER wallet_data_testnet/` if started as root
