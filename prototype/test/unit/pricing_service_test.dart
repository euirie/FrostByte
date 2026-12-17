import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/services/pricing_service.dart';

void main() {
  final service = PricingService();

  group('PricingService (FR02)', () {
    test('TC-FR02-01: RM 3.50 with a 90-day credit term is valid', () {
      expect(service.validateUnitPrice(350), isNull);
      expect(service.validateCreditTerm(90), isNull);
    });

    test('TC-FR02-02: unit price RM 0.00 is rejected', () {
      expect(service.validateUnitPrice(0), isNotNull);
    });

    test('TC-FR02-03: credit term of 91 days is rejected', () {
      expect(
        service.validateCreditTerm(91),
        'Credit term cannot exceed 3 months (90 days).',
      );
    });

    test('TC-FR02-04: credit term of 90 days is accepted', () {
      expect(service.validateCreditTerm(90), isNull);
    });

    test('Cash Only (no credit term) is valid', () {
      expect(service.validateCreditTerm(null), isNull);
    });

    test('credit term below 1 day is rejected', () {
      expect(service.validateCreditTerm(0), isNotNull);
    });

    test('negative unit price is rejected', () {
      expect(service.validateUnitPrice(-1), isNotNull);
    });
  });
}
