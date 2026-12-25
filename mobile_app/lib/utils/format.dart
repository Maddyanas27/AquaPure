import 'package:intl/intl.dart';

final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
final _date = DateFormat('d MMM yyyy');
final _dateTime = DateFormat('d MMM yyyy, h:mm a');

String rupees(int amount) => _inr.format(amount);
String formatDate(DateTime? d) => d == null ? '—' : _date.format(d);
String formatDateTime(DateTime? d) => d == null ? 'Just now' : _dateTime.format(d);

String titleCase(String s) => s
    .split('_')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
