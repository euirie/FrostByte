/// The kind of stock movement recorded against a lorry trip.
enum MovementType {
  /// Bags loaded onto the lorry from the factory.
  loadOut,

  /// Unsold bags returned from the lorry to the factory.
  returnIn,
}

/// Immutable bag counters for a single lorry trip.
class StockCounters {
  /// Creates counters; all values default to zero.
  const StockCounters({
    this.loaded = 0,
    this.delivered = 0,
    this.returned = 0,
  });

  /// Total bags loaded onto the lorry.
  final int loaded;

  /// Total bags delivered to shops.
  final int delivered;

  /// Total bags returned to the factory.
  final int returned;

  /// Bags still on the lorry: loaded - delivered - returned.
  int get remaining => loaded - delivered - returned;

  /// Returns a copy with the given counters replaced.
  StockCounters copyWith({int? loaded, int? delivered, int? returned}) {
    return StockCounters(
      loaded: loaded ?? this.loaded,
      delivered: delivered ?? this.delivered,
      returned: returned ?? this.returned,
    );
  }

  /// Two counters are equal when all three values match.
  @override
  bool operator ==(Object other) =>
      other is StockCounters &&
      other.loaded == loaded &&
      other.delivered == delivered &&
      other.returned == returned;

  /// Hash consistent with [operator ==].
  @override
  int get hashCode => Object.hash(loaded, delivered, returned);

  /// Debug representation of the counters.
  @override
  String toString() => 'StockCounters(loaded: $loaded, delivered: $delivered, '
      'returned: $returned, remaining: $remaining)';
}
