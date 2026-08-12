# Monero Wallet Project - Status Log

## Current status 03-04-2026

- 2350 read about the hello world java card process
  - need to come up dwith next steps
  - what to do about that authentication taken requirement?

## Current status 03-04-2026

- 2350 saw a video about hyperledger, the video is forwarded to whatsapp chat self

## Current status 03-03-2026

### What we did today
- **Hello World Java Card applet working on JCOP 4 card!**
- Downloaded and set up development toolchain:
  - JDK 11 (Adoptium Temurin 11.0.30+7)
  - Java Card SDK 3.0.5u3 (from martinpaljak/oracle_javacard_sdks)
  - Apache Ant 1.10.15 + ant-javacard build plugin
- Wrote `HelloWorldApplet.java` — stores "Hello World" and returns it via custom APDU command
- Built CAP file with ant-javacard (`build.xml` configured)
- Installed applet on JCOP 4 card via `gp --force --install` (--force needed due to AuthorizedManagement privilege)
- Tested: sent SELECT + GET_HELLO APDUs → got `48656c6c6f20576f726c64` back = "Hello World"
- Discovered JDK version requirements: SDK 3.0.5 needs JDK 11, SDK 3.1.0 needs JDK 17 (JDK 21 not supported)
- Card requires `-r "Generic EMV Smartcard Reader 0"` flag with gp.jar
- Created learning notes: `docs/java_card/java_card_learning.md`

### Next steps for tomorrow
1. **Test HelloWorld applet from Flutter app via NFC** — send APDU commands with `FlutterNfcKit.transceive()`
2. **Write a store/retrieve applet** — accept data via APDU, store in EEPROM, read back
3. **Plan Monero signing applet** — investigate Ed25519 support on JCOP 4

## Current status 03-02-2026

### What we did today
- Fixed Flutter NFC app build errors:
  - `transceive()` needed named parameter: `timeout: Duration(seconds: 5)`
  - `UriRecord.fromUriString()` replaced with `UriRecord(content: "...")`
- Added `print()` logging for NFC card scans in Flutter app
- Discovered `print()` / `debugPrint()` don't show in `flutter run` terminal over wireless debugging
  - **Fix**: Use `flutter logs` in a separate terminal
- Successfully scanned JCOP 4 Java Card via phone NFC:
  - Type: ISO 7816, NXP JCOP 4, Java Card v3
  - Card ID: 04530E6A991590
  - Historical bytes decode to "PVJCOP4SID"
  - Card is blank with default keys — ready to program
- Set up GlobalPlatformPro (gp.jar) and connected to card via USB reader
  - USB reader: Generic EMV Smartcard Reader
  - Card confirmed blank, GP v2.3, supports SCP02, AES, ECC P-256
- Tested a second card — unresponsive (likely contactless-only, no gold chip)
- Created documentation:
  - `docs/problems_and_solutions/flutter_logs_not_showing.md`
  - `docs/problems_and_solutions/pairing_android_device.md` (updated)
  - `docs/flutter/start_flutter.md`

### Next steps for tomorrow
1. **Install JDK 8** — required for compiling Java Card applets (JDK 21 won't work)
2. **Download Java Card SDK 3.0.4+** — provides Java Card API classes
3. **Write a hello world Java Card applet** — store and retrieve a string on the card
4. **Compile & install applet on JCOP 4 card** via GlobalPlatformPro
5. **Test applet from Flutter app** — send APDU commands via NFC to read/write data
6. **Plan Monero signing applet** — investigate Ed25519 support on JCOP 4

## Current status 2350 01-03-2026

- 2359 getting started with the card app, trying to do hellow world
- 0213 next step its to complete the developement of this card

## Current status 2350 27-02-2026

- start working with the flutter app 

## Current status 2350 26-02-2026

- reviewed the website, the website looks really cool.
- need to plan the next steps, (could be completed by march)
 - making transactions
 - signing the transactions from a dirrefent place
  
## Current status 2350 25-02-2026

- made progress with the website 

## Current status 2350 24-02-2026

-  2350 combining all of these worked and now able to access the wallet from outside

## Current status 2320 23-02-2026

- 2353 following commadn in series is working toke connect the rpc from outside:
  - start daemon (like usual)
  - start wallet like this:
    - cd /app/monero-x86_64-linux-gnu-v0.18.4.5 && ./monero-wallet-rpc \
    --testnet \
    --wallet-file /wallet_data_testnet/wallet_view_only \
    --password "" \
    --rpc-bind-port 18083 \
    --rpc-bind-ip 0.0.0.0 \
    --daemon-address localhost:28081 \
    --log-file /wallet_data_testnet/monero-wallet-rpc-view-only.log \
    --disable-rpc-ban \
    --disable-rpc-login \
    --trusted-daemon \
    --confirm-external-bind
  - start the server like usual
  - call the server get balance using docs

## Current status 1550 22-02-2026

- 1245 recheking the wallet rpc exposure

## Current status 1550 21-02-2026

missed, did not get enough sleep, count work

## Current status 1550 20-02-2026

- 2230 doing today bout of work --> need to  get the monero wallet accessible from outside
- 2250 starting the docker 
- 0147 it worked with the following call and I saw balance:
docker exec current wget -qO- --post-data='{"jsonrpc":"2.0","id":"0","method":"get_balance"}' --header='Content-Type: application/json' http://localhost:18083/json_rpc
will work on the PPT tomorrow.

## Current status 1550 19-02-2026

- Busy with office work

## Current status 1550 18-02-2026

- 1705 startin with the view only wallet, going throught he docs
- 1800 working on starting the wallet and accessing it from outside --> next step is to ask claude to fix it,
- 2225 asking claud to fix it
- 0117 running this but stuck at "starting":
./monero-wallet-rpc --testnet --wallet-file /wallet_data_testnet/wallet_view_only --password '' --rpc-bind-port 18083 --rpc-bind-ip 0.0.0.0 --daemon-address localhost:28081 --disable-rpc-login --disable-rpc-ban --trusted-daemon --confirm-external-bind --log-level 0


## Current status 1550 05-02-2026

- 1626 Tech

## Current status 1550 13-01-2026

- 1711 installed flutter in the office laptop would resume work soon

## Current status 1318 11-01-2026

- working ont the same
- did solve it that day, here is the problem link [solved](./docs/problems_and_solutions.md#problem-accessing-monero-daemon-rpc-from-different-machines)

## Current status 1318 10-01-2026

- Did not work on this for a while, had to put more time in office work
- starting with tansfering the code to laptop
  - the code is there, trying to connect to my specific daemon
  - try this (inside Docker):
    ./monerod --testnet --add-exclusive-node 192.168.29.187:28080 --data-dir /app/wallet_data_testnet --log-level 0 --disable-dns-checkpoints --check-updates disabled

## Current status 0830 05-01-2026

- still facing the same problem of how I start the json_rpc says that I am un authorized
- I added "sudo" to the start of wallet, I am hopefull it would fix it [monero wallet starter](./backend/utils/wallet_utils/monero_wallet_rpc_starter.py)
- started running monero in my laptop

### problem of opening with sudo

1. **Problem**: Running `monero-wallet-rpc` with `sudo` created files owned by root with restrictive permissions (`-rw-------`), making them inaccessible to regular user accounts.

2. **Symptom**: When attempting to compress the wallet directory, zip failed with "Permission Denied" errors on log files, wallet keys, and SSL certificates.

3. **Root Cause**: The following files were owned by root: `monero-wallet-rpc.log`, `wallet_data_testnet.keys`, `wallet_data_testnet.address.txt`, and `testnet/rpc_ssl.key`.

4. **Solution**: Changed file ownership to the current user with `sudo chown $USER:$USER <files>`, allowing normal user access to all wallet files.

5. **Best Practice**: Avoid running wallet processes with `sudo` unless necessary. If you must, change ownership afterward using `sudo chown -R $USER:$USER wallet_data_testnet/` to prevent access issues.

## Current status 0950 02-01-2026

- refreshed my memory about status quo
- started with the frontend
- some issues with server connection with jsobrpc
- facing issue getting the wallet started will continue with that
  - working on fixing the wallet/rpc/status
  - how to start the wallet without
- will try again tomorrow

## Current status 2218 12-10-2025

- 1742 fixed the error, fetch the balance from a outside call

### Next steps for 12-10-2025

- create a function that start the daemon and the monero-wallet-rpc and ensur theu could be accessed from outside without authentication
- resaerh on how to keep the wallet keys speate from rest of the wallet and keep rest of the wallet functioning without

## Current status 2218 11-10-2025

### Next steps for 11-10-2025

- got stuck in the exception handling part
- make fetch calls to get wallet detaisl and build a small UI to display that and interact with the wallet.
- before that we are getting an error that we need to fix.

### what i did this day

- Docker and process management: checked and managed running processes, installed psutil and procps, learned to start/stop/check wallet and daemon processes.
- Monero wallet CLI & daemon: started and monitored wallet CLI and monerod in Docker, ensured connectivity, handled startup programmatically.
- Backend refactoring: moved wallet/daemon logic to utils, created FastAPI endpoints, modularized backend with routers and utils.
- Exception handling: created global handler, moved to separate file, added custom handler for RPC connection errors, centralized error patterns/constants.
- Monero wallet RPC integration: built FastAPI router to proxy/simplify wallet RPC, discussed direct JSON-RPC calls, clarified FastAPI layer benefits.
- Best practices & architecture: implemented modular code, error handling, API design; compared direct RPC vs custom API; documented CLI vs RPC and wallet RPC capabilities.

## Current status 2218 10-10-2025

- I have created a docker image with monero test wallet inside it
- have mined some test monero coins

What I want to do next:

- create a python interface that either is:
  - with in the host system and is interacting with docker
  - or lyis within the docker and exposes api from with in the docker with the host system.

Which python idea is better?

- GPT 4.1 says the withi-docker method is better

Things I  need for within docker method:

- I need to add the backend as a mounted volume within docker
- install all the requiremnts
- need to ensure I still have the blockcahin intact when creating anew container.

Can I add a new wolume to a existing container?

