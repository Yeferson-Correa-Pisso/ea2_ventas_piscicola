import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ea2_ventas_piscicola/database/database_helper.dart';
import 'package:ea2_ventas_piscicola/models/producto.dart';
import 'package:ea2_ventas_piscicola/models/venta.dart';
import 'package:ea2_ventas_piscicola/providers/producto_provider.dart';
import 'package:ea2_ventas_piscicola/providers/venta_provider.dart';

import 'test_database.dart';

void main() {
  late Directory databaseDirectory;
  final database = DatabaseHelper.instance;

  setUpAll(() async {
    databaseDirectory = await configureTestDatabase('inicio');
  });

  tearDownAll(() async {
    await closeTestDatabase(databaseDirectory);
  });

  test(
    'los indicadores permanecen en cero cuando SQLite no tiene registros',
    () async {
      final productoProvider = ProductoProvider();
      final ventaProvider = VentaProvider();

      await productoProvider.cargarProductos();
      await ventaProvider.cargarHistorial();
      await ventaProvider.cargarTotalVendidoHoy();

      expect(productoProvider.resumenProductos, {
        'total': 0,
        'activos': 0,
        'disponibles': 0,
        'stock_bajo': 0,
        'agotados': 0,
      });
      expect(ventaProvider.historialVentas, isEmpty);
      expect(ventaProvider.cantidadVentasHoy, 0);
      expect(ventaProvider.totalVendidoHoy, 0);
    },
  );

  test(
    'actualiza el resumen al vender, cambiar el stock y el estado del producto',
    () async {
      final sufijo = DateTime.now().microsecondsSinceEpoch;
      final nombreDisponible = 'Disponible $sufijo';
      final nombreStockBajo = 'Stock bajo $sufijo';

      final idDisponible = await database.insertarProducto(
        Producto(
          nombre: nombreDisponible,
          categoria: 'Pescado fresco',
          precio: 5000,
          stock: 7,
          unidadMedida: 'Kg',
        ),
      );
      final idStockBajo = await database.insertarProducto(
        Producto(
          nombre: nombreStockBajo,
          categoria: 'Filetes',
          precio: 4000,
          stock: 3,
          unidadMedida: 'Kg',
        ),
      );
      await database.insertarProducto(
        Producto(
          nombre: 'Agotado $sufijo',
          categoria: 'Procesados',
          precio: 3000,
          stock: 0,
          unidadMedida: 'Unidad',
        ),
      );
      await database.insertarProducto(
        Producto(
          nombre: 'Inactivo $sufijo',
          categoria: 'Pescado fresco',
          precio: 2000,
          stock: 12,
          unidadMedida: 'Kg',
          activo: false,
        ),
      );

      final productoProvider = ProductoProvider();
      final ventaProvider = VentaProvider();

      await productoProvider.cargarProductos();
      await ventaProvider.cargarTotalVendidoHoy();
      expect(productoProvider.resumenProductos, {
        'total': 4,
        'activos': 3,
        'disponibles': 2,
        'stock_bajo': 1,
        'agotados': 1,
      });
      expect(ventaProvider.cantidadVentasHoy, 0);
      expect(ventaProvider.totalVendidoHoy, 0);

      final ahora = DateTime.now();
      final fecha =
          '${ahora.year.toString().padLeft(4, '0')}-'
          '${ahora.month.toString().padLeft(2, '0')}-'
          '${ahora.day.toString().padLeft(2, '0')}';

      await ventaProvider.registrarVenta(
        Venta(
          productoId: idDisponible,
          cantidad: 2,
          precioUnitario: 999,
          total: 1,
          medioPago: 'Efectivo',
          fecha: fecha,
        ),
      );
      await productoProvider.cargarProductos();

      expect(ventaProvider.cantidadVentasHoy, 1);
      expect(ventaProvider.totalVendidoHoy, 10000);
      expect(productoProvider.resumenProductos, {
        'total': 4,
        'activos': 3,
        'disponibles': 1,
        'stock_bajo': 2,
        'agotados': 1,
      });

      await productoProvider.actualizarProducto(
        Producto(
          id: idStockBajo,
          nombre: nombreStockBajo,
          categoria: 'Filetes',
          precio: 4000,
          stock: 0,
          unidadMedida: 'Kg',
        ),
      );
      expect(productoProvider.resumenProductos, {
        'total': 4,
        'activos': 3,
        'disponibles': 1,
        'stock_bajo': 1,
        'agotados': 2,
      });

      await productoProvider.actualizarProducto(
        Producto(
          id: idStockBajo,
          nombre: nombreStockBajo,
          categoria: 'Filetes',
          precio: 4000,
          stock: 0,
          unidadMedida: 'Kg',
          activo: false,
        ),
      );
      expect(productoProvider.resumenProductos, {
        'total': 4,
        'activos': 2,
        'disponibles': 1,
        'stock_bajo': 1,
        'agotados': 2,
      });

      await productoProvider.actualizarProducto(
        Producto(
          id: idStockBajo,
          nombre: nombreStockBajo,
          categoria: 'Filetes',
          precio: 4000,
          stock: 0,
          unidadMedida: 'Kg',
          activo: true,
        ),
      );
      expect(productoProvider.resumenProductos, {
        'total': 4,
        'activos': 3,
        'disponibles': 1,
        'stock_bajo': 1,
        'agotados': 2,
      });
    },
  );
}
