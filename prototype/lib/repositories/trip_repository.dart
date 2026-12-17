import '../core/rule_exception.dart';
import '../models/stock_counters.dart';

/// Pure stock rules for a lorry trip. Every method returns new counters and
/// never mutates its input.
class TripStockService {
  /// Applies a load-out or return movement of [bags] to [counters].
  ///
  /// Throws [RuleException] if [bags] is not positive, or if a return
  /// exceeds the remaining lorry stock.
  StockCounters applyMovement(
    StockCounters counters,
    MovementType type,
    int bags,
  ) {
    _requirePositive(bags);
    switch (type) {
      case MovementType.loadOut:
        return counters.copyWith(loaded: counters.loaded + bags);
      case MovementType.returnIn:
        if (bags > counters.remaining) {
          throw const RuleException(
            'Return quantity cannot exceed remaining lorry stock.',
          );
        }
        return counters.copyWith(returned: counters.returned + bags);
    }
  }

  /// Records [bags] delivered to a shop.
  ///
  /// Throws [RuleException] if [bags] is not positive or exceeds the
  /// remaining lorry stock.
  StockCounters applyDelivery(StockCounters counters, int bags) {
    _requirePositive(bags);
    if (bags > counters.remaining) {
      throw const RuleException(
        'Delivered quantity cannot exceed remaining lorry stock.',
      );
    }
    return counters.copyWith(delivered: counters.delivered + bags);
  }

  void _requirePositive(int bags) {
    if (bags <= 0) throw const RuleException('Enter a valid bag quantity');
  }
}
