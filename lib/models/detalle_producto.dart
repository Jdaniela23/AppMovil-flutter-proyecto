import 'producto_catalogo.dart';

class ProductoDetalle {
  final int? idDetalleProducto;
  final int? idProducto;
  final String? color; // Cambiado de ColorModel a String
  final String? talla; // Cambiado de TallaModel a String
  final int? stock;
  final ProductoCatalogo? producto;

  ProductoDetalle({
    this.idDetalleProducto,
    this.idProducto,
    this.color,
    this.talla,
    this.stock,
    this.producto,
  });

  factory ProductoDetalle.fromJson(Map<String, dynamic> json) {
    // Si la API devuelve un solo objeto, usamos 'json'. Si viene en 'detalle_Producto', lo usamos.
    final data = json['detalle_Producto'] is Map
        ? json['detalle_Producto']
        : json;

    return ProductoDetalle(
      idDetalleProducto: data['id_Detalle_Producto'],
      idProducto: data['id_Producto'],
      color: data['color'] as String?, // Se lee directamente como String
      talla: data['talla'] as String?, // Se lee directamente como String
      stock: data['stock'] as int?,
      producto: data['producto'] != null
          ? ProductoCatalogo.fromJson(data['producto'])
          : null,
    );
  }
}
