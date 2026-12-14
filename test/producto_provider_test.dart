import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ea2_ventas_piscicola/models/producto.dart';
import 'package:ea2_ventas_piscicola/providers/producto_provider.dart';
import 'package:ea2_ventas_piscicola/screens/producto_form_page.dart';
import 'package:ea2_ventas_piscicola/widgets/etiqueta_stock.dart';

import 'test_database.dart';

void main() {
  late Directory databaseDirectory;

  setUpAll(() async {
    databaseDirectory = await configureTestDatabase('producto-provider');
  });

  tearDownAll(() async {
    await closeTestDatabase(databaseDirectory);
  });

  test(
    'el proveedor conserva cambios y estado al volver a cargar SQLite',
    () async {
      final provider = ProductoProvider();
      final nombre =
          'Producto proveedor ${DateTime.now().microsecondsSinceEpoch}';

      await provider.agregarProducto(
        Producto(
          nombre: nombre,
          categoria: 'Pescado fresco',
          precio: 12000,
          stock: 8,
          unidadMedida: 'Kg',
        ),
      );

      var producto = provider.productos.singleWhere(
        (item) => item.nombre == nombre,
      );
      expect(producto.id, isNotNull);
      expect(producto.activo, isTrue);

      await provider.actualizarProducto(
        Producto(
          id: producto.id,
          nombre: nombre,
          categoria: 'Filetes',
          precio: 15000,
          stock: 4,
          unidadMedida: 'Paquete',
          activo: false,
        ),
      );

      final proveedorReiniciado = ProductoProvider();
      await proveedorReiniciado.cargarProductos();
      producto = proveedorReiniciado.productos.singleWhere(
        (item) => item.nombre == nombre,
      );
      expect(producto.categoria, 'Filetes');
      expect(producto.precio, 15000);
      expect(producto.stock, 4);
      expect(producto.unidadMedida, 'Paquete');
      expect(producto.activo, isFalse);

      await proveedorReiniciado.actualizarProducto(
        Producto(
          id: producto.id,
          nombre: producto.nombre,
          categoria: producto.categoria,
          precio: producto.precio,
          stock: producto.stock,
          unidadMedida: producto.unidadMedida,
          activo: true,
        ),
      );

      expect(
        proveedorReiniciado.productos
            .singleWhere((item) => item.nombre == nombre)
            .activo,
        isTrue,
      );
      expect(await proveedorReiniciado.eliminarProducto(producto.id!), isTrue);
    },
  );

  testWidgets('el formulario expone opciones y valida datos requeridos', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProductoProvider(),
        child: const MaterialApp(home: ProductoFormPage()),
      ),
    );

    final selectores = find.byType(DropdownButtonFormField<String>);
    expect(selectores, findsNWidgets(2));

    await tester.tap(selectores.first);
    await tester.pumpAndSettle();
    expect(find.text('Pescado fresco'), findsWidgets);
    expect(find.text('Filetes'), findsWidgets);
    expect(find.text('Procesados'), findsWidgets);
    await tester.tap(find.text('Filetes').last);
    await tester.pumpAndSettle();

    await tester.tap(selectores.last);
    await tester.pumpAndSettle();
    expect(find.text('Unidad'), findsWidgets);
    expect(find.text('Kg'), findsWidgets);
    expect(find.text('Libra'), findsWidgets);
    expect(find.text('Litro'), findsWidgets);
    expect(find.text('Paquete'), findsWidgets);
    await tester.tap(find.text('Kg').last);
    await tester.pumpAndSettle();

    final guardar = find.text('Guardar producto');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();

    expect(find.text('Ingresa el nombre del producto.'), findsOneWidget);
    expect(find.text('Ingresa el precio.'), findsOneWidget);
    expect(find.text('Ingresa la cantidad disponible.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextFormField).at(1));
    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(
      find.text('Ingresa un precio válido mayor que cero.'),
      findsOneWidget,
    );
  });

  testWidgets('la etiqueta distingue agotado, stock bajo y disponible', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              EtiquetaStock(stock: 0),
              EtiquetaStock(stock: 1),
              EtiquetaStock(stock: 5),
              EtiquetaStock(stock: 6),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Agotado'), findsOneWidget);
    expect(find.text('Stock bajo'), findsNWidgets(2));
    expect(find.text('Disponible'), findsOneWidget);
  });

  testWidgets('valida mínimo tres caracteres y avisa si el nombre se repite', (
    tester,
  ) async {
    final provider = ProductoProvider();
    final nombreExistente =
        'Producto duplicado ${DateTime.now().microsecondsSinceEpoch}';
    await provider.agregarProducto(
      Producto(
        nombre: nombreExistente,
        categoria: 'Pescado fresco',
        precio: 1000,
        stock: 5,
        unidadMedida: 'Kg',
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: ProductoFormPage()),
      ),
    );

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'AB');
    await tester.enterText(campos.at(1), '1200');
    await tester.enterText(campos.at(2), '3');
    final guardar = find.text('Guardar producto');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(
      find.text('El nombre debe tener al menos 3 caracteres.'),
      findsOneWidget,
    );

    await tester.enterText(campos.at(0), nombreExistente);
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(find.text('Ya existe un producto con ese nombre.'), findsOneWidget);
  });
}
