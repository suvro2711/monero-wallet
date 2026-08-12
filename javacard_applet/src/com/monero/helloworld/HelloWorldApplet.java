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
