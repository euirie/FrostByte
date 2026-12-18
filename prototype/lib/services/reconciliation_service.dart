import '../core/rule_exception.dart';

/// How a collection was paid.
enum CollectionMethod {
  /// Physical cash held by the driver.
  cash,

  /// Bank transfer paid directly to the company account.
  bankTransfer,
}

/// A payment collected during a trip.
class Collection {
  /// Creates a collection record.
  const Collection({required this.amountSen, required this.method});

  /// Amount collected, in sen.
  final int amountSen;

  /// How the amount was paid.
  final CollectionMethod method;
}

/// End-of-trip cash reconciliation rules.
class ReconciliationService {
  /// Sum of cash collections in sen; bank transfers are excluded.
  int expectedCashSen(List<Collection> collections) => collections
      .where((c) => c.method == CollectionMethod.cash)
      .fold(0, (sum, c) => sum + c.amountSen);

  /// Variance in sen: [actualSen] - [expectedSen].
  int varianceSen(int actualSen, int expectedSen) => actualSen - expectedSen;

  /// "Shortage" when [varianceSen] < 0, "Balanced" at 0, else "Excess".
  String statusFor(int varianceSen) {
    if (varianceSen < 0) return 'Shortage';
    if (varianceSen == 0) return 'Balanced';
    return 'Excess';
  }

  /// Throws [RuleException] if the actual handover [sen] is negative.
  void validateHandover(int sen) {
    if (sen < 0) {
      throw const RuleException('Actual handover cannot be negative');
    }
  }
}
