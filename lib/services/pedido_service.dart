import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:proyecto_final/models/pedido.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:proyecto_final/models/producto_catalogo.dart';
import 'package:proyecto_final/models/usuario.dart';
import 'package:proyecto_final/models/crear_pedido_dto.dart';
import 'package:proyecto_final/models/detalle_pedido.dart';
import 'package:proyecto_final/models/detalle_producto.dart';
import 'package:proyecto_final/models/color.dart';
import 'package:proyecto_final/models/talla.dart';


class PedidoService {
  final String _baseUrl = 'http://192.168.1.7:5282/api/Pedidos';
  final String _detallePedidosUrl = 'http://192.168.1.7:5282/api/DetallePedidoes';
  final String _usuariosUrl = 'http://192.168.1.7:5282/api/Usuarios';
  final String _productosUrl = 'http://192.168.1.7:5282/api/Productos';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Usuario?> getUsuario(String id) async {
    print('FLUTTER DEBUG: Buscando usuario con ID: $id');
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }
    final url = Uri.parse(_usuariosUrl);
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      final jsonUser = jsonList.firstWhere(
        (user) => user['id_Usuario'].toString() == id,
        orElse: () => null,
      );

      if (jsonUser != null) {
        print('FLUTTER DEBUG: Usuario encontrado: ${jsonUser['nombre_Completo']}');
        return Usuario.fromJson(jsonUser);
      } else {
        print('FLUTTER DEBUG: No se encontró un usuario con el ID: $id');
        return null;
      }
    } else {
      print('FLUTTER DEBUG: Error al obtener el usuario. Código de estado: ${response.statusCode}');
      return null;
    }
  }

  Future<List<Usuario>> getUsuarios() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }

    final url = Uri.parse(_usuariosUrl);
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print('DEBUG: Respuesta de getUsuarios: ${response.body}');

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Usuario.fromJson(item)).toList();
    } else {
      print('Error al cargar los usuarios. Código de estado: ${response.statusCode}');
      throw Exception('Error al cargar los usuarios');
    }
  }

  Future<List<ProductoCatalogo>> getProductos() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }

    final url = Uri.parse(_productosUrl);
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print('DEBUG: Respuesta de getProductos: ${response.body}');

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => ProductoCatalogo.fromJson(item)).toList();
    } else {
      print('Error al cargar los productos. Código de estado: ${response.statusCode}');
      throw Exception('Error al cargar los productos');
    }
  }

  Future<List<Pedido>> getPedidosAdmin() async {
    final token = await _getToken();
    if (token == null) {
      print('FLUTTER DEBUG: PedidoService - ERROR: No se encontró el token de autenticación.');
      throw Exception('No se encontró el token de autenticación');
    }

    final url = Uri.parse('$_baseUrl/admin');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print('FLUTTER DEBUG: PedidoService - Respuesta de la API: Código de estado ${response.statusCode}');
    print('FLUTTER DEBUG: JSON completo de pedidos: ${response.body}');

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      List<Pedido> pedidos = [];
      for (var item in body) {
        try {
          pedidos.add(Pedido.fromJson(item));
        } catch (e) {
          print('FLUTTER DEBUG: PedidoService - Error al parsear un pedido: $e. Objeto que falló: $item');
        }
      }
      return pedidos;
    } else {
      throw Exception('Error al cargar los pedidos de administrador. Código de estado: ${response.statusCode}');
    }
  }

  Future<bool> actualizarEstadoPedido(String id, String nuevoEstado) async {
    final token = await _getToken();
    if (token == null) {
      return false;
    }

    final url = Uri.parse('$_baseUrl/$id');

    final Map<String, dynamic> body = {
      'Id_Pedido': id,
      'Estado_Pedido': nuevoEstado,
    };

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(body),
    );

    if (response.statusCode == 204) {
      return true;
    } else {
      print('Error al actualizar el estado del pedido. Código de estado: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');
      return false;
    }
  }

  Future<bool> anularPedido(String id) async {
    final token = await _getToken();
    if (token == null) {
      return false;
    }

    final url = Uri.parse('$_baseUrl/$id');

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'Id_Pedido': id,
        'Estado_Pedido': 'Anulado',
      }),
    );

    if (response.statusCode == 204) {
      return true;
    } else {
      print('Error al anular el pedido. Código de estado: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');
      return false;
    }
  }

  Future<Pedido?> addPedido(Map<String, dynamic> nuevoPedidoData) async {
    final token = await _getToken();
    if (token == null) {
      return null;
    }

    final url = Uri.parse('$_baseUrl');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(nuevoPedidoData),
    );

    if (response.statusCode == 201) {
      final responseBody = jsonDecode(response.body);
      return Pedido.fromJson(responseBody);
    } else {
      print('Error al agregar el pedido. Código de estado: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');
      return null;
    }
  }

  Future<String> crearPedido(CrearPedidoDto pedidoDto) async {
    final url = Uri.parse('$_baseUrl/crear');
    final token = await _getToken();

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(pedidoDto.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['message'] ?? 'Pedido creado exitosamente.';
      } else if (response.statusCode >= 400 && response.statusCode < 500) {
        final errorData = jsonDecode(response.body);
        String errorMessage = errorData['message'] ?? 'Error desconocido';
        if (errorData is Map && errorData.containsKey('errors')) {
          final errors = errorData['errors'] as Map<String, dynamic>;
          errors.forEach((key, value) {
            if (value is List) {
              errorMessage += '\n' + value.join('\n');
            }
          });
        }
        return 'Error al crear el pedido: $errorMessage';
      } else {
        return 'Error del servidor: ${response.statusCode}. Intenta de nuevo más tarde.';
      }
    } catch (e) {
      return 'Error de conexión: $e';
    }
  }

  Future<Pedido> getPedidoById(String idPedido) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/$idPedido'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = json.decode(response.body);
        return Pedido.fromJson(decodedData);
      } else {
        throw Exception('Error al cargar el pedido. Código de estado: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Ha ocurrido un error al obtener el pedido: $e');
    }
  }

  Future<List<DetallePedido>> getDetallesPedido(String idPedido) async {
    if (idPedido == null || idPedido.isEmpty) {
      print('FLUTTER DEBUG: El ID del pedido no puede ser nulo o vacío.');
      throw Exception('El ID del pedido no puede ser nulo o vacío.');
    }
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }

    final url = Uri.parse('$_detallePedidosUrl/PedidoId/$idPedido');

    print('FLUTTER DEBUG: Llamando a la URL completa: $url');
    print('FLUTTER DEBUG: Obteniendo detalles para el ID del pedido: $idPedido (Tipo: ${idPedido.runtimeType})');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      print('FLUTTER DEBUG: PedidoService - Detalles de Pedido: Código de estado ${response.statusCode}');

      if (response.statusCode == 200) {
        print('FLUTTER DEBUG: PedidoService - JSON crudo de detalles de pedido: ${response.body}');
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => DetallePedido.fromJson(item)).toList();
      } else if (response.statusCode == 404) {
        print('FLUTTER DEBUG: El pedido con ID $idPedido no fue encontrado. El servidor devolvió 404.');
        print('FLUTTER DEBUG: Respuesta del servidor: ${response.body}');
        return [];
      } else {
        throw Exception('Error al cargar los detalles del pedido. Código de estado: ${response.statusCode}');
      }
    } catch (e) {
      print('FLUTTER DEBUG: PedidoService - Error de conexión al obtener detalles del pedido: $e');
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Pedido?> getPedido(String id) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }
    final url = Uri.parse('$_baseUrl/$id');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return Pedido.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('Error al obtener el pedido. Código de estado: ${response.statusCode}');
    }
  }

  Future<List<ProductoDetalle>> getDetalleProductos() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }

    final url = Uri.parse(_productosUrl);
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    print('FLUTTER DEBUG: Respuesta de getDetalleProductos: ${response.body}');

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => ProductoDetalle.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar los detalles de productos. Código de estado: ${response.statusCode}');
    }
  }

  Future<ProductoCatalogo?> getProducto(int id) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception('No se encontró el token de autenticación');
    }
    final url = Uri.parse('$_productosUrl/$id');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return ProductoCatalogo.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception('Error al obtener el producto. Código de estado: ${response.statusCode}');
    }
  }




Future<List<ColorModel>> getColores() async {
  final token = await _getToken();
  if (token == null) throw Exception('No se encontró el token');

  final url = Uri.parse('http://192.168.1.7:5282/api/Colores');
  final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});

  if (response.statusCode == 200) {
    List<dynamic> body = jsonDecode(response.body);
    return body.map((item) => ColorModel.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar colores');
  }
}

Future<List<TallaModel>> getTallas() async {
  final token = await _getToken();
  if (token == null) throw Exception('No se encontró el token');

  final url = Uri.parse('http://192.168.1.7:5282/api/Tallas');
  final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});

  if (response.statusCode == 200) {
    List<dynamic> body = jsonDecode(response.body);
    return body.map((item) => TallaModel.fromJson(item)).toList();
  } else {
    throw Exception('Error al cargar tallas');
  }
}

 Future<List<ProductoDetalle>> getDetallesProducto(int idProducto) async {
  final token = await _getToken();
  if (token == null) throw Exception('No se encontró el token');

  // Traer detalles del producto
  final urlDetalles = Uri.parse('$_productosUrl/$idProducto/detalles');
  final responseDetalles = await http.get(urlDetalles, headers: {'Authorization': 'Bearer $token'});

  if (responseDetalles.statusCode != 200) {
    throw Exception('Error al cargar los detalles de producto. Código: ${responseDetalles.statusCode}');
  }

  List<dynamic> detallesJson = jsonDecode(responseDetalles.body);

  // Traer colores y tallas
  final colores = await getColores();
  final tallas = await getTallas();

  // Mapear IDs a nombres directamente
  return detallesJson.map((d) {
    final colorNombre = colores.firstWhere(
      (c) => c.id_Color == d['id_Color'],
      orElse: () => ColorModel(nombre_Color: 'Desconocido'),
    ).nombre_Color;

    final tallaNombre = tallas.firstWhere(
      (t) => t.id_Talla == d['id_Talla'],
      orElse: () => TallaModel(nombre_Talla: 'Desconocida'),
    ).nombre_Talla;

    return ProductoDetalle(
      idDetalleProducto: d['id_Detalle_Producto'],
      idProducto: d['id_Producto'],
      color: colorNombre,
      talla: tallaNombre,
      stock: d['stock'],
      producto: d['producto'] != null ? ProductoCatalogo.fromJson(d['producto']) : null,
    );
  }).toList();
}
}