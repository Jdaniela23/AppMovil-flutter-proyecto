import 'package:proyecto_final/models/producto_catalogo.dart';

class DetallePedido {
  final int? idDetallePedido;
  final String? idPedido;
  final int? idProducto;
  final int? cantidad;
  final double? precioUnitario;
  final double? subtotal;
  final ProductoCatalogo? detalleProducto;
    // Agregar estas propiedades
  final String? color;
  final String? talla;

  DetallePedido({
    this.idDetallePedido,
    this.idPedido,
    this.idProducto,
    this.cantidad,
    this.precioUnitario,
    this.subtotal,
    this.detalleProducto,
     this.color,   // <-- nuevo
    this.talla,
  });

  factory DetallePedido.fromJson(Map<String, dynamic> json) {
    return DetallePedido(
      idDetallePedido: json['id_Detalle_Pedido'] as int?,
      idPedido: json['id_Pedido']?.toString(),
      // ¡CORREGIDO! Ahora lee del campo correcto de la API.
      idProducto: json['id_Detalle_Producto'] as int?,
      cantidad: json['cantidad'] as int?,
      precioUnitario: (json['precio_Unitario'] as num?)?.toDouble(),
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      detalleProducto: json['detalle_Producto'] != null
          ? ProductoCatalogo.fromJson(json['detalle_Producto'])
          : null,
        color: json['color'],   // <-- nuevo
      talla: json['talla'],  
    );
  }
}
