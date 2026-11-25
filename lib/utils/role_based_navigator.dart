import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:wargaja/services/pengurus_assignment_service.dart';

class RoleBasedNavigator {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final PengurusAssignmentService _assignmentService =
      PengurusAssignmentService();

  /// Get user role from Firestore (legacy fallback)
  static Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user role: $e');
      return null;
    }
  }

  /// Resolve route by active pengurus assignment (if any), else null.
  static String? _routeFromAssignment(Object? assignment) {
    if (assignment == null) return null;
    try {
      // PengurusAssignment has level/jabatan
      final level = (assignment as dynamic).level?.toString().toUpperCase() ?? '';
      final jabatan =
          (assignment as dynamic).jabatan?.toString().toLowerCase() ?? '';
      if (level == 'RT') {
        if (jabatan == 'ketua_rt' ||
            jabatan == 'admin_rt' ||
            jabatan == 'bendahara_rt' ||
            jabatan == 'sekretaris_rt') {
          return '/rt';
        }
      } else if (level == 'RW') {
        if (jabatan == 'ketua_rw' ||
            jabatan == 'admin_rw' ||
            jabatan == 'bendahara_rw' ||
            jabatan == 'sekretaris_rw') {
          return '/rw';
        }
      }
    } catch (_) {}
    return null;
  }

  static String? _accountRouteFromAssignment(Object? assignment) {
    if (assignment == null) return null;
    try {
      final level = (assignment as dynamic).level?.toString().toUpperCase() ?? '';
      final jabatan =
          (assignment as dynamic).jabatan?.toString().toLowerCase() ?? '';
      if (level == 'RT') {
        if (jabatan == 'ketua_rt' ||
            jabatan == 'admin_rt' ||
            jabatan == 'bendahara_rt' ||
            jabatan == 'sekretaris_rt') {
          return '/rt/account';
        }
      } else if (level == 'RW') {
        if (jabatan == 'ketua_rw' ||
            jabatan == 'admin_rw' ||
            jabatan == 'bendahara_rw' ||
            jabatan == 'sekretaris_rw') {
          return '/rw/account';
        }
      }
    } catch (_) {}
    return null;
  }

  /// Get route path based on user role (legacy)
  static String getRouteByRole(String? role) {
    switch (role) {
      case 'admin':
        return '/admin';
      case 'ketua_rt':
        return '/rt';
      case 'ketua_rw':
        return '/rw';
      case 'secretary':
        return '/secretary';
      case 'treasurer':
        return '/treasurer';
      case 'security':
        return '/security';
      case 'resident':
      default:
        return '/resident';
    }
  }

  /// Get account route path based on user role (legacy)
  static String getAccountRouteByRole(String? role) {
    switch (role) {
      case 'admin':
        return '/admin/account';
      case 'ketua_rt':
        return '/rt/account';
      case 'ketua_rw':
        return '/rw/account';
      case 'secretary':
        return '/secretary/account';
      case 'treasurer':
        return '/treasurer/account';
      case 'security':
        return '/security/account';
      case 'resident':
      default:
        return '/resident/account';
    }
  }

  /// Resolve effective home route for user: prefer active pengurus assignment, fallback to legacy role.
  static Future<String> resolveRouteForUser(String uid) async {
    try {
      final assignment = await _assignmentService.getActiveAssignmentForUser(uid);
      final fromAssignment = _routeFromAssignment(assignment);
      if (fromAssignment != null) {
        return fromAssignment;
      }
    } catch (e) {
      debugPrint('Error resolving route from assignment: $e');
    }
    final role = await getUserRole(uid);
    return getRouteByRole(role);
  }

  /// Resolve effective account route for user: prefer active pengurus assignment, fallback to legacy role.
  static Future<String> resolveAccountRouteForUser(String uid) async {
    try {
      final assignment = await _assignmentService.getActiveAssignmentForUser(uid);
      final fromAssignment = _accountRouteFromAssignment(assignment);
      if (fromAssignment != null) {
        return fromAssignment;
      }
    } catch (e) {
      debugPrint('Error resolving account route from assignment: $e');
    }
    final role = await getUserRole(uid);
    return getAccountRouteByRole(role);
  }

  /// Navigate to home screen based on user role (assignment-first)
  static Future<void> navigateToRoleBasedHome(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('No user logged in');
      return;
    }

    final route = await resolveRouteForUser(user.uid);

    if (!context.mounted) return;

    context.go(route);
  }

  /// Navigate to account screen based on user role (assignment-first)
  static Future<void> navigateToAccount(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('No user logged in');
      return;
    }

    final route = await resolveAccountRouteForUser(user.uid);

    if (!context.mounted) return;

    context.go(route);
  }
}
