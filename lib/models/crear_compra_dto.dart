// Archivo: models/crear_compra_dto.dart

import 'package:proyecto_final/models/crear_detalle_compra_dto.dart';

class CrearCompraDto {
  final int id_Proveedor;
  final String fecha_Compra_Proveedor;
  final String fecha_Registro; 
  final String forma_Pago;
  final double subtotal;
  final double descuento;
  final double iva;
  final double total;
  final List<CrearDetalleCompraDto> detalleCompras;

  CrearCompraDto({
    required this.id_Proveedor,
    required this.fecha_Compra_Proveedor,
    required this.fecha_Registro,
    required this.forma_Pago,
    required this.subtotal,
    required this.descuento,
    required this.iva,
    required this.total,
    required this.detalleCompras,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_Proveedor': id_Proveedor,
      'fecha_Compra_Proveedor': fecha_Compra_Proveedor,
      'fecha_registro': fecha_Registro,
      'forma_Pago': forma_Pago,
      'subtotal': subtotal,
      'descuento': descuento,
      'iva': iva,
      'total': total,
      'detalleCompras': detalleCompras.map((d) {
        final json = d.toJson();
        // 👇 agregamos subtotalProducto calculado
        json['subtotalProducto'] = d.cantidad * d.precio_Unitario;
        return json;
      }).toList(),
    };
  }
}
