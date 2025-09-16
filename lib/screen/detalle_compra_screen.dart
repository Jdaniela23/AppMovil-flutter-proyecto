import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:proyecto_final/models/compra.dart';
import 'package:proyecto_final/services/compra_service.dart';

class DetalleCompraScreen extends StatefulWidget {
  final int idCompra;

  const DetalleCompraScreen({Key? key, required this.idCompra}) : super(key: key);

  @override
  _DetalleCompraScreenState createState() => _DetalleCompraScreenState();
}

class _DetalleCompraScreenState extends State<DetalleCompraScreen> {
  late Future<Compra> _compraFuture;
  final ComprasService _comprasService = ComprasService();

  // Colores del tema dorado
  static const Color primaryGold = Color(0xFF9d6d28);
  static const Color lightGold = Color(0xFFc8996b);
  static const Color darkGold = Color(0xFF6b4a1c);
  static const Color backgroundGold = Color(0xFFF5F1E8);
  static const Color cardBackground = Colors.white;

  // Formateador de moneda para pesos colombianos
  final NumberFormat monedaFormat = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _compraFuture = _comprasService.getCompraCompleta(widget.idCompra);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGold,
      appBar: AppBar(
        title: Text(
          'Detalle de Compra #${widget.idCompra}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryGold,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Compra>(
        future: _compraFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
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
                    'Error: ${snapshot.error}',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final compra = snapshot.data!;
            final subtotalDetalles = compra.detalles.fold<double>(
                0.0, (sum, detalle) => sum + (detalle.subtotalProducto ?? 0.0));
            final ivaCalculado = subtotalDetalles * 0.16;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // INFORMACIÓN GENERAL
                  _buildSectionTitle('Información General', Icons.info_outline),
                  const SizedBox(height: 12),
                  _buildInfoCard(compra),

                  const SizedBox(height: 24),

                  // DETALLES DE PRODUCTOS
                  _buildSectionTitle('Detalles de Productos', Icons.shopping_cart_outlined),
                  const SizedBox(height: 12),
                  ...compra.detalles.map((detalle) => _buildProductCard(detalle)),

                  const SizedBox(height: 24),

                  // RESUMEN DE LA COMPRA
                  _buildSectionTitle('Resumen de la Compra', Icons.receipt_long_outlined),
                  const SizedBox(height: 12),
                  _buildSummaryCard(subtotalDetalles, ivaCalculado, compra.total),
                ],
              ),
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No se encontraron detalles para esta compra.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }
        },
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

  Widget _buildInfoCard(Compra compra) {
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
            _buildInfoRow(
              icon: Icons.business,
              label: 'Proveedor:',
              value: compra.proveedor?.nombre ?? "Sin proveedor",
              isBold: true,
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 24),
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'Fecha:',
              value: compra.fecha,
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 24),
            _buildInfoRow(
              icon: Icons.attach_money,
              label: 'Total:',
              value: monedaFormat.format(compra.total),
              valueColor: primaryGold,
              isBold: true,
            ),
            const Divider(color: Color(0xFFE0E0E0), height: 24),
            _buildInfoRow(
              icon: Icons.flag,
              label: 'Estado:',
              value: compra.estado,
              valueColor: compra.estado == 'Finalizada' ? Colors.green[600] : Colors.orange[600],
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic detalle) {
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
                    detalle.producto?.nombreProducto ?? "Producto desconocido",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkGold,
                    ),
                  ),
                ),
              ],
            ),
            if (detalle.producto?.marcaProducto != null) ...[
              const SizedBox(height: 8),
              Text(
                'Marca: ${detalle.producto!.marcaProducto}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (detalle.producto?.descripcionProducto != null) ...[
              const SizedBox(height: 4),
              Text(
                'Descripción: ${detalle.producto!.descripcionProducto}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundGold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDetailChip(
                    'Cantidad',
                    '${detalle.cantidad?.toStringAsFixed(0) ?? "0"}',
                    Icons.numbers,
                  ),
                  _buildDetailChip(
                    'Precio',
                    monedaFormat.format(detalle.precioUnitario ?? 0.0),
                    Icons.local_offer,
                  ),
                  _buildDetailChip(
                    'Subtotal',
                    monedaFormat.format(detalle.subtotalProducto ?? 0.0),
                    Icons.calculate,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip(String label, String value, IconData icon) {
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
                fontSize: 12,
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

  Widget _buildSummaryCard(double subtotal, double iva, double total) {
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
          children: [
            _buildSummaryRow('Subtotal:', monedaFormat.format(subtotal)),
            const SizedBox(height: 12),
            _buildSummaryRow('IVA (16%):', monedaFormat.format(iva)),
            const SizedBox(height: 16),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    primaryGold.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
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
                  const Text(
                    'Total:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    monedaFormat.format(total),
                    style: const TextStyle(
                      fontSize: 20,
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

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? darkGold : Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? primaryGold : darkGold,
          ),
        ),
      ],
    );
  }
}