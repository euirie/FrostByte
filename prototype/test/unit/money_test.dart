import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/money.dart';
import 'package:icetrack/core/rule_exception.dart';

void main() {
  group('MoneyUtil (FR04)', () {
    test('TC-FR04-01: 40 bags x RM 3.50 = RM 140.00', () {
      final total = MoneyUtil.lineTotalSen(40, 350);
      expect(total, 14000);
      expect(MoneyUtil.formatRm(total), 'RM 140.00');
    });

    test('TC-FR04-02: 3 bags x RM 1.15 = RM 3.45 (no float rounding)', () {
      final total = MoneyUtil.lineTotalSen(3, 115);
      expect(total, 345);
      expect(MoneyUtil.formatRm(total), 'RM 3.45');
    });

    test('zero amount formats as RM 0.00', () {
      expect(MoneyUtil.formatRm(0), 'RM 0.00');
    });

    test('negative amount formats as -RM 20.00', () {
      expect(MoneyUtil.formatRm(-2000), '-RM 20.00');
    });

    test('single-digit sen are zero-padded', () {
      expect(MoneyUtil.formatRm(105), 'RM 1.05');
      expect(MoneyUtil.formatRm(-5), '-RM 0.05');
    });
  });

  group('RuleException', () {
    test('toString returns the message', () {
      expect(const RuleException('x').toString(), 'x');
    });
  });
}
