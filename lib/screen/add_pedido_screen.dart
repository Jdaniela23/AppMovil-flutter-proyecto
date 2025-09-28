import 'package:flutter/material.dart';
import 'package:proyecto_final/services/pedido_service.dart';
import 'package:proyecto_final/models/crear_pedido_dto.dart';
import 'package:proyecto_final/models/producto_catalogo.dart';
import 'package:proyecto_final/models/detalle_producto.dart';
import 'package:proyecto_final/models/usuario.dart';
import 'package:intl/intl.dart';

class AddPedidoScreen extends StatefulWidget {
  const AddPedidoScreen({Key? key}) : super(key: key);

  @override
  State<AddPedidoScreen> createState() => _AddPedidoScreenState();
}

class _AddPedidoScreenState extends State<AddPedidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final PedidoService _pedidoService = PedidoService();

  List<Usuario> _usuarios = [];
  int? _selectedUsuarioId;

  List<ProductoCatalogo> _productosDisponibles = [];
  Map<int, List<ProductoDetalle>> _productosDetalles = {}; // idProducto -> lista de detalles
  Map<int, int> _productosSeleccionados = {}; // idDetalleProducto -> cantidad

  String _metodoPagoSeleccionado = 'Efectivo';
  bool _domicilio = false;
  DateTime? _fechaEntrega;
  TimeOfDay? _horaEntrega;

  bool _isLoading = true;
  final List<String> _metodosPago = ['Efectivo', 'Tarjeta', 'Transferencia'];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final fetchedUsuarios = await _pedidoService.getUsuarios();
      final fetchedProductos = await _pedidoService.getProductos();

      Map<int, List<ProductoDetalle>> tempDetalles = {};
      for (var producto in fetchedProductos) {
        final detalles = await _pedidoService.getDetallesProducto(producto.id_Producto!);
        tempDetalles[producto.id_Producto!] = detalles;
      }

      setState(() {
        _usuarios = fetchedUsuarios;
        _productosDisponibles = fetchedProductos;
        _productosDetalles = tempDetalles;
        _isLoading = false;
        if (_usuarios.isNotEmpty) {
          _selectedUsuarioId = int.parse(_usuarios.first.id);
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datos: $e')),
      );
    }
  }

  Future<void> _addPedido() async {
    if (_formKey.currentState!.validate() && _selectedUsuarioId != null) {
      final List<CrearDetallePedidoDto> productos = _productosSeleccionados.entries
          .map((entry) => CrearDetallePedidoDto(
                idDetalleProducto: entry.key,
                cantidad: entry.value,
              ))
          .toList();

      if (productos.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, agrega al menos un producto.')),
        );
        return;
      }

      final nuevoPedidoDto = CrearPedidoDto(
        idUsuario: _selectedUsuarioId!,
        metodoPago: _metodoPagoSeleccionado,
        domicilio: _domicilio,
        fechaEntregaEstimada: _domicilio ? _fechaEntrega?.toIso8601String() : null,
        horaEntregaEstimada: _domicilio ? _horaEntrega?.format(context) : null,
        productos: productos,
      );

      final String mensaje = await _pedidoService.crearPedido(nuevoPedidoDto);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));

      if (!mensaje.contains('Error')) {
        Navigator.pop(context, true);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona un usuario y valida los campos.')),
      );
    }
  }

  double get _precioTotal {
    double total = 0.0;
    _productosSeleccionados.forEach((idDetalle, cantidad) {
      final productoDetalle = _productosDetalles.values
          .expand((list) => list)
          .firstWhere((d) => d.idDetalleProducto == idDetalle);
      total += (productoDetalle.producto?.precio ?? 0) * cantidad;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Agregar Nuevo Pedido')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: 'Usuario'),
                      value: _selectedUsuarioId,
                      items: _usuarios.map((Usuario usuario) {
                        return DropdownMenuItem<int>(
                          value: int.parse(usuario.id),
                          child: Text(usuario.nombre),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        setState(() {
                          _selectedUsuarioId = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null) return 'Por favor, selecciona un usuario';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Método de Pago'),
                      value: _metodoPagoSeleccionado,
                      items: _metodosPago.map((String metodo) {
                        return DropdownMenuItem<String>(
                          value: metodo,
                          child: Text(metodo),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _metodoPagoSeleccionado = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('¿Es a domicilio?'),
                        Switch(
                          value: _domicilio,
                          activeColor: const Color(0xFF9d6d28),
                          activeTrackColor: const Color(0xFFd4a96b),
                          onChanged: (bool value) {
                            setState(() {
                              _domicilio = value;
                              if (!value) {
                                _fechaEntrega = null;
                                _horaEntrega = null;
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    if (_domicilio) ...[
                      const SizedBox(height: 16),
                      ListTile(
                        title: Text(
                          _fechaEntrega == null
                              ? 'Seleccionar fecha'
                              : 'Fecha: ${_fechaEntrega!.day}/${_fechaEntrega!.month}/${_fechaEntrega!.year}',
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2028),
                          );
                          if (picked != null && picked != _fechaEntrega) {
                            setState(() => _fechaEntrega = picked);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        title: Text(
                          _horaEntrega == null
                              ? 'Seleccionar hora'
                              : 'Hora: ${_horaEntrega!.format(context)}',
                        ),
                        trailing: const Icon(Icons.access_time),
                        onTap: () async {
                          final TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (picked != null && picked != _horaEntrega) {
                            setState(() => _horaEntrega = picked);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Text(
                      'Productos',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ..._productosDisponibles.map((producto) {
                      final detalles = _productosDetalles[producto.id_Producto] ?? [];
                      return ExpansionTile(
                        title: Text(producto.nombre_Producto ?? ''),
                        subtitle: Text('Precio: \$${(producto.precio ?? 0).toStringAsFixed(0)}'),
                        children: detalles.map((detalle) {
                          final cantidadSeleccionada =
                              _productosSeleccionados[detalle.idDetalleProducto] ?? 0;

                          // Usar color y talla directamente desde la API
                          final colorNombre = detalle.color ?? '-';
                          final tallaNombre = detalle.talla ?? '-';

                          return ListTile(
                            title: Text('Color: $colorNombre | Talla: $tallaNombre'),
                            subtitle: Text('Stock disponible: ${detalle.stock ?? 0}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: () {
                                    setState(() {
                                      if (detalle.idDetalleProducto != null &&
                                          cantidadSeleccionada > 0) {
                                        final nuevaCantidad = cantidadSeleccionada - 1;
                                        if (nuevaCantidad == 0) {
                                          _productosSeleccionados.remove(detalle.idDetalleProducto);
                                        } else {
                                          _productosSeleccionados[detalle.idDetalleProducto!] =
                                              nuevaCantidad;
                                        }
                                      }
                                    });
                                  },
                                ),
                                Text(cantidadSeleccionada.toString()),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: cantidadSeleccionada >= (detalle.stock ?? 0)
                                      ? null
                                      : () {
                                          setState(() {
                                            if (detalle.idDetalleProducto != null) {
                                              _productosSeleccionados.update(
                                                detalle.idDetalleProducto!,
                                                (value) => value + 1,
                                                ifAbsent: () => 1,
                                              );
                                            }
                                          });
                                        },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    }).toList(),
                    const SizedBox(height: 16),
                    Text(
                      'Precio Total: ${currencyFormat.format(_precioTotal)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    // Mostrar productos seleccionados con color y talla
                    ..._productosSeleccionados.entries.map((entry) {
                      final detalle = _productosDetalles.values
                          .expand((list) => list)
                          .firstWhere((d) => d.idDetalleProducto == entry.key);

                      final colorNombre = detalle.color ?? '-';
                      final tallaNombre = detalle.talla ?? '-';
                      final cantidad = entry.value;

                      return Text(
                        '${detalle.producto?.nombre_Producto} - Color: $colorNombre | Talla: $tallaNombre x$cantidad',
                        style: const TextStyle(fontSize: 16),
                      );
                    }).toList(),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _addPedido,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9d6d28),
                       foregroundColor: Colors.white, //color del texto
                      ),
                      child: const Text('Agregar Pedido'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
