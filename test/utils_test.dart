import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:ea2_ventas_piscicola/utils/formatos.dart';
import 'package:ea2_ventas_piscicola/utils/validadores.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_CO', null);
  });

  group('validadores', () {
    test('valida nombres obligatorios y de al menos tres caracteres', () {
      expect(validarNombre(null), 'Ingresa el nombre del producto.');
      expect(validarNombre('  '), 'Ingresa el nombre del producto.');
      expect(
        validarNombre('AB'),
        'El nombre debe tener al menos 3 caracteres.',
      );
      expect(validarNombre('Atún'), isNull);
    });

    test('valida precio, stock y cantidad', () {
      expect(validarPrecio('0'), 'Ingresa un precio válido mayor que cero.');
      expect(validarPrecio('12,5'), isNull);
      expect(validarStock('-1'), 'Ingresa una cantidad válida.');
      expect(validarStock('0'), isNull);
      expect(validarCantidad('0'), 'Ingresa una cantidad mayor que cero.');
      expect(
        validarCantidad('3', stockDisponible: 2),
        'No hay suficientes existencias.',
      );
      expect(validarCantidad('2', stockDisponible: 2), isNull);
    });
  });

  group('formatos', () {
    test('formatea pesos y fecha ISO', () {
      expect(formatoPesos(1500), contains('1.500'));
      expect(fechaHoy(fecha: DateTime(2026, 3, 5)), '2026-03-05');
      expect(formatoFecha('2026-03-05'), '05/03/2026');
      expect(formatoFecha('fecha inválida'), 'fecha inválida');
    });
  });
}
