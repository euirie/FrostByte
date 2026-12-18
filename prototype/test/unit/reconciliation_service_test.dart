import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/money.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/services/reconciliation_service.dart';

void main() {
  final service = ReconciliationService();

  group('ReconciliationService (FR08)', () {
    test('TC-FR08-01: expected 40000, handover 38000 -> variance -2000 '
        '(Shortage)', () {
      final variance = service.varianceSen(38000, 40000);
      expect(variance, -2000);
      expect(MoneyUtil.formatRm(variance), '-RM 20.00');
      expect(service.statusFor(variance), 'Shortage');
    });

    test('TC-FR08-02: handover equal to expected -> variance 0, Balanced', () {
      final variance = service.varianceSen(40000, 40000);
      expect(variance, 0);
      expect(service.statusFor(variance), 'Balanced');
    });

    test('TC-FR08-03: handover of -1 sen is rejected', () {
      expect(
        () => service.validateHandover(-1),
        throwsA(isA<RuleException>().having(
          (e) => e.message,
          'message',
          'Actual handover cannot be negative',
        )),
      );
    });

    test('handover of 0 sen is accepted', () {
      expect(() => service.validateHandover(0), returnsNormally);
    });

    test('handover RM 410 vs expected RM 400 -> +1000, Excess', () {
      final variance = service.varianceSen(41000, 40000);
      expect(variance, 1000);
      expect(MoneyUtil.formatRm(variance), 'RM 10.00');
      expect(service.statusFor(variance), 'Excess');
    });

    test('bank transfers are excluded from expected cash', () {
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
