import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:proyecto_final/models/pedido.dart';
import 'package:proyecto_final/screen/detalle_pedido_screen.dart'; // Importa la pantalla de detalles

class PedidoHistorial extends StatelessWidget {
  final List<Pedido> pedidos;

  const PedidoHistorial({super.key, required this.pedidos});

  @override
  Widget build(BuildContext context) {
    // Formateador de moneda en pesos colombianos con símbolo $
    final NumberFormat currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0, // sin decimales
    );

    if (pedidos.isEmpty) {
      return const Center(
        child: Text(
          'No hay pedidos en el historial.',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const Icon(Icons.history, color: Color(0xFF9d6d28)),
            title: Text(
              'Pedido #${pedido.idPedido}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Total: ${pedido.total != null ? currencyFormat.format(pedido.total! * 100) : 'N/A'}',
                ),
                Text('Estado: ${pedido.estadoPedido ?? 'N/A'}'),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Navegar a la pantalla de detalles del pedido al tocar el Card
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetallePedidoScreen(pedido: pedido),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
