import 'package:cloud_firestore/cloud_firestore.dart';

class PatrolCheckin {
  final String id;
  final String scannedByUid;
  final String? scannedByName;
  final String type;
  final String? block;
  final String? pointId;
  final String? label;
  final String? rawPayload;
  final DateTime? scannedAt;

  const PatrolCheckin({
    required this.id,
    required this.scannedByUid,
    this.scannedByName,
    required this.type,
    this.block,
    this.pointId,
    this.label,
    this.rawPayload,
    this.scannedAt,
  });

  factory PatrolCheckin.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    DateTime? scannedAt;
    final rawScannedAt = data['scannedAt'];
    if (rawScannedAt is Timestamp) {
      scannedAt = rawScannedAt.toDate();
    }
    return PatrolCheckin(
      id: doc.id,
      scannedByUid: (data['scannedByUid'] as String?) ?? '',
      scannedByName: data['scannedByName'] as String?,
      type: (data['type'] as String?) ?? '',
      block: data['block'] as String?,
      pointId: data['pointId'] as String?,
      label: data['label'] as String?,
      rawPayload: data['rawPayload'] as String?,
      scannedAt: scannedAt,
    );
  }
}
