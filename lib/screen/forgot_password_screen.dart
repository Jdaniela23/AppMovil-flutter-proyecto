import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart'; // Asegúrate de que la ruta sea correcta
import 'package:proyecto_final/screen/verify_code_screen.dart'; // ¡Importante: Importa VerifyCodeScreen!

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>(); // Clave para el formulario
  bool _isLoading = false; // Estado de carga para el botón

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _requestPasswordReset() async {
    if (!_formKey.currentState!.validate()) {
      return; // Si el formulario no es válido, no hacemos nada
    }

    setState(() {
      _isLoading = true; // Mostramos el indicador de carga
    });

    try {
      final success = await _authService.requestPasswordReset(
        _emailController.text,
      );

      if (success) {
        // Si el backend indica éxito (email enviado/token generado)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Si el correo electrónico existe, se ha enviado un código de verificación.'),
            backgroundColor: Colors.green,
          ),
        );
        // ¡Navegar a la pantalla para ingresar el código!
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyCodeScreen(email: _emailController.text),
          ),
        );
      } else {
        // Aunque el backend podría devolver 'false', por seguridad,
        // el mensaje sigue siendo genérico para no revelar si el email existe.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ha ocurrido un error. Por favor, inténtelo de nuevo más tarde.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al solicitar restablecimiento de contraseña: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false; // Ocultamos el indicador de carga
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar Contraseña'),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey, // Asignamos la clave al formulario
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Imagen superior (opcional, puedes quitarla o reemplazarla)
                // Image.asset(
                //   'assets/images/logo.png', // Reemplaza con la ruta de tu logo si tienes uno
                //   height: 120,
                // ),
                // const SizedBox(height: 30),
                Text(
                  'Ingresa tu email para enviar instrucciones de recuperar contraseña.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'Ingresa el email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFF9d6d28), width: 2.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    prefixIcon: const Icon(Icons.email, color: Color(0xFF9d6d28)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor, ingresa tu email.';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Ingresa un email válido.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isLoading ? null : _requestPasswordReset, // Deshabilitar si está cargando
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9d6d28),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white) // Indicador de carga
                      : const Text(
                          'Recuperar contraseña',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}