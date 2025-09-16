class CrearDetallePedidoDto {
  final int idDetalleProducto;
  final int cantidad;

  CrearDetallePedidoDto({
    required this.idDetalleProducto,
    required this.cantidad,
  });

  Map<String, dynamic> toJson() => {
        'idDetalleProducto': idDetalleProducto,
        'cantidad': cantidad,
      };
}
