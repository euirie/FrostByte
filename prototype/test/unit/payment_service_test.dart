import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/services/payment_service.dart';

Matcher throwsRule(String message) => throwsA(
      isA<RuleException>().having((e) => e.message, 'message', message),
    );

void main() {
  final service = PaymentService();
  final issued = DateTime(2026, 11, 15);

  group('PaymentService (FR05)', () {
    test('TC-FR05-01: total 14000, paid 10000 -> cash 10000, credit 4000, '
        'Partial, due issue + 90 days', () {
      final r = service.allocate(
        totalSen: 14000,
        amountPaidSen: 10000,
        issuedDate: issued,
        cashOnlyShop: false,
      );
      expect(r.cashSen, 10000);
      expect(r.creditSen, 4000);
      expect(r.status, 'Partial');
      expect(r.dueDate, DateTime(2027, 2, 13));
    });

    test('TC-FR05-02: credit shop paid 14000 -> Paid, credit 0', () {
      final r = service.allocate(
        totalSen: 14000,
        amountPaidSen: 14000,
        issuedDate: issued,
        cashOnlyShop: false,
      );
      expect(r.cashSen, 14000);
      expect(r.creditSen, 0);
      expect(r.status, 'Paid');
      expect(r.dueDate, isNull);
    });

    test('TC-FR05-04: paid 14001 on 14000 is rejected', () {
      expect(
        () => service.allocate(
          totalSen: 14000,
          amountPaidSen: 14001,
          issuedDate: issued,
          cashOnlyShop: false,
        ),
        throwsRule('Paid amount cannot exceed invoice total.'),
      );
    });

    test('TC-FR05-05: paid 0 -> credit 14000, Credit', () {
      final r = service.allocate(
        totalSen: 14000,
        amountPaidSen: 0,
        issuedDate: issued,
        cashOnlyShop: false,
      );
      expect(r.cashSen, 0);
      expect(r.creditSen, 14000);
      expect(r.status, 'Credit');
      expect(r.dueDate, DateTime(2027, 2, 13));
    });

    test('TC-FR05-06: Cash Only shop paid exactly 14000 -> Paid', () {
      final r = service.allocate(
        totalSen: 14000,
        amountPaidSen: 14000,
        issuedDate: issued,
        cashOnlyShop: true,
      );
      expect(r.creditSen, 0);
      expect(r.status, 'Paid');
    });

    test('Cash Only shop with a balance is rejected', () {
      expect(
        () => service.allocate(
          totalSen: 14000,
          amountPaidSen: 10000,
          issuedDate: issued,
          cashOnlyShop: true,
        ),
        throwsA(isA<RuleException>()),
      );
    });

    test('negative paid amount is rejected', () {
      expect(
        () => service.allocate(
          totalSen: 14000,
          amountPaidSen: -1,
          issuedDate: issued,
          cashOnlyShop: false,
        ),
        throwsA(isA<RuleException>()),
      );
    });
  });
}
