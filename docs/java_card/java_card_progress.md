# Java Card Progress

## Overview

The Java Card component is the **physical signing device** in the Monero wallet architecture. It will securely store private keys and sign transactions without exposing secrets to the web app or server. Communication happens via NFC between the Flutter mobile app and a JCOP 4 Java Card.

---

## Progress Summary

### Hardware Acquired & Verified

- **Card**: NXP JCOP 4 Java Card v3 (ISO 7816)
- **Card ID**: 04530E6A991590
- **Historical bytes**: Decode to "PVJCOP4SID"
- **Status**: Blank with default keys — ready to program
- **USB Reader**: Generic EMV Smartcard Reader (for development/loading applets)
- **Second card tested**: Unresponsive (likely contactless-only, no gold chip — unusable for USB reader)

### GlobalPlatformPro (gp.jar) Setup

- Installed and configured GlobalPlatformPro for managing Java Card applets
- Successfully connected to JCOP 4 card via USB reader
- Card confirmed:
  - GlobalPlatform v2.3
  - Supports SCP02
  - Supports AES and ECC P-256

### Flutter NFC App (Mobile Reader)

- Built Flutter app with `flutter_nfc_kit` and `ndef` packages
- Successfully scanned the JCOP 4 card via phone NFC
- App reads and displays tag metadata (type, ID, NDEF records, historical bytes)
- Sends ISO 7816 APDU commands via `transceive()`
- Supports reading NDEF records (decoded + raw) and Mifare Classic sectors
- **Bugs fixed during development**:
  - `transceive()` required named parameter: `timeout: Duration(seconds: 5)`
  - `UriRecord.fromUriString()` replaced with `UriRecord(content: "...")`
  - `print()` / `debugPrint()` don't show in `flutter run` terminal over wireless debugging — **fix**: use `flutter logs` in separate terminal

### Documentation Created

- `docs/problems_and_solutions/flutter_logs_not_showing.md`
- `docs/problems_and_solutions/pairing_android_device.md`
- `docs/flutter/start_flutter.md`
- `docs/java_card/java_card_progress.md` (this file)

---

## What's Been Done (Timeline)

| Date       | Milestone |
|------------|-----------|
| 27-02-2026 | Started working with the Flutter app |
| 01-03-2026 | Started with the card app, attempted hello world applet |
| 02-03-2026 | Fixed Flutter NFC build errors, successfully scanned JCOP 4 card via NFC, set up GlobalPlatformPro via USB reader, verified card is blank and ready to program |
| 03-03-2026 | **Hello World applet working on JCOP 4 card!** Downloaded JDK 11 + Java Card SDK 3.0.5, wrote applet, compiled CAP file with ant-javacard, installed via `gp --force --install`, tested APDU — got "Hello World" back from the card |

---

## Next Steps

1. ~~Install JDK 8~~ → **Done**: Using JDK 11 (Adoptium Temurin 11.0.30+7) — JDK 11 is the correct version for Java Card SDK 3.0.5
2. ~~Download Java Card SDK~~ → **Done**: Using Java Card SDK 3.0.5u3 from martinpaljak/oracle_javacard_sdks
3. ~~Write a hello world Java Card applet~~ → **Done**: `javacard_applet/src/com/monero/helloworld/HelloWorldApplet.java`
4. ~~Compile & install applet on JCOP 4 card~~ → **Done**: CAP file built with ant-javacard, installed with `gp --force --install`
5. **Test applet from Flutter app** — send APDU commands via NFC to read/write data on the card
6. **Write a store/retrieve applet** — accept data via APDU, store in EEPROM, retrieve later
7. **Plan Monero signing applet** — investigate Ed25519 support on JCOP 4

---

## Architecture Context

The Java Card fits into the overall Monero wallet architecture as follows:

```
User -> React Web App -> FastAPI Backend -> Prepare Unsigned Transaction
                                                    |
                                                    v
                                        Flutter App (NFC) <-> Java Card (JCOP 4)
                                                    |          - Stores private keys
                                                    |          - Signs transactions
                                                    v
                                        Signed Transaction -> Broadcast to Monero Network
```

- **Private keys never leave the Java Card**
- **Web app / server never stores secrets**
- **Transaction signing is isolated on the card**
- **NFC provides the communication channel between phone and card**

---

## Technical Details

### Card Specifications
- **Platform**: NXP JCOP 4
- **Java Card version**: 3.x
- **GlobalPlatform**: v2.3
- **Security**: SCP02, AES, ECC P-256
- **Interface**: Dual (contact via USB reader + contactless via NFC)

### Development Toolchain
- **Card management**: GlobalPlatformPro (`gp.jar`) at `D:\Personal\monero\javacard_tools\gp.jar`
- **Applet language**: Java (Java Card API)
- **Compiler**: JDK 11 (Adoptium Temurin 11.0.30+7) at `D:\Personal\monero\javacard_tools\jdk11\jdk-11.0.30+7`
- **SDK**: Java Card SDK 3.0.5u3 at `D:\Personal\monero\javacard_tools\oracle_javacard_sdks\jc305u3_kit`
- **Build tool**: Apache Ant 1.10.15 + ant-javacard at `D:\Personal\monero\javacard_tools\`
- **Mobile reader**: Flutter app with `flutter_nfc_kit`
- **USB reader**: Generic EMV Smartcard Reader
- **Applet source**: `javacard_applet/src/com/monero/helloworld/HelloWorldApplet.java`
- **Build file**: `javacard_applet/build.xml`

### Build Commands
```bash
# Build the applet (from javacard_applet/ directory)
cmd /c "set ANT_HOME=D:\Personal\monero\javacard_tools\apache-ant-1.10.15 && set JAVA_HOME=D:\Personal\monero\javacard_tools\jdk11\jdk-11.0.30+7 && ant build"

# Install on card (--force required due to AuthorizedManagement privilege on JCOP 4)
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --force --install out\helloworld.cap

# List what's on the card
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --list

# Test: SELECT applet then send GET_HELLO
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --apdu 00A4040009A00000000101010001 --apdu 8001000000
# Response: 48656c6c6f20576f726c64 = "Hello World"

# Delete applet from card
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --force --delete A000000001010100
```

### Key APDU Commands
| Command | Hex | Description |
|---------|-----|-------------|
| SELECT applet | `00A4040009A00000000101010001` | Select HelloWorld applet by AID |
| GET_HELLO | `8001000000` | Custom command: returns "Hello World" |
| Response | `48656c6c6f20576f726c64 9000` | "Hello World" + success status |

### Important Notes
- JCOP 4 card has `AuthorizedManagement` + `TokenVerification` privileges — requires `--force` flag with gp.jar for install/delete
- Must specify reader with `-r "Generic EMV Smartcard Reader 0"` (card also has "Windows Hello for Business 1" reader)
- ant-javacard enforces JDK version: SDK 3.0.5 requires JDK 11, SDK 3.1.0 requires JDK 17