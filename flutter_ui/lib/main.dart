
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:ndef/ndef.dart' as ndef;
import 'dart:convert';

void main() {
  debugPrint('====== APP STARTED ======');
  runApp(const NfcReaderApp());
}

class NfcReaderApp extends StatelessWidget {
  const NfcReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NFC Card Reader',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const NfcHomePage(),
    );
  }
}

class NfcHomePage extends StatefulWidget {
  const NfcHomePage({super.key});

  @override
  State<NfcHomePage> createState() => _NfcHomePageState();
}

class _NfcHomePageState extends State<NfcHomePage> {
  String _cardDetails = '';
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _startNfcScan();
  }

  void _startNfcScan() async {
    setState(() {
      _isScanning = true;
      _cardDetails = 'NFC Reader started.\n';
    });
    while (true) {
      try {
        var availability = await FlutterNfcKit.nfcAvailability;
        if (availability != NFCAvailability.available) {
          setState(() {
            _cardDetails += 'NFC is not available on this device.\n';
          });
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        var tag = await FlutterNfcKit.poll(timeout: Duration(seconds: 10), iosMultipleTagMessage: "Multiple tags found!", iosAlertMessage: "Scan your tag");
        var tagJson = jsonEncode(tag);
        print('=== NFC Card Scanned ===');
        print('Tag Data: $tagJson');
        print('Tag Type: ${tag.type}');
        print('NDEF Available: ${tag.ndefAvailable}');
        setState(() {
          _cardDetails += 'Tag found:\n' + tagJson + '\n';
        });
        
        // Try transceive - may fail on non-ISO7816 tags
        try {
          var result = await FlutterNfcKit.transceive("00B0950000", timeout: Duration(seconds: 5));
          print('ISO7816 transceive result: $result');
          setState(() {
            _cardDetails += 'ISO7816 transceive result: ' + result + '\n';
          });
        } catch (e) {
          print('Transceive failed: ${e.toString()}');
        }
        
        await FlutterNfcKit.setIosAlertMessage("hi there!");
        if (tag.ndefAvailable == true) {
          var ndefRecords = await FlutterNfcKit.readNDEFRecords(cached: false);
          print('NDEF Records count: ${ndefRecords.length}');
          if (ndefRecords.isNotEmpty) {
            _cardDetails += 'Decoded NDEF Records:\n';
            for (var record in ndefRecords) {
              print('NDEF Record: ${record.toString()}');
              _cardDetails += record.toString() + '\n';
            }
          }
          var rawRecords = await FlutterNfcKit.readNDEFRawRecords(cached: false);
          if (rawRecords.isNotEmpty) {
            _cardDetails += 'Raw NDEF Records:\n';
            for (var record in rawRecords) {
              _cardDetails += jsonEncode(record).toString() + '\n';
            }
          }
        }
        if (tag.ndefWritable == true) {
          await FlutterNfcKit.writeNDEFRecords([ndef.UriRecord(content: "https://github.com/nfcim/flutter_nfc_kit")]);
          // Example for raw record writing:
          // await FlutterNfcKit.writeNDEFRawRecords([new NDEFRawRecord("00", "0001", "0002", "0003", ndef.TypeNameFormat.unknown)]);
        }
        if (tag.type == NFCTagType.iso15693) {
          await FlutterNfcKit.writeBlock(1, [0xde, 0xad, 0xbe, 0xff]);
        }
        if (tag.type == NFCTagType.mifare_classic) {
          await FlutterNfcKit.authenticateSector(0, keyA: "FFFFFFFFFFFF");
          var sectorData = await FlutterNfcKit.readSector(0);
          var blockData = await FlutterNfcKit.readBlock(0);
          setState(() {
            _cardDetails += 'Mifare Classic Sector Data: ' + sectorData.toString() + '\n';
            _cardDetails += 'Mifare Classic Block Data: ' + blockData.toString() + '\n';
          });
        }
        await FlutterNfcKit.finish();
      } catch (e) {
        print('=== NFC Error ===');
        print('Error: ${e.toString()}');
        print('Error type: ${e.runtimeType}');
        setState(() {
          _cardDetails += 'Error: ' + e.toString() + '\n';
        });
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    setState(() {
      _isScanning = false;
    });
  }

  @override
  void dispose() {
    FlutterNfcKit.finish();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NFC Card Reader'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Hold an NFC card near your device:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: TextEditingController(text: _cardDetails),
              maxLines: 20,
              readOnly: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'NFC Reader Log',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
