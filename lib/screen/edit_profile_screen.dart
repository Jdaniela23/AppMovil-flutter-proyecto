import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';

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
  String? _currentProfileImageBase64; // Imagen original del usuario
  File? _newProfileImageFile; // Imagen nueva seleccionada por el usuario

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

  // Cargar datos actuales del perfil
  Future<void> _loadCurrentProfileData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userData = await _authService.getUserProfile();

      if (userData != null) {
        setState(() {
          _initialEmail = userData['email'] ?? '';
          _initialUserName = userData['nombreUsuario'] ?? '';
          _currentProfileImageBase64 = userData['foto'] as String?;

          _emailController.text = _initialEmail!;
          _userNameController.text = _initialUserName!;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No se pudieron obtener los datos del perfil.';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al cargar perfil: $e');
      setState(() {
        _errorMessage = 'Error al cargar perfil: ${e.toString()}';
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar perfil: ${e.toString()}')),
      );
    }
  }

  // Seleccionar nueva imagen
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _newProfileImageFile = File(image.path);
        _currentProfileImageBase64 =
            base64Encode(File(image.path).readAsBytesSync());
      });
    }
  }

  // Guardar cambios en el perfil (todos los campos opcionales)
  Future<void> _saveProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await _authService.updateProfile(
        email: _emailController.text.isNotEmpty ? _emailController.text : null,
        userName: _userNameController.text.isNotEmpty
            ? _userNameController.text
            : null,
        newProfileImageFile: _newProfileImageFile,
        currentProfileImageBase64: _currentProfileImageBase64,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado con éxito')),
        );
        Navigator.pop(context, true);
      } else {
        setState(() {
          _errorMessage = 'Error al actualizar el perfil.';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar el perfil')),
        );
      }
    } catch (e) {
      print('FLUTTER DEBUG: Error al guardar perfil: $e');
      setState(() {
        _errorMessage = 'Error inesperado al guardar perfil: ${e.toString()}';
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
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadCurrentProfileData,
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
              : SingleChildScrollView(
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
                            backgroundImage: _newProfileImageFile != null
                                ? FileImage(_newProfileImageFile!)
                                    as ImageProvider
                                : (_currentProfileImageBase64 != null &&
                                        _currentProfileImageBase64!.isNotEmpty)
                                    ? MemoryImage(
                                        base64Decode(_currentProfileImageBase64!))
                                    : null,
                            child: (_currentProfileImageBase64 == null &&
                                    _newProfileImageFile == null)
                                ? const Icon(Icons.camera_alt,
                                    size: 50, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Nombre de usuario
                        TextFormField(
                          controller: _userNameController,
                          decoration: InputDecoration(
                            labelText: 'Nombre de Usuario',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0)),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Color(0xFF9d6d28), width: 2.0),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            prefixIcon:
                                const Icon(Icons.person, color: Color(0xFF9d6d28)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Email
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0)),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: Color(0xFF9d6d28), width: 2.0),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            prefixIcon:
                                const Icon(Icons.email, color: Color(0xFF9d6d28)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9d6d28),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 15),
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
