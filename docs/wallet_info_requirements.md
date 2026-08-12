# Wallet Info Display Requirements

## What's Needed to Display Wallet Info (Balance, Transactions, Addresses)

### ✅ 1. Backend API Endpoints

Located in [backend/routes/monero_wallet_rpc.py](../backend/routes/monero_wallet_rpc.py):

- **GET `/wallet/balance`** - Get wallet balance (unlocked + locked)
- **GET `/wallet/address`** - Get primary wallet address
- **GET `/wallet/addresses`** - Get all addresses including subaddresses
- **GET `/wallet/transfers`** - Get transaction history (in/out/pending/failed)

### ✅ 2. Monero Wallet RPC Connection

The backend makes JSON-RPC calls to `monero-wallet-rpc`:

- **Port:** 18083 (testnet default)
- **Authentication:** HTTP Basic Auth (username: root, password: set via `MONERO_WALLET_PASSWORD` env var)
- **Methods used:**
  - `get_balance` - Returns balance in atomic units
  - `get_address` - Returns primary address and subaddresses
  - `get_transfers` - Returns transaction history with filters

### ✅ 3. Frontend Components

Located in [frontend/src/components/](../frontend/src/components/):

- **Balance.jsx** - Displays unlocked and locked balance
- **Address.jsx** - Displays primary wallet address
- **Transactions.jsx** - Displays transaction history (incoming/outgoing/pending)
  - Shows TxID, amount, fee, height, confirmations
  - Formats amounts from atomic units to XMR
  - Formats timestamps to readable dates

### ✅ 4. API Client

Located in [frontend/src/api.js](../frontend/src/api.js):

```javascript
export const getBalance = () => api('/wallet/balance')
export const getAddress = () => api('/wallet/address')
export const getAddresses = () => api('/wallet/addresses')
export const getTransfers = () => api('/wallet/transfers')
```

### 🔧 5. Running Requirements

To display wallet info, you need:

1. **Monero daemon running** (monerod)

   ```bash
   ./monerod --testnet --data-dir /wallet_data_testnet
   ```

2. **Wallet RPC running** (monero-wallet-rpc)

   ```bash
   ./monero-wallet-rpc --testnet \
     --wallet-file /wallet_data_testnet/wallet_data_testnet \
     --password "$MONERO_WALLET_PASSWORD" \
     --rpc-bind-port 18083 \
     --disable-rpc-login
   ```

3. **Backend server running**

   ```bash
   cd backend
   python server.py
   ```

4. **Frontend dev server running**

   ```bash
   cd frontend
   npm run dev
   ```

## Data Flow

```text
User Browser
    ↓
Frontend (React Components)
    ↓ HTTP GET
Backend API (FastAPI)
    ↓ JSON-RPC
Monero Wallet RPC
    ↓
Wallet Data (balance, addresses, transactions)
```

## Example API Responses

### Balance Response

```json
{
  "jsonrpc": "2.0",
  "result": {
    "balance": 184000000000000,
    "unlocked_balance": 184000000000000,
    "multisig_import_needed": false
  }
}
```

### Address Response

```json
{
  "jsonrpc": "2.0",
  "result": {
    "address": "9wm6oNA5nP3LnugTKRSwGJhW4vnYv8RAVdRvYyvbistbHUnojyTHyHcYpbZvbTZHDsi4rF1EK5TiYgnCN6FWM9HjfuXkq8Y",
    "addresses": [
      {
        "address": "9wm6oNA5nP3LnugTKRSwGJhW4vnYv8RAVdRvYyvbistbHUnojyTHyHcYpbZvbTZHDsi4rF1EK5TiYgnCN6FWM9HjfuXkq8Y",
        "address_index": 0,
        "label": "",
        "used": false
      }
    ]
  }
}
```

### Transfers Response

```json
{
  "jsonrpc": "2.0",
  "result": {
    "in": [
      {
        "address": "9wm6oNA...",
        "amount": 100000000000,
        "confirmations": 10,
        "double_spend_seen": false,
        "fee": 0,
        "height": 123456,
        "timestamp": 1609459200,
        "txid": "abc123...",
        "type": "in",
        "unlock_time": 0
      }
    ],
    "out": [],
    "pending": [],
    "failed": []
  }
}
```

## Security Notes

⚠️ **Current Implementation** - Development only:

- Credentials hardcoded (username: root, password: set via `MONERO_WALLET_PASSWORD` env var)
- No authentication on backend API
- Frontend connects directly to backend without encryption

🔒 **For Production** - As per architecture:

- Private keys should NEVER be on the web app server
- Wallet RPC should be on a separate secure device
- Transaction signing happens offline on physical device
- Only unsigned/signed transactions transmitted between systems
