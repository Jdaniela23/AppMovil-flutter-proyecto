import 'package:proyecto_final/models/producto.dart';

class DetalleCompra {
  final int? idDetalleCompra;
  final int? idCompra;
  final int? idProducto;
  final String? nombreProducto;
  final double? cantidad;
  final double? precioUnitario;
  final double? subtotalProducto;
  final Producto? producto;

  DetalleCompra({
    this.idDetalleCompra,
    this.idCompra,
    this.idProducto,
    this.nombreProducto,
    this.cantidad,
    this.precioUnitario,
    this.subtotalProducto,
    this.producto,
  });

  // Crear objeto desde JSON
  factory DetalleCompra.fromJson(Map<String, dynamic> json) {
    return DetalleCompra(
      idDetalleCompra: json['idDetalleCompra'] as int?,
      idCompra: json['idCompra'] as int?,
      idProducto: json['id_producto'] as int?,
      nombreProducto: json['nombreProducto'] as String?,
      cantidad: (json['cantidad'] ?? 0.0).toDouble(),
      precioUnitario: (json['precio_unitario'] ?? 0.0).toDouble(),
      subtotalProducto: (json['subtotalProducto'] ?? 0.0).toDouble(),
      producto: json['producto'] != null
          ? Producto.fromJson(json['producto'] as Map<String, dynamic>)
          : null,
    );
  }

  // Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'idDetalleCompra': idDetalleCompra,
      'idCompra': idCompra,
      'id_producto': idProducto,
      'nombreProducto': nombreProducto,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotalProducto': subtotalProducto,
      'producto': producto?.toJson(),
    };
  }
}
