import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ea2_ventas_piscicola/database/database_helper.dart';
import 'package:ea2_ventas_piscicola/models/producto.dart';
import 'package:ea2_ventas_piscicola/models/venta.dart';
import 'package:ea2_ventas_piscicola/providers/producto_provider.dart';

import 'test_database.dart';

void main() {
  late Directory databaseDirectory;

  setUpAll(() async {
    databaseDirectory = await configureTestDatabase('database-helper');
  });

  tearDownAll(() async {
    await closeTestDatabase(databaseDirectory);
  });

  final database = DatabaseHelper.instance;
  final identificador = DateTime.now().microsecondsSinceEpoch;

  test(
    'permite insertar, consultar, actualizar y eliminar productos',
    () async {
      final nombre = 'Producto prueba $identificador';
      final id = await database.insertarProducto(
        Producto(
          nombre: nombre,
          categoria: 'Prueba',
          precio: 10,
          stock: 5,
          unidadMedida: 'kg',
        ),
      );

      final consultados = await database.obtenerProductos(busqueda: nombre);
      expect(consultados, hasLength(1));
      expect(consultados.single.id, id);

      final actualizados = await database.actualizarProducto(
        Producto(
          id: id,
          nombre: nombre,
          categoria: 'Prueba',
          precio: 12,
          stock: 7,
          unidadMedida: 'kg',
          activo: false,
        ),
      );
      expect(actualizados, 1);

      final productoActualizado = (await database.obtenerProductos(
        busqueda: nombre,
      )).single;
      expect(productoActualizado.precio, 12);
      expect(productoActualizado.stock, 7);
      expect(productoActualizado.activo, isFalse);

      expect(await database.eliminarProducto(id), 1);
      expect(await database.obtenerProductos(busqueda: nombre), isEmpty);
    },
  );

  test(
    'registra venta transaccional con precio histórico e inventario',
    () async {
      final nombre = 'Venta prueba $identificador';
      final id = await database.insertarProducto(
        Producto(
          nombre: nombre,
          categoria: 'Prueba',
          precio: 4.5,
          stock: 3,
          unidadMedida: 'kg',
        ),
      );

      await database.registrarVenta(
        Venta(
          productoId: id,
          cantidad: 2,
          precioUnitario: 999,
          total: 1998,
          medioPago: 'Efectivo',
          fecha: '2030-01-01',
        ),
      );

      var producto = (await database.obtenerProductos(busqueda: nombre)).single;
      expect(producto.stock, 1);

      await database.actualizarProducto(
        Producto(
          id: id,
          nombre: nombre,
          categoria: 'Prueba',
          precio: 6.5,
          stock: producto.stock,
          unidadMedida: 'kg',
        ),
      );

      final historial = await database.obtenerHistorialVentas();
      final ventaRegistrada = historial.singleWhere(
        (venta) => venta['nombre_producto'] == nombre,
      );
      expect(ventaRegistrada['precio_unitario'], 4.5);
      expect(ventaRegistrada['total'], 9.0);

      await expectLater(
        database.registrarVenta(
          Venta(
            productoId: id,
            cantidad: 2,
            precioUnitario: 6.5,
            total: 13,
            medioPago: 'Efectivo',
            fecha: '2030-01-02',
          ),
        ),
        throwsA(isA<Exception>()),
      );

      producto = (await database.obtenerProductos(busqueda: nombre)).single;
      expect(producto.stock, 1);
      expect(
        (await database.obtenerHistorialVentas()).where(
          (venta) => venta['nombre_producto'] == nombre,
        ),
        hasLength(1),
      );

      final provider = ProductoProvider();
      expect(await provider.eliminarProducto(id), isFalse);
      expect(await database.obtenerProductos(busqueda: nombre), hasLength(1));
    },
  );
}
