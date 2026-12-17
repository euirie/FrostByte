import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/models/stock_counters.dart';
import 'package:icetrack/repositories/trip_repository.dart';

Matcher throwsRule(String message) => throwsA(
      isA<RuleException>().having((e) => e.message, 'message', message),
    );

void main() {
  final service = TripStockService();

  group('TripStockService (FR03)', () {
    test('TC-FR03-01: Load Out 200 on an empty trip gives 200 loaded, '
        '200 remaining', () {
      final result = service.applyMovement(
        const StockCounters(),
        MovementType.loadOut,
        200,
      );
      expect(result.loaded, 200);
      expect(result.remaining, 200);
    });

    test('TC-FR03-02: quantity 0 is rejected', () {
      expect(
        () => service.applyMovement(
          const StockCounters(),
          MovementType.loadOut,
          0,
        ),
        throwsRule('Enter a valid bag quantity'),
      );
    });

    test('TC-FR03-03: return more than remaining is rejected', () {
      const start = StockCounters(loaded: 100, delivered: 90);
      expect(
        () => service.applyMovement(start, MovementType.returnIn, 11),
        throwsRule('Return quantity cannot exceed remaining lorry stock.'),
      );
    });

    test('TC-FR03-04: returning exactly the remaining 80 is allowed and '
        'leaves 0', () {
      final result = service.applyMovement(
        const StockCounters(loaded: 200, delivered: 120),
        MovementType.returnIn,
        80,
      );
      expect(result.returned, 80);
      expect(result.remaining, 0);
    });

    test('return of 20 bags reduces remaining stock', () {
      const start = StockCounters(loaded: 100, delivered: 50);
      final result = service.applyMovement(start, MovementType.returnIn, 20);
      expect(result.returned, 20);
      expect(result.remaining, 30);
      expect(start.remaining, 50, reason: 'input must not be mutated');
    });

    test('negative quantity is rejected for movements and deliveries', () {
      expect(
        () => service.applyMovement(
          const StockCounters(),
          MovementType.loadOut,
          -5,
        ),
        throwsRule('Enter a valid bag quantity'),
      );
      for (final bags in [0, -5]) {
        expect(
          () => service.applyDelivery(const StockCounters(loaded: 10), bags),
          throwsRule('Enter a valid bag quantity'),
        );
      }
    });
  });

  group('TripStockService deliveries (FR04)', () {
    test('TC-FR04-03: delivering more than remaining stock is rejected', () {
      expect(
        () => service.applyDelivery(const StockCounters(loaded: 10), 11),
        throwsRule('Delivered quantity cannot exceed remaining lorry stock.'),
      );
    });

    test('TC-FR04-05: delivering 40 of 200 leaves 160 remaining', () {
      final result = service.applyDelivery(const StockCounters(loaded: 200), 40);
      expect(result.delivered, 40);
      expect(result.remaining, 160);
    });
  });

  group('StockCounters', () {
    test('value equality, hashCode and toString', () {
      const a = StockCounters(loaded: 5, delivered: 2, returned: 1);
      const b = StockCounters(loaded: 5, delivered: 2, returned: 1);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.toString(), contains('remaining: 2'));
    });
  });
}
