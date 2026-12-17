import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/money.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/services/reconciliation_service.dart';

void main() {
  final service = ReconciliationService();

  group('ReconciliationService (FR08)', () {
    test('TC-FR08-01: handover RM 380 vs expected RM 400 is -RM 20.00, '
        'Shortage', () {
      final variance = service.varianceSen(38000, 40000);
      expect(variance, -2000);
      expect(MoneyUtil.formatRm(variance), '-RM 20.00');
      expect(service.statusFor(variance), 'Shortage');
    });

    test('TC-FR08-02: handover equal to expected is Balanced', () {
      final variance = service.varianceSen(40000, 40000);
      expect(variance, 0);
      expect(service.statusFor(variance), 'Balanced');
    });

    test('TC-FR08-03: handover RM 410 vs expected RM 400 is +RM 10.00, '
        'Excess', () {
      final variance = service.varianceSen(41000, 40000);
      expect(variance, 1000);
      expect(MoneyUtil.formatRm(variance), 'RM 10.00');
      expect(service.statusFor(variance), 'Excess');
    });

    test('TC-FR08-04: negative actual handover is rejected', () {
      expect(
        () => service.validateHandover(-1),
        throwsA(isA<RuleException>().having(
          (e) => e.message,
          'message',
          'Actual handover cannot be negative',
        )),
      );
      expect(() => service.validateHandover(0), returnsNormally);
    });

    test('TC-FR08-05: bank transfers are excluded from expected cash', () {
      const collections = [
        Collection(amountSen: 30000, method: CollectionMethod.cash),
        Collection(amountSen: 10000, method: CollectionMethod.cash),
        Collection(amountSen: 5000, method: CollectionMethod.bankTransfer),
      ];
      expect(service.expectedCashSen(collections), 40000);
    });

    test('no collections means RM 0 expected', () {
      expect(service.expectedCashSen(const []), 0);
    });
  });
}
