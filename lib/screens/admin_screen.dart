import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/producto_model.dart';
import '../services/tienda_service.dart';
import '../theme/smart_energy_theme.dart';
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
            backgroundColor: SmartEnergyColors.bgDark,
            appBar: AppBar(
              backgroundColor: SmartEnergyColors.surface,
              foregroundColor: SmartEnergyColors.silver,
              title: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      'assets/brand/smart_energy_icon.png',
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.bolt,
                          color: SmartEnergyColors.electricBlue),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Admin Smart Energy'),
                ],
              ),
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
                labelColor: SmartEnergyColors.cyanGlow,
                unselectedLabelColor: SmartEnergyColors.steel,
                indicatorColor: SmartEnergyColors.electricBlue,
                tabs: [
                  Tab(icon: Icon(Icons.tune), text: 'Precios USD y Cats.'),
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
      backgroundColor: SmartEnergyColors.bgDark,
      appBar: AppBar(title: const Text('Acceso Administrador')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/brand/smart_energy_logo.jpg',
                  height: 150,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.bolt,
                    size: 64,
                    color: SmartEnergyColors.electricBlue,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Correo administrador',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                ),
              ),
              if (_errorLogin != null) ...[
                const SizedBox(height: 10),
                Text(_errorLogin!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      SmartEnergyColors.cobalt,
                      SmartEnergyColors.electricBlue,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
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
                  child: const Text(
                    'Ingresar al Panel',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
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
                  backgroundColor: SmartEnergyColors.electricBlue,
                  foregroundColor: Colors.white,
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
            'Los 9.230 productos del Excel ya están activos con precios en Dólares. Acá podés sumar productos destacados propios con fotos reales y variantes.',
            style: TextStyle(fontSize: 12, color: SmartEnergyColors.steel),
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
                  child: Text(
                    'No cargaste productos propios todavía.',
                    style: TextStyle(color: SmartEnergyColors.steel),
                  ),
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
                        child: Container(
                          width: 54,
                          height: 54,
                          color: Colors.white,
                          child: ProductoImagen(url: p.imagenUrl),
                        ),
                      ),
                      title: Text(
                        '${p.nombre} (${p.condicion})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: SmartEnergyColors.silver),
                      ),
                      subtitle: Text(
                        '${p.marca} • ${p.categoria} • ${formatearUsd(p.precioUsd)} • Stock: ${p.stockTotal}',
                        style:
                            const TextStyle(color: SmartEnergyColors.cyanGlow),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar producto',
                            icon: const Icon(Icons.edit_outlined,
                                color: SmartEnergyColors.cyanGlow),
                            onPressed: () =>
                                _dialogoProducto(context, productoExistente: p),
                          ),
                          IconButton(
                            tooltip: 'Eliminar producto',
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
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
          return const Center(
            child: Text(
              'Aún no hay pedidos recibidos.',
              style: TextStyle(color: SmartEnergyColors.steel),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data();
            final cliente = Map<String, dynamic>.from(data['cliente'] ?? {});
            final items = List<dynamic>.from(data['items'] ?? []);
            final totalUsd = (data['total_usd'] as num?)?.toDouble();
            final totalGs = (data['total_gs'] as num?)?.toInt() ?? 0;
            final estadoPedido = data['estado_pedido'] ?? 'nuevo';

            final textoTotal = totalUsd != null
                ? '${formatearUsd(totalUsd)} (Ref. ${formatearGs(totalGs)})'
                : formatearGs(totalGs);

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
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: SmartEnergyColors.silver),
                        ),
                        Chip(
                          backgroundColor: SmartEnergyColors.surfaceElevated,
                          label: Text(
                            estadoPedido.toUpperCase(),
                            style: const TextStyle(
                                color: SmartEnergyColors.cyanGlow,
                                fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    Text('WhatsApp: ${cliente['telefono'] ?? '-'}',
                        style: const TextStyle(color: SmartEnergyColors.steel)),
                    Text('Entrega: ${data['tipo_entrega'] ?? '-'}',
                        style: const TextStyle(color: SmartEnergyColors.steel)),
                    Text('Dirección: ${cliente['direccion'] ?? '-'}',
                        style: const TextStyle(color: SmartEnergyColors.steel)),
                    const Divider(color: SmartEnergyColors.border),
                    ...items.map((it) {
                      final m = Map<String, dynamic>.from(it);
                      return Text(
                        '• ${m['cantidad']}x ${m['nombre']} (${m['marca'] ?? ''})',
                        style: const TextStyle(
                            fontSize: 13, color: SmartEnergyColors.silver),
                      );
                    }),
                    const SizedBox(height: 6),
                    Text(
                      'Total: $textoTotal (Pago: ${data['estado_pago']})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: SmartEnergyColors.cyanGlow),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['nuevo', 'confirmado', 'enviado', 'entregado']
                          .map((est) => ActionChip(
                                backgroundColor:
                                    SmartEnergyColors.surfaceElevated,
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
            ? productoExistente.precioUsd.toStringAsFixed(2)
            : '');
    final precioAntCtrl = TextEditingController(
        text: productoExistente?.precioAnteriorUsd != null
            ? productoExistente!.precioAnteriorUsd!.toStringAsFixed(2)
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
                      color: SmartEnergyColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SmartEnergyColors.border),
                    ),
                    child: Column(
                      children: [
                        if (imagenCtrl.text.trim().isNotEmpty)
                          Container(
                            height: 130,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ProductoImagen(url: imagenCtrl.text.trim()),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Icon(Icons.add_photo_alternate_outlined,
                                size: 40, color: SmartEnergyColors.steel),
                          ),
                        const SizedBox(height: 8),
                        if (subiendoFoto)
                          const LinearProgressIndicator()
                        else
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SmartEnergyColors.electricBlue,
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
                                  color: Colors.redAccent, fontSize: 12)),
                        ],
                        const SizedBox(height: 8),
                        TextField(
                          controller: imagenCtrl,
                          onChanged: (_) => setDialogState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'O pegar URL de imagen',
                            isDense: true,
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
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Condición',
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: condicion,
                              dropdownColor: SmartEnergyColors.surfaceElevated,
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
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: categoria,
                        dropdownColor: SmartEnergyColors.surfaceElevated,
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
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio US\$ * (ej. 850.00)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: precioAntCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Antes US\$ (opc.)',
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
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Visible en la tienda'),
                    value: activo,
                    activeTrackColor: SmartEnergyColors.electricBlue,
                    onChanged: (v) => setDialogState(() => activo = v),
                  ),
                  const Divider(color: SmartEnergyColors.border),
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
                                color: Colors.redAccent, size: 18),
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
                              labelText: 'Color', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: capacidadCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Capacidad', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Stock', isDense: true),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: SmartEnergyColors.electricBlue,
                          foregroundColor: Colors.white,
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
                backgroundColor: SmartEnergyColors.electricBlue,
                foregroundColor: Colors.white,
              ),
              onPressed: guardando
                  ? null
                  : () async {
                      final precio = double.tryParse(
                              precioCtrl.text.trim().replaceAll(',', '.')) ??
                          0.0;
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
                      final precioAnt = double.tryParse(
                          precioAntCtrl.text.trim().replaceAll(',', '.'));
                      final prod = ProductoModel(
                        id: productoExistente?.id ?? '',
                        nombre: nombreCtrl.text.trim(),
                        marca: marcaCtrl.text.trim().isEmpty
                            ? 'SMART ENERGY'
                            : marcaCtrl.text.trim().toUpperCase(),
                        categoria: categoria,
                        condicion: condicion,
                        precioUsd: precio,
                        precioAnteriorUsd:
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
  final _margenCtrl = TextEditingController();
  final _cotizacionCtrl = TextEditingController();
  Set<String> _ocultas = {};
  bool _inicializado = false;
  bool _guardando = false;

  @override
  void dispose() {
    _margenCtrl.dispose();
    _cotizacionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ConfigTienda>(
      stream: widget.service.streamConfigTienda(),
      builder: (context, snapshot) {
        final cfg = snapshot.data ?? const ConfigTienda();
        if (!_inicializado &&
            snapshot.connectionState != ConnectionState.waiting) {
          _margenCtrl.text = cfg.margenPorcentaje.toStringAsFixed(0);
          _cotizacionCtrl.text = '${cfg.cotizacionUsd}';
          _ocultas = cfg.categoriasOcultas.toSet();
          _inicializado = true;
        }

        final margenActual = double.tryParse(_margenCtrl.text.trim()) ??
            cfg.margenPorcentaje;
        final cotizActual =
            int.tryParse(_cotizacionCtrl.text.trim()) ?? cfg.cotizacionUsd;
        final ejemploUsd = calcularPrecioUsdConMargen(100.0, margenActual);
        final ejemploGs = convertirUsdAGs(ejemploUsd, cotizActual);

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
                      'Precios en Dólares (9.230 productos)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: SmartEnergyColors.silver,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Poné 0% si querés mostrar exactamente el precio base del Excel en USD, o sumá un margen (%) que se aplica en vivo a toda la tienda.',
                      style: TextStyle(
                          fontSize: 12, color: SmartEnergyColors.steel),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _margenCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Margen ganancia (%)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _cotizacionCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Ref. Dólar en Gs. (Pagopar)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: SmartEnergyColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: SmartEnergyColors.electricBlue
                                .withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.attach_money,
                              color: SmartEnergyColors.cyanGlow),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Ejemplo: costo US\$ 100.00 → se vende a ${formatearUsd(ejemploUsd)} (Ref. ${formatearGs(ejemploGs)})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: SmartEnergyColors.silver,
                              ),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: SmartEnergyColors.silver,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Desactivá cualquier rubro que no quieras mostrar hoy (por ejemplo Perfumería o Cosmética).',
                      style: TextStyle(
                          fontSize: 12, color: SmartEnergyColors.steel),
                    ),
                    const SizedBox(height: 8),
                    ...ordenCategoriasPrioridad.map((cat) {
                      final visible = !_ocultas.contains(cat);
                      return SwitchListTile(
                        dense: true,
                        title: Text(cat),
                        value: visible,
                        activeTrackColor: SmartEnergyColors.electricBlue,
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
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    SmartEnergyColors.cobalt,
                    SmartEnergyColors.electricBlue,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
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
                                'Precios en USD y categorías guardados en vivo'),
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
