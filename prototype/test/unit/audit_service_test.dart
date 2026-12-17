import 'package:flutter_test/flutter_test.dart';
import 'package:icetrack/core/rule_exception.dart';
import 'package:icetrack/services/audit_service.dart';

void main() {
  final service = AuditService();
  const message =
      'A written reason (minimum 10 characters) is required for audit '
      'compliance.';
  final throwsAuditRule = throwsA(
    isA<RuleException>().having((e) => e.message, 'message', message),
  );

  group('AuditService (FR10)', () {
    test('TC-FR10-02: empty reason is rejected', () {
      expect(() => service.validateReason(''), throwsAuditRule);
    });

    test('TC-FR10-03: 9-character reason rejected, 10 accepted', () {
      expect(() => service.validateReason('123456789'), throwsAuditRule);
      expect(() => service.validateReason('1234567890'), returnsNormally);
    });

    test('whitespace does not count toward the minimum', () {
      expect(
        () => service.validateReason('  1234 5678 9  \n'),
        throwsAuditRule,
      );
      expect(() => service.validateReason(' 12345 67890 '), returnsNormally);
    });
  });
}
