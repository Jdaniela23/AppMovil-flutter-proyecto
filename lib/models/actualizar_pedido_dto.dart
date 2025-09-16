// Archivo: lib/models/actualizar_pedido_dto.dart

class ActualizarPedidoDto {
  final int idPedido;
  final String nuevoEstado;

  ActualizarPedidoDto({
    required this.idPedido,
    required this.nuevoEstado,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_Pedido': idPedido,
      'estado_Pedido': nuevoEstado,
    };
  }
}