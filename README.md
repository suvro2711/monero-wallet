# Monero Wallet - Quick Reference

## Start everything (daemon + wallet RPC + server)

```bash
# 1. Start the container
docker start current

# 2. Run start_steps inside the container (starts daemon, view-only wallet RPC, FastAPI server, and checks balance)
docker exec -it current bash -lc "source /usr/local/bin/shortcuts.sh && start_steps"

# 3. Verify from host
curl -s http://localhost:8000/wallet/balance | python3 -m json.tool
```

Ports after startup: **8000** (API + docs at `/docs`), **28081** (daemon RPC), **18083** (wallet RPC)

## source shortcuts

source /etc/profile.d/shortcuts.sh

## Important for clipboard

cd monero-x86_64-linux-gnu-v0.18.4.5

## Current container with backend

```bash
docker run -it --name current \
  -p 8000:8000 \
  -p 28081:28081 \
  -p 18083:18083 \
  -v /home/user/personal/monero_wallet/wallet_data_testnet:/wallet_data_testnet \
  -v /home/user/personal/monero_wallet/backend:/backend \
  -v /home/user/personal/monero_wallet/shortcuts.sh:/usr/local/bin/shortcuts.sh \
  monero_wallet bash -l
```

## Run the server

```bash
cd /backend
# THank
```

## Run Monero Wallet Docker Container with wallet_data_testnet Mounted

- sudo usermod -aG docker $USER

- docker run -it -v /path/to/wallet_data_testnet:/wallet_data_testnet monero_wallet bash -c 'export PATH="/app/monero-x86_64-linux-gnu-v0.18.4.1:$PATH"; exec bash'

## Currently

docker start current -i

## To open a separate terminal that is also connected to docker

docker exec -it current bash

## Start wallet

monero-wallet-cli --testnet --wallet-file /wallet_data_testnet/wallet_data_testnet

### Wallet commands

- check which wallets are running:
  ps aux | grep monero-wallet-cli
- asd

## Start the node

./monerod --testnet --data-dir /wallet_data_testnet --log-level 0

### Daemon commands

<!-- to check sync status -->
status
<!-- 
    status: syncing, daemon RPC v3.14, SSL (if the the monero hasn't downloaded fully)
    status: synced if otherwsie
 -->

## Update shortcuts.sh

- copy the updated file into the container
  docker cp ~/personal/monero_wallet/shortcuts.sh current:/usr/local/bin/shortcuts.sh

- ensure it's executable
  docker exec current chmod +x /usr/local/bin/shortcuts.sh

- Open a new interactive shell in the container (new shell will source it)
  docker exec -it current bash

- OR run it and drop into a shell that has it loaded
  docker exec -it current bash -lc "source /usr/local/bin/shortcuts.sh; bash"

- CON=current; docker cp /home/user/personal/monero_wallet/shortcuts.sh "$CON":/usr/local/bin/shortcuts.sh && docker exec "$CON" chmod +x /usr/local/bin/shortcuts.sh

- CON=current; docker cp /home/user/personal/monero_wallet/shortcuts.sh "$CON":/root/shortcuts.sh && docker exec "$CON" chmod +x /root/shortcuts.sh
