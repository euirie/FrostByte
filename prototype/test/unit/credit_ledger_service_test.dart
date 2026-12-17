import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/services/credit_ledger_service.dart';

void main() {
  final service = CreditLedgerService();
  final due = DateTime(2027, 2, 13);

  group('CreditLedgerService (FR09)', () {
    test('TC-FR09-01: 1 Jan 2027 with due 13 Feb 2027 is Active', () {
      expect(service.flagFor(DateTime(2027, 1, 1), due, 10000), 'Active');
    });

    test('TC-FR09-02: 14 Feb 2027 with due 13 Feb 2027 is Overdue', () {
      expect(service.flagFor(DateTime(2027, 2, 14), due, 10000), 'Overdue');
    });

    test('TC-FR09-03: 6 Feb 2027 (7 days before due) is Due Soon', () {
      expect(service.flagFor(DateTime(2027, 2, 6), due, 10000), 'Due Soon');
      expect(service.flagFor(DateTime(2027, 2, 5), due, 10000), 'Active');
      expect(
        service.flagFor(DateTime(2027, 2, 13, 23, 59), due, 10000),
        'Due Soon',
        reason: 'the due date itself is not overdue; time of day is ignored',
      );
    });

    test('TC-FR09-04: sortReceivables returns unpaid only, earliest due first',
        () {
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

    test('zero credit is Paid even after the due date', () {
      expect(service.flagFor(DateTime(2027, 3, 1), due, 0), 'Paid');
    });
  });
}
