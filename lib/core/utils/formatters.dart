import 'package:intl/intl.dart';

class Fmt {
  static final _m = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static String moeda(double v) => _m.format(v);
  static String data(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
}
