# start sync from host

- docker start current_exposed (on the host machine)
- run monerod with these ports exposed:

    ```bash
    ./monerod --testnet --data-dir /wallet_data_testnet --log-level 0 \
    --rpc-bind-ip 0.0.0.0 \
    --rpc-bind-port 28081 \
    --confirm-external-bind
    ```

- run monerod with these in the client machine:

    ```bash
    ./monerod --testnet --add-exclusive-node 192.168.29.187:28080 --data-dir /path/to/data --log-level 0
    ```