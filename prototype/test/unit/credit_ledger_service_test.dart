import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/services/credit_ledger_service.dart';

void main() {
  final service = CreditLedgerService();
  final due = DateTime(2027, 2, 13);
  const rm100 = 10000;

  group('CreditLedgerService (FR09)', () {
    test('TC-FR09-01: due 13 Feb 2027 viewed 1 Feb 2027 with RM 100 owed '
        'is Active', () {
      expect(service.flagFor(DateTime(2027, 2, 1), due, rm100), 'Active');
    });

    test('TC-FR09-02: due 13 Feb 2027 viewed 14 Feb 2027 is Overdue', () {
      expect(service.flagFor(DateTime(2027, 2, 14), due, rm100), 'Overdue');
    });

    test('TC-FR09-03: due 13 Feb 2027 viewed 6 Feb 2027 (due = today + 7) '
        'is Due Soon', () {
      expect(service.flagFor(DateTime(2027, 2, 6), due, rm100), 'Due Soon');
    });

    test('8 days before due is Active', () {
      expect(service.flagFor(DateTime(2027, 2, 5), due, rm100), 'Active');
    });

    test('on the due date itself is Due Soon; time of day is ignored', () {
      expect(
        service.flagFor(DateTime(2027, 2, 13, 23, 59), due, rm100),
        'Due Soon',
      );
    });

    test('zero credit is Paid even after the due date', () {
      expect(service.flagFor(DateTime(2027, 3, 1), due, 0), 'Paid');
    });

    test('sortReceivables returns unpaid only, earliest due first', () {
      final list = [
        Receivable(invoiceId: 'C', dueDate: DateTime(2027, 3, 1), creditSen: 1),
        Receivable(invoiceId: 'P', dueDate: DateTime(2027, 1, 1), creditSen: 0),
        Receivable(invoiceId: 'A', dueDate: DateTime(2027, 2, 1), creditSen: 5),
        Receivable(invoiceId: 'B', dueDate: DateTime(2027, 2, 1), creditSen: 9),
      ];
      final sorted = service.sortReceivables(list);
      expect(sorted.map((r) => r.invoiceId), ['A', 'B', 'C']);
      expect(list.length, 4, reason: 'input list must not be modified');
    });
  });
}
