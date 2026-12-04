import 'package:cloud_firestore/cloud_firestore.dart';

/// Read helpers for the canonical `users` collection.
///
/// Admin screens must never invent user records: every name, NIK, email,
/// address and status shown there is read from this collection.
class UserDirectory {
  static const String collection = 'users';

  static String text(dynamic value, [String fallback = '-']) {
    if (value == null) return fallback;
    final result = value.toString().trim();
    return result.isEmpty ? fallback : result;
  }

  static String displayName(Map<String, dynamic> data, String docId) {
    final name = text(data['name'], '');
    if (name.isNotEmpty) return name;
    final display = text(data['displayName'], '');
    if (display.isNotEmpty) return display;
    final email = text(data['email'], '');
    return email.isNotEmpty ? email : docId;
  }

  static String initials(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      final single = parts.first;
      return single.substring(0, single.length >= 2 ? 2 : 1).toUpperCase();
    }
    final first = parts[0].isNotEmpty ? parts[0][0] : '';
    final second = parts[1].isNotEmpty ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  static String address(Map<String, dynamic> data) {
    final parts = <String>[];
    final street = text(data['address'], '');
    if (street.isNotEmpty) parts.add(street);

    final rt = text(data['rt'], '');
    final rw = text(data['rw'], '');
    if (rt.isNotEmpty || rw.isNotEmpty) {
      parts.add('RT ${rt.isEmpty ? '-' : rt} / RW ${rw.isEmpty ? '-' : rw}');
    }
    return parts.isEmpty ? '-' : parts.join(' • ');
  }

  static String contact(Map<String, dynamic> data) {
    final phone = text(data['phone'], '');
    if (phone.isNotEmpty) return phone;
    return text(data['email'], '');
  }

  static DateTime? dateOf(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  static String formatDate(dynamic value) {
    final date = dateOf(value);
    if (date == null) return '-';
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String role(Map<String, dynamic> data) =>
      text(data['role'], 'resident');

  static bool isResident(Map<String, dynamic> data) => role(data) == 'resident';

  /// A new registration lands here: onboarding writes `accountStatus: pending`.
  static bool isPendingAccount(Map<String, dynamic> data) =>
      isResident(data) && text(data['accountStatus'], '') == 'pending';

  /// Approved (or legacy, field absent) residents that still need data review.
  static bool needsVerification(Map<String, dynamic> data) {
    if (!isResident(data)) return false;
    final account = text(data['accountStatus'], '');
    if (account == 'pending' || account == 'rejected') return false;
    final verification = text(data['verificationStatus'], '');
    return verification.isEmpty || verification == 'pending';
  }

  static String accountStatusLabel(Map<String, dynamic> data) {
    switch (text(data['accountStatus'], '')) {
      case 'pending':
        return 'Menunggu';
      case 'rejected':
        return 'Nonaktif';
      default:
        return 'Aktif';
    }
  }

  static bool isAccountActive(Map<String, dynamic> data) =>
      text(data['accountStatus'], '') != 'rejected';

  static String photoUrl(Map<String, dynamic> data) {
    final candidates = <dynamic>[
      data['photoUrl'],
      data['photoURL'],
      data['avatarUrl'],
      data['ktpUrl'],
    ];
    for (final candidate in candidates) {
      final value = text(candidate, '');
      if (value.isNotEmpty) return value;
    }
    return '';
  }
}
