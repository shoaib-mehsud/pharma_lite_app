import 'package:intl/intl.dart';

/// Formatting helpers for PKR currency and pharmacy dates.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _pkrWhole = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _pkrDecimal = NumberFormat('#,##0.##', 'en_US');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');
  static final DateFormat _fullDate = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');

  /// Formats [amount] as `Rs. 1,250` (or `Rs. 1,250.5` if fractional).
  static String formatPkr(num amount, {bool allowDecimals = false}) {
    final formatter = allowDecimals ? _pkrDecimal : _pkrWhole;
    return 'Rs. ${formatter.format(amount)}';
  }

  /// Formats [date] as `Jan 2027` for batch expiry display.
  static String formatExpiryMonth(DateTime date) => _monthYear.format(date);

  /// Formats [date] as `14 Dec 2026`.
  static String formatDate(DateTime date) => _fullDate.format(date);

  /// Formats [date] as `14 Dec 2026, 09:41 AM`.
  static String formatDateTime(DateTime date) => _dateTime.format(date);
}
