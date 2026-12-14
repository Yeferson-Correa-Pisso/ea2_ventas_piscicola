import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';

class ProductoProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Producto> _productos = [];
  Map<String, int> _resumenProductos = const {
    'total': 0,
    'activos': 0,
    'disponibles': 0,
    'stock_bajo': 0,
    'agotados': 0,
  };
  bool _cargando = false;

  List<Producto> get productos => _productos;

  Map<String, int> get resumenProductos => _resumenProductos;

  bool get cargando => _cargando;

  List<Producto> get productosActivos {
    return _productos.where((producto) => producto.activo).toList();
  }

  List<Producto> get productosParaVenta {
    return _productos
        .where((producto) => producto.activo && producto.stock > 0)
        .toList();
  }

  List<Producto> get productosStockBajo {
    return _productos
        .where((producto) => producto.activo && producto.stock <= 5)
        .toList();
  }

  Future<void> cargarProductos({
    String busqueda = '',
    String? categoria,
  }) async {
    _cargando = true;
    notifyListeners();

    try {
      _productos = await _database.obtenerProductos(
        busqueda: busqueda,
        categoria: categoria,
      );
      _resumenProductos = await _database.obtenerResumenProductos();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> agregarProducto(Producto producto) async {
    await _database.insertarProducto(producto);
    await cargarProductos();
  }

  Future<void> actualizarProducto(Producto producto) async {
    await _database.actualizarProducto(producto);
    await cargarProductos();
  }

  Future<bool> eliminarProducto(int id) async {
    final cantidadVentas = await _database.contarVentasProducto(id);

    if (cantidadVentas > 0) {
      return false;
    }

    await _database.eliminarProducto(id);
    await cargarProductos();

    return true;
  }

  Future<void> desactivarProducto(Producto producto) async {
    final productoActualizado = Producto(
      id: producto.id,
      nombre: producto.nombre,
      categoria: producto.categoria,
      precio: producto.precio,
      stock: producto.stock,
      unidadMedida: producto.unidadMedida,
      activo: false,
    );

    await actualizarProducto(productoActualizado);
  }

  void limpiarBusqueda() {
    cargarProductos();
  }
}
