import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ea2_ventas_piscicola/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('la aplicación muestra la pantalla de inicio', (
    tester,
  ) async {
    await initializeDateFormatting('es_CO', null);
    await tester.pumpWidget(const MyApp());

    expect(find.text('Ventas – Piscícola'), findsOneWidget);
    expect(find.text('Resumen del negocio'), findsOneWidget);
  });
}
