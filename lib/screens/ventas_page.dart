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
      MaterialPageRoute(builder: (context) => const VentaFormPage()),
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
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(
                venta['nombre_producto'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Text(
                _formatearDinero(venta['total']),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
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
            Text('Fecha: ${_formatearFecha(venta['fecha'] as String)}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de ventas')),
      body: Consumer<VentaProvider>(
        builder: (context, provider, child) {
          if (provider.cargando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.historialVentas.isEmpty) {
            return RefreshIndicator(
              onRefresh: provider.actualizarInformacion,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: 1,
                itemBuilder: (context, index) {
                  return const SizedBox(
                    height: 320,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text('Todavía no hay ventas registradas.'),
                        SizedBox(height: 8),
                        Text('Las ventas que realices aparecerán aquí.'),
                      ],
                    ),
                  );
                },
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.actualizarInformacion,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.historialVentas.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Card(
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
                            '${_formatearDinero(provider.totalHistorialVentas)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (index == 1) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Ventas realizadas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }

                return _construirVenta(provider.historialVentas[index - 2]);
              },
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
