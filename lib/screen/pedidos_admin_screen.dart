import 'package:flutter/material.dart';
import 'package:proyecto_final/models/pedido.dart';
import 'package:proyecto_final/models/usuario.dart';
import 'package:proyecto_final/services/pedido_service.dart';
import 'package:proyecto_final/screen/detalle_pedido_screen.dart';
import 'package:proyecto_final/screen/add_pedido_screen.dart';
import 'package:intl/intl.dart';

class PedidosAdminScreen extends StatefulWidget {
  const PedidosAdminScreen({Key? key}) : super(key: key);

  @override
  State<PedidosAdminScreen> createState() => _PedidosAdminScreenState();
}

class _PedidosAdminScreenState extends State<PedidosAdminScreen> {
  final PedidoService _pedidoService = PedidoService();
  final TextEditingController _searchController = TextEditingController();
  List<Pedido> _allPedidos = [];
  Map<String, Usuario?> _usersMap = {};
  List<Pedido> _filteredPedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedidos();
  }

  // ✅ Función corregida para mostrar correctamente los montos en pesos colombianos
  String _formatNumber(dynamic number) {
    if (number == null) return '\$ 0';

    double value;
    if (number is int) {
      value = number.toDouble();
    } else if (number is double) {
      value = number;
    } else {
      return '\$ 0';
    }

    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0, // sin decimales
    );

    return formatter.format(value);
  }

  Future<void> _loadPedidos() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final pedidos = await _pedidoService.getPedidosAdmin();
      _allPedidos = pedidos;
      await _fetchUsersForPedidos(pedidos);
      _filterPedidos(_searchController.text);
    } catch (e) {
      print('Error al cargar pedidos: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUsersForPedidos(List<Pedido> pedidos) async {
    final userIds = pedidos.map((p) => p.idUsuario).whereType<String>().toSet();
    for (var userId in userIds) {
      if (!_usersMap.containsKey(userId)) {
        try {
          final usuario = await _pedidoService.getUsuario(userId);
          _usersMap[userId] = usuario;
        } catch (e) {
          _usersMap[userId] = null;
          print('Error al cargar usuario $userId: $e');
        }
      }
    }
  }

  void _anularPedido(Pedido pedido) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Anular Pedido'),
        content: const Text(
          '¿Estás seguro de que quieres anular este pedido? Esta acción es irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      if (pedido.idPedido != null) {
        bool exito = await _pedidoService.actualizarEstadoPedido(
          pedido.idPedido!,
          'Anulado',
        );
        if (exito) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pedido anulado con éxito')),
          );
          _loadPedidos();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al anular el pedido')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se puede anular un pedido sin ID.')),
        );
      }
    }
  }

  void _actualizarEstado(String idPedido, String nuevoEstado) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cambiar Estado a "$nuevoEstado"'),
        content: Text(
          '¿Estás seguro de que quieres cambiar el estado de este pedido a "$nuevoEstado"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      bool exito = await _pedidoService.actualizarEstadoPedido(
        idPedido,
        nuevoEstado,
      );
      if (exito) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado actualizado con éxito')),
        );
        _loadPedidos();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar el estado')),
        );
      }
    }
  }

  void _filterPedidos(String query) {
    if (query.isEmpty) {
      _filteredPedidos = _allPedidos;
    } else {
      final lowerCaseQuery = query.toLowerCase();
      _filteredPedidos = _allPedidos.where((pedido) {
        final idMatch = pedido.idPedido?.toLowerCase().contains(lowerCaseQuery) ?? false;
        final user = _usersMap[pedido.idUsuario];
        final userMatch = user?.nombre.toLowerCase().contains(lowerCaseQuery) ?? false;
        final estadoMatch = pedido.estadoPedido?.toLowerCase().contains(lowerCaseQuery) ?? false;
        return idMatch || userMatch || estadoMatch;
      }).toList();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestión de Pedidos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar pedidos...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filterPedidos,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPedidos.isEmpty
                    ? const Center(child: Text('No hay pedidos para mostrar.'))
                    : ListView.builder(
                        itemCount: _filteredPedidos.length,
                        itemBuilder: (context, index) {
                          final pedido = _filteredPedidos[index];
                          final user = _usersMap[pedido.idUsuario];
                          final nombreUsuario = user?.nombre ?? 'N/A';
                          final bool isAnulado = pedido.estadoPedido == 'Anulado';

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: ListTile(
                              leading: const Icon(
                                Icons.shopping_bag_outlined,
                                color: Color.fromARGB(255, 8, 8, 8),
                              ),
                              title: Text('Pedido #${pedido.idPedido ?? 'N/A'}'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Usuario: $nombreUsuario'),
                                  Text('Estado: ${pedido.estadoPedido ?? 'N/A'}'),
                                  Text('Total: ${_formatNumber(pedido.total ?? 0)}'),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PopupMenuButton<String>(
                                    onSelected: isAnulado
                                        ? null
                                        : (String result) {
                                            if (pedido.idPedido != null) {
                                              _actualizarEstado(pedido.idPedido!, result);
                                            }
                                          },
                                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                                      const PopupMenuItem<String>(
                                        value: 'Completado',
                                        child: Text('Completado'),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'Enviado',
                                        child: Text('Enviado'),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'Pendiente',
                                        child: Text('Pendiente'),
                                      ),
                                      const PopupMenuItem<String>(
                                        value: 'En proceso',
                                        child: Text('En proceso'),
                                      ),
                                    ],
                                    icon: Icon(Icons.edit, color: isAnulado ? Colors.grey : Colors.blue),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.cancel, color: isAnulado ? Colors.grey : Colors.red),
                                    onPressed: isAnulado ? null : () => _anularPedido(pedido),
                                  ),
                                ],
                              ),
                              onTap: () {
                                if (pedido.idPedido != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetallePedidoScreen(pedido: pedido),
                                    ),
                                  ).then((_) => _loadPedidos());
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPedidoScreen()),
          ).then((result) {
            if (result == true) _loadPedidos();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
