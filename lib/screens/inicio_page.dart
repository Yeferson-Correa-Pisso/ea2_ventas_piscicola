
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../widgets/tarjeta_resumen.dart';

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarInformacion();
    });
  }

  Future<void> _cargarInformacion() async {
    final productoProvider = context.read<ProductoProvider>();
    final ventaProvider = context.read<VentaProvider>();

    await Future.wait([
      productoProvider.cargarProductos(),
      ventaProvider.cargarTotalVendidoHoy(),
    ]);
  }

  String _formatearDinero(double valor) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(valor);
  }

  @override
  Widget build(BuildContext context) {
    final fechaActual = DateFormat(
      'EEEE, d \'de\' MMMM \'de\' y',
      'es_CO',
    ).format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventas – Piscícola'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: _cargarInformacion,
        child: Consumer2<ProductoProvider, VentaProvider>(
          builder: (context, productoProvider, ventaProvider, child) {
            if (productoProvider.cargando ||
                ventaProvider.cargando) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final totalProductos =
                productoProvider.productosActivos.length;

            final productosStockBajo =
                productoProvider.productosStockBajo.length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Resumen del negocio',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  fechaActual,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                Text(
                  'Indicadores generales',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final anchoTarjeta =
                        (constraints.maxWidth - 12) / 2;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: anchoTarjeta,
                          child: TarjetaResumen(
                            titulo: 'Productos activos',
                            valor: totalProductos.toString(),
                            icono: Icons.inventory_2_outlined,
                          ),
                        ),
                        SizedBox(
                          width: anchoTarjeta,
                          child: TarjetaResumen(
                            titulo: 'Stock bajo o agotado',
                            valor: productosStockBajo.toString(),
                            icono: Icons.warning_amber_rounded,
                          ),
                        ),
                        SizedBox(
                          width: anchoTarjeta,
                          child: TarjetaResumen(
                            titulo: 'Vendido hoy',
                            valor: _formatearDinero(
                              ventaProvider.totalVendidoHoy,
                            ),
                            icono: Icons.point_of_sale,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Los indicadores se actualizan con la '
                            'información almacenada en la base de '
                            'datos local.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
