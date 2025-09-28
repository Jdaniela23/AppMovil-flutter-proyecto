import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

const String _baseUrl = 'http://192.168.1.7:5282/api';

class AuthService extends ChangeNotifier {
  final Dio _dio = Dio();

  AuthService() {
    // >>>>> INICIO DEL CAMBIO CRÍTICO: Configurar Tiempos de Espera <<<<<
    _dio.options.connectTimeout = const Duration(
      seconds: 15,
    ); // Dar 15s para establecer conexión
    _dio.options.receiveTimeout = const Duration(
      seconds: 15,
    ); // Dar 15s para recibir respuesta
    // >>>>> FIN DEL CAMBIO CRÍTICO <<<<<

    _dio.interceptors.add(
      LogInterceptor(responseBody: true, requestBody: true),
    );
  }

  // --- Métodos de gestión de Token y SharedPreferences ---

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_profile_image_url');
    await prefs.remove('user_id');
    print(
      'FLUTTER DEBUG: [AuthService.logout] Sesión cerrada y datos limpiados de SharedPreferences.',
    );
  }

  Future<bool> requestPasswordReset(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/Auth/forgot-password'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{'email': email}),
      );

      if (response.statusCode == 200) {
        print(
          'FLUTTER DEBUG: Solicitud de restablecimiento de contraseña enviada con éxito.',
        );
        return true;
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        print(
          'FLUTTER DEBUG: Error 400 al solicitar restablecimiento: ${responseBody['message']}',
        );
        return false;
      } else {
        print(
          'FLUTTER DEBUG: Error al solicitar restablecimiento. Código de estado: ${response.statusCode}',
        );
        print('FLUTTER DEBUG: Cuerpo de respuesta: ${response.body}');
        throw Exception(
          'Error al solicitar restablecimiento de contraseña: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('FLUTTER DEBUG: Excepción en requestPasswordReset: $e');
      throw Exception(
        'No se pudo conectar al servidor para solicitar restablecimiento: $e',
      );
    }
  }

  //Metodo
  Future<bool> verifyResetCode(String email, String code) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/Auth/verify-code'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{'email': email, 'code': code}),
      );

      if (response.statusCode == 200) {
        print(
          'FLUTTER DEBUG: Código de verificación enviado y validado con éxito.',
        );
        return true;
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        print(
          'FLUTTER DEBUG: Error 400 al verificar código: ${responseBody['message']}',
        );
        return false;
      } else {
        print(
          'FLUTTER DEBUG: Error al verificar código. Código de estado: ${response.statusCode}',
        );
        print('FLUTTER DEBUG: Cuerpo de respuesta: ${response.body}');
        throw Exception('Error al verificar código: ${response.statusCode}');
      }
    } catch (e) {
      print('FLUTTER DEBUG: Excepción en verifyResetCode: $e');
      throw Exception(
        'No se pudo conectar al servidor para verificar el código: $e',
      );
    }
  }

  // --- Métodos para obtener datos del token decodificado ---

  Future<String?> getUserIdFromToken() async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final decodedToken = JwtDecoder.decode(token);
      return decodedToken['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier']
              as String? ??
          decodedToken['sub'] as String? ??
          decodedToken['userId'] as String?;
    } catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getUserIdFromToken] Error decodificando token o obteniendo ID de usuario: $e',
      );
      return null;
    }
  }

  Future<String?> getUserRoleFromToken() async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final decodedToken = JwtDecoder.decode(token);
      return decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role']
              as String? ??
          decodedToken['role'] as String?;
    } catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getUserRoleFromToken] Error decodificando token o obteniendo rol de usuario: $e',
      );
      return null;
    }
  }

  Future<String?> getUserNameFromToken() async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final decodedToken = JwtDecoder.decode(token);
      return decodedToken['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name']
              as String? ??
          decodedToken['name'] as String?;
    } catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getUserNameFromToken] Error decodificando token o obteniendo nombre de usuario: $e',
      );
      return null;
    }
  }

  Future<String?> getUserEmailFromToken() async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final decodedToken = JwtDecoder.decode(token);
      return decodedToken['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress']
              as String? ??
          decodedToken['email'] as String?;
    } catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getUserEmailFromToken] Error decodificando token o obteniendo email de usuario: $e',
      );
      return null;
    }
  }

  // --- Método LOGIN ---
  Future<Map<String, dynamic>?> login(String email, String password) async {
    print(
      'FLUTTER DEBUG: [AuthService.login] Intentando iniciar sesión en: $_baseUrl/Auth/login',
    );
    print(
      'FLUTTER DEBUG: [AuthService.login] Email: $email, Password: [OCULTO]',
    );

    try {
      final response = await _dio.post(
        '$_baseUrl/Auth/login',
        data: {'Email': email, 'Password': password},
        options: Options(
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData =
            response.data as Map<String, dynamic>;
        print(
          'FLUTTER DEBUG: [AuthService.login] Login exitoso. Respuesta de la API: $responseData',
        );

        final String? token = responseData['token'];
        if (token != null) {
          await saveToken(token);
          print(
            'FLUTTER DEBUG: [AuthService.login] Token guardado en SharedPreferences.',
          );
        }
        return responseData;
      } else {
        print(
          'FLUTTER DEBUG: [AuthService.login] Error en el login. Código de estado: ${response.statusCode}',
        );
        print(
          'FLUTTER DEBUG: [AuthService.login] Mensaje de error: ${response.data}',
        );
        return {
          'message':
              response.data['message'] ??
              'Error desconocido en el servidor. Código: ${response.statusCode}',
        };
      }
    } on DioException catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.login] DioException al iniciar sesión:',
      );
      print('FLUTTER DEBUG:   Status Code: ${e.response?.statusCode}');
      print('FLUTTER DEBUG:   Response data: ${e.response?.data}');
      print('FLUTTER DEBUG:   Message: ${e.message}');
      if (e.response != null) {
        return {
          'message':
              e.response?.data['message'] ??
              'Error de servidor: ${e.response?.statusCode}',
        };
      } else {
        return {
          'message':
              'No se pudo conectar al servidor. Error de red o API inaccesible.',
        };
      }
    } catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.login] Excepción inesperada al iniciar sesión: $e',
      );
      return {'message': 'Ocurrió un error inesperado.'};
    }
  }

  // --- MÉTODO PARA REGISTRAR UN NUEVO USUARIO (CON COMPRESIÓN DE IMAGEN) ---
  Future<Map<String, dynamic>?> register(Map<String, dynamic> userData) async {
    print(
      'FLUTTER DEBUG: [AuthService.register] Inicio del método de registro con JSON/Base64.',
    );

    try {
      String? base64Image;
      if (userData.containsKey('Foto') && userData['Foto'] != null) {
        final File profileImage = userData['Foto'];
        print(
          'FLUTTER DEBUG: [AuthService.register] Procesando imagen para compresión...',
        );
        final Directory tempDir = await getTemporaryDirectory();
        final String targetPath =
            '${tempDir.path}/compressed_profile_image_${DateTime.now().millisecondsSinceEpoch}.jpg';

        XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
          profileImage.path,
          targetPath,
          minWidth: 800,
          minHeight: 600,
          quality: 80,
          format: CompressFormat.jpeg,
        );

        if (compressedXFile != null) {
          File compressedFile = File(compressedXFile.path);
          List<int> imageBytes = await compressedFile.readAsBytes();
          base64Image = base64Encode(imageBytes);
          print(
            'FLUTTER DEBUG: [AuthService.register] Imagen comprimida y codificada a Base64. Longitud: ${base64Image.length} caracteres.',
          );
          await compressedFile.delete();
        } else {
          print(
            'FLUTTER DEBUG: [AuthService.register] Fallo al comprimir la imagen. Se enviará null para la foto.',
          );
        }
      }

      // El Id_Rol, Id_Barrio y Tipo_Documento deben venir de la pantalla de registro
      // ya con sus IDs resueltos.
      final Map<String, dynamic> requestBody = {
        'Email': userData['Email'],
        'Password': userData['Password'],
        'Nombre_Usuario': userData['Nombre_Usuario'],
        'Id_Rol': userData['Id_Rol'],
        'Nombre_Completo': userData['Nombre_Completo'],
        'Apellido': userData['Apellido'],
        'NumeroContacto': userData['NumeroContacto'],
        'Documento': userData['Documento'],
        'Tipo_Documento': userData['Tipo_Documento'],
        'Id_Barrio': userData['Id_Barrio'],
        'Direccion': userData['Direccion'],
        'Foto': base64Image,
      };

      print(
        'FLUTTER DEBUG: [AuthService.register] Enviando solicitud a: $_baseUrl/Auth/register',
      );
      print(
        'FLUTTER DEBUG: [AuthService.register] Cuerpo completo de la petición:',
      );
      print(jsonEncode(requestBody));

      final response = await _dio.post(
        '$_baseUrl/Auth/register',
        data: requestBody, // Usamos el mapa corregido directamente
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      print(
        'FLUTTER DEBUG: [AuthService.register] Respuesta recibida. Status Code: ${response.statusCode}',
      );
      print(
        'FLUTTER DEBUG: [AuthService.register] Cuerpo de la respuesta: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData =
            response.data as Map<String, dynamic>;
        print(
          'FLUTTER DEBUG: [AuthService.register] Registro exitoso. Procesando respuesta...',
        );
        final String? token = responseData['token'];
        if (token != null) {
          await saveToken(token);
          print(
            'FLUTTER DEBUG: [AuthService.register] Token guardado en SharedPreferences: $token',
          );
        }
        return responseData;
      } else {
        print(
          'FLUTTER DEBUG: [AuthService.register] Error en el registro. Código de estado: ${response.statusCode}',
        );
        print(
          'FLUTTER DEBUG: [AuthService.register] Mensaje de error: ${response.data}',
        );
        return {
          'error': 'Error del servidor: ${response.statusCode}',
          'details': response.data,
        };
      }
    } on DioException catch (e) {
      print('FLUTTER DEBUG: [AuthService.register] DioException capturada:');
      print('FLUTTER DEBUG:   Status Code: ${e.response?.statusCode}');
      print('FLUTTER DEBUG:   Response data: ${e.response?.data}');
      print('FLUTTER DEBUG:   Message: ${e.message}');
      if (e.response != null) {
        return {
          'error': 'Error de red o servidor: ${e.response?.statusCode}',
          'details': e.response?.data,
        };
      } else {
        return {
          'error':
              'Error de conexión: ${e.message ?? 'No se pudo conectar al servidor.'}',
        };
      }
    } catch (e) {
      print('FLUTTER DEBUG: [AuthService.register] Excepción inesperada: $e');
      return {'error': 'Ocurrió un error inesperado: ${e.toString()}'};
    }
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/Auth/reset-password'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        print('FLUTTER DEBUG: Contraseña restablecida con éxito.');
        return true;
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        print(
          'FLUTTER DEBUG: Error 400 al restablecer contraseña: ${responseBody['message']}',
        );
        return false;
      } else {
        print(
          'FLUTTER DEBUG: Error al restablecer contraseña. Código de estado: ${response.statusCode}',
        );
        print('FLUTTER DEBUG: Cuerpo de respuesta: ${response.body}');
        throw Exception(
          'Error al restablecer contraseña: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('FLUTTER DEBUG: Excepción en resetPassword: $e');
      throw Exception(
        'No se pudo conectar al servidor para restablecer la contraseña: $e',
      );
    }
  }

  // --- MÉTODO PARA OBTENER LOS BARRIOS CON SUS IDs ---
  Future<Map<String, int>> getBarriosWithIds() async {
    print(
      'FLUTTER DEBUG: [AuthService.getBarriosWithIds] Intentando obtener barrios de: $_baseUrl/Barrios',
    );
    try {
      final response = await _dio.get('$_baseUrl/Barrios');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        Map<String, int> barrioMap = {};
        for (var item in data) {
          barrioMap[item['nombre'].toString()] = item['id'] as int;
        }
        print(
          'FLUTTER DEBUG: [AuthService.getBarriosWithIds] Barrios cargados: ${barrioMap.keys.toList()}',
        );
        return barrioMap;
      } else {
        print(
          'FLUTTER DEBUG: [AuthService.getBarriosWithIds] Error al obtener barrios (${response.statusCode}): ${response.data}',
        );
        return {};
      }
    } on DioException catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getBarriosWithIds] DioException al obtener barrios: ${e.response?.statusCode}',
      );
      return {};
    }
  }

  // --- MÉTODO PARA OBTENER LOS TIPOS DE DOCUMENTO CON SUS IDs ---
  Future<Map<String, int>> getDocumentTypesWithIds() async {
    print(
      'FLUTTER DEBUG: [AuthService.getDocumentTypesWithIds] Intentando obtener tipos de documento de: $_baseUrl/Auth/TipoDocumento',
    );
    try {
      final response = await _dio.get('$_baseUrl/Auth/TipoDocumento');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        Map<String, int> docTypeMap = {};
        for (var item in data) {
          docTypeMap[item['tipo'].toString()] = item['id'] as int;
        }
        print(
          'FLUTTER DEBUG: [AuthService.getDocumentTypesWithIds] Tipos de documento cargados: ${docTypeMap.keys.toList()}',
        );
        return docTypeMap;
      } else {
        print(
          'FLUTTER DEBUG: [AuthService.getDocumentTypesWithIds] Error al obtener tipos de documento (${response.statusCode}): ${response.data}',
        );
        return {};
      }
    } on DioException catch (e) {
      print(
        'FLUTTER DEBUG: [AuthService.getDocumentTypesWithIds] DioException al obtener tipos de documento: ${e.response?.statusCode}',
      );
      return {};
    }
  }

  // === OBTENER PERFIL ===
  Future<Map<String, dynamic>?> getUserProfile() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final response = await _dio.get(
        '$_baseUrl/Usuarios/MiPerfil',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error al obtener perfil: $e');
      return null;
    }
  }

  // === ACTUALIZAR PERFIL ===
  Future<bool> updateProfile({
    String? email,
    String? userName,
    String? nombreCliente,
    String? apellidoCliente,
    String? telefono,
    String? documento,
    String? tipoDocumento,
    String? barrio,
    String? direccion,
    String? currentProfileImageBase64,
    File? newProfileImageFile,
    int? idBarrio,
  }) async {
    final token = await getToken();
    if (token == null) return false;

    String? fotoBase64;
    if (newProfileImageFile != null) {
      final bytes = await newProfileImageFile.readAsBytes();
      fotoBase64 = base64Encode(bytes);
    } else if (currentProfileImageBase64 != null) {
      fotoBase64 = currentProfileImageBase64;
    }

    final data = {
      if (email != null) 'Email': email,
      if (userName != null) 'NombreUsuario': userName,
      if (nombreCliente != null) 'NombreCompleto': nombreCliente,
      if (apellidoCliente != null) 'Apellido': apellidoCliente,
      if (telefono != null) 'NumeroContacto': telefono,
      if (documento != null) 'Documento': documento,
      if (tipoDocumento != null) 'Tipo_Documento': tipoDocumento,
      if (direccion != null) 'Direccion': direccion,
      if (idBarrio != null) 'Id_Barrio': idBarrio,
      if (fotoBase64 != null) 'FotoBase64': fotoBase64,
    };

    try {
      final response = await _dio.put(
        '$_baseUrl/Usuarios/ActualizarPerfil',
        data: jsonEncode(data),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error al actualizar perfil: $e');
      return false;
    }
  }

  Future<String?> getUserProfileImageBase64() async {
    // Ya no necesitas obtener el userId
    final profileData = await getUserProfile();
    return profileData?['Foto'] as String?;
  }
}
