// Archivo: models/crear_detalle_compra_dto.dart

class CrearDetalleCompraDto {
  final int id_Producto;
  final int cantidad;
  final double precio_Unitario;
  final double subtotalProducto; // 👈 agregado

  CrearDetalleCompraDto({
    required this.id_Producto,
    required this.cantidad,
    required this.precio_Unitario,
  }) : subtotalProducto = cantidad * precio_Unitario; // 👈 cálculo automático

  Map<String, dynamic> toJson() {
    return {
      'id_producto': id_Producto,       
      'cantidad': cantidad,
      'precio_unitario': precio_Unitario,
      'subtotalProducto': subtotalProducto, // 👈 agregado al JSON
    };
  }
}

