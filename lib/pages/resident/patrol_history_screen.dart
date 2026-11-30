import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wargaja/models/patrol_checkin.dart';
import 'package:wargaja/services/patrol_checkin_service.dart';
import 'package:wargaja/widgets/rukunin_app_bar.dart';

class PatrolHistoryScreen extends StatelessWidget {
  const PatrolHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PatrolCheckinService();
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

    return Scaffold(
      appBar: const RukuninAppBar(title: 'Riwayat Patroli'),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.watchRecentCheckins(limit: 50),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat riwayat patroli.'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada riwayat patroli.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = PatrolCheckin.fromFirestore(docs[index]);
              final title = (item.label != null && item.label!.isNotEmpty)
                  ? item.label!
                  : (item.block != null && item.block!.isNotEmpty)
                      ? 'Blok ${item.block}'
                      : (item.pointId != null && item.pointId!.isNotEmpty)
                          ? item.pointId!
                          : 'Titik Patroli';
              final subtitleParts = <String>[];
              if (item.block != null &&
                  item.block!.isNotEmpty &&
                  item.label != item.block) {
                subtitleParts.add('Blok ${item.block}');
              }
              if (item.pointId != null &&
                  item.pointId!.isNotEmpty &&
                  item.pointId != title) {
                subtitleParts.add('ID: ${item.pointId}');
              }
              final timeText = item.scannedAt != null
                  ? dateFormat.format(item.scannedAt!)
                  : '-';
              final byText =
                  (item.scannedByName != null && item.scannedByName!.isNotEmpty)
                      ? item.scannedByName!
                      : 'Petugas Security';
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    [
                      if (subtitleParts.isNotEmpty) subtitleParts.join(' • '),
                      'Oleh: $byText',
                      timeText,
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
