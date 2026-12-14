import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/producto_model.dart';
import '../services/tienda_service.dart';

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
          length: 2,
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
                  Tab(icon: Icon(Icons.inventory), text: 'Productos'),
                  Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _tabProductos(context),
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
              const Icon(Icons.lock_outline, size: 54, color: Color(0xFF0F172A)),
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

  Widget _tabProductos(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853),
                  foregroundColor: Colors.black,
                ),
                onPressed: () => _dialogoNuevoProducto(context),
                icon: const Icon(Icons.add),
                label: const Text('Nuevo Producto'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await _service.cargarProductosDemo();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('4 productos demo cargados')),
                  );
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Cargar 4 productos demo'),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<ProductoModel>>(
            stream: _service.streamTodosProductos(),
            builder: (context, snapshot) {
              final productos = snapshot.data ?? [];
              if (productos.isEmpty) {
                return const Center(
                    child: Text(
                        'No hay productos. Tocá "Cargar 4 productos demo".'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: productos.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final p = productos[index];
                  return ListTile(
                    title: Text('${p.nombre} (${p.condicion})'),
                    subtitle: Text(
                        '${p.categoria} • ${formatearGs(p.precioGs)} • Stock total: ${p.stockTotal}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _service.eliminarProducto(p.id),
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
            final cliente =
                Map<String, dynamic>.from(data['cliente'] ?? {});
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

  void _dialogoNuevoProducto(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    final imagenCtrl = TextEditingController();
    final colorCtrl = TextEditingController(text: 'Negro');
    final capacidadCtrl = TextEditingController(text: '128 GB');
    final stockCtrl = TextEditingController(text: '5');
    String categoria = 'iPhones';
    String condicion = 'Nuevo';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nuevo Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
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
                      items: ['iPhones', 'Android', 'Audio JBL', 'Accesorios']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => categoria = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Condición',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: condicion,
                      isExpanded: true,
                      items: ['Nuevo', 'Acondicionado']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => condicion = v!),
                    ),
                  ),
                ),
                TextField(
                  controller: precioCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Precio en Gs. *'),
                ),
                TextField(
                  controller: imagenCtrl,
                  decoration: const InputDecoration(
                      labelText: 'URL de imagen (opcional)'),
                ),
                const Divider(),
                TextField(
                  controller: colorCtrl,
                  decoration: const InputDecoration(labelText: 'Color'),
                ),
                TextField(
                  controller: capacidadCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Capacidad / Modelo'),
                ),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stock inicial'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final precio = int.tryParse(precioCtrl.text.trim()) ?? 0;
                if (nombreCtrl.text.trim().isEmpty || precio <= 0) return;

                final prod = ProductoModel(
                  id: '',
                  nombre: nombreCtrl.text.trim(),
                  categoria: categoria,
                  condicion: condicion,
                  precioGs: precio,
                  imagenUrl: imagenCtrl.text.trim(),
                  variantes: [
                    VarianteProducto(
                      color: colorCtrl.text.trim(),
                      capacidad: capacidadCtrl.text.trim(),
                      stock: int.tryParse(stockCtrl.text.trim()) ?? 1,
                    ),
                  ],
                );
                await _service.guardarProducto(prod);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
