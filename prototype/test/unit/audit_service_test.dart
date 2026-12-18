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
    test('TC-FR10-01: "Typos fixed" (10 non-whitespace) is accepted', () {
      expect(() => service.validateReason('Typos fixed'), returnsNormally);
    });

    test('TC-FR10-02: "Typo fixed" (9 non-whitespace) is rejected', () {
      expect(() => service.validateReason('Typo fixed'), throwsAuditRule);
    });

    test('TC-FR10-03: empty reason is rejected', () {
      expect(() => service.validateReason(''), throwsAuditRule);
    });

    test('TC-FR10-04: ten spaces are rejected', () {
      expect(() => service.validateReason('          '), throwsAuditRule);
    });

    test('tabs and newlines do not count toward the minimum', () {
      expect(() => service.validateReason('\t123456789\n'), throwsAuditRule);
    });
  });
}
