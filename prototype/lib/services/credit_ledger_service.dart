/// An outstanding credit balance owed by a shop.
class Receivable {
  /// Creates a receivable.
  const Receivable({
    required this.invoiceId,
    required this.dueDate,
    required this.creditSen,
  });

  /// The invoice this balance belongs to.
  final String invoiceId;

  /// Date the balance falls due.
  final DateTime dueDate;

  /// Outstanding balance in sen.
  final int creditSen;
}

/// Rules for the credit ledger: due-date flags and receivable ordering.
class CreditLedgerService {
  /// Days before the due date at which a balance is flagged "Due Soon".
  static const int dueSoonDays = 7;

  /// Returns "Paid", "Overdue", "Due Soon" or "Active" for a balance.
  ///
  /// Only the calendar dates of [today] and [dueDate] are compared.
  String flagFor(DateTime today, DateTime dueDate, int creditSen) {
    if (creditSen <= 0) return 'Paid';
    final daysLeft = _dateOnly(dueDate).difference(_dateOnly(today)).inDays;
    if (daysLeft < 0) return 'Overdue';
    if (daysLeft <= dueSoonDays) return 'Due Soon';
    return 'Active';
  }

  /// Returns only unpaid receivables, earliest due date first.
  List<Receivable> sortReceivables(List<Receivable> receivables) {
    final unpaid = receivables.where((r) => r.creditSen > 0).toList();
    // List.sort is not guaranteed stable, so break ties by original order.
    final order = {for (var i = 0; i < unpaid.length; i++) unpaid[i]: i};
    unpaid.sort((a, b) {
      final byDate = _dateOnly(a.dueDate).compareTo(_dateOnly(b.dueDate));
      return byDate != 0 ? byDate : order[a]!.compareTo(order[b]!);
    });
    return unpaid;
  }

  /// UTC midnight avoids daylight-saving shifts in day differences.
  static DateTime _dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}
