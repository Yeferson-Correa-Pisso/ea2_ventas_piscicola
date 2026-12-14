
class Producto {
  final int? id;
  final String nombre;
  final String categoria;
  final double precio;
  final int stock;
  final String unidadMedida;
  final bool activo;

  Producto({
    this.id,
    required this.nombre,
    required this.categoria,
    required this.precio,
    required this.stock,
    required this.unidadMedida,
    this.activo = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'categoria': categoria,
      'precio': precio,
      'stock': stock,
      'unidad_medida': unidadMedida,
      'activo': activo ? 1 : 0,
    };
  }

  factory Producto.fromMap(Map<String, dynamic> mapa) {
    return Producto(
      id: mapa['id'] as int,
      nombre: mapa['nombre'] as String,
      categoria: mapa['categoria'] as String,
      precio: (mapa['precio'] as num).toDouble(),
      stock: mapa['stock'] as int,
      unidadMedida: mapa['unidad_medida'] as String,
      activo: mapa['activo'] == 1,
    );
  }
}
