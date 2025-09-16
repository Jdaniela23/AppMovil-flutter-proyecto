class Producto {
  final int? idProducto;
  final int? idCategoriaProducto;
  final String? nombreProducto;
  final String? descripcionProducto;
  final bool? estadoProducto;
  final int? stock;
  final double? precio;
  final DateTime? fechaCreacion;
  final String? marcaProducto;

  Producto({
    
    this.idProducto,
    this.idCategoriaProducto,
    this.nombreProducto,
    this.descripcionProducto,
    this.estadoProducto,
    this.stock,
    this.precio,
    this.fechaCreacion,
    this.marcaProducto,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      // CORRECCIÓN: Usamos un cast nulo (as int?)
      idProducto: json['id_Producto'] as int?,
      // CORRECCIÓN: Usamos un cast nulo y verificamos la clave
      idCategoriaProducto: json.containsKey('id_Categoria_Producto') && json['id_Categoria_Producto'] != null
          ? json['id_Categoria_Producto'] as int?
          : null,
      nombreProducto: json.containsKey('nombre_Producto') && json['nombre_Producto'] is String
          ? json['nombre_Producto'] as String?
          : null,
      descripcionProducto: json.containsKey('descripcion_Producto') && json['descripcion_Producto'] is String
          ? json['descripcion_Producto'] as String?
          : null,
      estadoProducto: json.containsKey('estado_Producto') && json['estado_Producto'] is bool
          ? json['estado_Producto'] as bool?
          : null,
      // CORRECCIÓN: Usamos la clave 'stock' del JSON y verificamos nulidad
      stock: json.containsKey('stock') && json['stock'] != null
          ? json['stock'] as int?
          : null,
      precio: json.containsKey('precio') && json['precio'] != null
          ? (json['precio'] as num).toDouble()
          : null,
      fechaCreacion: json.containsKey('fecha_Creacion') && json['fecha_Creacion'] != null
          ? DateTime.parse(json['fecha_Creacion'] as String)
          : null,
      marcaProducto: json.containsKey('marca_Producto') && json['marca_Producto'] is String
          ? json['marca_Producto'] as String?
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_Producto': idProducto,
      'id_Categoria_Producto': idCategoriaProducto,
      'nombre_Producto': nombreProducto,
      'descripcion_Producto': descripcionProducto,
      'estado_Producto': estadoProducto,
      // CORRECCIÓN: Usamos la clave correcta 'stock'
      'stock': stock,
      'precio': precio,
      'fecha_Creacion': fechaCreacion?.toIso8601String(),
      'marca_Producto': marcaProducto,
    };
  }
}