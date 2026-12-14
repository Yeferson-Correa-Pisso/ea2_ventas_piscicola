
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/venta_provider.dart';
import 'venta_form_page.dart';

class VentasPage extends StatefulWidget {
  const VentasPage({super.key});

  @override
  State<VentasPage> createState() => _VentasPageState();
}

class _VentasPageState extends State<VentasPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VentaProvider>().actualizarInformacion();
    });
  }

  String _formatearDinero(dynamic valor) {
    final cantidad = (valor as num).toDouble();

    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(cantidad);
  }

  String _formatearFecha(String fecha) {
    try {
      final fechaConvertida = DateFormat('yyyy-MM-dd').parse(fecha);

      return DateFormat('dd/MM/yyyy').format(fechaConvertida);
    } catch (error) {
      return fecha;
    }
  }

  Future<void> _abrirFormularioVenta() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VentaFormPage(),
      ),
    );

    if (!mounted) return;

    await context.read<VentaProvider>().actualizarInformacion();
  }

  Widget _construirVenta(Map<String, dynamic> venta) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.receipt_long_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    venta['nombre_producto'] as String,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  _formatearDinero(venta['total']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Divider(),
            Text('Cantidad: ${venta['cantidad']}'),
            const SizedBox(height: 5),
            Text(
              'Precio unitario: '
              '${_formatearDinero(venta['precio_unitario'])}',
            ),
            const SizedBox(height: 5),
            Text('Medio de pago: ${venta['medio_pago']}'),
            const SizedBox(height: 5),
            Text(
              'Fecha: ${_formatearFecha(venta['fecha'] as String)}',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de ventas'),
      ),
      body: Consumer<VentaProvider>(
        builder: (context, provider, child) {
          if (provider.cargando) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.historialVentas.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.actualizarInformacion,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Todavía no hay ventas registradas.',
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Las ventas que realices aparecerán aquí.',
                    ),
                  ),
                ],
              ),
            );
          }

          final totalVentas = provider.historialVentas.fold<double>(
            0,
            (suma, venta) =>
                suma + (venta['total'] as num).toDouble(),
          );

          return RefreshIndicator(
            onRefresh: provider.actualizarInformacion,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resumen del historial',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Ventas registradas: '
                          '${provider.historialVentas.length}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Total vendido: '
                          '${_formatearDinero(totalVentas)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ventas realizadas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...provider.historialVentas.map(
                  (venta) => _construirVenta(venta),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioVenta,
        icon: const Icon(Icons.add),
        label: const Text('Registrar venta'),
      ),
    );
  }
}
