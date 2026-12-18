/// Validation rules for shop pricing and credit terms.
///
/// Each validator returns `null` when the value is valid, otherwise the
/// user-facing error message.
class PricingService {
  /// The longest credit term allowed (3 months).
  static const int maxCreditTermDays = 90;

  /// Validates a shop's credit term in [days].
  ///
  /// `null` means Cash Only and is valid. 1 to 90 days is valid.
  String? validateCreditTerm(int? days) {
    if (days == null) return null;
    if (days > maxCreditTermDays) {
      return 'Credit term cannot exceed 3 months (90 days).';
    }
    if (days < 1) {
      return 'Credit term must be at least 1 day.';
    }
    return null;
  }

  /// Validates a per-bag unit price in sen; it must be greater than zero.
  String? validateUnitPrice(int sen) {
    if (sen <= 0) return 'Unit price must be greater than RM 0.00.';
    return null;
  }
}
