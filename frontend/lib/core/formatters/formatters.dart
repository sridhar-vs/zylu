import 'package:intl/intl.dart';

final NumberFormat _currency = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String formatCurrency(num value) => _currency.format(value);

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatIsoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
