class Usuario {
  final String id;
  final String nombre;
  final String? telefonoUsuario;
  final String? apellido;
  final String? email;

  Usuario({
    required this.id, 
    required this.nombre, 
    this.telefonoUsuario, 
    this.apellido,
    this.email,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id_Usuario']?.toString() ?? '',
      nombre: json['nombre_Completo'] ?? '',
      // Se corrigió el nombre de la clave para que coincida con el JSON de la API
      telefonoUsuario: json['numeroContacto']?.toString(),
      apellido: json['apellido'],
      email: json['email'],
    );
  }
}
