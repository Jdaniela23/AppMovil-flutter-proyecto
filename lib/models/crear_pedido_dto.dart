// Este modelo representa la estructura de los datos para crear un pedido en tu API.
// Coincide con el DTO 'CrearPedidoDto' de C#.
class CrearPedidoDto {
  final int? idUsuario;
  final String metodoPago;
  final bool domicilio;
  final String? fechaEntregaEstimada;
  final String? horaEntregaEstimada;
  final double? total; // Agrega esta linea
  final List<CrearDetallePedidoDto> productos;

  CrearPedidoDto({
    this.idUsuario,
    required this.metodoPago,
    required this.domicilio,
    this.fechaEntregaEstimada,
    this.horaEntregaEstimada,
    this.total, // Agrega esta linea
    required this.productos,
  });

  Map<String, dynamic> toJson() {
    return {
      // Usamos PascalCase para los campos de la API de C#
      'Id_Usuario': idUsuario,
      'Metodo_Pago': metodoPago,
      'Domicilio': domicilio,
      'Fecha_Entrega_Estimada': fechaEntregaEstimada,
      'Hora_Entrega_Estimada': horaEntregaEstimada,
      'Total': total, // Agrega esta linea
      'Productos': productos.map((p) => p.toJson()).toList(),
    };
  }
}

// Clase para el detalle de cada producto en el pedido.
// Coincide con el DTO 'CrearDetallePedidoDto' de C#.
class CrearDetallePedidoDto {
  final int idDetalleProducto;
  final int cantidad;
  
  CrearDetallePedidoDto({
    required this.idDetalleProducto,
    required this.cantidad,
  });

  Map<String, dynamic> toJson() {
    return {
      // Usamos PascalCase para los campos de la API de C#
      'Id_Detalle_Producto': idDetalleProducto,
      'Cantidad': cantidad,
    };
  }
}
