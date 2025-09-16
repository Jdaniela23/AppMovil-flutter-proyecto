// Archivo: services/compra_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:proyecto_final/models/compra.dart';
import 'package:proyecto_final/models/detalle_compra.dart';
import 'package:proyecto_final/models/producto.dart';
import 'package:proyecto_final/models/proveedor.dart';
import 'package:proyecto_final/models/crear_compra_dto.dart';
import 'package:proyecto_final/models/actualizar_compra_dto.dart'; // Importa el DTO

class ComprasService {
  final String _baseUrl = 'http://192.168.1.7:5282/api';

  // --- Actualizar el estado de una compra ---
  Future<void> updateCompraEstado(int idCompra, String nuevoEstado) async {
    final url = Uri.parse('$_baseUrl/Compras/$idCompra');
    
    // Crea el objeto DTO para enviar solo los datos necesarios
    final updateDto = UpdateCompraDto(idCompra: idCompra, estado: nuevoEstado);

    try {
      final response = await http.put(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(updateDto.toJson()),
      );

      if (response.statusCode == 204) {
        print('DEBUG: Compra con ID $idCompra actualizada con éxito.');
      } else {
        print('ERROR: No se pudo actualizar la compra. Código de estado: ${response.statusCode}');
        print('ERROR: Mensaje de la API: ${response.body}');
        throw Exception('Error al actualizar la compra. La API devolvió un código de estado: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Error de conexión: Verifica que el servidor está en ejecución.');
    } catch (e) {
      throw Exception('Ocurrió un error inesperado al actualizar la compra: $e');
    }
  }

  // --- Anular compra (utiliza el mismo método de actualización) ---
  Future<void> anularCompra(int id) async {
    print('DEBUG: Solicitando anulación de la compra con ID: $id');
    try {
      await updateCompraEstado(id, "Anulado");
      print('DEBUG: Compra con ID $id anulada con éxito.');
    } catch (e) {
      print('ERROR: Ocurrió un error al anular la compra: $e');
      rethrow; // Propaga el error para que la interfaz pueda manejarlo
    }
  }
  
  // --- Obtener todas las compras ---
  Future<List<Compra>> getCompras() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/Compras'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(utf8.decode(response.bodyBytes));
        return jsonList.map((json) => Compra.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load compras. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to connect to the server: $e');
    }
  }

  // --- Obtener detalles de una compra por idCompra ---
  Future<List<DetalleCompra>> getDetalleCompra(int idCompra) async {
    print('DEBUG: Solicitando detalles de la compra para idCompra: $idCompra');
    try {
      final response = await http.get(Uri.parse('$_baseUrl/DetalleCompras/ByCompraId/$idCompra'));
      print('DEBUG: La respuesta tiene un código de estado: ${response.statusCode}');

      if (response.statusCode == 200) {
        if (response.body.isEmpty || response.body.trim() == 'null') {
          print('DEBUG: El cuerpo de la respuesta está vacío o es nulo. Devolviendo lista vacía.');
          return [];
        }

        try {
          final dynamic decodedData = json.decode(response.body);

          if (decodedData is List) {
            print('DEBUG: Los datos decodificados son una lista.');
            return decodedData.map((jsonItem) {
              try {
                return DetalleCompra.fromJson(jsonItem);
              } catch (e) {
                print('ERROR: No se pudo parsear un detalle: $e, json: $jsonItem');
                return null;
              }
            }).whereType<DetalleCompra>().toList();
          } else {
            print('DEBUG: La API devolvió un tipo de dato inesperado: $decodedData. Se devolverá una lista vacía.');
            return [];
          }
        } on FormatException {
          print('ERROR: El cuerpo de la respuesta no es un JSON válido. Cuerpo: ${response.body}');
          return [];
        }
      } else {
        throw Exception('Error al cargar los detalles de la compra. Código de estado: ${response.statusCode}');
      }
    } on SocketException {
      print('ERROR: Error de conexión. El servidor no está respondiendo.');
      throw Exception('Error de conexión: Verifica que el servidor está en ejecución.');
    } catch (e) {
      print('ERROR: Ocurrió un error inesperado en getDetalleCompra: $e');
      throw Exception('Ocurrió un error inesperado al obtener los detalles: $e');
    }
  }

  // --- Obtener compra completa con detalles y productos ---
  Future<Compra> getCompraCompleta(int idCompra) async {
    print('DEBUG: Solicitando la compra completa para idCompra: $idCompra');
    try {
      final responseCompra = await http.get(Uri.parse('$_baseUrl/Compras/$idCompra'));
      print('DEBUG: La respuesta de Compra tiene un código de estado: ${responseCompra.statusCode}');

      if (responseCompra.statusCode != 200) {
        throw Exception('Error al cargar la compra. Código de estado: ${responseCompra.statusCode}');
      }

      final Map<String, dynamic> compraData = json.decode(responseCompra.body);
      print('DEBUG: Compra principal decodificada.');

      final List<DetalleCompra> detalles = await getDetalleCompra(idCompra);
      print('DEBUG: Detalles obtenidos con éxito. Cantidad: ${detalles.length}');

      compraData['detalles'] = detalles.map((d) => d.toJson()).toList();

      return Compra.fromJson(compraData);
    } on SocketException {
      throw Exception('Error de conexión: Verifica que el servidor está en ejecución.');
    } catch (e) {
      throw Exception('Ocurrió un error al cargar la compra completa: $e');
    }
  }

  // --- Crear nueva compra ---
  Future<Compra> crearCompra(CrearCompraDto compraDto) async {
    print('DEBUG: Enviando nueva compra a la API...');
    final url = Uri.parse('$_baseUrl/Compras');

    try {
      final Map<String, dynamic> requestBody = compraDto.toJson();
      print('DEBUG: JSON enviado a la API: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201) {
        print('DEBUG: La compra se ha creado correctamente.');
        final dynamic decodedData = json.decode(response.body);
        return Compra.fromJson(decodedData);
      } else {
        print('ERROR: No se pudo crear la compra. Código de estado: ${response.statusCode}');
        print('ERROR: Mensaje de la API: ${response.body}');
        throw Exception('Error al crear la compra. La API devolvió un código de estado: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Error de conexión: Verifica que el servidor está en ejecución.');
    } catch (e) {
      print('ERROR: Ocurrió un error inesperado al crear la compra: $e');
      throw Exception('Ocurrió un error inesperado: $e');
    }
  }

  // --- Obtener lista de productos ---
  Future<List<Producto>> getProductos() async {
    print('DEBUG: Solicitando productos a: $_baseUrl/Productos');
    try {
      final response = await http.get(Uri.parse('$_baseUrl/Productos'));
      print('DEBUG: La respuesta de productos tiene un código de estado: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decodedData = json.decode(response.body);

        if (decodedData is List) {
          print('DEBUG: Se obtuvieron ${decodedData.length} productos.');
          return decodedData.map((json) => Producto.fromJson(json)).toList();
        } else {
          print('ERROR: La API de productos devolvió un tipo de dato inesperado: ${decodedData.runtimeType}');
          return [];
        }
      } else {
        throw Exception('Error al cargar los productos. Código de estado: ${response.statusCode}');
      }
    } on SocketException {
      print('ERROR: Error de conexión. El servidor no está respondiendo.');
      throw Exception('Error de conexión: Verifica que el servidor está en ejecución.');
    } on FormatException {
      print('ERROR: El cuerpo de la respuesta de productos no es un JSON válido.');
      return [];
    } catch (e) {
      print('ERROR: Ocurrió un error inesperado en getProductos: $e');
      throw Exception('Ocurrió un error inesperado al obtener los productos: $e');
    }
  }

  // --- Obtener lista de proveedores ---
  Future<List<Proveedor>> getProveedores() async {
    print('DEBUG: Solicitando proveedores a: $_baseUrl/Proveedores');

    try {
      final response = await http.get(Uri.parse('$_baseUrl/Proveedores'));

      if (response.statusCode == 200) {
        final dynamic decodedData = json.decode(response.body);
        if (decodedData is List) {
          return decodedData.map((json) => Proveedor.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw Exception('Error al cargar los proveedores. Código: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Error de conexión al obtener proveedores.');
    } catch (e) {
      throw Exception('Ocurrió un error inesperado al obtener proveedores: $e');
    }
  }
}