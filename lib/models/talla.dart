// talla_model.dart
class TallaModel {
  final int? id_Talla;
  final String? nombre_Talla;
  final String? descripcion;

  TallaModel({
    this.id_Talla,
    this.nombre_Talla,
    this.descripcion,
  });

  factory TallaModel.fromJson(Map<String, dynamic> json) {
    return TallaModel(
      id_Talla: json['id_Talla'],
      nombre_Talla: json['nombre_Talla'],
      descripcion: json['descripcion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_Talla': id_Talla,
      'nombre_Talla': nombre_Talla,
      'descripcion': descripcion,
    };
  }
}