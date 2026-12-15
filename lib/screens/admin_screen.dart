import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/producto_model.dart';
import '../services/tienda_service.dart';
import '../widgets/producto_imagen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final TiendaService _service = TiendaService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _errorLogin;
  bool _cargando = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        if (user == null) {
          return _pantallaLogin();
        }
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              title: const Text('Admin Smart Energy'),
              actions: [
                IconButton(
                  tooltip: 'Ver Tienda',
                  icon: const Icon(Icons.storefront),
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/'),
                ),
                IconButton(
                  tooltip: 'Cerrar sesión',
                  icon: const Icon(Icons.logout),
                  onPressed: () => FirebaseAuth.instance.signOut(),
                ),
              ],
              bottom: const TabBar(
                labelColor: Color(0xFF00E676),
                unselectedLabelColor: Colors.white70,
                indicatorColor: Color(0xFF00E676),
                tabs: [
                  Tab(icon: Icon(Icons.tune), text: 'Precios y Cats.'),
                  Tab(icon: Icon(Icons.inventory), text: 'Propios'),
                  Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _TabConfigPrecios(service: _service),
                _tabProductosPropios(context),
                _tabPedidos(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pantallaLogin() {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso Administrador')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline,
                  size: 54, color: Color(0xFF0F172A)),
              const SizedBox(height: 16),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Correo administrador',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_errorLogin != null) ...[
                const SizedBox(height: 10),
                Text(_errorLogin!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _cargando
                      ? null
                      : () async {
                          setState(() {
                            _cargando = true;
                            _errorLogin = null;
                          });
                          try {
                            await FirebaseAuth.instance
                                .signInWithEmailAndPassword(
                              email: _emailCtrl.text.trim(),
                              password: _passCtrl.text.trim(),
                            );
                          } catch (_) {
                            setState(() => _errorLogin =
                                'Credenciales inválidas. Creá el usuario en Firebase Authentication.');
                          } finally {
                            if (mounted) setState(() => _cargando = false);
                          }
                        },
                  child: const Text('Ingresar al Panel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabProductosPropios(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853),
                  foregroundColor: Colors.black,
                ),
                onPressed: () => _dialogoProducto(context),
                icon: const Icon(Icons.add),
                label: const Text('Agregar Producto Propio / Destacado'),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Los 9.230 productos del Excel ya están activos en el catálogo. Acá podés sumar productos destacados propios con fotos reales y variantes.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: StreamBuilder<List<ProductoModel>>(
            stream: _service.streamTodosProductosPropios(),
            builder: (context, snapshot) {
              final productos = snapshot.data ?? [];
              if (productos.isEmpty) {
                return const Center(
                  child: Text('No cargaste productos propios todavía.'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: productos.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final p = productos[index];
                  return Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 54,
                          height: 54,
                          child: ProductoImagen(url: p.imagenUrl),
                        ),
                      ),
                      title: Text(
                        '${p.nombre} (${p.condicion})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                          '${p.marca} • ${p.categoria} • ${formatearGs(p.precioGs)} • Stock: ${p.stockTotal}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar producto',
                            icon: const Icon(Icons.edit_outlined,
                                color: Color(0xFF0F172A)),
                            onPressed: () =>
                                _dialogoProducto(context, productoExistente: p),
                          ),
                          IconButton(
                            tooltip: 'Eliminar producto',
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _confirmarEliminar(context, p),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _confirmarEliminar(BuildContext context, ProductoModel p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Seguro que querés eliminar "${p.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await _service.eliminarProducto(p.id);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Widget _tabPedidos() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _service.streamPedidos(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('Aún no hay pedidos recibidos.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final cliente = Map<String, dynamic>.from(data['cliente'] ?? {});
            final items = List<dynamic>.from(data['items'] ?? []);
            final total = (data['total_gs'] ?? 0) as int;
            final estadoPedido = data['estado_pedido'] ?? 'nuevo';

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          cliente['nombre'] ?? 'Cliente',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Chip(label: Text(estadoPedido.toUpperCase())),
                      ],
                    ),
                    Text('WhatsApp: ${cliente['telefono'] ?? '-'}'),
                    Text('Entrega: ${data['tipo_entrega'] ?? '-'}'),
                    Text('Dirección: ${cliente['direccion'] ?? '-'}'),
                    const Divider(),
                    ...items.map((it) {
                      final m = Map<String, dynamic>.from(it);
                      return Text(
                        '• ${m['cantidad']}x ${m['nombre']} (${m['marca'] ?? ''})',
                        style: const TextStyle(fontSize: 13),
                      );
                    }),
                    const SizedBox(height: 6),
                    Text(
                      'Total: ${formatearGs(total)} (Pago: ${data['estado_pago']})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['nuevo', 'confirmado', 'enviado', 'entregado']
                          .map((est) => ActionChip(
                                label: Text(est),
                                onPressed: () =>
                                    _service.actualizarEstadoPedido(doc.id, est),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _dialogoProducto(BuildContext context,
      {ProductoModel? productoExistente}) {
    final esEdicion = productoExistente != null;
    final nombreCtrl =
        TextEditingController(text: productoExistente?.nombre ?? '');
    final marcaCtrl =
        TextEditingController(text: productoExistente?.marca ?? 'APPLE');
    final precioCtrl = TextEditingController(
        text: productoExistente != null
            ? '${productoExistente.precioGs}'
            : '');
    final precioAntCtrl = TextEditingController(
        text: productoExistente?.precioAnteriorGs != null
            ? '${productoExistente!.precioAnteriorGs}'
            : '');
    final descCtrl =
        TextEditingController(text: productoExistente?.descripcion ?? '');
    final imagenCtrl =
        TextEditingController(text: productoExistente?.imagenUrl ?? '');

    final colorCtrl = TextEditingController(text: 'Negro');
    final capacidadCtrl = TextEditingController(text: '128 GB');
    final stockCtrl = TextEditingController(text: '5');

    String categoria =
        ordenCategoriasPrioridad.contains(productoExistente?.categoria)
            ? productoExistente!.categoria
            : 'Celulares';
    String condicion = productoExistente?.condicion ?? 'Nuevo';
    bool activo = productoExistente?.activo ?? true;
    List<VarianteProducto> variantes = productoExistente != null
        ? List<VarianteProducto>.from(productoExistente.variantes)
        : [];

    bool subiendoFoto = false;
    String? errorFoto;
    bool guardando = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(esEdicion ? 'Editar Producto' : 'Nuevo Producto Propio'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        if (imagenCtrl.text.trim().isNotEmpty)
                          SizedBox(
                            height: 130,
                            width: double.infinity,
                            child: ProductoImagen(url: imagenCtrl.text.trim()),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Icon(Icons.add_photo_alternate_outlined,
                                size: 40, color: Colors.grey),
                          ),
                        const SizedBox(height: 8),
                        if (subiendoFoto)
                          const LinearProgressIndicator()
                        else
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F172A),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () async {
                              final picker = ImagePicker();
                              final picked = await picker.pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1200,
                                imageQuality: 85,
                              );
                              if (picked == null) return;
                              setDialogState(() {
                                subiendoFoto = true;
                                errorFoto = null;
                              });
                              try {
                                final bytes = await picked.readAsBytes();
                                final url = await _service.subirImagenProducto(
                                    bytes, picked.name);
                                setDialogState(() => imagenCtrl.text = url);
                              } catch (_) {
                                setDialogState(() {
                                  errorFoto =
                                      'Activá Firebase Storage o pegá un enlace directo abajo.';
                                });
                              } finally {
                                setDialogState(() => subiendoFoto = false);
                              }
                            },
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Subir foto desde mi PC/Celular'),
                          ),
                        if (errorFoto != null) ...[
                          const SizedBox(height: 6),
                          Text(errorFoto!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        ],
                        const SizedBox(height: 8),
                        TextField(
                          controller: imagenCtrl,
                          onChanged: (_) => setDialogState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'O pegar URL de imagen',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del producto *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: marcaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Marca *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Condición',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: condicion,
                              isExpanded: true,
                              items: ['Nuevo', 'Acondicionado']
                                  .map((c) => DropdownMenuItem(
                                      value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) =>
                                  setDialogState(() => condicion = v!),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: categoria,
                        isExpanded: true,
                        items: ordenCategoriasPrioridad
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setDialogState(() => categoria = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: precioCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Precio Gs. *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: precioAntCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Precio antes',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Descripción corta',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Visible en la tienda'),
                    value: activo,
                    onChanged: (v) => setDialogState(() => activo = v),
                  ),
                  const Divider(),
                  const Text('Variantes (Color, Capacidad, Stock)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ...variantes.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final v = entry.value;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${v.color} • ${v.capacidad}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Stock: ${v.stock}'),
                          IconButton(
                            icon: const Icon(Icons.close,
                                color: Colors.red, size: 18),
                            onPressed: () =>
                                setDialogState(() => variantes.removeAt(idx)),
                          ),
                        ],
                      ),
                    );
                  }),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: colorCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Color',
                              isDense: true,
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: capacidadCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Capacidad',
                              isDense: true,
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Stock',
                              isDense: true,
                              border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            variantes.add(VarianteProducto(
                              color: colorCtrl.text.trim().isEmpty
                                  ? 'Único'
                                  : colorCtrl.text.trim(),
                              capacidad: capacidadCtrl.text.trim().isEmpty
                                  ? 'Estándar'
                                  : capacidadCtrl.text.trim(),
                              stock: int.tryParse(stockCtrl.text.trim()) ?? 1,
                            ));
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                foregroundColor: Colors.black,
              ),
              onPressed: guardando
                  ? null
                  : () async {
                      final precio = int.tryParse(precioCtrl.text.trim()) ?? 0;
                      if (nombreCtrl.text.trim().isEmpty || precio <= 0) return;

                      if (variantes.isEmpty) {
                        variantes.add(VarianteProducto(
                          color: colorCtrl.text.trim().isEmpty
                              ? 'Único'
                              : colorCtrl.text.trim(),
                          capacidad: capacidadCtrl.text.trim().isEmpty
                              ? 'Estándar'
                              : capacidadCtrl.text.trim(),
                          stock: int.tryParse(stockCtrl.text.trim()) ?? 1,
                        ));
                      }

                      setDialogState(() => guardando = true);
                      final precioAnt = int.tryParse(precioAntCtrl.text.trim());
                      final prod = ProductoModel(
                        id: productoExistente?.id ?? '',
                        nombre: nombreCtrl.text.trim(),
                        marca: marcaCtrl.text.trim().isEmpty
                            ? 'SMART ENERGY'
                            : marcaCtrl.text.trim().toUpperCase(),
                        categoria: categoria,
                        condicion: condicion,
                        precioGs: precio,
                        precioAnteriorGs:
                            (precioAnt != null && precioAnt > 0)
                                ? precioAnt
                                : null,
                        imagenUrl: imagenCtrl.text.trim(),
                        descripcion: descCtrl.text.trim(),
                        variantes: variantes,
                        activo: activo,
                      );
                      await _service.guardarProducto(prod);
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                    },
              child: Text(esEdicion ? 'Guardar cambios' : 'Crear producto'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabConfigPrecios extends StatefulWidget {
  final TiendaService service;

  const _TabConfigPrecios({required this.service});

  @override
  State<_TabConfigPrecios> createState() => _TabConfigPreciosState();
}

class _TabConfigPreciosState extends State<_TabConfigPrecios> {
  final _cotizacionCtrl = TextEditingController();
  final _margenCtrl = TextEditingController();
  Set<String> _ocultas = {};
  bool _inicializado = false;
  bool _guardando = false;

  @override
  void dispose() {
    _cotizacionCtrl.dispose();
    _margenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ConfigTienda>(
      stream: widget.service.streamConfigTienda(),
      builder: (context, snapshot) {
        final cfg = snapshot.data ?? const ConfigTienda();
        if (!_inicializado && snapshot.connectionState != ConnectionState.waiting) {
          _cotizacionCtrl.text = '${cfg.cotizacionUsd}';
          _margenCtrl.text = cfg.margenPorcentaje.toStringAsFixed(0);
          _ocultas = cfg.categoriasOcultas.toSet();
          _inicializado = true;
        }

        final cotizActual = int.tryParse(_cotizacionCtrl.text.trim()) ?? cfg.cotizacionUsd;
        final margenActual = double.tryParse(_margenCtrl.text.trim()) ?? cfg.margenPorcentaje;
        final ejemplo100 = calcularPrecioGsDesdeUsd(100, cotizActual, margenActual);

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Precios del Catálogo (9.230 productos)',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Cambiá la cotización del dólar o tu margen y los precios de toda la tienda se actualizan al instante.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cotizacionCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Cotización USD (Gs.)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _margenCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Margen ganancia (%)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calculate_outlined,
                              color: Color(0xFF00A152)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ejemplo: producto de US\$ 100 → se vende a ${formatearGs(ejemplo100)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Categorías visibles en la tienda',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Desactivá cualquier rubro que no quieras mostrar hoy (por ejemplo Perfumería o Cosmética).',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 8),
                    ...ordenCategoriasPrioridad.map((cat) {
                      final visible = !_ocultas.contains(cat);
                      return SwitchListTile(
                        dense: true,
                        title: Text(cat),
                        value: visible,
                        activeTrackColor: const Color(0xFF00C853),
                        onChanged: (v) {
                          setState(() {
                            if (v) {
                              _ocultas.remove(cat);
                            } else {
                              _ocultas.add(cat);
                            }
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _guardando
                    ? null
                    : () async {
                        setState(() => _guardando = true);
                        await widget.service.guardarConfigTienda(
                          ConfigTienda(
                            cotizacionUsd: cotizActual,
                            margenPorcentaje: margenActual,
                            categoriasOcultas: _ocultas.toList(),
                          ),
                        );
                        if (!context.mounted) return;
                        setState(() => _guardando = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Configuración guardada y aplicada en toda la tienda'),
                          ),
                        );
                      },
                icon: const Icon(Icons.save),
                label: const Text(
                  'Guardar Precios y Categorías',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
