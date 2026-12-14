String? validarNombre(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'Ingresa el nombre del producto.';
  }

  if (valor.trim().length < 3) {
    return 'El nombre debe tener al menos 3 caracteres.';
  }

  return null;
}

String? validarPrecio(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'Ingresa el precio.';
  }

  final precio = double.tryParse(valor.trim().replaceAll(',', '.'));
  if (precio == null || precio <= 0) {
    return 'Ingresa un precio válido mayor que cero.';
  }

  return null;
}

String? validarStock(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'Ingresa la cantidad disponible.';
  }

  final stock = int.tryParse(valor.trim());
  if (stock == null || stock < 0) {
    return 'Ingresa una cantidad válida.';
  }

  return null;
}

String? validarCantidad(String? valor, {int? stockDisponible}) {
  final cantidad = int.tryParse(valor?.trim() ?? '');
  if (cantidad == null || cantidad <= 0) {
    return 'Ingresa una cantidad mayor que cero.';
  }

  if (stockDisponible != null && cantidad > stockDisponible) {
    return 'No hay suficientes existencias.';
  }

  return null;
}
