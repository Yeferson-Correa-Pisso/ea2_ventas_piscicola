class Venta {
  final int? id;
  final int productoId;
  final int cantidad;
  final double precioUnitario;
  final double total;
  final String medioPago;
  final String fecha;

  Venta({
    this.id,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    required this.total,
    required this.medioPago,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'total': total,
      'medio_pago': medioPago,
      'fecha': fecha,
    };
  }

  factory Venta.fromMap(Map<String, dynamic> mapa) {
    return Venta(
      id: mapa['id'] as int?,
      productoId: mapa['producto_id'] as int,
      cantidad: mapa['cantidad'] as int,
      precioUnitario: (mapa['precio_unitario'] as num).toDouble(),
      total: (mapa['total'] as num).toDouble(),
      medioPago: mapa['medio_pago'] as String,
      fecha: mapa['fecha'] as String,
    );
  }
}
