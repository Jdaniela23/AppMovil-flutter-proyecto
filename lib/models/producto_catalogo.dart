class ProductoCatalogo {
  final int? id_Producto;
  final int? id_Categoria_Producto;
  final String? nombre_Producto;
  final String? descripcion;
  final bool? estado_Producto;
  final int? stock_Total;
  final double? precio;
  final String? marca_Producto;

  ProductoCatalogo({
    required this.id_Producto,
    required this.id_Categoria_Producto,
    required this.nombre_Producto,
    this.descripcion,
    required this.estado_Producto,
    required this.stock_Total,
    required this.precio,
    required this.marca_Producto,
  });

  factory ProductoCatalogo.fromJson(Map<String, dynamic> json) {
    return ProductoCatalogo(
      id_Producto: json['id_Producto'] as int,
      id_Categoria_Producto: json['id_Categoria_Producto'] as int,
      nombre_Producto: json['nombre_Producto'] as String,
      descripcion: json['descripcion'] as String?,
      estado_Producto: json['estado_Producto'] as bool,
      stock_Total: json['stock_Total'] as int,
      precio: (json['precio'] as num).toDouble(),
      marca_Producto: json['marca_Producto'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_Producto': id_Producto,
      'id_Categoria_Producto': id_Categoria_Producto,
      'nombre_Producto': nombre_Producto,
      'descripcion': descripcion,
      'estado_Producto': estado_Producto,
      'stock_Total': stock_Total,
      'precio': precio,
      'marca_Producto': marca_Producto,
    };
  }
}
