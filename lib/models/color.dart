// color_model.dart
class ColorModel {
  final int? id_Color;
  final String? nombre_Color;
  final String? descripcion;

  ColorModel({
    this.id_Color,
    this.nombre_Color,
    this.descripcion,
  });

  factory ColorModel.fromJson(Map<String, dynamic> json) {
    return ColorModel(
      id_Color: json['id_Color'],
      nombre_Color: json['nombre_Color'],
      descripcion: json['descripcion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_Color': id_Color,
      'nombre_Color': nombre_Color,
      'descripcion': descripcion,
    };
  }
}
