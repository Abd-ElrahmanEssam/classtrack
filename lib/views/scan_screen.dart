import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final Stopwatch _watch = Stopwatch()..start();
  String? _code;
  int? _ms;
  String? _error;

  void _onDetect(BarcodeCapture capture) {
    if (_code != null || capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue?.trim().toUpperCase();
    if (value == null) return;
    _watch.stop();
    setState(() {
      _ms = _watch.elapsedMilliseconds;
      // Input validation: only accept a 6-character ClassTrack code
      if (RegExp(r'^[A-Z0-9]{6}$').hasMatch(value)) {
        _code = value;
        _error = null;
      } else {
        _error = 'Not a ClassTrack QR code';
      }
    });
  }

  void _again() {
    setState(() {
      _code = null;
      _error = null;
      _ms = null;
    });
    _watch
      ..reset()
      ..start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan class QR')),
      body: Column(
        children: [
          Expanded(child: MobileScanner(onDetect: _onDetect)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (_code == null && _error == null)
                  const Text('Point the camera at the class QR code'),
                if (_error != null)
                  Text('$_error  ($_ms ms)',
                      style: const TextStyle(color: Colors.red)),
                if (_code != null)
                  Text('Detected code: $_code  ($_ms ms)',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_code != null || _error != null)
                      OutlinedButton(
                          onPressed: _again, child: const Text('Scan again')),
                    const SizedBox(width: 12),
                    if (_code != null)
                      ElevatedButton(
                          onPressed: () => Navigator.pop(context, _code),
                          child: const Text('Use this code')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}