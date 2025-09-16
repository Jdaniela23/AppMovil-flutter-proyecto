import 'package:flutter/material.dart';
import 'package:proyecto_final/models/pedido.dart';
import 'package:proyecto_final/screen/detalle_pedido_screen.dart'; // Importa la pantalla de detalles

class PedidoPendiente extends StatelessWidget {
  final List<Pedido> pedidos;

  const PedidoPendiente({super.key, required this.pedidos});

  @override
  Widget build(BuildContext context) {
    if (pedidos.isEmpty) {
      return const Center(
        child: Text(
          'No hay pedidos pendientes.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const Icon(Icons.access_time, color: Color(0xFF9d6d28)),
            title: Text(
              'Pedido #${pedido.idPedido}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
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
