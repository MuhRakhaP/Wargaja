import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wargaja/services/patrol_checkin_service.dart';

class SecurityScanQrTab extends StatefulWidget {
  const SecurityScanQrTab({super.key});

  @override
  State<SecurityScanQrTab> createState() => _SecurityScanQrTabState();
}

class _SecurityScanQrTabState extends State<SecurityScanQrTab> {
  final MobileScannerController _controller = MobileScannerController();
  final PatrolCheckinService _service = PatrolCheckinService();
  bool _isProcessing = false;
  bool _paused = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _fetchUserName(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null) return null;
      final name = data['name'] ?? data['displayName'];
      if (name is String && name.isNotEmpty) return name;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_isProcessing || _paused) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final raw = barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Anda belum login.')),
          );
        }
        return;
      }

      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid JSON object');
        }
        data = decoded;
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('QR tidak valid untuk patroli')),
          );
        }
        return;
      }

      final type = data['type'];
      if (type != 'patrol_point') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('QR tidak valid untuk patroli')),
          );
        }
        return;
      }

      final block = (data['block'] as String?)?.trim();
      final pointId = (data['pointId'] as String?)?.trim();
      final label = (data['label'] as String?)?.trim();

      final hasValidField = (block != null && block.isNotEmpty) ||
          (pointId != null && pointId.isNotEmpty) ||
          (label != null && label.isNotEmpty);
      if (!hasValidField) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('QR tidak valid untuk patroli')),
          );
        }
        return;
      }

      final scannedByName = await _fetchUserName(user.uid);

      await _service.createCheckin(
        scannedByUid: user.uid,
        scannedByName: scannedByName,
        type: 'patrol_point',
        block: (block != null && block.isNotEmpty) ? block : null,
        pointId: (pointId != null && pointId.isNotEmpty) ? pointId : null,
        label: (label != null && label.isNotEmpty) ? label : null,
        rawPayload: raw,
      );

      final shownLabel = (label != null && label.isNotEmpty)
          ? label
          : (block != null && block.isNotEmpty)
              ? 'Blok $block'
              : (pointId ?? 'Titik patroli');

      if (mounted) {
        setState(() {
          _paused = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Patroli tercatat: $shownLabel')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Arahkan kamera ke QR titik patroli.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  MobileScanner(
                    controller: _controller,
                    onDetect: _handleBarcode,
                  ),
                  if (_paused)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Scan dijeda.',
                              style: TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _paused = false;
                                });
                                _controller.start();
                              },
                              child: const Text('Scan lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_isProcessing) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(
            'Jika kamera tidak muncul, pastikan izin kamera sudah diaktifkan.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
