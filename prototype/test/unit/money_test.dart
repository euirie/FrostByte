import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/money.dart';
import 'package:icetrack/core/rule_exception.dart';

void main() {
  group('MoneyUtil (FR04)', () {
    test('TC-FR04-01: 40 x 350 sen = 14000 sen ("RM 140.00")', () {
      final total = MoneyUtil.lineTotalSen(40, 350);
      expect(total, 14000);
      expect(MoneyUtil.formatRm(total), 'RM 140.00');
    });

    test('TC-FR04-05: 3 x 333 sen = 999 sen ("RM 9.99")', () {
      final total = MoneyUtil.lineTotalSen(3, 333);
      expect(total, 999);
      expect(MoneyUtil.formatRm(total), 'RM 9.99');
    });

    test('3 x 115 sen = 345 sen ("RM 3.45") with no float rounding', () {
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
