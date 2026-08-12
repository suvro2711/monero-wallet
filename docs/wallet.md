## Difference between monero-wallet-cli and monero-wallet-rpc

- **monero-wallet-cli**: This is the interactive command-line wallet for Monero. You interact with it via terminal commands, and it is designed for manual use. Automation is possible by scripting with stdin/stdout, but it is not as robust or convenient for programmatic access.

- **monero-wallet-rpc**: This is a wallet server that exposes a JSON-RPC API over HTTP. It is designed for programmatic access, allowing you to control the wallet, check status, send transactions, and more using HTTP requests. This is the preferred method for integrating Monero wallets into applications and services.

**Summary:**
- Use `monero-wallet-cli` for manual, interactive use.
- Use `monero-wallet-rpc` for automation, integration, and building wallet-based services or web apps.

## What you can do with monero-wallet-rpc

- Create a new wallet
- Open an existing wallet
- Get wallet balance and address
- Get transaction history
- Transfer/send Monero to another address
- Get incoming and outgoing transfers
- Query payment details by payment ID
- Generate integrated addresses
- Create and manage subaddresses
- Create and manage accounts
- Sign and verify messages
- Export/import key images
- Export/import outputs
- Change wallet password
- Query wallet status (sync progress, height, etc.)
- Start/stop wallet refresh
- Get wallet seed and keys (if allowed)
- Make multisig wallets and transactions

All of these are accessible via HTTP JSON-RPC calls, making automation and integration with other apps or web frontends easy and robust.
