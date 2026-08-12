# Java Card — Q&A Learning Notes

---

### Q: What is GlobalPlatformPro?

**GlobalPlatformPro (gp.jar)** is an open-source command-line tool for managing Java Card smart cards. It implements the **GlobalPlatform** standard, which is the industry specification for how applets (small programs) are loaded, installed, and managed on smart cards.

**What it does:**
- **Install applets** onto a Java Card (`gp --install applet.cap`)
- **List** what's currently on the card (`gp --list`)
- **Delete applets** from the card (`gp --delete <AID>`)
- **Lock/unlock** the card's security domain
- **Send raw APDU commands** to the card for testing
- **Authenticate** with the card using secure channel protocols (SCP02, SCP03)

**Key concepts:**
- Every Java Card has a **Card Manager** (also called Issuer Security Domain) that controls what gets installed
- The card ships with **default keys** (usually `404142434445464748494A4B4C4D4E4F`) — GlobalPlatformPro uses these to authenticate and manage the card
- Applets are deployed as **CAP files** (Converted Applet Package) — gp.jar uploads these to the card

**Example commands:**
```bash
# List everything on the card
java -jar gp.jar --list

# Install an applet
java -jar gp.jar --install MyApplet.cap

# Delete an applet by its AID (Application Identifier)
java -jar gp.jar --delete A0000000010101

# Send a raw APDU command
java -jar gp.jar --apdu 00A4040007A0000000010101
```

**Why we use it:** It's the bridge between our development machine and the JCOP 4 card. We compile Java Card applets into CAP files, then use GlobalPlatformPro to load them onto the card via the USB smart card reader.

---

### Q: What are the properties of a Java Card?

A Java Card is a **smart card that runs a tiny Java Virtual Machine (JVM)**, allowing you to write and deploy small Java programs (applets) onto the card. Here are its key properties:

#### Hardware Properties
| Property | Typical Value (JCOP 4) |
|----------|----------------------|
| **CPU** | 16-bit or 32-bit secure microcontroller |
| **RAM** | ~6 KB (transient/working memory — lost on power off) |
| **ROM** | ~400 KB (stores the OS, JVM, and Java Card API) |
| **EEPROM/Flash** | ~80–160 KB (persistent storage — survives power off, stores applets + data) |
| **Clock speed** | ~30 MHz |
| **Interface** | Contact (ISO 7816 gold chip) and/or Contactless (ISO 14443 NFC) |

#### Software Properties
- **Java Card OS**: A stripped-down Java runtime built into the card's ROM
- **Java Card API version**: 3.0.x (our JCOP 4 is v3) — defines what classes/methods are available
- **GlobalPlatform version**: 2.3 (manages applet lifecycle)
- **Language**: Subset of Java — no `String`, no `float`, no garbage collection, no threads
- **Applet model**: Each applet is an independent program selected by its AID (Application Identifier)

#### Security Properties
- **Tamper-resistant hardware** — chip is designed to resist physical attacks (probing, fault injection)
- **Secure Channel Protocols** — SCP02/SCP03 for authenticated communication with the card manager
- **Cryptographic coprocessor** — hardware acceleration for:
  - AES (128/192/256-bit)
  - RSA (up to 4096-bit)
  - ECC (P-256, P-384, P-521)
  - SHA-1, SHA-256, SHA-384, SHA-512
  - DES/3DES
- **Firewall between applets** — one applet cannot access another applet's data
- **Secure key storage** — keys stored in EEPROM are never readable from outside the card

#### Communication Properties
- **Protocol**: APDU (Application Protocol Data Unit) — all communication is request/response
- **Command APDU** (sent to card): `CLA | INS | P1 | P2 | Lc | Data | Le`
- **Response APDU** (from card): `Data | SW1 | SW2` (SW = status word, e.g., `9000` = success)
- **Max APDU size**: ~256 bytes per command (extended APDU up to 32 KB on some cards)

#### Key Limitations
- **No standard library** — no `java.util`, no `java.lang.String`, no collections
- **No garbage collection** — objects allocated are permanent (until applet deletion)
- **No floating point** — only `byte`, `short`, and `byte[]` (no `int` on older cards, JCOP 4 supports `int`)
- **No multithreading** — single-threaded execution only
- **Persistent vs transient memory** — you must explicitly choose where data lives:
  - `EEPROM` = survives power off (limited write cycles ~500K)
  - `RAM` = cleared on power off or card reset (fast, unlimited writes)

#### What our JCOP 4 card supports (confirmed via GlobalPlatformPro)
- GlobalPlatform v2.3
- SCP02 (Secure Channel Protocol 02)
- AES encryption
- ECC P-256 (relevant for potential Ed25519 workarounds for Monero signing)
- Dual interface: contact (USB reader) + contactless (NFC)

---

### Q: How to do Hello World with a Java Card?

A Java Card "Hello World" means: write an applet that stores a message on the card, and lets you read it back via APDU commands. There's no screen on a card — **the response APDU *is* your "Hello World"**.

#### Step 1: Set up the development environment

You need three things:
1. **JDK 8** — Java Card applets must be compiled with JDK 8 (newer versions won't work)
2. **Java Card SDK 3.0.4+** — provides the `javacard.framework` API classes
3. **Apache Ant** (optional) — for building, or you can compile manually

```bash
# Verify JDK 8 is active
java -version   # should show 1.8.x
javac -version  # should show 1.8.x
```

#### Step 2: Write the applet

Create `HelloWorldApplet.java`:

```java
package com.monero.helloworld;

import javacard.framework.*;

public class HelloWorldApplet extends Applet {

    // The "Hello World" message stored in EEPROM
    private static final byte[] HELLO = {
        (byte)'H', (byte)'e', (byte)'l', (byte)'l', (byte)'o',
        (byte)' ',
        (byte)'W', (byte)'o', (byte)'r', (byte)'l', (byte)'d'
    };

    // Custom instruction codes
    private static final byte INS_GET_HELLO = (byte) 0x01;

    // Constructor — called once when applet is installed on the card
    protected HelloWorldApplet() {
        register();  // Register this applet with the card manager
    }

    // Called by GlobalPlatform when the applet is installed
    public static void install(byte[] bArray, short bOffset, byte bLength) {
        new HelloWorldApplet();
    }

    // Called every time an APDU command is sent to this applet
    public void process(APDU apdu) {
        // Ignore the SELECT command (sent automatically when applet is selected)
        if (selectingApplet()) {
            return;
        }

        byte[] buffer = apdu.getBuffer();

        switch (buffer[ISO7816.OFFSET_INS]) {
            case INS_GET_HELLO:
                // Copy "Hello World" into the APDU response buffer
                Util.arrayCopyNonAtomic(HELLO, (short) 0, buffer, (short) 0, (short) HELLO.length);
                // Send the response
                apdu.setOutgoingAndSend((short) 0, (short) HELLO.length);
                break;
            default:
                ISOException.throwIt(ISO7816.SW_INS_NOT_SUPPORTED);
        }
    }
}
```

**Key things to understand:**
- `Applet` is the base class — every Java Card applet extends it
- `install()` is called once when the applet is loaded onto the card
- `process()` is called for every APDU command sent to this applet
- `register()` tells the card "this applet exists and can be selected"
- `APDU.getBuffer()` gives you the raw command bytes the reader sent
- `ISO7816.OFFSET_INS` = byte position 1 in the APDU (the instruction byte)

#### Step 3: Compile and convert to CAP file

The build process has 2 phases:

```
.java → javac → .class → Java Card converter → .cap
```

**Directory structure:**
```
hello_world/
├── src/
│   └── com/monero/helloworld/
│       └── HelloWorldApplet.java
├── build/
│   └── classes/
│       └── com/monero/helloworld/
│           └── HelloWorldApplet.class
└── out/
    └── com/monero/helloworld/
        └── helloworld.cap
```

**Compile:**
```bash
# Compile against Java Card API (not standard Java)
javac -source 1.6 -target 1.6 \
  -cp "path/to/javacard-sdk/lib/api_classic.jar" \
  -d build/classes \
  src/com/monero/helloworld/HelloWorldApplet.java
```

**Convert to CAP:**
```bash
# Use the Java Card converter tool from the SDK
java -jar path/to/javacard-sdk/lib/tools.jar \
  -classdir build/classes \
  -exportpath path/to/javacard-sdk/api_export_files \
  -applet 0xA0:0x00:0x00:0x00:0x01:0x01:0x01 com.monero.helloworld.HelloWorldApplet \
  -o out/helloworld.cap \
  com.monero.helloworld 0xA0:0x00:0x00:0x00:0x01:0x01 1.0
```

> **AID** (Application Identifier) is a hex ID that uniquely identifies your applet on the card. `A0000000010101` is a test AID — for production you'd register a real one.

**Easier alternative — use `ant-javacard`:**
```xml
<!-- build.xml -->
<project name="HelloWorld" default="build">
  <import file="ant-javacard.xml"/>
  <target name="build">
    <javacard jckit="path/to/javacard-sdk">
      <cap output="out/helloworld.cap"
           aid="A000000001010100"
           sources="src"
           classes="build/classes">
        <applet class="com.monero.helloworld.HelloWorldApplet"
                aid="A00000000101010001"/>
      </cap>
    </javacard>
  </target>
</project>
```

#### Step 4: Install applet on the card

Insert the JCOP 4 card into the USB reader, then:

```bash
# Install the CAP file onto the card
gp --install out/helloworld.cap

# Verify it's installed
gp --list
```

#### Step 5: Test it — send APDU commands

**From command line (via GlobalPlatformPro):**
```bash
# Select the applet (by AID), then send our custom command
gp --apdu 00A404000700A0000000010101    # SELECT applet
gp --apdu 80010000                       # INS=0x01 = GET_HELLO
```

Expected response: `48656C6C6F20576F726C64 9000`
- `48656C6C6F20576F726C64` = "Hello World" in hex
- `9000` = success status word

**From Flutter app (via NFC):**
```dart
// Select the applet
var selectResponse = await FlutterNfcKit.transceive(
  "00A404000700A0000000010101",
  timeout: Duration(seconds: 5),
);
print('SELECT response: $selectResponse');  // Should end with 9000

// Send GET_HELLO command
var helloResponse = await FlutterNfcKit.transceive(
  "80010000",
  timeout: Duration(seconds: 5),
);
print('Hello response: $helloResponse');  // 48656C6C6F20576F726C64 9000
```

#### APDU breakdown for the commands above

| Field | SELECT command | GET_HELLO command |
|-------|---------------|-------------------|
| **CLA** | `00` (ISO standard) | `80` (custom/proprietary) |
| **INS** | `A4` (SELECT) | `01` (our custom instruction) |
| **P1** | `04` (select by name) | `00` (unused) |
| **P2** | `00` | `00` (unused) |
| **Lc** | `07` (AID is 7 bytes) | — |
| **Data** | `A0000000010101` (AID) | — |

#### Summary of the full flow

```
Write .java → Compile with JDK 8 → Convert to .cap → Install via gp.jar → Send APDUs to interact
```

---

### Q: What are .class files?

A `.class` file is the **compiled bytecode** version of a `.java` source file. When you run `javac`, it converts human-readable Java code into JVM bytecode that machines can execute.

In our Java Card flow:
```
HelloWorldApplet.java -> javac -> HelloWorldApplet.class -> Java Card converter -> helloworld.cap
```

- `.java` = source code you write
- `.class` = compiled Java bytecode (intermediate file)
- `.cap` = final Java Card package installed on the smart card

Key points:
- `.class` files are **binary**, not normal readable text
- They are **platform-independent** (same bytecode can run on different OS with a JVM)
- Usually each class creates one matching `.class` file (`HelloWorldApplet.java` -> `HelloWorldApplet.class`)
- `.class` files are **not** sent directly to Java Card; they must be converted into `.cap`

Why conversion is needed for Java Card:
- Smart cards have very limited memory/resources
- Java Card VM is different from full JVM
- `.cap` format is optimized/compact for card deployment