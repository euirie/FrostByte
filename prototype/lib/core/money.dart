/// Money helpers. All amounts are integer sen (1 RM = 100 sen) to avoid
/// floating-point rounding errors.
class MoneyUtil {
  MoneyUtil._();

  /// Returns the line total in sen for [bags] at [unitPriceSen] per bag.
  ///
  /// Example: 40 bags x 350 sen = 14000 sen (RM 140.00).
  static int lineTotalSen(int bags, int unitPriceSen) => bags * unitPriceSen;

  /// Formats [sen] as Malaysian Ringgit with two decimals.
  ///
  /// 14000 -> "RM 140.00", -2000 -> "-RM 20.00", 0 -> "RM 0.00".
  static String formatRm(int sen) {
    final sign = sen < 0 ? '-' : '';
    final abs = sen.abs();
    final ringgit = abs ~/ 100;
    final cents = (abs % 100).toString().padLeft(2, '0');
    return '${sign}RM $ringgit.$cents';
  }
}
