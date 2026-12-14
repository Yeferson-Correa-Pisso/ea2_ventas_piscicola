
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../models/venta.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';

class VentaFormPage extends StatefulWidget {
  const VentaFormPage({super.key});

  @override
  State<VentaFormPage> createState() => _VentaFormPageState();
}

class _VentaFormPageState extends State<VentaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController(text: '1');

  Producto? _productoSeleccionado;
  String _medioPago = 'Efectivo';
  bool _guardando = false;

  final List<String> _mediosPago = [
    'Efectivo',
    'Transferencia',
    'Otro',
  ];

  int get _cantidad {
    return int.tryParse(_cantidadController.text) ?? 0;
  }

  double get _total {
    if (_productoSeleccionado == null || _cantidad <= 0) {
      return 0;
    }

    return _productoSeleccionado!.precio * _cantidad;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductoProvider>().cargarProductos();
    });
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  String _formatearDinero(double valor) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(valor);
  }

  Future<void> _registrarVenta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final producto = _productoSeleccionado!;

    if (_cantidad > producto.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La cantidad supera las existencias disponibles.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _guardando = true;
    });

    final ahora = DateTime.now();
    final fecha = DateFormat('yyyy-MM-dd').format(ahora);

    final venta = Venta(
      productoId: producto.id!,
      cantidad: _cantidad,
      precioUnitario: producto.precio,
      total: _total,
      medioPago: _medioPago,
      fecha: fecha,
    );

    final ventaProvider = context.read<VentaProvider>();
    final productoProvider = context.read<ProductoProvider>();

    try {
      await ventaProvider.registrarVenta(venta);

      if (!mounted) return;

      await productoProvider.cargarProductos();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venta registrada correctamente.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No fue posible registrar la venta: ${error.toString()}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar venta'),
      ),
      body: Consumer<ProductoProvider>(
        builder: (context, provider, child) {
          final productos = provider.productosParaVenta;

          if (provider.cargando) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (productos.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No hay productos disponibles para vender.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Registra productos activos con existencias '
                      'para poder realizar una venta.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        provider.cargarProductos();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Actualizar'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_productoSeleccionado != null &&
              !productos.any(
                (producto) =>
                    producto.id == _productoSeleccionado!.id,
              )) {
            _productoSeleccionado = null;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Información de la venta',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<int>(
                    initialValue: _productoSeleccionado?.id,
                    decoration: const InputDecoration(
                      labelText: 'Seleccionar producto',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                      border: OutlineInputBorder(),
                    ),
                    isExpanded: true,
                    items: productos.map((producto) {
                      return DropdownMenuItem<int>(
                        value: producto.id,
                        child: Text(
                          '${producto.nombre} '
                          '(Stock: ${producto.stock})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (id) {
                      setState(() {
                        _productoSeleccionado = productos.firstWhere(
                          (producto) => producto.id == id,
                        );
                      });
                    },
                    validator: (valor) {
                      if (valor == null) {
                        return 'Selecciona un producto.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  if (_productoSeleccionado != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Información del producto',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Categoría: '
                              '${_productoSeleccionado!.categoria}',
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Precio unitario: '
                              '${_formatearDinero(_productoSeleccionado!.precio)}',
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Existencias: '
                              '${_productoSeleccionado!.stock} '
                              '${_productoSeleccionado!.unidadMedida}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextFormField(
                    controller: _cantidadController,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad a vender',
                      prefixIcon: Icon(Icons.numbers),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (valor) {
                      setState(() {});
                    },
                    validator: (valor) {
                      final cantidad = int.tryParse(
                        valor?.trim() ?? '',
                      );

                      if (cantidad == null || cantidad <= 0) {
                        return 'Ingresa una cantidad mayor que cero.';
                      }

                      if (_productoSeleccionado != null &&
                          cantidad > _productoSeleccionado!.stock) {
                        return 'No hay suficientes existencias.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _medioPago,
                    decoration: const InputDecoration(
                      labelText: 'Medio de pago',
                      prefixIcon: Icon(Icons.payment),
                      border: OutlineInputBorder(),
                    ),
                    items: _mediosPago.map((medio) {
                      return DropdownMenuItem(
                        value: medio,
                        child: Text(medio),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      if (valor == null) return;

                      setState(() {
                        _medioPago = valor;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          const Text(
                            'Total de la venta',
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatearDinero(_total),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: _guardando ? null : _registrarVenta,
                    icon: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.point_of_sale),
                    label: Text(
                      _guardando
                          ? 'Registrando...'
                          : 'Confirmar venta',
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
