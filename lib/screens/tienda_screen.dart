import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto_model.dart';
import '../providers/carrito_provider.dart';
import '../services/tienda_service.dart';

class TiendaScreen extends StatefulWidget {
  const TiendaScreen({super.key});

  @override
  State<TiendaScreen> createState() => _TiendaScreenState();
}

class _TiendaScreenState extends State<TiendaScreen> {
  final TiendaService _service = TiendaService();
  String _categoriaSeleccionada = 'Todos';
  String _busqueda = '';

  final List<String> _categorias = [
    'Todos',
    'iPhones',
    'Android',
    'Audio JBL',
    'Accesorios',
  ];

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();
    final ancho = MediaQuery.of(context).size.width;
    final columnas = ancho > 1100
        ? 4
        : ancho > 750
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.bolt, color: Color(0xFF00E676)),
            SizedBox(width: 8),
            Text(
              'SMART ENERGY',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Panel Administrador',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/admin'),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Ver Carrito',
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () => _abrirCarrito(context),
              ),
              if (carrito.cantidadTotal > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00C853),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${carrito.cantidadTotal}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF0F172A),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: TextField(
              onChanged: (v) => setState(() => _busqueda = v.toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar iPhone, JBL, cargador...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _categorias.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categorias[index];
                final seleccionada = cat == _categoriaSeleccionada;
                return ChoiceChip(
                  label: Text(cat),
                  selected: seleccionada,
                  selectedColor: const Color(0xFF00C853),
                  labelStyle: TextStyle(
                    color: seleccionada ? Colors.black : Colors.black87,
                    fontWeight:
                        seleccionada ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) =>
                      setState(() => _categoriaSeleccionada = cat),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ProductoModel>>(
              stream: _service.streamProductosActivos(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final todos = snapshot.data ?? [];
                final filtrados = todos.where((p) {
                  final coincideCat = _categoriaSeleccionada == 'Todos' ||
                      p.categoria == _categoriaSeleccionada;
                  final coincideBusq = _busqueda.isEmpty ||
                      p.nombre.toLowerCase().contains(_busqueda);
                  return coincideCat && coincideBusq;
                }).toList();

                if (filtrados.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.inventory_2_outlined,
                            size: 56, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('No hay productos cargados todavía.'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/admin'),
                          icon: const Icon(Icons.add),
                          label: const Text('Ir al Panel Admin para cargar'),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columnas,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 335,
                  ),
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    return _TarjetaProducto(
                      producto: filtrados[index],
                      onSeleccionar: () =>
                          _mostrarSelectorVariante(context, filtrados[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: carrito.cantidadTotal > 0
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _abrirCarrito(context),
                  child: Text(
                    'Ver Carrito (${carrito.cantidadTotal}) • ${formatearGs(carrito.totalGs)}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  void _mostrarSelectorVariante(BuildContext context, ProductoModel producto) {
    VarianteProducto? seleccionada =
        producto.variantes.isNotEmpty ? producto.variantes.first : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatearGs(producto.precioGs),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00A152),
                    ),
                  ),
                  if (producto.descripcion.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(producto.descripcion,
                        style: const TextStyle(color: Colors.black54)),
                  ],
                  const SizedBox(height: 16),
                  const Text('Elegí color y capacidad:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: producto.variantes.map((v) {
                      final isSelected = seleccionada == v;
                      final sinStock = v.stock <= 0;
                      return ChoiceChip(
                        label: Text(
                          '${v.color} - ${v.capacidad} (${v.stock} disp.)',
                        ),
                        selected: isSelected,
                        onSelected: sinStock
                            ? null
                            : (_) => setModalState(() => seleccionada = v),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed:
                          (seleccionada == null || seleccionada!.stock <= 0)
                              ? null
                              : () {
                                  context
                                      .read<CarritoProvider>()
                                      .agregarProducto(producto, seleccionada!);
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          '${producto.nombre} agregado al carrito'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Agregar al carrito'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _abrirCarrito(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final direccionCtrl = TextEditingController();
    final rucCtrl = TextEditingController();
    String tipoEntrega = 'Retiro en tienda';
    bool enviando = false;

    int costoEnvio(String tipo) {
      if (tipo == 'Delivery local') return 20000;
      if (tipo == 'Encomienda nacional') return 35000;
      return 0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final carrito = ctx.watch<CarritoProvider>();
            final envio = costoEnvio(tipoEntrega);
            final totalFinal = carrito.totalGs + envio;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu Carrito de Compras',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (carrito.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: Text('Tu carrito está vacío')),
                      )
                    else ...[
                      ...carrito.items.map((item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.producto.nombre,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                                '${item.variante.color} • ${item.variante.capacidad}\n${formatearGs(item.subtotalGs)}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      carrito.quitarUnidad(item.claveUnica),
                                ),
                                Text('${item.cantidad}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => carrito.agregarProducto(
                                      item.producto, item.variante),
                                ),
                              ],
                            ),
                          )),
                      const Divider(),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Método de entrega',
                          border: OutlineInputBorder(),
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: tipoEntrega,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: 'Retiro en tienda',
                                child: Text('Retiro en tienda (Gratis)'),
                              ),
                              DropdownMenuItem(
                                value: 'Delivery local',
                                child: Text('Delivery local (+ Gs. 20.000)'),
                              ),
                              DropdownMenuItem(
                                value: 'Encomienda nacional',
                                child: Text(
                                    'Encomienda a todo el país (+ Gs. 35.000)'),
                              ),
                            ],
                            onChanged: (v) =>
                                setModalState(() => tipoEntrega = v!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre y Apellido *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: telefonoCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp / Teléfono *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: direccionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad y Dirección de entrega',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: rucCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Cédula o RUC para factura',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total a pagar:',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(formatearGs(totalFinal),
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00A152))),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00C853),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: enviando
                              ? null
                              : () async {
                                  if (nombreCtrl.text.trim().isEmpty ||
                                      telefonoCtrl.text.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Completá tu nombre y WhatsApp')),
                                    );
                                    return;
                                  }
                                  setModalState(() => enviando = true);
                                  final pedidoId = await _service.crearPedido(
                                    cliente: {
                                      'nombre': nombreCtrl.text.trim(),
                                      'telefono': telefonoCtrl.text.trim(),
                                      'direccion': direccionCtrl.text.trim(),
                                      'ruc': rucCtrl.text.trim(),
                                    },
                                    items: carrito.items,
                                    subtotalGs: carrito.totalGs,
                                    costoEnvioGs: envio,
                                    tipoEntrega: tipoEntrega,
                                  );
                                  carrito.limpiar();
                                  if (!ctx.mounted) return;
                                  Navigator.pop(ctx);
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('¡Pedido registrado!'),
                                      content: Text(
                                        'Tu orden #$pedidoId fue guardada correctamente.\n\nEn el siguiente paso conectaremos el botón directo de pago con Pagopar.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Aceptar'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                          child: enviando
                              ? const CircularProgressIndicator()
                              : const Text(
                                  'Confirmar Pedido',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  final ProductoModel producto;
  final VoidCallback onSeleccionar;

  const _TarjetaProducto({
    required this.producto,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    final esNuevo = producto.condicion.toLowerCase() == 'nuevo';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: producto.imagenUrl.isNotEmpty
                      ? Image.network(
                          producto.imagenUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.smartphone,
                                size: 48, color: Colors.grey),
                          ),
                        )
                      : const Center(
                          child: Icon(Icons.smartphone,
                              size: 48, color: Colors.grey),
                        ),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: esNuevo
                        ? const Color(0xFF00C853)
                        : Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    producto.condicion,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${producto.variantes.length} opciones • Stock: ${producto.stockTotal}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const Spacer(),
                  if (producto.precioAnteriorGs != null)
                    Text(
                      formatearGs(producto.precioAnteriorGs!),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    formatearGs(producto.precioGs),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      onPressed: producto.stockTotal > 0 ? onSeleccionar : null,
                      child: Text(
                        producto.stockTotal > 0
                            ? 'Elegir opción'
                            : 'Sin stock',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
