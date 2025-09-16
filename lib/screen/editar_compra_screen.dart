// Archivo: screens/editar_compra_screen.dart
import 'package:flutter/material.dart';
import 'package:proyecto_final/models/compra.dart';
import 'package:proyecto_final/services/compra_service.dart';

class EditarCompraScreen extends StatefulWidget {
  final int idCompra;

  // Opcional: Si tienes el objeto de la compra, puedes pasarlo
  // para evitar la primera llamada a la API.
  final Compra? compra;

  const EditarCompraScreen({Key? key, required this.idCompra, this.compra}) : super(key: key);

  @override
  _EditarCompraScreenState createState() => _EditarCompraScreenState();
}

class _EditarCompraScreenState extends State<EditarCompraScreen> {
  final ComprasService _comprasService = ComprasService();
  final List<String> _estados = ['Activo', 'En Proceso', 'Finalizado']; // Ajusta a tus estados
  String? _selectedEstado;
  late Future<Compra> _compraFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Si la compra no se pasó como parámetro, la buscamos
    if (widget.compra == null) {
      _compraFuture = _comprasService.getCompraCompleta(widget.idCompra);
    } else {
      _compraFuture = Future.value(widget.compra!);
    }
  }

  void _actualizarEstado() async {
    if (_selectedEstado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un estado para actualizar.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Llamada al servicio con el nuevo formato.
      // Ya no se usa el DTO.
      await _comprasService.updateCompraEstado(widget.idCompra, _selectedEstado!);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estado de la compra actualizado con éxito.')),
      );
      Navigator.pop(context, true); // Retorna 'true' para indicar que hubo un cambio
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar el estado: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Editar Compra #${widget.idCompra}'),
        backgroundColor: Colors.blueAccent,
      ),
      body: FutureBuilder<Compra>(
        future: _compraFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final compra = snapshot.data!;
            // Si el estado no ha sido seleccionado, inicialízalo con el estado actual
            _selectedEstado ??= compra.estado;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información General',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          Text('Proveedor: ${compra.proveedor?.nombre ?? "N/A"}'),
                          const SizedBox(height: 5),
                          Text('Fecha: ${compra.fecha.split('T')[0]}'),
                          const SizedBox(height: 5),
                          Text('Total: \$${compra.total.toStringAsFixed(2)}'),
                          const SizedBox(height: 5),
                          Text('Estado Actual: ${compra.estado}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Cambiar Estado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Nuevo Estado', border: OutlineInputBorder()),
                    value: _selectedEstado,
                    items: _estados.map((estado) => DropdownMenuItem(value: estado, child: Text(estado))).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedEstado = newValue;
                      });
                    },
                    validator: (value) => value == null ? 'Selecciona un estado' : null,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _actualizarEstado,
                    child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Actualizar Estado'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No se encontraron datos de la compra.'));
          }
        },
      ),
    );
  }
}