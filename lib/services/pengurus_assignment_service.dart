import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:wargaja/models/pengurus_assignment.dart';

class PengurusAssignmentService {
  PengurusAssignmentService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Fetch active assignment for a given uid.
  /// Returns null if none found or on error (defensive, fallback to legacy role).
  Future<PengurusAssignment?> getActiveAssignmentForUser(String uid) async {
    try {
      final query = await _firestore
          .collection('pengurus_assignments')
          .where('userId', isEqualTo: uid)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return null;
      }

      final doc = query.docs.first;
      final data = doc.data();
      return PengurusAssignment.fromMap(doc.id, data);
    } catch (e) {
      debugPrint('Error fetching pengurus assignment: $e');
      return null;
    }
  }
}
