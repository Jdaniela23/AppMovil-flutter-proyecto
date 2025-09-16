// Archivo: screens/compras_admin_screen.dart
import 'package:flutter/material.dart';
import 'package:proyecto_final/models/compra.dart';
import 'package:proyecto_final/services/compra_service.dart';
import 'package:proyecto_final/screen/detalle_compra_screen.dart';
import 'package:proyecto_final/screen/add_compra_screen.dart';
import 'package:proyecto_final/screen/editar_compra_screen.dart';
import 'package:intl/intl.dart'; // ✅ Import necesario para formatear moneda

class ComprasAdminScreen extends StatefulWidget {
  const ComprasAdminScreen({Key? key}) : super(key: key);

  @override
  State<ComprasAdminScreen> createState() => _ComprasAdminScreenState();
}

class _ComprasAdminScreenState extends State<ComprasAdminScreen> {
  final ComprasService _comprasService = ComprasService();
  final TextEditingController _searchController = TextEditingController();

  List<Compra> _allCompras = [];
  List<Compra> _filteredCompras = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCompras();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCompras() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final compras = await _comprasService.getCompras();
      setState(() {
        _allCompras = compras;
        _filterCompras(_searchController.text);
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar las compras: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterCompras(String query) {
    final lowerCaseQuery = query.toLowerCase();
    setState(() {
      if (lowerCaseQuery.isEmpty) {
        _filteredCompras = _allCompras;
      } else {
        _filteredCompras = _allCompras.where((compra) {
          final formattedDate = compra.fecha.length >= 10 ? compra.fecha.substring(0, 10) : '';
          final estado = compra.estado.toLowerCase();
          final idCompra = compra.idCompra?.toString().toLowerCase() ?? '';
          final proveedorNombre = compra.proveedor?.nombre?.toLowerCase() ?? '';
          return estado.contains(lowerCaseQuery) ||
              formattedDate.contains(lowerCaseQuery) ||
              idCompra.contains(lowerCaseQuery) ||
              proveedorNombre.contains(lowerCaseQuery);
        }).toList();
      }
    });
  }

  Future<void> _anularCompra(int id) async {
    final bool confirmacion = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Anulación'),
        content: const Text('¿Estás seguro de que quieres anular esta compra?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Anular', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (confirmacion) {
      setState(() {
        _isLoading = true;
      });
      try {
        await _comprasService.anularCompra(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compra anulada con éxito.')),
        );
        _fetchCompras();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al anular la compra: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Formateador de moneda en pesos colombianos
    final currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestión Compras 🛒',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Buscar por ID, estado, fecha o proveedor',
                  prefixIcon: const Icon(Icons.search, color: Colors.black54),
                  border: const OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                  enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.black, width: 2.0)),
                  filled: true,
                  fillColor: const Color.fromARGB(255, 255, 255, 255),
                ),
                onChanged: _filterCompras,
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red, fontSize: 16),
                            ),
                          ),
                        )
                      : _filteredCompras.isEmpty
                          ? const Center(child: Text('No hay compras para mostrar.'))
                          : ListView.builder(
                              itemCount: _filteredCompras.length,
                              itemBuilder: (context, index) {
                                final compra = _filteredCompras[index];
                                final formattedDate = compra.fecha.length >= 10 ? compra.fecha.substring(0, 10) : 'Sin fecha';
                                
                                final isAnulada = compra.estado.toLowerCase() == 'anulado';
                                final iconColor = isAnulada ? const Color.fromARGB(255, 236, 231, 231) : Colors.blue;
                                final textColor = isAnulada ? Colors.grey[700] : Colors.black;
                                final subtitleColor = isAnulada ? Colors.grey[600] : Colors.black54;

                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
                                    leading: CircleAvatar(
                                      backgroundColor: iconColor.withOpacity(0.1),
                                      radius: 25,
                                      child: Icon(Icons.shopping_cart, color: iconColor),
                                    ),
                                    title: Text(
                                      'ID: ${compra.idCompra}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                        color: textColor,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          'Proveedor: ${compra.proveedor?.nombre ?? 'Desconocido'}',
                                          style: TextStyle(color: subtitleColor),
                                        ),
                                        Text(
                                          'Estado: ${compra.estado}',
                                          style: TextStyle(
                                            color: subtitleColor,
                                            fontWeight: isAnulada ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                        Text(
                                          'Fecha: $formattedDate',
                                          style: TextStyle(color: subtitleColor),
                                        ),
                                        // ✅ Total formateado correctamente
                                        Text(
                                          'Total: ${currencyFormat.format(compra.total)}',
                                          style: TextStyle(
                                            color: isAnulada ? subtitleColor : Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => DetalleCompraScreen(idCompra: compra.idCompra!),
                                        ),
                                      );
                                    },
                                    trailing: PopupMenuButton<String>(
                                      icon: Icon(
                                        Icons.more_vert,
                                        color: isAnulada ? Colors.grey : Colors.black54,
                                      ),
                                      onSelected: (value) async {
                                        if (value == 'anular') {
                                          _anularCompra(compra.idCompra!);
                                        } else if (value == 'editar') {
                                          final bool? result = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => EditarCompraScreen(idCompra: compra.idCompra!),
                                            ),
                                          );
                                          if (result == true) {
                                            _fetchCompras();
                                          }
                                        }
                                      },
                                      itemBuilder: (BuildContext context) {
                                        return [
                                          PopupMenuItem<String>(
                                            value: 'editar',
                                            enabled: !isAnulada,
                                            child: Row(
                                              children: [
                                                Icon(Icons.edit, color: !isAnulada ? Colors.blue : Colors.grey[300]),
                                                const SizedBox(width: 8),
                                                Text('Editar Estado', style: TextStyle(color: !isAnulada ? Colors.black : Colors.grey)),
                                              ],
                                            ),
                                          ),
                                          PopupMenuItem<String>(
                                            value: 'anular',
                                            enabled: !isAnulada,
                                            child: Row(
                                              children: [
                                                Icon(Icons.cancel, color: !isAnulada ? Colors.red : Colors.grey[300]),
                                                const SizedBox(width: 8),
                                                Text('Anular', style: TextStyle(color: !isAnulada ? Colors.black : Colors.grey)),
                                              ],
                                            ),
                                          ),
                                        ];
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AgregarCompraScreen(),
            ),
          );
          _fetchCompras();
        },
        backgroundColor: const Color(0xFF9d6d28),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
