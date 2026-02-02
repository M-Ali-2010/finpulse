import 'package:intl/intl.dart';

class FormatUtils {
  // 🇺🇸 USD ONLY
  static final NumberFormat _usdFormat = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static final NumberFormat _compactUsdFormat = NumberFormat.compactCurrency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 1,
  );

  static final DateFormat _fullDateFormat = DateFormat('d MMMM yyyy', 'en_US');
  static final DateFormat _shortDateFormat = DateFormat('d MMM yyyy', 'en_US');
  static final DateFormat _dayOfWeekFormat = DateFormat('EEEE', 'en_US');

  // ================= 💵 MONEY =================

  static String formatCurrency(double amount) {
    return _usdFormat.format(amount);
  }

  static String formatUSD(double amount) {
    return _usdFormat.format(amount);
  }

  static String formatCompactCurrency(double amount) {
    return _compactUsdFormat.format(amount);
  }

  static String formatSignedCurrency(double amount) {
    return amount >= 0
        ? '+${_usdFormat.format(amount)}'
        : _usdFormat.format(amount);
  }

  // ================= 📅 DATES =================

  static String formatSmartDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    final diffDays = dateOnly.difference(today).inDays;

    if (dateOnly == today) return 'Today';
    if (dateOnly == yesterday) return 'Yesterday';
    if (dateOnly == tomorrow) return 'Tomorrow';
    if (diffDays > 0 && diffDays < 7) return 'In $diffDays days';
    if (diffDays < 0 && diffDays > -7) return '${-diffDays} days ago';
    if (now.difference(date).inDays < 30) return _shortDateFormat.format(date);
    return _fullDateFormat.format(date);
  }

  static String formatDate(DateTime date) => _shortDateFormat.format(date);
  static String formatFullDate(DateTime date) => _fullDateFormat.format(date);
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);
  static String formatDayOfWeek(DateTime date) => _dayOfWeekFormat.format(date);

  // ================= 📊 PERCENT =================

  static String formatPercentage(double value, {int digits = 1}) {
    final fmt = NumberFormat.percentPattern('en_US');
    fmt.maximumFractionDigits = digits;
    fmt.minimumFractionDigits = digits;
    return fmt.format(value / 100);
  }

  // ================= 🔢 COMPACT NUMBERS =================

  static String formatCompactNumber(double value) {
    if (value >= 1000000000) return '${(value / 1000000000).toStringAsFixed(1)}B';
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}