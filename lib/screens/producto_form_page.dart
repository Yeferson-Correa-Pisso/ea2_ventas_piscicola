
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/producto_provider.dart';

class ProductoFormPage extends StatefulWidget {
  final Producto? producto;

  const ProductoFormPage({
    super.key,
    this.producto,
  });

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();

  final List<String> _categorias = [
    'Pescado fresco',
    'Filetes',
    'Procesados',
  ];

  final List<String> _unidades = [
    'Unidad',
    'Kg',
    'Libra',
    'Litro',
    'Paquete',
  ];

  String? _categoriaSeleccionada;
  String? _unidadSeleccionada;

  bool _activo = true;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();

    final producto = widget.producto;

    if (producto != null) {
      _nombreController.text = producto.nombre;
      _precioController.text = producto.precio.toString();
      _stockController.text = producto.stock.toString();

      _categoriaSeleccionada = producto.categoria;
      _unidadSeleccionada = producto.unidadMedida;

      _activo = producto.activo;
    } else {
      _categoriaSeleccionada = _categorias.first;
      _unidadSeleccionada = _unidades.first;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();

    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (_guardando) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreController.text.trim(),
      categoria: _categoriaSeleccionada!,
      precio: double.parse(
        _precioController.text.trim().replaceAll(',', '.'),
      ),
      stock: int.parse(_stockController.text.trim()),
      unidadMedida: _unidadSeleccionada!,
      activo: _activo,
    );

    try {
      final provider = context.read<ProductoProvider>();

      if (_esEdicion) {
        await provider.actualizarProducto(producto);
      } else {
        await provider.agregarProducto(producto);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Producto actualizado correctamente.'
                : 'Producto registrado correctamente.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error, stackTrace) {
      debugPrint('ERROR AL GUARDAR PRODUCTO: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $error'),
          duration: const Duration(seconds: 8),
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
        title: Text(
          _esEdicion ? 'Editar producto' : 'Nuevo producto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _esEdicion
                    ? 'Modifica la información del producto.'
                    : 'Ingresa la información del nuevo producto.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  hintText: 'Ejemplo: Tilapia roja',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingresa el nombre del producto.';
                  }

                  if (valor.trim().length < 2) {
                    return 'El nombre debe tener al menos 2 caracteres.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: _categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _categoriaSeleccionada = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Selecciona una categoría.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio de venta',
                  hintText: 'Ejemplo: 15000',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingresa el precio.';
                  }

                  final precio = double.tryParse(
                    valor.trim().replaceAll(',', '.'),
                  );

                  if (precio == null || precio <= 0) {
                    return 'Ingresa un precio válido mayor que cero.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Cantidad disponible',
                  hintText: 'Ejemplo: 20',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingresa la cantidad disponible.';
                  }

                  if (int.tryParse(valor.trim()) == null) {
                    return 'Ingresa una cantidad válida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _unidadSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Unidad de medida',
                  prefixIcon: Icon(Icons.straighten),
                  border: OutlineInputBorder(),
                ),
                items: _unidades.map((unidad) {
                  return DropdownMenuItem(
                    value: unidad,
                    child: Text(unidad),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _unidadSeleccionada = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Selecciona una unidad de medida.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Producto activo'),
                subtitle: const Text(
                  'Los productos inactivos no estarán disponibles para la venta.',
                ),
                value: _activo,
                onChanged: (valor) {
                  setState(() {
                    _activo = valor;
                  });
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _guardando ? null : _guardarProducto,
                icon: _guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _guardando ? 'Guardando...' : 'Guardar producto',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
