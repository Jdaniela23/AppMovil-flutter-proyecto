import 'detalle_pedido.dart';

class Pedido {
  final String? idPedido;
  final String? idUsuario;
  final String? estadoPedido;
  final double? total;
  final bool? esDomicilio;
  final DateTime? fechaEntregaEsperada;
  final String? horaEntregaEsperada;
  final List<DetallePedido>? detallesPedido;
  final DateTime? fechaCreacion; // Nuevo campo para la fecha de creación

  Pedido({
    this.idPedido,
    this.idUsuario,
    this.estadoPedido,
    this.total,
    this.esDomicilio,
    this.fechaEntregaEsperada,
    this.horaEntregaEsperada,
    this.detallesPedido,
    this.fechaCreacion,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    // Maneja la conversión de la fecha de entrega esperada.
    DateTime? parsedFechaEntregaEsperada;
    if (json['fecha_Entrega_Estimada'] != null) {
      try {
        // Asegúrate de que el formato sea ISO 8601 (2024-04-20T17:00:00.000Z)
        parsedFechaEntregaEsperada = DateTime.parse(json['fecha_Entrega_Estimada']);
      } catch (e) {
        // En caso de error, imprime el problema para depuración
        print('FLUTTER DEBUG: Error al parsear la fecha de entrega: $e. Valor recibido: ${json['fecha_Entrega_Estimada']}');
      }
    }
    
    // Maneja la conversión de la fecha de creación.
    DateTime? parsedFechaCreacion;
    if (json['fecha_Creacion'] != null) {
      try {
        parsedFechaCreacion = DateTime.parse(json['fecha_Creacion']);
      } catch (e) {
        print('FLUTTER DEBUG: Error al parsear la fecha de creación: $e. Valor recibido: ${json['fecha_Creacion']}');
      }
    }

    // 2. Manejar la lista de detalles de pedido
    List<DetallePedido>? detallesList;
    if (json['detalles_Pedido'] != null) {
      detallesList = (json['detalles_Pedido'] as List)
          .map((item) => DetallePedido.fromJson(item))
          .toList();
    }

    // 3. Imprimir los valores antes de crear el objeto
    print('FLUTTER DEBUG: Creando Pedido desde JSON. Fecha de entrega: $parsedFechaEntregaEsperada, Hora: ${json['hora_Entrega_Estimada']}');
    
    return Pedido(
      idPedido: json['id_Pedido']?.toString(),
      idUsuario: json['id_Usuario']?.toString(),
      estadoPedido: json['estado_Pedido'] as String?,
      total: (json['total_Pedido'] as num?)?.toDouble(),
        esDomicilio: json['domicilio'] as bool?, // Corregido: lee el valor directamente como booleano
      fechaEntregaEsperada: parsedFechaEntregaEsperada,
      horaEntregaEsperada: json['hora_Entrega_Estimada'] as String?,
      detallesPedido: detallesList,
      fechaCreacion: parsedFechaCreacion,
    );
  }
}
