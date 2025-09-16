import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:proyecto_final/main.dart';
import 'dart:convert';
import 'package:http/http.dart' as http; // Importar el paquete http
import 'package:proyecto_final/screen/edit_profile_screen.dart';
import 'package:proyecto_final/models/pedido.dart'; // Importa el modelo Pedido
import 'package:proyecto_final/widgets/pedido_historial.dart'; // Importa el widget
import 'package:proyecto_final/widgets/pedido_pendiente.dart'; // Importa el widget

class ProfileClientScreen extends StatefulWidget {
  const ProfileClientScreen({super.key});

  @override
  State<ProfileClientScreen> createState() => _ProfileClientScreenState();
}

class _ProfileClientScreenState extends State<ProfileClientScreen> {
  final AuthService _authService = AuthService();
  String _userName = 'Cargando...';
  String _userEmail = 'cargando@ejemplo.com';
  String? _profileImageBase64;
  List<Pedido> _historialPedidos = [];
  List<Pedido> _pedidosPendientes = [];
  bool _isLoading = true; // Nuevo estado de carga

  // La URL de la API ahora está definida directamente aquí.
  static const String apiUrl = 'http://192.168.1.7:5282/api';

  @override
  void initState() {
    super.initState();
    _loadAllData(); // Ahora carga todos los datos
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = await _authService.getUserIdFromToken();
      if (userId == null) {
        print('FLUTTER DEBUG: ID de usuario no encontrado.');
        setState(() {
          _userName = 'Error: No autenticado';
          _userEmail = '';
          _isLoading = false;
        });
        return;
      }

      await _loadUserData(userId);
      await _fetchPedidos(userId);
    } catch (e) {
      print('FLUTTER DEBUG: Error al cargar datos: $e');
      setState(() {
        _isLoading = false;
        _userName = 'Error de carga';
        _userEmail = '';
      });
      _addFallbackData(); // Agrega datos de prueba en caso de error
    }

    if (_pedidosPendientes.isEmpty && _historialPedidos.isEmpty) {
      _addFallbackData(); // Agrega datos de prueba si las listas están vacías
    }
  }

  void _addFallbackData() {
    _pedidosPendientes = [
      Pedido.fromJson({
        'idPedido': '1',
        'clienteId': 'cliente1',
        'estadoPedido': 'Pendiente',
        'fechaPedido': '2025-09-13T10:00:00.000Z',
        'totalPrecio': 25.50,
        'productos': [
          {'nombre': 'Hamburguesa Clásica', 'cantidad': 1},
          {'nombre': 'Papas Fritas', 'cantidad': 1},
        ],
      }),
    ];
    _historialPedidos = [
      Pedido.fromJson({
        'idPedido': '2',
        'clienteId': 'cliente1',
        'estadoPedido': 'Completado',
        'fechaPedido': '2025-09-12T15:30:00.000Z',
        'totalPrecio': 15.00,
        'productos': [
          {'nombre': 'Refresco Grande', 'cantidad': 2},
        ],
      }),
    ];
    setState(() {
      _isLoading = false;
    });
  }

  // Método para cargar datos del usuario
  Future<void> _loadUserData(String userId) async {
    final userData = await _authService.getUserProfile(userId);
    if (userData != null) {
      setState(() {
        _userName = userData['nombreUsuario'] ?? 'Usuario Desconocido';
        _userEmail = userData['email'] ?? 'email@dominio.com';
        _profileImageBase64 = userData['foto'] as String?;
      });
    } else {
      print('FLUTTER DEBUG: No se recibieron datos del perfil.');
    }
  }

  // Nuevo método para obtener los pedidos del cliente
  Future<void> _fetchPedidos(String userId) async {
    try {
      final token = await _authService.getToken();
      // Usamos la variable local 'apiUrl'
      final url = Uri.parse('$apiUrl/Pedidos/cliente/$userId');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> pedidosJson = json.decode(response.body);
        final List<Pedido> pedidos = pedidosJson.map((json) => Pedido.fromJson(json)).toList();

        // Limpiar las listas antes de rellenarlas
        _historialPedidos.clear();
        _pedidosPendientes.clear();

        // Separar pedidos por estado
        for (var pedido in pedidos) {
          if (pedido.estadoPedido == 'Completado') { // Asume 'Completado' es el estado final
            _historialPedidos.add(pedido);
          } else {
            _pedidosPendientes.add(pedido);
          }
        }

        setState(() {
          _isLoading = false;
        });
      } else {
        throw Exception('FLUTTER DEBUG: Falló la carga de pedidos: ${response.statusCode}');
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al obtener pedidos: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar pedidos: $e')),
      );
    }
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MyHomePage(title: 'JulietaStreamline Login')),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navegar a Catálogo/Carrito (Pendiente)')),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.black),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty)
                        ? MemoryImage(base64Decode(_profileImageBase64!)) as ImageProvider<Object>
                        : null,
                    child: (_profileImageBase64 == null || _profileImageBase64!.isEmpty)
                        ? const Icon(Icons.person, size: 60, color: Colors.white)
                        : null,
                    backgroundColor: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _userName,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _userEmail,
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                      );
                      if (result == true) {
                        _loadAllData(); // Recarga toda la pantalla si se edita el perfil
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9d6d28),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    child: const Text('Editar perfil'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    labelColor: Color(0xFF9d6d28),
                    indicatorColor: Color(0xFF9d6d28),
                    unselectedLabelColor: Colors.grey,
                    tabs: [
                      Tab(text: 'Historial pedido'),
                      Tab(text: 'Pedidos pendientes'),
                    ],
                  ),
                  _isLoading
                      ? const SizedBox(
                          height: 400,
                          child: Center(child: CircularProgressIndicator(color: Color(0xFF9d6d28))),
                        )
                      : SizedBox(
                          height: 400, // Altura fija para el TabBarView
                          child: TabBarView(
                            children: [
                              PedidoHistorial(pedidos: _historialPedidos),
                              PedidoPendiente(pedidos: _pedidosPendientes),
                            ],
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
