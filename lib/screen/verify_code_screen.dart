import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart'; // Ajusta la ruta a tu AuthService
import 'package:provider/provider.dart'; // Para acceder a AuthService
import 'package:proyecto_final/screen/reset_password_screen.dart'; // ¡Necesitaremos esta pantalla después!

class VerifyCodeScreen extends StatefulWidget {
  final String email;

  const VerifyCodeScreen({super.key, required this.email});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;

  Future<void> _verifyCode() async {
    if (_codeController.text.isEmpty) {
      _showSnackBar('Por favor, ingresa el código de verificación.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      bool success = await authService.verifyResetCode(widget.email, _codeController.text);

      if (success) {
        _showSnackBar('Código verificado correctamente.');
        // ¡Navegar a la pantalla de restablecimiento de contraseña!
        // Asegúrate de que ResetPasswordScreen exista e impórtala
        Navigator.pushReplacement(
         context,
         MaterialPageRoute(
          builder: (context) => ResetPasswordScreen(email: widget.email), // Pasar el email o un identificador
          ),
        );
         print('DEBUG: Navegar a ResetPasswordScreen. Por ahora, solo mensaje.');
      } else {
        _showSnackBar('Código inválido o expirado. Intenta de nuevo.');
      }
    } catch (e) {
      _showSnackBar('Error al verificar el código: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Código'),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView( // Para evitar overflows al abrir teclado
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Hemos enviado un código de verificación de 6 dígitos a tu correo electrónico. Por favor, ingrésalo a continuación.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.0),
            ),
            const SizedBox(height: 30.0),
            TextFormField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Código de Verificación',
                hintText: 'Ej: 123456',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                prefixIcon: const Icon(Icons.vpn_key),
              ),
            ),
            const SizedBox(height: 30.0),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _verifyCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9d6d28),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text(
                      'Verificar Código',
                      style: TextStyle(fontSize: 18.0),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}