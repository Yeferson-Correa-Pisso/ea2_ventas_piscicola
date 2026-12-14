import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../widgets/tarjeta_resumen.dart';
import 'productos_page.dart';
import 'venta_form_page.dart';
import 'ventas_page.dart';

class InicioPage extends StatefulWidget {
  final bool activa;

  const InicioPage({super.key, this.activa = true});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  bool _cargandoPanel = true;
  String? _errorCarga;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarInformacion();
    });
  }

  @override
  void didUpdateWidget(covariant InicioPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.activa && widget.activa) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _cargarInformacion();
        }
      });
    }
  }

  Future<void> _cargarInformacion() async {
    if (!mounted) return;

    setState(() {
      _cargandoPanel = true;
    });

    final productoProvider = context.read<ProductoProvider>();
    final ventaProvider = context.read<VentaProvider>();

    try {
      await Future.wait([
        productoProvider.cargarProductos(),
        ventaProvider.cargarTotalVendidoHoy(),
      ]);

      if (!mounted) return;

      setState(() {
        _errorCarga = null;
      });
    } catch (error, stackTrace) {
      debugPrint('ERROR AL ACTUALIZAR EL PANEL: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _errorCarga = 'No fue posible actualizar la información del panel.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargandoPanel = false;
        });
      }
    }
  }

  Future<void> _abrirPantalla(Widget pantalla) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => pantalla),
    );

    if (mounted) {
      await _cargarInformacion();
    }
  }

  String _formatearDinero(double valor) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(valor);
  }

  Widget _construirTarjetas(
    BuildContext context,
    List<TarjetaResumen> tarjetas,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final anchoTarjeta = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: tarjetas
              .map((tarjeta) => SizedBox(width: anchoTarjeta, child: tarjeta))
              .toList(),
        );
      },
    );
  }

  Widget _construirMensaje({required IconData icono, required String mensaje}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icono, color: Colors.grey),
            const SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
      ),
    );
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
            if (_cargandoPanel ||
                productoProvider.cargando ||
                ventaProvider.cargando) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_errorCarga != null) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  const Icon(Icons.error_outline, size: 56, color: Colors.red),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(_errorCarga!, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _cargarInformacion,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Intentar de nuevo'),
                    ),
                  ),
                ],
              );
            }

            final resumenProductos = productoProvider.resumenProductos;
            final cantidadProductos = resumenProductos['total']!;
            final productosActivos = resumenProductos['activos']!;
            final productosDisponibles = resumenProductos['disponibles']!;
            final productosStockBajo = resumenProductos['stock_bajo']!;
            final productosAgotados = resumenProductos['agotados']!;
            final colores = Theme.of(context).colorScheme;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Resumen de hoy',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tu actividad del día, en un vistazo.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(fechaActual, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 24),
                Text(
                  'Indicadores generales',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _construirTarjetas(context, [
                  TarjetaResumen(
                    titulo: 'Productos activos',
                    valor: productosActivos.toString(),
                    icono: Icons.inventory_2_outlined,
                    color: colores.primary,
                  ),
                  TarjetaResumen(
                    titulo: 'Ventas de hoy',
                    valor: ventaProvider.cantidadVentasHoy.toString(),
                    icono: Icons.receipt_long_outlined,
                    color: colores.secondary,
                  ),
                  TarjetaResumen(
                    titulo: 'Total vendido hoy',
                    valor: _formatearDinero(ventaProvider.totalVendidoHoy),
                    icono: Icons.point_of_sale,
                    color: colores.primary,
                  ),
                ]),
                const SizedBox(height: 24),
                Text(
                  'Accesos directos',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: const Text('Productos'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _abrirPantalla(const ProductosPage()),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.point_of_sale),
                        title: const Text('Registrar venta'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _abrirPantalla(const VentaFormPage()),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: const Text('Historial de ventas'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _abrirPantalla(const VentasPage()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Resumen del inventario',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _construirTarjetas(context, [
                  TarjetaResumen(
                    titulo: 'Productos disponibles',
                    valor: productosDisponibles.toString(),
                    icono: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                  TarjetaResumen(
                    titulo: 'Stock bajo (1 a 5)',
                    valor: productosStockBajo.toString(),
                    icono: Icons.warning_amber_rounded,
                    color: Colors.orange,
                  ),
                  TarjetaResumen(
                    titulo: 'Productos agotados',
                    valor: productosAgotados.toString(),
                    icono: Icons.remove_circle_outline,
                    color: colores.error,
                  ),
                ]),
                const SizedBox(height: 16),
                if (cantidadProductos == 0)
                  _construirMensaje(
                    icono: Icons.inventory_2_outlined,
                    mensaje: 'No hay productos registrados en el inventario.',
                  )
                else if (productosActivos == 0)
                  _construirMensaje(
                    icono: Icons.inventory_2_outlined,
                    mensaje: 'No hay productos activos en el inventario.',
                  ),
                if (ventaProvider.cantidadVentasHoy == 0)
                  _construirMensaje(
                    icono: Icons.receipt_long_outlined,
                    mensaje: 'No se han registrado ventas durante el día.',
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
