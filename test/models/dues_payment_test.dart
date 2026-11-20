import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wargaja/modules/community/models/dues_payment.dart';

void main() {
  final createdAt = DateTime(2026, 1, 15, 10, 30);

  DuesPayment buildPayment(PaymentStatus status) => DuesPayment(
    userId: 'user-1',
    userName: 'Budi',
    userPhone: '081234567890',
    rt: '01',
    rw: '05',
    amount: 100000,
    month: 'Januari',
    year: 2026,
    receiptImageUrl: 'receipts/user-1.jpg',
    status: status,
    createdAt: createdAt,
  );

  group('DuesPayment.toFirestore', () {
    test('writes a pending payment without legacy auto-verification keys', () {
      final data = buildPayment(PaymentStatus.pending).toFirestore();

      expect(data['status'], 'pending');
      expect(data['amount'], 100000);
      expect(data['createdAt'], Timestamp.fromDate(createdAt));
      expect(data.containsKey('isAutoVerified'), isFalse);
      expect(data.containsKey('verificationScore'), isFalse);
    });

    test('writes a manually verified payment with verifier metadata only', () {
      final verifiedAt = DateTime(2026, 1, 16, 8, 0);
      final payment = buildPayment(
        PaymentStatus.verified,
      ).copyWith(verifiedAt: verifiedAt, verifiedBy: 'treasurer-1');

      final data = payment.toFirestore();

      expect(data['status'], 'verified');
      expect(data['verifiedAt'], Timestamp.fromDate(verifiedAt));
      expect(data['verifiedBy'], 'treasurer-1');
      expect(data.containsKey('isAutoVerified'), isFalse);
      expect(data.containsKey('verificationScore'), isFalse);
    });
  });

  group('DuesPayment.fromFirestore', () {
    test('parses a pending payment submitted for manual review', () {
      final data = buildPayment(PaymentStatus.pending).toFirestore();

      final payment = DuesPayment.fromFirestore(data, 'payment-1');

      expect(payment.id, 'payment-1');
      expect(payment.status, PaymentStatus.pending);
      expect(payment.createdAt, createdAt);
      expect(payment.isAutoVerified, isFalse);
      expect(payment.verificationScore, isNull);
    });

    test('still parses legacy autoVerified documents as autoVerified', () {
      // Historical documents are not migrated; they must keep deserializing
      // as Paid via the autoVerified status instead of being reset to pending.
      final data = <String, dynamic>{
        'userId': 'legacy-user',
        'userName': 'Legacy User',
        'userPhone': '081111111111',
        'rt': '01',
        'rw': '05',
        'amount': 75000,
        'month': 'Desember',
        'year': 2025,
        'receiptImageUrl': 'receipts/legacy.jpg',
        'status': 'autoVerified',
        'createdAt': Timestamp.fromDate(createdAt),
        'isAutoVerified': true,
        'verificationScore': 0.96,
      };

      final payment = DuesPayment.fromFirestore(data, 'legacy-payment');

      expect(payment.status, PaymentStatus.autoVerified);
      expect(payment.isAutoVerified, isTrue);
      expect(payment.verificationScore, 0.96);
      expect(payment.toFirestore()['status'], 'autoVerified');
    });
  });
}
