import 'package:flutter/material.dart';
import 'package:proyecto_final/models/detalle_pedido.dart';
import 'package:proyecto_final/services/pedido_service.dart';
import 'package:proyecto_final/models/pedido.dart';
import 'package:proyecto_final/models/usuario.dart';
import 'package:proyecto_final/models/producto_catalogo.dart';
import 'package:intl/intl.dart';

class DetallePedidoScreen extends StatefulWidget {
  final Pedido pedido;

  const DetallePedidoScreen({super.key, required this.pedido});

  @override
  State<DetallePedidoScreen> createState() => _DetallePedidoScreenState();
}

class _DetallePedidoScreenState extends State<DetallePedidoScreen> {
  final PedidoService _pedidoService = PedidoService();
  bool _isLoading = true;
  String _error = '';
  Pedido? _pedido;
  Usuario? _usuario;
  List<Map<String, dynamic>> _detallesConProductos = [];

  // Colores del tema dorado
  static const Color primaryGold = Color(0xFF9d6d28);
  static const Color lightGold = Color(0xFFc8996b);
  static const Color darkGold = Color(0xFF6b4a1c);
  static const Color backgroundGold = Color(0xFFF5F1E8);
  static const Color cardBackground = Colors.white;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      if (widget.pedido.idPedido == null) {
        throw Exception('ID de pedido no proporcionado.');
      }

      final pedidoCompleto =
          await _pedidoService.getPedidoById(widget.pedido.idPedido!);
      _pedido = pedidoCompleto;

      if (_pedido!.idUsuario == null) {
        throw Exception('ID de usuario no proporcionado.');
      }

      final usuario = await _pedidoService.getUsuario(_pedido!.idUsuario!);
      if (usuario == null) throw Exception('Usuario no encontrado');
      _usuario = usuario;

      final detalles =
          await _pedidoService.getDetallesPedido(_pedido!.idPedido!);

      List<Map<String, dynamic>> tempDetalles = [];
      for (var detalle in detalles) {
        if (detalle.idProducto != null) {
          final producto =
              await _pedidoService.getProducto(detalle.idProducto!);
          if (producto != null) {
            tempDetalles.add({'detalle': detalle, 'producto': producto});
          }
        }
      }
      _detallesConProductos = tempDetalles;
    } catch (e) {
      _error = 'Error al cargar los detalles: $e';
      print('DEBUG: $_error');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  double _calcularSubtotalTotal() {
    double total = 0.0;
    for (var item in _detallesConProductos) {
      final detalle = item['detalle'] as DetallePedido;
      total += detalle.subtotal ?? 0.0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGold,
      appBar: AppBar(
        title: const Text(
          'Detalles del Pedido',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryGold,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
              ),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildOrderSummaryCard(),
                        const SizedBox(height: 16),
                        _buildUserDetailsCard(),
                        const SizedBox(height: 16),
                        _buildDeliveryDetailsCard(),
                        const SizedBox(height: 24),
                        _buildSectionTitle(
                            'Productos del Pedido', Icons.shopping_bag_outlined),
                        const SizedBox(height: 12),
                        ..._buildProductDetailsList(),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryGold,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: darkGold,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryGold.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Resumen del Pedido',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    primaryGold.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.tag,
              label: 'ID del Pedido:',
              value: '${_pedido?.idPedido ?? 'N/A'}',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.flag_outlined,
              label: 'Estado:',
              value: _pedido?.estadoPedido ?? 'N/A',
              valueColor: _getStatusColor(_pedido?.estadoPedido),
              isBold: true,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.calculate_outlined,
              label: 'Subtotal:',
              value: _currencyFormat.format(_calcularSubtotalTotal()),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryGold, lightGold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.attach_money,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Total:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _currencyFormat.format(_pedido?.total ?? 0),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserDetailsCard() {
    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryGold.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Información del Cliente',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    primaryGold.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.account_circle_outlined,
              label: 'Nombre:',
              value: _usuario?.nombre ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.badge_outlined,
              label: 'Apellido:',
              value: _usuario?.apellido ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.phone_outlined,
              label: 'Teléfono:',
              value: _usuario?.telefonoUsuario ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryDetailsCard() {
    final bool isDomicilio = _pedido?.esDomicilio ?? false;
    final String tipoPedido =
        isDomicilio ? 'Domicilio' : 'Recogida en tienda';
    String fecha = 'N/A';
    String hora = 'N/A';

    if (isDomicilio) {
      fecha = _pedido?.fechaEntregaEsperada != null
          ? DateFormat('dd/MM/yyyy').format(_pedido!.fechaEntregaEsperada!)
          : 'N/A';
      hora = _pedido?.horaEntregaEsperada ?? 'N/A';
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryGold.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isDomicilio ? Icons.delivery_dining : Icons.store_outlined,
                    color: primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Detalles de Entrega',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    primaryGold.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: isDomicilio ? Icons.home_outlined : Icons.store,
              label: 'Tipo de Pedido:',
              value: tipoPedido,
              valueColor: isDomicilio ? Colors.blue[600] : Colors.green[600],
              isBold: true,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Fecha Esperada:',
              value: fecha,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.access_time,
              label: 'Hora Esperada:',
              value: hora,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildProductDetailsList() {
    if (_detallesConProductos.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No hay productos en este pedido.',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return _detallesConProductos.map((item) {
      final detalle = item['detalle'] as DetallePedido;
      final producto = item['producto'] as ProductoCatalogo;
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryGold.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: lightGold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: primaryGold,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      producto.nombre_Producto ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkGold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Mostrar color y talla
              Text(
                'Color: ${detalle.color ?? '-'} | Talla: ${detalle.talla ?? '-'}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: backgroundGold,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _buildProductDetailChip(
                      'Cantidad',
                      '${detalle.cantidad}',
                      Icons.numbers,
                    ),
                    _buildProductDetailChip(
                      'P. Unitario',
                      _currencyFormat.format(detalle.precioUnitario ?? 0),
                      Icons.local_offer,
                    ),
                    _buildProductDetailChip(
                      'Subtotal',
                      _currencyFormat.format(detalle.subtotal ?? 0),
                      Icons.calculate,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildProductDetailChip(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          children: [
            Icon(
              icon,
              size: 16,
              color: primaryGold,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                color: darkGold,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: primaryGold,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? darkGold,
            ),
            softWrap: true,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Color? _getStatusColor(String? status) {
    if (status == null) return null;
    switch (status.toLowerCase()) {
      case 'pendiente':
        return Colors.orange[600];
      case 'en proceso':
        return Colors.blue[600];
      case 'completado':
      case 'finalizado':
        return Colors.green[600];
      case 'cancelado':
        return Colors.red[600];
      default:
        return Colors.grey[600];
    }
  }
}
