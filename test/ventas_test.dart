import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ea2_ventas_piscicola/database/database_helper.dart';
import 'package:ea2_ventas_piscicola/models/producto.dart';
import 'package:ea2_ventas_piscicola/models/venta.dart';

import 'test_database.dart';

void main() {
  late Directory databaseDirectory;
  final database = DatabaseHelper.instance;

  setUpAll(() async {
    databaseDirectory = await configureTestDatabase('ventas');
  });

  tearDownAll(() async {
    await closeTestDatabase(databaseDirectory);
  });

  Future<int> crearProducto({
    required String nombre,
    required double precio,
    required int stock,
    bool activo = true,
  }) {
    return database.insertarProducto(
      Producto(
        nombre: nombre,
        categoria: 'Pescado fresco',
        precio: precio,
        stock: stock,
        unidadMedida: 'Kg',
        activo: activo,
      ),
    );
  }

  Venta crearVenta({
    required int productoId,
    required int cantidad,
    required String fecha,
  }) {
    return Venta(
      productoId: productoId,
      cantidad: cantidad,
      precioUnitario: 999999,
      total: 999999,
      medioPago: 'Efectivo',
      fecha: fecha,
    );
  }

  test(
    'registra el total, precio histórico y descuenta el inventario',
    () async {
      final nombre = 'Venta correcta ${DateTime.now().microsecondsSinceEpoch}';
      final id = await crearProducto(nombre: nombre, precio: 12.5, stock: 5);
      final fecha = DateTime.now().toIso8601String().substring(0, 10);

      await database.registrarVenta(
        crearVenta(productoId: id, cantidad: 2, fecha: fecha),
      );

      final producto = (await database.obtenerProductos(busqueda: nombre))
          .single;
      expect(producto.stock, 3);

      final ventas = (await database.obtenerHistorialVentas())
          .where((venta) => venta['nombre_producto'] == nombre)
          .toList();
      expect(ventas, hasLength(1));
      expect(ventas.single['cantidad'], 2);
      expect(ventas.single['precio_unitario'], 12.5);
      expect(ventas.single['total'], 25.0);
      expect(ventas.single['fecha'], fecha);
      expect(ventas.single['medio_pago'], 'Efectivo');
      expect(await database.totalVendidoEnFecha(fecha), 25.0);
    },
  );

  test(
    'rechaza ventas inválidas, productos inactivos y stock insuficiente',
    () async {
      final sufijo = DateTime.now().microsecondsSinceEpoch;
      final nombreStock = 'Stock insuficiente $sufijo';
      final idStock = await crearProducto(
        nombre: nombreStock,
        precio: 10,
        stock: 2,
      );
      final nombreInactivo = 'Producto inactivo $sufijo';
      final idInactivo = await crearProducto(
        nombre: nombreInactivo,
        precio: 10,
        stock: 4,
        activo: false,
      );
      final nombreAgotado = 'Producto agotado $sufijo';
      final idAgotado = await crearProducto(
        nombre: nombreAgotado,
        precio: 10,
        stock: 0,
      );

      final intentos = [
        crearVenta(productoId: idStock, cantidad: 3, fecha: '2098-01-01'),
        crearVenta(productoId: idStock, cantidad: 0, fecha: '2098-01-02'),
        crearVenta(productoId: idStock, cantidad: -1, fecha: '2098-01-03'),
        crearVenta(productoId: idInactivo, cantidad: 1, fecha: '2098-01-04'),
        crearVenta(productoId: idAgotado, cantidad: 1, fecha: '2098-01-05'),
      ];

      for (final intento in intentos) {
        await expectLater(
          database.registrarVenta(intento),
          throwsA(isA<Exception>()),
        );
      }

      expect(
        (await database.obtenerProductos(busqueda: nombreStock)).single.stock,
        2,
      );
      expect(
        (await database.obtenerProductos(busqueda: nombreInactivo))
            .single
            .activo,
        isFalse,
      );
      expect(
        (await database.obtenerProductos(busqueda: nombreAgotado)).single.stock,
        0,
      );

      final historial = await database.obtenerHistorialVentas();
      expect(
        historial.where(
          (venta) => [
            nombreStock,
            nombreInactivo,
            nombreAgotado,
          ].contains(venta['nombre_producto']),
        ),
        isEmpty,
      );
    },
  );

  test('revierte el descuento si falla la inserción de la venta', () async {
    final nombre = 'Venta revertida ${DateTime.now().microsecondsSinceEpoch}';
    final id = await crearProducto(nombre: nombre, precio: 8, stock: 4);
    final db = await database.database;

    await db.execute('''
      CREATE TEMP TRIGGER fail_venta_insert
      BEFORE INSERT ON ventas
      BEGIN
        SELECT RAISE(ABORT, 'fallo forzado de prueba');
      END
    ''');

    try {
      await expectLater(
        database.registrarVenta(
          crearVenta(productoId: id, cantidad: 2, fecha: '2098-02-01'),
        ),
        throwsA(isA<Exception>()),
      );
    } finally {
      await db.execute('DROP TRIGGER IF EXISTS fail_venta_insert');
    }

    expect((await database.obtenerProductos(busqueda: nombre)).single.stock, 4);
    expect(
      (await database.obtenerHistorialVentas()).where(
        (venta) => venta['nombre_producto'] == nombre,
      ),
      isEmpty,
    );
  });

  test(
    'el historial incluye los datos y ordena fecha e ID descendentes',
    () async {
      final nombre = 'Orden historial ${DateTime.now().microsecondsSinceEpoch}';
      final totalPrevio = await database.obtenerTotalHistorialVentas();
      final id = await crearProducto(nombre: nombre, precio: 3.5, stock: 6);

      await database.registrarVenta(
        crearVenta(productoId: id, cantidad: 1, fecha: '2098-04-04'),
      );
      await database.registrarVenta(
        crearVenta(productoId: id, cantidad: 2, fecha: '2098-04-06'),
      );
      await database.registrarVenta(
        crearVenta(productoId: id, cantidad: 1, fecha: '2098-04-06'),
      );

      final historial = (await database.obtenerHistorialVentas())
          .where((venta) => venta['nombre_producto'] == nombre)
          .toList();
      expect(historial.map((venta) => venta['fecha']).toList(), [
        '2098-04-06',
        '2098-04-06',
        '2098-04-04',
      ]);
      expect(historial[0]['id'] as int, greaterThan(historial[1]['id'] as int));
      expect(historial.first['nombre_producto'], nombre);
      expect(historial.first['cantidad'], 1);
      expect(historial.first['precio_unitario'], 3.5);
      expect(historial.first['total'], 3.5);
      expect(historial.first['medio_pago'], 'Efectivo');
      expect(await database.totalVendidoEnFecha('2098-04-06'), 10.5);
      expect(await database.obtenerTotalHistorialVentas(), totalPrevio + 14.0);
    },
  );
}
