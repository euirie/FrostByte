import '../core/rule_exception.dart';

/// The result of splitting an invoice total into cash and credit.
class PaymentAllocation {
  /// Creates an allocation result.
  const PaymentAllocation({
    required this.cashSen,
    required this.creditSen,
    required this.status,
    required this.dueDate,
  });

  /// Amount paid in cash now, in sen.
  final int cashSen;

  /// Outstanding balance carried as credit, in sen.
  final int creditSen;

  /// "Paid", "Partial" or "Credit".
  final String status;

  /// Date the credit balance falls due, or `null` when fully paid.
  final DateTime? dueDate;
}

/// Payment rules for invoices.
class PaymentService {
  /// Status when the invoice is fully paid.
  static const String paid = 'Paid';

  /// Status when part of the invoice is paid.
  static const String partial = 'Partial';

  /// Status when nothing is paid.
  static const String credit = 'Credit';

  /// Days from the issue date until a credit balance falls due.
  static const int creditDays = 90;

  /// Splits [totalSen] into cash and credit given [amountPaidSen].
  ///
  /// Throws [RuleException] when the paid amount is negative or exceeds
  /// the total, or when a Cash Only shop would be left with a balance.
  PaymentAllocation allocate({
    required int totalSen,
    required int amountPaidSen,
    required DateTime issuedDate,
    required bool cashOnlyShop,
  }) {
    if (amountPaidSen < 0) {
      throw const RuleException('Paid amount cannot be negative.');
    }
    if (amountPaidSen > totalSen) {
      throw const RuleException('Paid amount cannot exceed invoice total.');
    }
    final creditSen = totalSen - amountPaidSen;
    if (cashOnlyShop && creditSen > 0) {
      throw const RuleException(
        'Cash Only shop must pay the full invoice total.',
      );
    }

    final String status;
    if (creditSen == 0) {
      status = paid;
    } else if (amountPaidSen == 0) {
      status = credit;
    } else {
      status = partial;
    }

    return PaymentAllocation(
      cashSen: amountPaidSen,
      creditSen: creditSen,
      status: status,
      dueDate: creditSen == 0
          ? null
          : DateTime(
              issuedDate.year,
              issuedDate.month,
              issuedDate.day + creditDays,
            ),
    );
  }
}
