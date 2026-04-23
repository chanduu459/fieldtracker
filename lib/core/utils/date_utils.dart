import 'package:intl/intl.dart';

String formatDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);
String formatDateTime(DateTime date) => DateFormat('dd MMM yyyy, hh:mm a').format(date);
String ymd(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
