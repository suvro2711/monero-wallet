# Java Card Hello World — Complete Setup & Development Log

**Date**: 03-03-2026  
**Goal**: Write, compile, install, and test a Hello World Java Card applet on a JCOP 4 smart card  
**Result**: SUCCESS — card returns "Hello World" via APDU command

---
**
## Table of Contents

- [Java Card Hello World — Complete Setup \& Development Log](#java-card-hello-world--complete-setup--development-log)
  - [Table of Contents](#table-of-contents)
  - [Starting Point](#starting-point)
  - [What We Had Before Today](#what-we-had-before-today)
  - [Tools We Needed](#tools-we-needed)
  - [Development Flow (Neat Diagram)](#development-flow-neat-diagram)
  - [Step 1: Downloading Apache Ant](#step-1-downloading-apache-ant)
  - [Step 2: Downloading ant-javacard](#step-2-downloading-ant-javacard)
  - [Step 3: Downloading Java Card SDK](#step-3-downloading-java-card-sdk)
  - [Step 4: Writing the HelloWorld Applet](#step-4-writing-the-helloworld-applet)
  - [Step 5: Creating the Build File](#step-5-creating-the-build-file)
  - [Step 6: First Build Attempt — JDK 21 (FAILED)](#step-6-first-build-attempt--jdk-21-failed)
  - [Step 7: Second Build Attempt — JDK 17 (FAILED)](#step-7-second-build-attempt--jdk-17-failed)
  - [Step 8: Third Build Attempt — SDK 3.1.0 + JDK 17 (BUILT but FAILED to install)](#step-8-third-build-attempt--sdk-310--jdk-17-built-but-failed-to-install)
  - [Step 9: Fourth Build Attempt — JDK 11 + SDK 3.0.5 (SUCCESS)](#step-9-fourth-build-attempt--jdk-11--sdk-305-success)
  - [Step 10: Installing the Applet — First Attempt (FAILED)](#step-10-installing-the-applet--first-attempt-failed)
  - [Step 11: Installing the Applet — With --force (SUCCESS)](#step-11-installing-the-applet--with---force-success)
  - [Step 12: Testing the Applet (SUCCESS)](#step-12-testing-the-applet-success)
  - [JDK Version Compatibility Matrix](#jdk-version-compatibility-matrix)
  - [All Tools \& Their Locations](#all-tools--their-locations)
  - [Key Commands Reference](#key-commands-reference)
    - [Build the applet](#build-the-applet)
    - [List card contents](#list-card-contents)
    - [Get card info (detailed)](#get-card-info-detailed)
    - [Install applet on card](#install-applet-on-card)
    - [Test: SELECT + GET\_HELLO](#test-select--get_hello)
    - [Delete applet from card](#delete-applet-from-card)
  - [Lessons Learned](#lessons-learned)
    - [1. JDK Version Hell](#1-jdk-version-hell)
    - [2. SDK Version Must Match the Card](#2-sdk-version-must-match-the-card)
    - [3. The --force Flag](#3-the---force-flag)
    - [4. Reader Selection](#4-reader-selection)
    - [5. Ant from PowerShell](#5-ant-from-powershell)
    - [6. GitHub Repo Names Matter](#6-github-repo-names-matter)
    - [7. Java Card Is Not Java](#7-java-card-is-not-java)
    - [8. APDU Is Everything](#8-apdu-is-everything)
  - [Card CPLC Information (from gp --info)](#card-cplc-information-from-gp---info)

---

## Starting Point

We had a JCOP 4 Java Card that we'd successfully scanned via NFC from a Flutter app (02-03-2026). The card was confirmed blank and ready to program. The goal for today was to go from zero to a working applet on the card.

**System environment:**
- **OS**: Windows 11, amd64
- **Installed JDK**: OpenJDK 21.0.8 (Microsoft build, came with Android Studio)
- **JAVA_HOME**: `C:\Program Files\Android\openjdk\jdk-21.0.8`
- **Package managers**: No scoop, no winget working, no chocolatey
- **Card reader**: Generic EMV Smartcard Reader (USB)
- **Card**: NXP JCOP 4 Java Card v3 (ISO 7816)

---

## What We Had Before Today

From the previous session (02-03-2026), we already had:

| Item | Location | Status |
|------|----------|--------|
| GlobalPlatformPro (gp.jar) | `D:\Personal\monero\javacard_tools\gp.jar` | Working |
| JCOP 4 card | Physical card in USB reader | Blank, default keys |
| Flutter NFC app | `flutter_ui/` | Can scan card via NFC |

The `javacard_tools` directory only had `gp.jar` in it — everything else needed to be downloaded.

---

## Tools We Needed

To build a Java Card applet, you need:

1. **JDK** (Java Development Kit) — to compile `.java` → `.class` files
2. **Java Card SDK** — provides `javacard.framework.*` API classes (these don't exist in standard Java)
3. **Apache Ant** — build automation tool (like Make for Java)
4. **ant-javacard** — an Ant plugin that handles the Java Card conversion (`.class` → `.cap`)
5. **GlobalPlatformPro** — to install the `.cap` file onto the physical card (already had this)

---

## Development Flow (Neat Diagram)

This flow shows how Java Card source code moves through tools and ends up running on the physical card.

```mermaid
flowchart TD
  subgraph DEV[🖥️ Development Machine]
    direction LR
    A[✏️ Write applet source] --> B[⚙️ Compile to class files] --> C[📦 Build CAP with Ant]
  end

  subgraph DEPLOY[🚀 Deployment]
    direction LR
    D[🔧 GlobalPlatformPro CLI] --> E[💾 Install CAP to card]
  end

  subgraph CARD[💳 Java Card Runtime]
    direction LR
    F[✅ Applet on card] --> G[📨 Reader sends APDU] --> H[⚡ Process method runs] --> I[📬 Card returns response]
  end

  C --> D
  E --> F
```

**Runtime path after install:** Reader/App -> APDU -> Card OS -> Selected Applet -> `process(APDU)` -> Response APDU.

---

## Step 1: Downloading Apache Ant

**Source**: https://dlcdn.apache.org/ant/binaries/apache-ant-1.10.15-bin.zip  
**Size**: 9,939,901 bytes (~9.5 MB)  
**Destination**: `D:\Personal\monero\javacard_tools\apache-ant-1.10.15-bin.zip`

```powershell
$antUrl = "https://dlcdn.apache.org//ant/binaries/apache-ant-1.10.15-bin.zip"
$antZip = "D:\Personal\monero\javacard_tools\apache-ant-1.10.15-bin.zip"
Invoke-WebRequest -Uri $antUrl -OutFile $antZip -UseBasicParsing
```

**Extraction issue**: First extraction appeared to complete but left the `bin/` and `lib/` directories empty. Had to delete and re-extract:

```powershell
Remove-Item "D:\Personal\monero\javacard_tools\apache-ant-1.10.15" -Recurse -Force
Expand-Archive -Path $antZip -DestinationPath "D:\Personal\monero\javacard_tools" -Force
```

After re-extraction, `ant.bat` was present in `bin/`.

**Result**: `D:\Personal\monero\javacard_tools\apache-ant-1.10.15\bin\ant.bat` — verified.

---

## Step 2: Downloading ant-javacard

**Source**: https://github.com/martinpaljak/ant-javacard/releases  
**Size**: 61,218 bytes (~60 KB)  
**Destination**: `D:\Personal\monero\javacard_tools\ant-javacard.jar`

**Issue**: First tried `niccokunzmann/ant-javacard` — that URL didn't work. The correct repo is `martinpaljak/ant-javacard`.

```powershell
$antJcUrl = "https://github.com/martinpaljak/ant-javacard/releases/download/22.08.29/ant-javacard.jar"
Invoke-WebRequest -Uri $antJcUrl -OutFile "D:\Personal\monero\javacard_tools\ant-javacard.jar" -UseBasicParsing
```

**What it does**: ant-javacard is an Ant task that wraps the entire Java Card build pipeline — compilation, verification, and CAP conversion — into a single `<javacard>` XML element in `build.xml`.

---

## Step 3: Downloading Java Card SDK

**Source**: https://github.com/martinpaljak/oracle_javacard_sdks.git  
**Method**: Git clone (the repo contains ALL SDK versions)

**Issue**: First tried `niccokunzmann/oracle_javacard_sdks` — **repo not found** (404). The correct repo is `martinpaljak/oracle_javacard_sdks`.

```powershell
cd "D:\Personal\monero\javacard_tools"
git clone --depth 1 "https://github.com/martinpaljak/oracle_javacard_sdks.git"
```

**Available SDK versions after clone:**
```
jc211_kit, jc212_kit, jc221_kit, jc222_kit,
jc303_kit, jc304_kit, jc305u1_kit, jc305u2_kit, jc305u3_kit, jc305u4_kit,
jc310b43_kit, jc310r20210706_kit,
jc320v24.0_kit, jc320v24.1_kit, jc320v25.0_kit, jc320v25.1_kit
```

**We used**: `jc305u3_kit` (Java Card SDK 3.0.5 Update 3) — this matches our JCOP 4 card which runs Java Card v3.

**Key file from the SDK**: `jc305u3_kit/lib/api_classic.jar` — contains the `javacard.framework.*` classes we import in our applet code.

---

## Step 4: Writing the HelloWorld Applet

**File**: `javacard_applet/src/com/monero/helloworld/HelloWorldApplet.java`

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
        register();
    }

    // Called by GlobalPlatform when the applet is installed
    public static void install(byte[] bArray, short bOffset, byte bLength) {
        new HelloWorldApplet();
    }

    // Called every time an APDU command is sent to this applet
    public void process(APDU apdu) {
        if (selectingApplet()) {
            return;
        }

        byte[] buffer = apdu.getBuffer();

        switch (buffer[ISO7816.OFFSET_INS]) {
            case INS_GET_HELLO:
                Util.arrayCopyNonAtomic(HELLO, (short) 0, buffer, (short) 0, (short) HELLO.length);
                apdu.setOutgoingAndSend((short) 0, (short) HELLO.length);
                break;
            default:
                ISOException.throwIt(ISO7816.SW_INS_NOT_SUPPORTED);
        }
    }
}
```

**Key things about this code:**
- No `String` type — Java Card doesn't support it. We use `byte[]` with cast characters instead.
- `register()` — tells the card manager "this applet exists"
- `process(APDU apdu)` — the main entry point, called for every command sent to the applet
- `selectingApplet()` — we skip processing the SELECT command (it's just for selecting this applet)
- `Util.arrayCopyNonAtomic()` — Java Card's version of `System.arraycopy()`
- `apdu.setOutgoingAndSend()` — sends the response bytes back to the reader

---

## Step 5: Creating the Build File

**File**: `javacard_applet/build.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project name="HelloWorldApplet" default="build" basedir=".">
    <property name="tools.dir" value="D:/Personal/monero/javacard_tools"/>
    <property name="sdk.dir" value="${tools.dir}/oracle_javacard_sdks/jc305u3_kit"/>

    <taskdef name="javacard" classname="pro.javacard.ant.JavaCard"
             classpath="${tools.dir}/ant-javacard.jar"/>

    <target name="build">
        <javacard jckit="${sdk.dir}">
            <cap output="out/helloworld.cap"
                 sources="src"
                 aid="A000000001010100"
                 package="com.monero.helloworld"
                 version="1.0">
                <applet class="com.monero.helloworld.HelloWorldApplet"
                        aid="A00000000101010001"/>
            </cap>
        </javacard>
    </target>

    <target name="clean">
        <delete dir="build"/>
        <delete dir="out"/>
    </target>
</project>
```

**AID explained:**
- Package AID: `A000000001010100` — identifies the package on the card
- Applet AID: `A00000000101010001` — identifies the specific applet (used in SELECT command)
- These are test AIDs. For production, you'd register an AID with ISO.

---

## Step 6: First Build Attempt — JDK 21 (FAILED)

**What we tried**: Build with the system's existing JDK 21.

```powershell
cmd /c "set ANT_HOME=... && set JAVA_HOME=C:\Program Files\Android\openjdk\jdk-21.0.8 && ant build"
```

**Error:**
```
BUILD FAILED
JDK 17 is the latest supported JDK.
PLEASE READ https://github.com/martinpaljak/ant-javacard#readme
```

**Root cause**: ant-javacard explicitly checks the JDK version and rejects anything newer than JDK 17. This is a hard check in the plugin, not just a compilation issue.

**Lesson**: JDK 21 is NOT supported for Java Card development. ant-javacard caps at JDK 17.

---

## Step 7: Second Build Attempt — JDK 17 (FAILED)

Since JDK 21 was rejected, we downloaded JDK 17:

```powershell
# Downloaded Adoptium Temurin JDK 17
Invoke-WebRequest -Uri "https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk" `
  -OutFile "D:\Personal\monero\javacard_tools\jdk17.zip" -UseBasicParsing
# Size: 190,661,454 bytes (~182 MB)
# Extracted to: D:\Personal\monero\javacard_tools\jdk17\jdk-17.0.18+8
```

**Build with JDK 17 + SDK 3.0.5:**
```
BUILD FAILED
Can't use JDK 17 with JavaCard kit 3.0.5 (use JDK 11)
```

**Root cause**: ant-javacard has a **version matrix** — each SDK version only works with specific JDK versions. SDK 3.0.5 requires JDK 11 (not 17).

**Lesson**: It's not just "any JDK ≤ 17" — each SDK version has a specific maximum JDK version.

---

## Step 8: Third Build Attempt — SDK 3.1.0 + JDK 17 (BUILT but FAILED to install)

We changed `build.xml` to use SDK 3.1.0 (which supports JDK 17):

```xml
<property name="sdk.dir" value="${tools.dir}/oracle_javacard_sdks/jc310r20210706_kit"/>
```

**Build result**: SUCCESS! CAP file created (5,188 bytes).

**Install attempt:**
```powershell
java -jar gp.jar -r "Generic EMV Smartcard Reader 0" --install out\helloworld.cap
```

**Error:**
```
Applet loading not allowed. Are you sure the domain can accept it?
Error: LOAD failed: 0x6985 (Conditions of use not satisfied)
```

**Root cause**: The CAP file was compiled for Java Card 3.1.0, but our JCOP 4 card only supports Java Card **3.0.x**. The card rejected the incompatible bytecode version.

**Lesson**: The SDK version must match what the **card** supports, not what the latest available is. Our JCOP 4 is Java Card v3.0.x, so we must use SDK 3.0.5 or lower.

---

## Step 9: Fourth Build Attempt — JDK 11 + SDK 3.0.5 (SUCCESS)

Downloaded JDK 11:

```powershell
# Downloaded Adoptium Temurin JDK 11
Invoke-WebRequest -Uri "https://api.adoptium.net/v3/binary/latest/11/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk" `
  -OutFile "D:\Personal\monero\javacard_tools\jdk11.zip" -UseBasicParsing
# Size: 199,408,909 bytes (~190 MB)
# Extracted to: D:\Personal\monero\javacard_tools\jdk11\jdk-11.0.30+7
```

Changed `build.xml` back to SDK 3.0.5:
```xml
<property name="sdk.dir" value="${tools.dir}/oracle_javacard_sdks/jc305u3_kit"/>
```

**Build command:**
```powershell
cmd /c "set ANT_HOME=D:\Personal\monero\javacard_tools\apache-ant-1.10.15 && set JAVA_HOME=D:\Personal\monero\javacard_tools\jdk11\jdk-11.0.30+7 && cd /d D:\Personal\monero\monero_wallet\javacard_applet && ant build"
```

**Output:**
```
Buildfile: D:\Personal\monero\monero_wallet\javacard_applet\build.xml

build:
 [javacard] ant-javacard v26.02.22
 [javacard] INFO: using JavaCard 3.0.5 SDK in .../jc305u3_kit with JDK 11
 [javacard] Building CAP with 1 applet from package com.monero.helloworld (AID: A000000001010100)
 [javacard] com.monero.helloworld.HelloWorldApplet A00000000101010001
  [compile] Compiling files from .../javacard_applet/src
  [compile] Compiling 1 source file
   [verify] Verification passed
      [cap] CAP saved to .../javacard_applet/out/helloworld.cap

BUILD SUCCESSFUL
Total time: 4 seconds
```

**CAP file**: `out/helloworld.cap` — 5,188 bytes

---

## Step 10: Installing the Applet — First Attempt (FAILED)

```powershell
java -jar gp.jar -r "Generic EMV Smartcard Reader 0" --install out\helloworld.cap
```

**Error (same as Step 8, but different reason):**
```
Applet loading not allowed. Are you sure the domain can accept it?
Error: INSTALL [for load] failed: 0x6985 (Conditions of use not satisfied)
```

This time the CAP was compiled with the correct SDK version. The issue was the **card's security policy**.

**Investigation** — ran `gp --info` and found:

```
Privs: SecurityDomain, CardLock, CardTerminate, CardReset, CVMManagement,
       TrustedPath, AuthorizedManagement, TokenVerification, GlobalDelete,
       GlobalLock, GlobalRegistry, FinalApplication, ReceiptGeneration
```

**Root cause**: The JCOP 4 card's Issuer Security Domain (ISD) has `AuthorizedManagement` and `TokenVerification` privileges enabled. This means:
- The card normally requires **authorization tokens** for loading applets
- Standard `gp --install` doesn't provide these tokens
- This is a security feature — prevents unauthorized applet installation

---

## Step 11: Installing the Applet — With --force (SUCCESS)

The `--force` flag tells GlobalPlatformPro to bypass the authorization token requirement:

```powershell
java -jar gp.jar -r "Generic EMV Smartcard Reader 0" --force --install out\helloworld.cap
```

**Output:**
```
# Warning: no keys given, defaulting to 404142434445464748494A4B4C4D4E4F
out\helloworld.cap loaded: com.monero.helloworld A000000001010100
```

**Verification** — listed card contents:

```powershell
java -jar gp.jar -r "Generic EMV Smartcard Reader 0" --list
```

**Output:**
```
ISD: A000000151000000 (OP_READY)
     Privs: SecurityDomain, CardLock, CardTerminate, ...

APP: A00000000101010001 (SELECTABLE)    ← OUR APPLET!
     Parent: A000000151000000
     From:   A000000001010100

PKG: A000000001010100 (LOADED)          ← OUR PACKAGE!
     Version: 1.0
     Applet:  A00000000101010001
```

The applet was installed and marked as SELECTABLE.

---

## Step 12: Testing the Applet (SUCCESS)

**Sent two APDU commands:**
1. SELECT the applet (by AID)
2. Send our custom GET_HELLO command

```powershell
java -jar gp.jar -r "Generic EMV Smartcard Reader 0" `
  --apdu 00A4040009A00000000101010001 `
  --apdu 8001000000
```

**Response:**
```
48656c6c6f20576f726c64
```

**Decoding the hex response:**
```
48 65 6c 6c 6f 20 57 6f 72 6c 64
H  e  l  l  o     W  o  r  l  d
```

**= "Hello World"**

**APDU breakdown:**

| Byte | SELECT command | GET_HELLO command |
|------|---------------|-------------------|
| CLA | `00` (ISO standard) | `80` (proprietary) |
| INS | `A4` (SELECT by AID) | `01` (our custom: get hello) |
| P1 | `04` (select by name) | `00` |
| P2 | `00` | `00` |
| Lc | `09` (AID = 9 bytes) | `00` |
| Data | `A00000000101010001` | — |
| Le | — | `00` (return whatever) |

---

## JDK Version Compatibility Matrix

This was the most painful lesson. Here's the complete matrix we discovered:

| Java Card SDK | Max JDK | Build Result | Card Install |
|---------------|---------|--------------|-------------|
| SDK 3.0.5 + JDK 21 | ❌ REJECTED | `JDK 17 is the latest supported JDK` | — |
| SDK 3.0.5 + JDK 17 | ❌ REJECTED | `Can't use JDK 17 with JavaCard kit 3.0.5 (use JDK 11)` | — |
| SDK 3.1.0 + JDK 17 | ✅ BUILDS | CAP file created | ❌ `0x6985` — card doesn't support JC 3.1.0 |
| **SDK 3.0.5 + JDK 11** | **✅ BUILDS** | **CAP file created** | **✅ WORKS** |

**The winning combination**: **Java Card SDK 3.0.5u3 + JDK 11 (Adoptium Temurin 11.0.30+7)**

**Why this matters:**
- The **ant-javacard plugin** enforces JDK version checks — you can't just use any JDK
- The **card itself** enforces SDK version checks — a CAP built with SDK 3.1.0 won't load on a JC 3.0 card
- You need to match BOTH: the build toolchain AND the target card

---

## All Tools & Their Locations

```
D:\Personal\monero\javacard_tools\
├── gp.jar                              (14.7 MB) — GlobalPlatformPro, card management
├── ant-javacard.jar                    (61 KB)   — Ant build plugin for Java Card
├── apache-ant-1.10.15\                 (extracted) — Apache Ant build tool
│   └── bin\ant.bat                     — the Ant executable
├── jdk11\jdk-11.0.30+7\               (extracted) — Adoptium Temurin JDK 11 ✅ (the one we use)
│   └── bin\javac.exe
├── jdk17\jdk-17.0.18+8\               (extracted) — Adoptium Temurin JDK 17 (downloaded but not used)
├── oracle_javacard_sdks\               (git clone) — All Java Card SDK versions
│   ├── jc305u3_kit\                    ✅ (the one we use)
│   │   └── lib\api_classic.jar         — Java Card API classes
│   ├── jc310r20210706_kit\             — SDK 3.1.0 (too new for our card)
│   └── ... (other versions)
├── apache-ant-1.10.15-bin.zip          (9.9 MB)  — can be deleted
├── jdk11.zip                           (190 MB)  — can be deleted
└── jdk17.zip                           (199 MB)  — can be deleted
```

**Applet project:**
```
D:\Personal\monero\monero_wallet\javacard_applet\
├── build.xml                           — Ant build configuration
├── src\
│   └── com\monero\helloworld\
│       └── HelloWorldApplet.java       — the applet source code
├── build\                              — compiled .class files (generated)
└── out\
    └── helloworld.cap                  — the installable CAP file (5,188 bytes)
```

---

## Key Commands Reference

### Build the applet
```powershell
# From the javacard_applet directory:
cmd /c "set ANT_HOME=D:\Personal\monero\javacard_tools\apache-ant-1.10.15 && set JAVA_HOME=D:\Personal\monero\javacard_tools\jdk11\jdk-11.0.30+7 && cd /d D:\Personal\monero\monero_wallet\javacard_applet && D:\Personal\monero\javacard_tools\apache-ant-1.10.15\bin\ant.bat build"
```

### List card contents
```powershell
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --list
```

### Get card info (detailed)
```powershell
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --info
```

### Install applet on card
```powershell
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --force --install out\helloworld.cap
```

### Test: SELECT + GET_HELLO
```powershell
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --apdu 00A4040009A00000000101010001 --apdu 8001000000
```

### Delete applet from card
```powershell
java -jar D:\Personal\monero\javacard_tools\gp.jar -r "Generic EMV Smartcard Reader 0" --force --delete A000000001010100
```

---

## Lessons Learned

### 1. JDK Version Hell
The single biggest time sink. We went through 4 build attempts across 3 JDK versions before finding the right combination. **Always check the ant-javacard README** for the version matrix before starting.

### 2. SDK Version Must Match the Card
Building with a newer SDK (3.1.0) produced a valid CAP file, but the card rejected it with `0x6985`. The SDK version must match what the physical card's Java Card runtime supports. Our JCOP 4 is v3.0.x, so we must use SDK 3.0.5.

### 3. The --force Flag
JCOP 4 cards have `AuthorizedManagement` privilege on their ISD, which blocks standard installs. The `--force` flag bypasses this. This is fine for development but wouldn't work on a locked production card.

### 4. Reader Selection
The system has two smart card readers: "Generic EMV Smartcard Reader 0" (our USB reader) and "Windows Hello for Business 1" (built-in). Must specify `-r "Generic EMV Smartcard Reader 0"` every time.

### 5. Ant from PowerShell
Running `ant.bat` from PowerShell is unreliable. The batch file doesn't always execute properly with `& "path\ant.bat"`. The reliable way is to use `cmd /c` with all environment variables set inline:
```powershell
cmd /c "set ANT_HOME=... && set JAVA_HOME=... && ant build"
```

### 6. GitHub Repo Names Matter
The Java Card SDK repo is at `martinpaljak/oracle_javacard_sdks`, NOT `niccokunzmann/oracle_javacard_sdks`. Similarly, ant-javacard is at `martinpaljak/ant-javacard`. Martin Paljak is the author of both GlobalPlatformPro and ant-javacard.

### 7. Java Card Is Not Java
No `String`, no `float`, no garbage collection, no threads, no `java.util.*`. Everything is `byte[]` and `short`. The "Hello World" string must be a `byte[]` with manual character casting. This is essentially a different language that happens to use Java syntax.

### 8. APDU Is Everything
There's no screen, no file system API, no network. The only way to interact with an applet is via APDU commands (5-byte header + optional data). Design your applet as a command processor: receive command → process → send response.

---

## Card CPLC Information (from gp --info)

For reference, here's the complete card identification data:

```
CPLC:
  ICFabricator=4790
  ICType=D321
  OperatingSystemID=4700
  ICFabricationDate=3041 (2023-02-10)
  ICSerialNumber=02450820
  ICBatchIdentifier=5547

Card Data:
  Global Platform card
  GP Version: 2.3
  GP SCP02 (i=55)
  JavaCard v3

Card Capabilities:
  Supports SCP02 i=15 i=35 i=55 i=75
  Supported LFDB hash: SHA-256
  Supported Token Verification: RSA1024_SHA1, RSAPSS_SHA256, CMAC_AES128/192/256, ECCP256_SHA256
  Supported DAP Verification: RSA1024_SHA1, RSAPSS_SHA256, CMAC_AES128/192/256, ECCP256_SHA256

Keys (default):
  Version 1, ID 1: DES3, 16 bytes
  Version 1, ID 2: DES3, 16 bytes
  Version 1, ID 3: DES3, 16 bytes
  Default key: 404142434445464748494A4B4C4D4E4F
```
