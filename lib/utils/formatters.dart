import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 0,
  );

  static final NumberFormat _compactCurrency =
      NumberFormat.compactSimpleCurrency(name: 'USD');

  static final DateFormat _shortDate = DateFormat('dd MMM');
  static final DateFormat _longDate = DateFormat('EEE, dd MMM');
  static final DateFormat _transactionDate = DateFormat('dd MMM, h:mm a');

  static String currency(num value) => _currency.format(value);

  static String compactCurrency(num value) => _compactCurrency.format(value);

  static String signedCurrency(num value) {
    final prefix = value >= 0 ? '+' : '-';
    return '$prefix${currency(value.abs())}';
  }

  static String shortDate(DateTime value) => _shortDate.format(value);

  static String longDate(DateTime value) => _longDate.format(value);

  static String transactionDate(DateTime value) => _transactionDate.format(value);

  static String percentage(num value) => '${(value * 100).round()}%';
}

