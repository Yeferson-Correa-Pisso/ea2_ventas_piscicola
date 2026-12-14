import 'package:flutter/material.dart';

class EtiquetaStock extends StatelessWidget {
  final int stock;

  const EtiquetaStock({
    super.key,
    required this.stock,
  });

  String get estado {
    if (stock == 0) {
      return 'Agotado';
    } else if (stock <= 5) {
      return 'Stock bajo';
    } else {
      return 'Disponible';
    }
  }

  Color get colorEstado {
    if (stock == 0) {
      return Colors.red;
    } else if (stock <= 5) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: colorEstado.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: colorEstado,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}