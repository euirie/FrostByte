/// Thrown when an IceTrack business rule is violated.
///
/// The [message] is user-facing and matches the wording in the SDS exactly.
class RuleException implements Exception {
  /// Creates a rule violation carrying the user-facing [message].
  const RuleException(this.message);

  /// The user-facing explanation of the violated rule.
  final String message;

  /// Returns the user-facing [message].
  @override
  String toString() => message;
}
