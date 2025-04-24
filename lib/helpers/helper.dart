import 'package:intl/intl.dart';

class Helper {
  String dateConvert(date) {
    final DateFormat formatter = DateFormat('dd MMM yyyy', 'id_ID');
    final String formatted = formatter.format(date);

    return formatted;
  }

  String numberFormat(value) {
    final format = NumberFormat.currency(
      locale: "id_ID",
      symbol: "",
      decimalDigits: 0,
    );
    return format.format(value);
  }

  String currencyFormat(value) {
    final format = NumberFormat.currency(
      locale: "id_ID",
      symbol: "Rp ",
      decimalDigits: 2,
    );
    return format.format(value);
  }
}
