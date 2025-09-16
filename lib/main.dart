import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:proyecto_final/screen/register_screen.dart';
import 'package:proyecto_final/screen/profile_client_screen.dart';
import 'package:proyecto_final/screen/edit_profile_screen.dart';
import 'package:proyecto_final/screen/profile_admin_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:proyecto_final/screen/forgot_password_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JulietaStreamline',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 10, 9, 10),
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<String?>(
        future: AuthService().getToken(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            print(
                'FLUTTER DEBUG: MyApp - Comprobando token: ConnectionState.waiting',
            );
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasData &&
              snapshot.data != null &&
              !JwtDecoder.isExpired(snapshot.data!)) {
            print(
                'FLUTTER DEBUG: MyApp - Token encontrado y válido. Decodificando rol...',
            );
            return FutureBuilder<String?>(
              future: AuthService().getUserRoleFromToken(),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  print(
                      'FLUTTER DEBUG: MyApp - Obteniendo rol: ConnectionState.waiting',
                  );
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                } else if (roleSnapshot.hasData &&
                    roleSnapshot.data == 'Administrador') {
                  print(
                      'FLUTTER DEBUG: MyApp - Redirigiendo a ProfileAdminScreen.',
                  );
                  return const ProfileAdminScreen();
                } else {
                  print(
                      'FLUTTER DEBUG: MyApp - Redirigiendo a ProfileClientScreen (rol: ${roleSnapshot.data ?? 'N/A'}).',
                  );
                  return const ProfileClientScreen();
                }
              },
            );
          } else {
            print(
                'FLUTTER DEBUG: MyApp - No hay token o ha expirado. Redirigiendo a MyHomePage (Login).',
            );
            return const MyHomePage(title: 'Flutter Demo Home Page');
          }
        },
      ),
      routes: {
        '/login': (context) => const MyHomePage(title: 'Login'),
        '/register': (context) => const RegisterScreen(),
        '/client_profile': (context) => const ProfileClientScreen(),
        '/admin_profile': (context) => const ProfileAdminScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _passwordVisible = false;
  final AuthService _authService = AuthService();

  Future<void> _handleLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    print('FLUTTER DEBUG: _handleLogin - Iniciando proceso de login.');

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Por favor, ingresa tu email y contraseña.');
      print('FLUTTER DEBUG: _handleLogin - Email o contraseña vacíos.');
      return;
    }

    final Map<String, dynamic>? loginResponse = await _authService.login(
      email,
      password,
    );

    if (loginResponse != null) {
      if (loginResponse.containsKey('token')) {
        final String? token = loginResponse['token'];
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          
          // --- LÍNEA AGREGADA: AQUÍ ES DONDE SE GUARDA EL TOKEN ---
          await prefs.setString('auth_token', token);
          print('FLUTTER DEBUG: _handleLogin - ¡Token guardado exitosamente!');

          Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
          final String? userRol =
              decodedToken['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];

          if (userRol != null) {
            await prefs.setString('user_role', userRol);
            print(
                'FLUTTER DEBUG: _handleLogin - Rol decodificado y guardado: $userRol',
            );

            if (userRol == 'Cliente') {
              _showSnackBar('Inicio de sesión exitoso como Cliente!');
              print(
                  'FLUTTER DEBUG: _handleLogin - Redirigiendo a ProfileClientScreen.',
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileClientScreen(),
                ),
              );
            } else if (userRol == 'Administrador') {
              _showSnackBar('Inicio de sesión exitoso como Administrador!');
              print(
                  'FLUTTER DEBUG: _handleLogin - Redirigiendo a ProfileAdminScreen.',
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileAdminScreen(),
                ),
              );
            } else {
              _showSnackBar(
                  'Inicio de sesión exitoso, pero rol desconocido. Redirigiendo a perfil de cliente por defecto.',
              );
              print(
                  'FLUTTER DEBUG: _handleLogin - Rol desconocido, redirigiendo a perfil de cliente.',
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileClientScreen(),
                ),
              );
            }
          } else {
            _showSnackBar('Error: No se pudo obtener el rol del token.');
            print(
                'FLUTTER DEBUG: _handleLogin - Advertencia: El rol no se encontró en el token decodificado.',
            );
          }
        } else {
          _showSnackBar('Error: Token recibido es nulo.');
          print('FLUTTER DEBUG: _handleLogin - Token recibido nulo de la API.');
        }
      } else {
        String errorMessage = 'Error desconocido al iniciar sesión.';
        if (loginResponse.containsKey('message')) {
          errorMessage = loginResponse['message'];
        } else if (loginResponse.containsKey('error')) {
          errorMessage = loginResponse['error'];
        } else if (loginResponse.containsKey('errors')) {
          Map<String, dynamic> errors = loginResponse['errors'];
          List<String> errorMessages = [];
          errors.forEach((key, value) {
            if (value is List) {
              errorMessages.addAll(value.map((e) => e.toString()));
            } else {
              errorMessages.add(value.toString());
            }
          });
          if (errorMessages.isNotEmpty) {
            errorMessage = errorMessages.join('\n');
          }
        }
        _showSnackBar(errorMessage);
        print(
            'FLUTTER DEBUG: _handleLogin - Mensaje de error mostrado al usuario: $errorMessage',
        );
        print(
            'FLUTTER DEBUG: _handleLogin - Respuesta completa del error: $loginResponse',
        );
      }
    } else {
      _showSnackBar(
          'No se pudo conectar al servidor. Inténtalo de nuevo más tarde.',
      );
      print(
          'FLUTTER DEBUG: _handleLogin - loginResponse fue nulo, indicando un fallo de conexión en AuthService (probablemente SocketException).',
      );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    print('FLUTTER DEBUG: SnackBar mostrada: $message');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              height: 320,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 59, 57, 55),
              ),
              child: Center(
                child: Image.asset(
                  'assets/imagen-principal.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Center(
                    child: Text(
                      'Iniciar sesión',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9d6d28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Email:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    cursorColor: const Color(0xFF9d6d28),
                    decoration: InputDecoration(
                      hintText: 'Ingresa el email@',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(color: Color(0xFF9d6d28)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(
                          color: Color(0xFF9d6d28),
                          width: 2.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(color: Color(0xFF9d6d28)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15.0,
                        horizontal: 15.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Clave:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passwordController,
                    obscureText: !_passwordVisible,
                    decoration: InputDecoration(
                      hintText: 'Ingresa tu clave:',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(color: Color(0xFF9d6d28)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(
                          color: Color(0xFF9d6d28),
                          width: 2.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: const BorderSide(color: Color(0xFF9d6d28)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15.0,
                        horizontal: 15.0,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: const Color.fromARGB(255, 97, 83, 3),
                        ),
                        onPressed: () {
                          setState(() {
                            _passwordVisible = !_passwordVisible;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Recuperar Clave',
                          style: TextStyle(
                            color: Color(
                              0xFF9d6d28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9d6d28),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: Text(
                        '¿No tienes cuenta? Regístrate aquí',
                        style: TextStyle(color: Colors.grey[700], fontSize: 16),
                      ),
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
