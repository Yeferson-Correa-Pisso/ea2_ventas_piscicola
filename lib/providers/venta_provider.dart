
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/venta.dart';

class VentaProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<Map<String, dynamic>> _historialVentas = [];

  bool _cargando = false;

  double _totalVendidoHoy = 0;

  List<Map<String, dynamic>> get historialVentas => _historialVentas;

  bool get cargando => _cargando;

  double get totalVendidoHoy => _totalVendidoHoy;

  Future<void> cargarHistorial() async {
    _cargando = true;
    notifyListeners();

    try {
      _historialVentas =
          await _database.obtenerHistorialVentas();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cargarTotalVendidoHoy() async {
    final ahora = DateTime.now();

    final fecha =
        '${ahora.year.toString().padLeft(4, '0')}-'
        '${ahora.month.toString().padLeft(2, '0')}-'
        '${ahora.day.toString().padLeft(2, '0')}';

    _totalVendidoHoy =
        await _database.totalVendidoEnFecha(fecha);

    notifyListeners();
  }

  Future<void> registrarVenta(Venta venta) async {
    await _database.registrarVenta(venta);

    await cargarHistorial();
    await cargarTotalVendidoHoy();
  }

  Future<void> actualizarInformacion() async {
    await cargarHistorial();
    await cargarTotalVendidoHoy();
  }
}
