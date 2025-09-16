import 'dart:convert';
import 'package:http/http.dart' as http;

/// Envía un JSON de prueba a la API para crear una compra.
Future<void> crearCompra() async {
  print('UG: Enviando JSON de prueba a la API...');

  // URL del endpoint de la API para crear una compra.
  final String apiUrl = 'http://192.168.1.7:5282/api/Compras';

  // Objeto con los datos de la compra
  // Nota: Ya no está anidado dentro de un objeto "compras"
  final Map<String, dynamic> compra = {
    // IMPORTANTE: Asegúrate de que este ID de proveedor exista en tu base de datos
 
 
  "id_Compra": 28,
  "id_Proveedor": 1,
  "detalleCompras": [
    {
      "id_Detalle_Compra": 73,
      "id_Compra": 28,
      "cantidad": 5,
      "precio_Unitario": 12000.00,
      "subtotal_Producto": 60000.00,
      "compra": null,
      "id_Producto": 1
    },
    {
      "id_Detalle_Compra": 0,
      "id_Compra": 0,
      "cantidad": 10,
      "precio_Unitario": 12000.00,
      "subtotal_Producto": 120000.00,
      "compra": null,
      "id_Producto": 1
    }
  ],
  "fecha_Compra_Proveedor": "2025-09-15T16:30:00.000Z",
  "fecha_Registro": "2025-09-15T16:30:00.000Z",
  "forma_Pago": "Efectivo",
  "estado": "Pendiente",
  "subtotal": 180000.00,
  "descuento": 0.0,
  "iva": 28800.00,
  "total": 208800.00
}
;


  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
      },
      // Enviamos el objeto 'compra' directamente, sin envoltorios.
      body: jsonEncode(compra),
    );

    print('DEBUG: JSON a enviar: ${jsonEncode(compra)}');
    print('DEBUG: Código de estado de la respuesta: ${response.statusCode}');
    print('DEBUG: Cuerpo de la respuesta: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('ÉXITO: Compra creada correctamente.');
    } else {
      print('ERROR: Fallo al crear la compra. La API devolvió un código de estado: ${response.statusCode}');
      print('DETALLES DEL ERROR: ${response.body}');
    }
  } catch (e) {
    print('ERROR: Ocurrió un error al enviar la solicitud: $e');
  }
}

// Punto de entrada del script
void main() async {
  await crearCompra();
}
