# Problem: Accessing Monero Wallet RPC from Outside Docker

## The Issue
When running the `monero-wallet-rpc` server inside a Docker container, it was accessible from within the container (e.g., using `wget` or `curl` inside the container), but requests from the host machine (outside Docker) were failing with errors like:
- `curl: (7) Failed to connect to localhost port 18083 after 0 ms: Connection refused`
- `curl: (56) Recv failure: Connection reset by peer`

## The Cause
There were two separate issues preventing access:

1. **RPC Bind IP**: By default, `monero-wallet-rpc` binds to `127.0.0.1` (localhost), which means it only accepts connections originating from inside the container itself.
2. **Docker Port Mapping**: Even if the RPC server is listening on all interfaces, Docker isolates the container's network. If the port isn't explicitly mapped when the container is created, the host machine cannot reach it.

## The Solution

### Step 1: Bind the RPC Server to All Interfaces
When starting `monero-wallet-rpc`, you must tell it to listen on all network interfaces, not just localhost. This is done using the `--rpc-bind-ip` flag.

```bash
./monero-wallet-rpc \
  --testnet \
  --wallet-file /wallet_data_testnet/wallet_view_only \
  --password '' \
  --rpc-bind-port 18083 \
  --rpc-bind-ip 0.0.0.0 \
  --daemon-address localhost:28081 \
  --disable-rpc-login \
  --disable-rpc-ban \
  --trusted-daemon \
  --confirm-external-bind \
  --log-level 0
```
*Note: `--confirm-external-bind` is required when binding to `0.0.0.0` to acknowledge the security implications.*

### Step 2: Map the Port in Docker
The container must be created with the `-p` flag to map the host's port to the container's port. If the container was already created without this mapping, it must be stopped, removed, and recreated.

```bash
# Stop and remove the old container
docker stop current
docker rm current

# Recreate the container with the new port mapping (-p 18083:18083)
docker run -it --name current \
  -p 8000:8000 \
  -p 28081:28081 \
  -p 18083:18083 \
  -v /home/user/personal/monero_wallet/wallet_data_testnet:/wallet_data_testnet \
  -v /home/user/personal/monero_wallet/backend:/backend \
  monero_wallet bash
```

### Step 3: Verify the Connection
Once the container is running with the correct port mapping and the RPC server is started with `0.0.0.0`, you can verify the connection from the host machine:

```bash
curl -X POST http://localhost:18083/json_rpc \
  -d '{"jsonrpc":"2.0","id":"0","method":"get_balance"}' \
  -H 'Content-Type: application/json'
```

If successful, it will return the wallet balance JSON response.