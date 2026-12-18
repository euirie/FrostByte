import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/models/stock_counters.dart';
import 'package:icetrack/repositories/trip_repository.dart';

Matcher throwsRule(String message) => throwsA(
      isA<RuleException>().having((e) => e.message, 'message', message),
    );

void main() {
  final service = TripStockService();

  /// 200 loaded, 120 delivered: 80 bags remaining on the lorry.
  const eightyRemaining = StockCounters(loaded: 200, delivered: 120);

  /// 40 bags remaining on the lorry.
  const fortyRemaining = StockCounters(loaded: 40);

  group('TripStockService movements (FR03)', () {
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

    test('TC-FR03-02: Return In 100 with 80 remaining is rejected', () {
      expect(
        () => service.applyMovement(
          eightyRemaining,
          MovementType.returnIn,
          100,
        ),
        throwsRule('Return quantity cannot exceed remaining lorry stock.'),
      );
    });

    test('TC-FR03-03: Return In 80 with 80 remaining leaves 0 remaining', () {
      final result = service.applyMovement(
        eightyRemaining,
        MovementType.returnIn,
        80,
      );
      expect(result.returned, 80);
      expect(result.remaining, 0);
    });

    test('TC-FR03-04: quantity 0 is rejected with "Enter a valid bag '
        'quantity"', () {
      expect(
        () => service.applyMovement(
          const StockCounters(),
          MovementType.loadOut,
          0,
        ),
        throwsRule('Enter a valid bag quantity'),
      );
    });

    test('TC-FR03-05: quantity -5 is rejected', () {
      expect(
        () => service.applyMovement(
          const StockCounters(),
          MovementType.loadOut,
          -5,
        ),
        throwsRule('Enter a valid bag quantity'),
      );
    });

    test('return of 20 bags reduces remaining stock without mutating input',
        () {
      const start = StockCounters(loaded: 100, delivered: 50);
      final result = service.applyMovement(start, MovementType.returnIn, 20);
      expect(result.returned, 20);
      expect(result.remaining, 30);
      expect(start.remaining, 50, reason: 'input must not be mutated');
    });
  });

  group('TripStockService deliveries (FR04)', () {
    test('TC-FR04-02: delivering 41 with 40 remaining is rejected', () {
      expect(
        () => service.applyDelivery(fortyRemaining, 41),
        throwsRule('Delivered quantity cannot exceed remaining lorry stock.'),
      );
    });

    test('TC-FR04-03: delivering 40 with 40 remaining leaves 0 remaining', () {
      final result = service.applyDelivery(fortyRemaining, 40);
      expect(result.delivered, 40);
      expect(result.remaining, 0);
    });

    test('TC-FR04-06: delivering 0 bags is rejected', () {
      expect(
        () => service.applyDelivery(fortyRemaining, 0),
        throwsRule('Enter a valid bag quantity'),
      );
    });

    test('delivering a negative quantity is rejected', () {
      expect(
        () => service.applyDelivery(fortyRemaining, -5),
        throwsRule('Enter a valid bag quantity'),
      );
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
