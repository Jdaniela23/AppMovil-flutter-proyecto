import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:proyecto_final/main.dart';
import 'package:proyecto_final/screen/pedidos_admin_screen.dart';
import 'package:proyecto_final/screen/compras_admin_screen.dart'; // Importamos la nueva pantalla

class ProfileAdminScreen extends StatefulWidget {
  const ProfileAdminScreen({super.key});

  @override
  State<ProfileAdminScreen> createState() => _ProfileAdminScreenState();
}

class _ProfileAdminScreenState extends State<ProfileAdminScreen> {
  final AuthService _authService = AuthService();
  String _adminName = 'Administrador';
  String _adminEmail = 'admin@example.com';

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    final name = await _authService.getUserNameFromToken();
    final email = await _authService.getUserEmailFromToken();

    setState(() {
      _adminName = name ?? 'Administrador';
      _adminEmail = email ?? 'admin@dominio.com';
    });
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const MyHomePage(title: 'JulietaStreamline Login'),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'JulietaStreamline',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF9d6d28),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [],
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF9d6d28),
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              UserAccountsDrawerHeader(
                accountName: Text(
                  _adminName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                accountEmail: Text(
                  _adminEmail,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                currentAccountPicture: CircleAvatar(
                  child: ClipOval(
                    child: Image.asset(
                      'assets/imagen-principal.png',
                      fit: BoxFit.cover,
                      width: 100,
                      height: 100,
                    ),
                  ),
                ),
                decoration: const BoxDecoration(color: Color(0xFF9d6d28)),
              ),
              _buildDrawerItem(
                context,
                icon: Icons.shopping_cart_outlined,
                text: 'Compras',
                onTap: () {
                  Navigator.pop(context); // Cierra el drawer
                  // Navega a la nueva pantalla de compras
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ComprasAdminScreen(),
                    ),
                  );
                },
              ),
              _buildDrawerItem(
                context,
                icon: Icons.receipt_long,
                text: 'Pedidos',
                onTap: () {
                  Navigator.pop(context); // Cierra el drawer primero
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PedidosAdminScreen(),
                    ),
                  );
                },
              ),
              const Divider(color: Colors.white70, indent: 16, endIndent: 16),
              _buildDrawerItem(
                context,
                icon: Icons.logout,
                text: 'Cerrar sesión',
                onTap: _handleLogout,
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Bienvenido $_adminName!',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9d6d28),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Desde aquí tiene el control sobre las compras, y supervisar todos los pedidos de nuestros clientes.',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildCatalogCarousel(context),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¿Cómo utilizar el aplicativo móvil? 👩🏻‍💻',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF9d6d28),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Esta versión móvil de JulietaStreamline es más sencilla de utilizar, desde aquí maneja solo los '
                        'pedidos desde crear cada pedido hasta manejar las compras.',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '1. En el menú lateral de la aplicación 2 enlaces que dirige a cada una de esas secciones ',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '2. Al darles un clic y irás a cada sección de la app ✅',
                        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
      onTap: onTap,
    );
  }

  Widget _buildCatalogCarousel(BuildContext context) {
    final List<String> productImages = [
      'assets/imagen-carrusel-uno.jpg',
      'assets/imagen-carrusel-tres.jpg',
      'assets/imagen-previa-dos.jpg',
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                itemCount: productImages.length,
                controller: PageController(
                  viewportFraction: 0.95,
                ),
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 10.0,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: AssetImage(productImages[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(productImages.length, (index) {
                  return Container(
                    width: 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[400],
                    ),
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Navegar a Ver Catálogo')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9d6d28),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Ver catálogo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
