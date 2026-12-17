import '../core/rule_exception.dart';

/// Audit-compliance rules for corrections and overrides.
class AuditService {
  /// Minimum non-whitespace characters required in a reason.
  static const int minReasonLength = 10;

  /// Throws [RuleException] unless [reason] has at least 10
  /// non-whitespace characters.
  void validateReason(String reason) {
    final meaningful = reason.replaceAll(RegExp(r'\s'), '').length;
    if (meaningful < minReasonLength) {
      throw const RuleException(
        'A written reason (minimum 10 characters) is required for audit '
        'compliance.',
      );
    }
  }
}
