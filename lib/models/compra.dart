// Archivo: compra.dart
import 'package:proyecto_final/models/detalle_compra.dart';
import 'package:proyecto_final/models/proveedor.dart';

class Compra {
  final int? idCompra;
  final Proveedor? proveedor; // Relación con proveedor
  final String fecha; // fecha_Compra_Proveedor
  final String fechaRegistro; // fecha_registro
  final double total;
  String estado;
  final double subtotal;
  final double descuento;
  final double iva;
  final String formaPago;
  final List<DetalleCompra> detalles;

  Compra({
    this.idCompra,
    this.proveedor,
    required this.fecha,
    required this.fechaRegistro,
    required this.total,
    required this.estado,
    required this.subtotal,
    required this.descuento,
    required this.iva,
    required this.formaPago,
    required this.detalles,
  });

  factory Compra.fromJson(Map<String, dynamic> json) {
    // ✅ Cambiado a 'detalles' porque así se envía desde el backend
    final List<dynamic>? detallesJson = json['detalles'];
    final List<DetalleCompra> detallesList = detallesJson != null
        ? detallesJson
            .map((item) => DetalleCompra.fromJson(item as Map<String, dynamic>))
            .toList()
        : [];

    // Verificamos si la clave 'proveedor' existe
    final proveedorData = json['proveedor'];
    final Proveedor? proveedorObj =
        proveedorData != null ? Proveedor.fromJson(proveedorData) : null;

    return Compra(
      idCompra: json['id_Compra'] as int?,
      proveedor: proveedorObj,
      fecha: json['fecha_Compra_Proveedor'] ?? '',
      fechaRegistro: json['fecha_Registro'] ?? '',
      total: (json['total'] ?? 0.0).toDouble(),
      estado: json['estado'] ?? '',
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      descuento: (json['descuento'] ?? 0.0).toDouble(),
      iva: (json['iva'] ?? 0.0).toDouble(),
      formaPago: json['forma_Pago']?.toString() ?? 'Desconocido',
      detalles: detallesList,
    );
  }

  /// Convierte el objeto Compra a JSON para la API
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'idCompra': idCompra,
      'id_Proveedor': proveedor?.idProveedor,
      'fecha_Compra_Proveedor': fecha,
      'total': total,
      'estado': estado,
      'subtotal': subtotal,
      'descuento': descuento,
      'iva': iva,
      'forma_Pago': formaPago,
      'detalles': detalles.map((detalle) => detalle.toJson()).toList(),
    };

    // Incluye 'fecha_Registro' solo si no está vacío
    if (fechaRegistro.isNotEmpty) {
      data['fecha_Registro'] = fechaRegistro;
    }

    // ¡Nuevo! Envuelve los datos en una clave "compra" para que la API pueda procesarlos.
    return {
      'compra': data,
    };
  }
}