import 'package:cloud_firestore/cloud_firestore.dart';

class PatrolCheckinService {
  final _firestore = FirebaseFirestore.instance;

  Future<void> createCheckin({
    required String scannedByUid,
    String? scannedByName,
    required String type,
    String? block,
    String? pointId,
    String? label,
    String? rawPayload,
  }) async {
    await _firestore.collection('patrol_checkins').add({
      'scannedByUid': scannedByUid,
      'scannedByName': scannedByName,
      'type': type,
      'block': block,
      'pointId': pointId,
      'label': label,
      'rawPayload': rawPayload,
      'scannedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchRecentCheckins({
    int limit = 50,
  }) {
    return _firestore
        .collection('patrol_checkins')
        .orderBy('scannedAt', descending: true)
        .limit(limit)
        .snapshots();
  }
}
