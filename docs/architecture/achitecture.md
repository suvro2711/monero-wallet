# Monero Wallet Solution Architecture

## Overview

This solution consists of two main components:

### 1. **Fullstack Web Application**

- Purpose:  
  - Allows users to view personal wallet details (balance, transaction history, etc.)
  - Provides a user-friendly interface for wallet management
- Features:
  - Displays wallet info (balance, transactions, addresses)
  - Initiates transactions (but does **not** sign them)
  - Does **not** store or access private keys/secrets
  - Communicates with the physical device for signing

### 2. **Physical Signing Device**

- Purpose:  
  - Securely stores all wallet secrets (private keys, mnemonic, etc.)
  - Signs transactions without exposing secrets to the web app or server
- Features:
  - Connects to the web app via USB, NFC, Bluetooth, or QR code (air-gapped)
  - Receives unsigned transaction data from the web app
  - Signs transactions and returns signed data (e.g., via QR code or direct connection)
  - Can generate QR codes for signed transactions or receive transaction data via QR

---

## Data Flow

1. **User views wallet info in the web app**
2. **User initiates a transaction in the web app**
3. **Web app prepares unsigned transaction data**
4. **Unsigned transaction is sent to the physical device (via contact or QR)**
5. **Physical device signs the transaction**
6. **Signed transaction is sent back to the web app (via contact or QR)**
7. **Web app broadcasts the signed transaction to the Monero network**

---

## Security Considerations

- **Private keys never leave the physical device**
- **Web app/server never stores secrets**
- **Transaction signing is isolated and secure**
- **Communication between web app and device can be air-gapped (QR codes) or via secure contact**

---

## Resources

- [Monero Wallet RPC documentation](https://monerodocs.org/interacting/monero-wallet-rpc-reference/)
- [Monero Daemon RPC documentation](https://monerodocs.org/interacting/monero-daemon-rpc-reference/)
- [Monero transaction signing (cold signing)](https://monerodocs.org/advanced/cold-signing/)
- [Hardware wallet integration concepts](https://monerodocs.org/hardware-wallets/overview/)

---

## Next Steps

1. Design the web app UI for viewing wallet info and preparing transactions
2. Define the protocol for communication between web app and physical device (contact/QR)
3. Prototype the physical device for secure key storage and transaction signing
4. Implement transaction flow: prepare, sign, broadcast
