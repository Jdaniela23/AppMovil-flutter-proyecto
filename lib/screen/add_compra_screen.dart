// Archivo: screens/agregar_compra_screen.dart
import 'package:flutter/material.dart';
import 'package:proyecto_final/models/producto.dart';
import 'package:proyecto_final/models/proveedor.dart';
import 'package:proyecto_final/services/compra_service.dart';
import 'package:proyecto_final/models/detalle_compra.dart';
import 'package:proyecto_final/models/crear_compra_dto.dart';
import 'package:proyecto_final/models/crear_detalle_compra_dto.dart';

class AgregarCompraScreen extends StatefulWidget {
  const AgregarCompraScreen({Key? key}) : super(key: key);

  @override
  _AgregarCompraScreenState createState() => _AgregarCompraScreenState();
}

class _AgregarCompraScreenState extends State<AgregarCompraScreen> {
  final _formKey = GlobalKey<FormState>();
  final _detalleFormKey = GlobalKey<FormState>();

  final _cantidadController = TextEditingController();
  final _precioUnitarioController = TextEditingController();

  final _fechaController = TextEditingController();
  final _subtotalController = TextEditingController(text: '0.00');
  final _descuentoTotalController = TextEditingController(text: '0.00');
  final _ivaController = TextEditingController(text: '0.00');
  final _totalController = TextEditingController(text: '0.00');

  List<DetalleCompra> _detallesCompra = [];
  late Future<List<Producto>> _productosFuture;
  late Future<List<Proveedor>> _proveedoresFuture;
  Producto? _selectedProduct;
  Proveedor? _selectedProveedor;
  String? _selectedFormaPago;

  final List<String> _formasPago = ['Efectivo', 'Tarjeta', 'Transferencia'];

  @override
  void initState() {
    super.initState();
    _productosFuture = ComprasService().getProductos();
    _proveedoresFuture = ComprasService().getProveedores();
    _fechaController.text = DateTime.now().toLocal().toString().split(' ')[0];
    _descuentoTotalController.addListener(_calcularTotales);
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _precioUnitarioController.dispose();
    _descuentoTotalController.removeListener(_calcularTotales);
    _descuentoTotalController.dispose();
    _fechaController.dispose();
    _subtotalController.dispose();
    _ivaController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  void _agregarDetalle() {
    if (_detalleFormKey.currentState!.validate()) {
      final int cantidad = int.tryParse(_cantidadController.text) ?? 0;
      final double precioUnitario =
          double.tryParse(_precioUnitarioController.text) ?? 0.0;

      if (_selectedProduct != null) {
        final subtotalCalculado = cantidad * precioUnitario;

        final nuevoDetalle = DetalleCompra(
          idProducto: _selectedProduct!.idProducto,
          nombreProducto: _selectedProduct!.nombreProducto,
          cantidad: cantidad.toDouble(),
          precioUnitario: precioUnitario,
          subtotalProducto: subtotalCalculado,
          idCompra: null,
          idDetalleCompra: null,
        );

        setState(() {
          _detallesCompra.add(nuevoDetalle);
          _calcularTotales();
          _detalleFormKey.currentState!.reset();
          _cantidadController.clear();
          _precioUnitarioController.clear();
          _selectedProduct = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${nuevoDetalle.nombreProducto} agregado con éxito'),
          ),
        );
      }
    }
  }

  void _calcularTotales() {
    double subtotal = 0.0;
    for (var detalle in _detallesCompra) {
      subtotal += detalle.subtotalProducto ?? 0.0;
    }
    final descuento = double.tryParse(_descuentoTotalController.text) ?? 0.0;
    final subtotalConDescuento = subtotal - descuento;
    final iva = subtotalConDescuento > 0 ? subtotalConDescuento * 0.16 : 0.0;
    final total = subtotalConDescuento > 0 ? subtotalConDescuento + iva : 0.0;

    setState(() {
      _subtotalController.text = subtotal.toStringAsFixed(2);
      _ivaController.text = iva.toStringAsFixed(2);
      _totalController.text = total.toStringAsFixed(2);
    });
  }

  void _guardarCompraCompleta() {
    if (_formKey.currentState!.validate() &&
        _detallesCompra.isNotEmpty &&
        _selectedProveedor != null &&
        _selectedFormaPago != null) {
      final detallesDto =
          _detallesCompra.map((detalle) {
            return CrearDetalleCompraDto(
              id_Producto: detalle.idProducto!,
              cantidad: detalle.cantidad!.toInt(),
              precio_Unitario: detalle.precioUnitario!,
            );
          }).toList();

      final nuevaCompraDto = CrearCompraDto(
        id_Proveedor: _selectedProveedor!.idProveedor,
        fecha_Compra_Proveedor: _fechaController.text,
        forma_Pago: _selectedFormaPago!,
        fecha_Registro: DateTime.now().toIso8601String(),
        subtotal: double.parse(_subtotalController.text),
        descuento: double.parse(_descuentoTotalController.text),
        iva: double.parse(_ivaController.text),
        total: double.parse(_totalController.text),
        detalleCompras: detallesDto,
      );

      ComprasService()
          .crearCompra(nuevaCompraDto)
          .then((compraCreada) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Compra guardada con éxito')),
            );
            Navigator.pop(context);
          })
          .catchError((error) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error al guardar: $error')));
          });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Completa todos los campos y agrega al menos un producto.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF9d6d28);
    const Color textColor = Colors.black87;
    const Color headingColor = Colors.black;

    const OutlineInputBorder borderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12.0)),
      borderSide: BorderSide(color: Colors.black, width: 1.5),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Agregar Nueva Compra',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([_proveedoresFuture, _productosFuture]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar datos: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          } else if (!snapshot.hasData ||
              snapshot.data![0].isEmpty ||
              snapshot.data![1].isEmpty) {
            return const Center(
              child: Text(
                'No hay proveedores o productos disponibles.',
                style: TextStyle(color: textColor),
              ),
            );
          } else {
            final List<Proveedor> proveedores = snapshot.data![0];
            final List<Producto> productos = snapshot.data![1];

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Datos de la Compra',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<Proveedor>(
                        decoration: InputDecoration(
                          labelText: 'Proveedor',
                          labelStyle: const TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        value: _selectedProveedor,
                        items: proveedores
                            .map(
                              (prov) => DropdownMenuItem(
                                value: prov,
                                child: Text(
                                  prov.nombre,
                                  style: const TextStyle(color: textColor),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (Proveedor? newValue) =>
                            setState(() => _selectedProveedor = newValue),
                        validator: (value) =>
                            value == null ? 'Selecciona un proveedor' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _fechaController,
                        style: const TextStyle(color: textColor),
                        decoration: const InputDecoration(
                          labelText: 'Fecha de Compra',
                          labelStyle: TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        readOnly: true,
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2101),
                          );
                          if (pickedDate != null) {
                            _fechaController.text =
                                pickedDate.toLocal().toString().split(' ')[0];
                          }
                        },
                        validator: (value) =>
                            value == null || value.isEmpty
                                ? 'Ingresa la fecha'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Forma de Pago',
                          labelStyle: const TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        value: _selectedFormaPago,
                        items: _formasPago
                            .map(
                              (forma) => DropdownMenuItem(
                                value: forma,
                                child: Text(
                                  forma,
                                  style: const TextStyle(color: textColor),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? newValue) =>
                            setState(() => _selectedFormaPago = newValue),
                        validator: (value) =>
                            value == null ? 'Selecciona una forma de pago' : null,
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Detalles de Productos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Form(
                        key: _detalleFormKey,
                        child: Column(
                          children: [
                            DropdownButtonFormField<Producto>(
                              decoration: InputDecoration(
                                labelText: 'Producto',
                                labelStyle: const TextStyle(color: textColor),
                                border: borderStyle,
                                enabledBorder: borderStyle,
                                focusedBorder: borderStyle,
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              value: _selectedProduct,
                              items: productos
                                  .map(
                                    (prod) => DropdownMenuItem(
                                      value: prod,
                                      child: Text(
                                        prod.nombreProducto ?? 'N/A',
                                        style: const TextStyle(
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (Producto? newValue) {
                                setState(() {
                                  _selectedProduct = newValue;
                                  if (newValue != null)
                                    _precioUnitarioController.text =
                                        newValue.precio.toString();
                                });
                              },
                              validator: (value) =>
                                  value == null ? 'Selecciona un producto' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _cantidadController,
                              style: const TextStyle(color: textColor),
                              decoration: const InputDecoration(
                                labelText: 'Cantidad',
                                labelStyle: TextStyle(color: textColor),
                                border: borderStyle,
                                enabledBorder: borderStyle,
                                focusedBorder: borderStyle,
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null ||
                                      int.tryParse(value) == null
                                  ? 'Ingresa una cantidad válida'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _precioUnitarioController,
                              style: const TextStyle(color: textColor),
                              decoration: const InputDecoration(
                                labelText: 'Precio Unitario',
                                labelStyle: TextStyle(color: textColor),
                                border: borderStyle,
                                enabledBorder: borderStyle,
                                focusedBorder: borderStyle,
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null ||
                                      double.tryParse(value) == null
                                  ? 'Ingresa un precio válido'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: ElevatedButton(
                                  onPressed: _agregarDetalle,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16.0,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Agregar Detalle'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Detalles Agregados',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_detallesCompra.isEmpty)
                        const Center(
                          child: Text(
                            'No hay productos agregados.',
                            style: TextStyle(color: textColor),
                          ),
                        )
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.black,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white,
                            ),
                            columns: const [
                              DataColumn(
                                label: Text(
                                  'Producto',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Cantidad',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Precio',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Subtotal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Acciones',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: headingColor,
                                  ),
                                ),
                              ),
                            ],
                            rows: _detallesCompra.map((detalle) {
                              // Conversión de cantidad para mostrar 1 en lugar de 1.0
                              final cantidadTexto = detalle.cantidad! % 1 == 0
                                  ? detalle.cantidad!.toInt().toString()
                                  : detalle.cantidad!.toStringAsFixed(2);

                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      detalle.nombreProducto ?? 'N/A',
                                      style: const TextStyle(color: textColor),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      cantidadTexto,
                                      style: const TextStyle(color: textColor),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      detalle.precioUnitario
                                              ?.toStringAsFixed(2) ??
                                          'N/A',
                                      style: const TextStyle(color: textColor),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      detalle.subtotalProducto
                                              ?.toStringAsFixed(2) ??
                                          'N/A',
                                      style: const TextStyle(color: textColor),
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _detallesCompra.remove(detalle);
                                          _calcularTotales();
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 32),
                      const Text(
                        'Resumen de la Compra',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: headingColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _subtotalController,
                        style: const TextStyle(color: textColor),
                        decoration: const InputDecoration(
                          labelText: 'Subtotal',
                          labelStyle: TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descuentoTotalController,
                        style: const TextStyle(color: textColor),
                        decoration: const InputDecoration(
                          labelText: 'Descuento Total',
                          labelStyle: TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _ivaController,
                        style: const TextStyle(color: textColor),
                        decoration: const InputDecoration(
                          labelText: 'IVA (16%)',
                          labelStyle: TextStyle(color: textColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _totalController,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: headingColor,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Total',
                          labelStyle: TextStyle(color: headingColor),
                          border: borderStyle,
                          enabledBorder: borderStyle,
                          focusedBorder: borderStyle,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        readOnly: true,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _guardarCompraCompleta,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.cloud_done,
                        ),
                        label: const Text(
                          'Guardar Compra',
                          style: TextStyle(fontSize: 18.0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
