class UserProfile {
  final int? id;
  final String? userName;
  final String? email;
  final String? nombreCompleto;
  final String? apellido;
  final String? numeroContacto;
  final String? documento;
  final String? tipoDocumento;
  final String? barrio;
  final String? direccion;
  final String? foto; // Cambiado a 'foto' para coincidir con la API

  UserProfile({
    this.id,
    this.userName,
    this.email,
    this.nombreCompleto,
    this.apellido,
    this.numeroContacto,
    this.documento,
    this.tipoDocumento,
    this.barrio,
    this.direccion,
    this.foto,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      userName: json['nombreUsuario'] ?? '',
      email: json['email'] ?? '',
      nombreCompleto: json['nombreCompleto'] ?? '',
      apellido: json['apellido'] ?? '',
      numeroContacto: json['numeroContacto'] ?? '',
      documento: json['documento'] ?? '',
      tipoDocumento: json['tipoDocumento'] ?? '',
      barrio: json['barrio'] ?? '',
      direccion: json['direccion'] ?? '',
      foto: json['foto'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombreUsuario': userName,
      'email': email,
      'nombreCompleto': nombreCompleto,
      'apellido': apellido,
      'numeroContacto': numeroContacto,
      'documento': documento,
      'tipoDocumento': tipoDocumento,
      'barrio': barrio,
      'direccion': direccion,
      'foto': foto,
    };
  }
}