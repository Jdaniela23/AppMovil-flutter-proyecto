import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/usuario.dart';

class UserService {
  final String _baseUrl = "http://192.168.1.7:5282/api/usuarios";

  Future<List<Usuario>> getUsuarios() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => Usuario.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar los usuarios. Código de estado: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al conectar con la API: $e');
    }
  }
}
