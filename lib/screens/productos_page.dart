
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../widgets/etiqueta_stock.dart';
import 'producto_form_page.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final TextEditingController _busquedaController =
      TextEditingController();

  final List<String> _categorias = [
    'Todas',
    'Pescado fresco',
    'Filetes',
    'Procesados',
  ];

  String _categoriaSeleccionada = 'Todas';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductoProvider>().cargarProductos();
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  Future<void> _buscarProductos() async {
    await context.read<ProductoProvider>().cargarProductos(
          busqueda: _busquedaController.text.trim(),
          categoria: _categoriaSeleccionada == 'Todas'
              ? null
              : _categoriaSeleccionada,
        );
  }

  String _formatearPrecio(double precio) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(precio);
  }

  Future<void> _abrirFormulario({Producto? producto}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductoFormPage(
          producto: producto,
        ),
      ),
    );

    if (!mounted) return;

    await _buscarProductos();
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar producto'),
          content: Text(
            '¿Estás seguro de que deseas eliminar '
            '"${producto.nombre}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    try {
      final eliminado = await context
          .read<ProductoProvider>()
          .eliminarProducto(producto.id!);

      if (!mounted) return;

      if (eliminado) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Producto eliminado correctamente.'),
          ),
        );
      } else {
        final desactivar = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Producto con ventas'),
              content: const Text(
                'Este producto tiene ventas registradas y no se '
                'puede eliminar. ¿Deseas desactivarlo?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Desactivar'),
                ),
              ],
            );
          },
        );

        if (desactivar == true && mounted) {
          await context
              .read<ProductoProvider>()
              .desactivarProducto(producto);

          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Producto desactivado correctamente.'),
            ),
          );
        }
      }

      await _buscarProductos();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No fue posible realizar la operación.'),
        ),
      );
    }
  }

  Widget _construirProducto(Producto producto) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(producto.categoria),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (opcion) {
                    if (opcion == 'editar') {
                      _abrirFormulario(producto: producto);
                    } else if (opcion == 'eliminar') {
                      _eliminarProducto(producto);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'editar',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 8),
                          Text('Editar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline),
                          SizedBox(width: 8),
                          Text('Eliminar'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(),
            Text(
              'Precio: ${_formatearPrecio(producto.precio)}',
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Existencias: ${producto.stock} ${producto.unidadMedida}',
                  ),
                ),
                EtiquetaStock(stock: producto.stock),
              ],
            ),
            if (!producto.activo) ...[
              const SizedBox(height: 8),
              const Text(
                'Producto inactivo',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _busquedaController,
                  decoration: InputDecoration(
                    labelText: 'Buscar producto',
                    hintText: 'Escribe el nombre del producto',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _busquedaController.clear();
                        _buscarProductos();
                      },
                      icon: const Icon(Icons.clear),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (valor) {
                    _buscarProductos();
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey(_categoriaSeleccionada),
                  initialValue: _categoriaSeleccionada,
                  decoration: const InputDecoration(
                    labelText: 'Filtrar por categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: _categorias.map((categoria) {
                    return DropdownMenuItem(
                      value: categoria,
                      child: Text(categoria),
                    );
                  }).toList(),
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      _categoriaSeleccionada = valor;
                    });

                    _buscarProductos();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<ProductoProvider>(
              builder: (context, provider, child) {
                if (provider.cargando) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (provider.productos.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _buscarProductos,
                    child: ListView(
                      children: const [
                        SizedBox(height: 100),
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Center(
                          child: Text(
                            'No hay productos registrados.',
                          ),
                        ),
                        SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Agrega un producto para comenzar.',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _buscarProductos,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    itemCount: provider.productos.length,
                    itemBuilder: (context, index) {
                      final producto = provider.productos[index];

                      return _construirProducto(producto);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
    );
  }
}
