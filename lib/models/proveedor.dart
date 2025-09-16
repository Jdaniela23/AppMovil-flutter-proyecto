class Proveedor {
  final int idProveedor;
  final String nombre;
  final String telefono;
  final String email;
  final String direccion;
  final String ciudad;
  final String estado;

  Proveedor({
    required this.idProveedor,
    required this.nombre,
    required this.telefono,
    required this.email,
    required this.direccion,
    required this.ciudad,
    required this.estado,
  });

  // Factory constructor para crear una instancia de Proveedor desde un mapa JSON.
  factory Proveedor.fromJson(Map<String, dynamic> json) {
    // Primero, obtenemos el valor booleano y lo convertimos a String
    final bool estadoBool = json['estado'] as bool;
    final String estadoTexto = estadoBool ? 'Activo' : 'Inactivo';

    return Proveedor(
      idProveedor: json['idProveedor'] as int,
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String,
      email: json['email'] as String,
      direccion: json['direccion'] as String,
      ciudad: json['ciudad'] as String,
      estado: estadoTexto, // Asignamos el String convertido
    );
  }

  // Método para convertir una instancia de Proveedor en un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'idProveedor': idProveedor,
      'nombre': nombre,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
      'ciudad': ciudad,
      'estado': estado,
    };
  }
}
