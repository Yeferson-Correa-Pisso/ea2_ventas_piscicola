import 'package:intl/intl.dart';

String formatoPesos(double valor) {
  return NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  ).format(valor);
}

String fechaHoy({DateTime? fecha}) {
  final ahora = fecha ?? DateTime.now();
  final mes = ahora.month.toString().padLeft(2, '0');
  final dia = ahora.day.toString().padLeft(2, '0');

  return '${ahora.year}-$mes-$dia';
}

String formatoFecha(String fecha) {
  try {
    final fechaConvertida = DateFormat('yyyy-MM-dd').parseStrict(fecha);
    return DateFormat('dd/MM/yyyy').format(fechaConvertida);
  } on FormatException {
    return fecha;
  }
}

String formatoFechaLarga(DateTime fecha) {
  return DateFormat('EEEE, d \'de\' MMMM \'de\' y', 'es_CO').format(fecha);
}
