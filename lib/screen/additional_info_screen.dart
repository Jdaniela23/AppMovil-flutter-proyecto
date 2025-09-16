import 'package:flutter/material.dart';
import 'package:proyecto_final/services/auth_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:proyecto_final/main.dart';
import 'package:dio/dio.dart';

class AdditionalInfoScreen extends StatefulWidget {
  final String userEmail;
  final String userName;
  final String userPassword;
  final String confirmPassword;

  const AdditionalInfoScreen({
    super.key,
    required this.userEmail,
    required this.userName,
    required this.userPassword,
    required this.confirmPassword,
  });

  @override
  State<AdditionalInfoScreen> createState() => _AdditionalInfoScreenState();
}

class _AdditionalInfoScreenState extends State<AdditionalInfoScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _documentController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // Lista estática para los tipos de documento
  final List<String> _documentTypes = ['C.C', 'C.E', 'Pasaporte', 'T.I'];
  String? _selectedDocumentType;

  // Mapas y listas para los barrios (estos siguen viniendo de la API)
  Map<String, int> _barriosMap = {};
  List<String> _barrios = [];
  String? _selectedBarrio;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    // Inicializa el tipo de documento seleccionado con el primer valor de la lista estática
    _selectedDocumentType = _documentTypes.first;
    // Carga los barrios desde la API
    _loadBarrios();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _documentController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _loadBarrios() async {
    try {
      final fetchedBarriosMap = await _authService.getBarriosWithIds();
      if (mounted) {
        setState(() {
          _barriosMap = fetchedBarriosMap;
          _barrios = fetchedBarriosMap.keys.toList();
          if (_barrios.isNotEmpty) {
            _selectedBarrio = _barrios.first;
          } else {
            _selectedBarrio = null;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error al cargar barrios: ${e.toString()}');
      }
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _handleRegisterFinal() async {
    final String nombreCompleto = _nameController.text.trim();
    final String apellido = _lastNameController.text.trim();
    final String numeroContacto = _phoneController.text.trim();
    final String documento = _documentController.text.trim();
    final String direccion = _addressController.text.trim();
    
    // Obtiene el valor del tipo de documento directamente del Dropdown
    final String? tipoDocumento = _selectedDocumentType;
    // Obtiene el ID del barrio, que sí se carga de la API
    final int? barrioId = _barriosMap[_selectedBarrio];

    if (nombreCompleto.isEmpty ||
        apellido.isEmpty ||
        numeroContacto.isEmpty ||
        documento.isEmpty ||
        tipoDocumento == null ||
        barrioId == null) {
      _showSnackBar('Por favor, completa todos los campos requeridos.');
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF9d6d28)));
      },
    );

    try {
      final Map<String, dynamic> userData = {
        'Email': widget.userEmail,
        'Password': widget.userPassword,
        'ConfirmPassword': widget.confirmPassword,
        'Nombre_Usuario': widget.userName,
        'Nombre_Completo': nombreCompleto,
        'Apellido': apellido,
        'NumeroContacto': numeroContacto,
        'Documento': documento,
        'Tipo_Documento': tipoDocumento, // Se envía el String directamente
        'Id_Barrio': barrioId, // Se envía el ID del barrio
        'Direccion': direccion,
        'Id_Rol': 2,
      };

      if (_profileImage != null) {
        userData['Foto'] = _profileImage;
      }

      final response = await _authService.register(userData);

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      if (response != null && response.containsKey('token')) {
        _showSnackBar('¡Registro exitoso!');
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MyHomePage(title: 'JulietaStreamline Login')),
          (Route<dynamic> route) => false,
        );
      } else if (response != null && response.containsKey('message')) {
        _showSnackBar('Fallo en el registro: ${response['message']}');
      } else {
        _showSnackBar('Respuesta inesperada del servidor.');
      }
    } on DioException catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      String errorMessage = 'Error de conexión. Inténtalo de nuevo.';
      if (e.response != null && e.response!.data != null) {
        errorMessage = e.response!.data.toString();
      }
      _showSnackBar(errorMessage);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _showSnackBar('Error inesperado: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 10),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Bienvenido',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9d6d28),
                ),
              ),
            ),
            Center(
              child: Text(
                'Ingresa la siguiente información por primera vez ✅',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Por favor, llena los siguientes datos:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _nameController,
              label: 'Nombre completo:',
              hint: 'Ingresa tu nombre completo',
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _lastNameController,
              label: 'Apellido:',
              hint: 'Ingresa tu apellido',
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _phoneController,
              label: 'Número de contacto:',
              hint: 'Ingresa tu número de contacto',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            _buildDropdownField(
              label: 'Tipo de documento:',
              value: _selectedDocumentType,
              items: _documentTypes,
              hint: 'Selecciona tipo de documento',
              onChanged: (String? newValue) {
                setState(() {
                  _selectedDocumentType = newValue;
                });
              },
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _documentController,
              label: 'Documento:',
              hint: 'Ingresa tu número de documento',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            _buildDropdownField(
              label: 'Selecciona un barrio:',
              value: _selectedBarrio,
              items: _barrios,
              hint: 'Selecciona tu barrio',
              onChanged: (String? newValue) {
                setState(() {
                  _selectedBarrio = newValue;
                });
              },
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _addressController,
              label: 'Dirección:',
              hint: 'Ingresa tu dirección',
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF9d6d28).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF9d6d28)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt, color: Color(0xFF9d6d28)),
                    const SizedBox(width: 10),
                    Text(
                      _profileImage == null ? 'Subir foto de perfil' : 'Foto seleccionada',
                      style: const TextStyle(
                        color: Color(0xFF9d6d28),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_profileImage != null)
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: FileImage(_profileImage!),
                    backgroundColor: Colors.grey.shade200,
                  ),
                ),
              ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _handleRegisterFinal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9d6d28),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  'Guardar',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          cursorColor: const Color(0xFF9d6d28),
          decoration: InputDecoration(
            hintText: hint,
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
            contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF9d6d28)),
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              hint: Text(hint),
              value: value,
              items: items.map<DropdownMenuItem<String>>((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}