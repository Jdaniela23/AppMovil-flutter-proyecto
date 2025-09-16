// Archivo: models/update_compra_dto.dart
class UpdateCompraDto {
  final int idCompra; // <-- Asegúrate de que este nombre sea correcto
  final String estado;

  UpdateCompraDto({
    required this.idCompra, // <-- Y que esté aquí en el constructor
    required this.estado,
  });

  Map<String, dynamic> toJson() {
    return {
      'IdCompra': idCompra,
      'Estado': estado,
    };
  }
}