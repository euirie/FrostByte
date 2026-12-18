import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/services/pricing_service.dart';

void main() {
  final service = PricingService();

  group('PricingService (FR02)', () {
    test('TC-FR02-02: credit term of 91 days is rejected', () {
      expect(
        service.validateCreditTerm(91),
        'Credit term cannot exceed 3 months (90 days).',
      );
    });

    test('TC-FR02-03: credit term of 90 days is accepted', () {
      expect(service.validateCreditTerm(90), isNull);
    });

    test('TC-FR02-04: unitPriceSen 0 is rejected', () {
      expect(service.validateUnitPrice(0), isNotNull);
    });

    test('TC-FR02-05: unitPriceSen 1 (RM 0.01) is accepted', () {
      expect(service.validateUnitPrice(1), isNull);
    });

    test('Cash Only (no credit term) is valid', () {
      expect(service.validateCreditTerm(null), isNull);
    });

    test('credit term of 1 day is valid, below 1 day is rejected', () {
      expect(service.validateCreditTerm(1), isNull);
      expect(service.validateCreditTerm(0), isNotNull);
    });

    test('negative unit price is rejected', () {
      expect(service.validateUnitPrice(-1), isNotNull);
    });
  });
}
