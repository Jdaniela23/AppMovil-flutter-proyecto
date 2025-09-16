import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:image_picker/image_picker.dart'; // Para seleccionar imágenes
import 'dart:io'; // Para manejar la clase File
import 'dart:convert'; // Para base64Decode si muestras la imagen

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _emailController;
  late TextEditingController _userNameController;

  String? _initialEmail;
  String? _initialUserName;
  String? _currentProfileImageBase64; // Almacenará la Base64 actual del usuario

  File? _newProfileImageFile; // Guardará la nueva imagen seleccionada por el usuario

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _userNameController = TextEditingController();
    _loadCurrentProfileData();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _userNameController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null; // Reiniciamos el mensaje de error al intentar cargar
    });

    try {
      final userId = await _authService.getUserIdFromToken();
      if (userId == null) {
        throw Exception('ID de usuario no encontrado. No se pudo cargar el perfil.');
      }

      final userData = await _authService.getUserProfile(userId);

      if (userData != null) {
        setState(() {
          _initialEmail = userData['email'] ?? '';
          _initialUserName = userData['nombreUsuario'] ?? '';
          // Aquí accedes a la imagen como 'foto' o 'Foto' según tu backend
          _currentProfileImageBase64 = userData['foto'] as String?; 

          _emailController.text = _initialEmail!;
          _userNameController.text = _initialUserName!;

          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No se pudieron obtener los datos del perfil.'; // Usando la variable
          _isLoading = false;
        });
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al cargar datos del perfil en EditProfileScreen: $e');
      setState(() {
        _errorMessage = 'Error al cargar perfil: ${e.toString()}'; // Usando la variable
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar perfil: ${e.toString()}')),
      );
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _newProfileImageFile = File(image.path);
        // Opcional: para que se vea la preview de la nueva imagen
        _currentProfileImageBase64 = base64Encode(File(image.path).readAsBytesSync());
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null; // Reiniciamos el mensaje de error al intentar guardar
    });

    try {
      // Solo enviamos los campos que se van a editar
      final success = await _authService.updateProfile(
        email: _emailController.text,
        userName: _userNameController.text,
        newProfileImageFile: _newProfileImageFile, // La nueva imagen File
        currentProfileImageBase64: _currentProfileImageBase64, // La Base64 actual si no se cambió
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado con éxito')),
        );
        Navigator.pop(context, true); // Regresar y pasar 'true' para indicar éxito
      } else {
        setState(() {
          _errorMessage = 'Error al actualizar el perfil. Inténtalo de nuevo.'; // Usando la variable
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar el perfil')),
        );
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al guardar perfil en EditProfileScreen: $e');
      setState(() {
        _errorMessage = 'Error inesperado al guardar perfil: ${e.toString()}'; // Usando la variable
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar perfil: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // Si está cargando
          : _errorMessage != null // Si hay un mensaje de error, muéstralo
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!, // Aquí usamos la variable _errorMessage
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadCurrentProfileData, // Permite al usuario reintentar carga
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9d6d28),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Reintentar Carga'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView( // Si no hay carga ni error, muestra el formulario
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: CircleAvatar(
                            radius: 70,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: (_currentProfileImageBase64 != null && _currentProfileImageBase64!.isNotEmpty)
                                ? MemoryImage(base64Decode(_currentProfileImageBase64!))
                                : null,
                            child: (_currentProfileImageBase64 == null || _currentProfileImageBase64!.isEmpty)
                                ? const Icon(Icons.camera_alt, size: 50, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // TextFormField para Nombre de Usuario con decoración
                        TextFormField(
                          controller: _userNameController,
                          decoration: InputDecoration(
                            labelText: 'Nombre de Usuario',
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
                            prefixIcon: const Icon(Icons.person, color: Color(0xFF9d6d28)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, introduce un nombre de usuario';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        // TextFormField para Email con decoración
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Email',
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
                              return 'Por favor, introduce tu email';
                            }
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                              return 'Introduce un email válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9d6d28),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('Guardar Cambios'),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}