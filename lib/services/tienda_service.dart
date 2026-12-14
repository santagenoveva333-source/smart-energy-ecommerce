import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto_model.dart';
import '../providers/carrito_provider.dart';

class TiendaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ProductoModel>> streamProductosActivos() {
    return _db
        .collection('productos')
        .where('activo', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ProductoModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<ProductoModel>> streamTodosProductos() {
    return _db.collection('productos').snapshots().map((snap) => snap.docs
        .map((doc) => ProductoModel.fromFirestore(doc.id, doc.data()))
        .toList());
  }

  Future<void> guardarProducto(ProductoModel producto) async {
    if (producto.id.isEmpty) {
      await _db.collection('productos').add(producto.toMap());
    } else {
      await _db.collection('productos').doc(producto.id).update(producto.toMap());
    }
  }

  Future<void> eliminarProducto(String id) async {
    await _db.collection('productos').doc(id).delete();
  }

  Future<String> crearPedido({
    required Map<String, dynamic> cliente,
    required List<ItemCarrito> items,
    required int subtotalGs,
    required int costoEnvioGs,
    required String tipoEntrega,
  }) async {
    final docRef = await _db.collection('pedidos').add({
      'cliente': cliente,
      'items': items
          .map((i) => {
                'producto_id': i.producto.id,
                'nombre': i.producto.nombre,
                'color': i.variante.color,
                'capacidad': i.variante.capacidad,
                'cantidad': i.cantidad,
                'precio_unitario_gs': i.producto.precioGs,
              })
          .toList(),
      'subtotal_gs': subtotalGs,
      'costo_envio_gs': costoEnvioGs,
      'total_gs': subtotalGs + costoEnvioGs,
      'tipo_entrega': tipoEntrega,
      'metodo_pago': 'pendiente_pagopar',
      'estado_pago': 'pendiente',
      'estado_pedido': 'nuevo',
      'creado_en': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamPedidos() {
    return _db
        .collection('pedidos')
        .orderBy('creado_en', descending: true)
        .snapshots();
  }

  Future<void> actualizarEstadoPedido(String id, String estado) async {
    await _db.collection('pedidos').doc(id).update({'estado_pedido': estado});
  }

  Future<void> cargarProductosDemo() async {
    final demos = [
      ProductoModel(
        id: '',
        nombre: 'iPhone 15 Pro Max',
        categoria: 'iPhones',
        condicion: 'Nuevo',
        precioGs: 8950000,
        precioAnteriorGs: 9400000,
        imagenUrl:
            'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=600',
        descripcion: 'Equipo sellado en caja con garantía oficial de 1 año.',
        variantes: [
          VarianteProducto(
              color: 'Titanio Natural', capacidad: '256 GB', stock: 4),
          VarianteProducto(
              color: 'Titanio Negro', capacidad: '512 GB', stock: 2),
        ],
      ),
      ProductoModel(
        id: '',
        nombre: 'iPhone 13',
        categoria: 'iPhones',
        condicion: 'Acondicionado',
        precioGs: 3650000,
        precioAnteriorGs: 4100000,
        imagenUrl:
            'https://images.unsplash.com/photo-1632661674596-df8be070a5c5?w=600',
        descripcion: 'Batería +90%, estética impecable, incluye cargador.',
        variantes: [
          VarianteProducto(color: 'Medianoche', capacidad: '128 GB', stock: 5),
          VarianteProducto(color: 'Blanco Estelar', capacidad: '128 GB', stock: 3),
        ],
      ),
      ProductoModel(
        id: '',
        nombre: 'JBL Charge 5',
        categoria: 'Audio JBL',
        condicion: 'Nuevo',
        precioGs: 1180000,
        imagenUrl:
            'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=600',
        descripcion: 'Parlante portátil resistente al agua IP67 con Powerbank.',
        variantes: [
          VarianteProducto(color: 'Negro', capacidad: 'Estándar', stock: 6),
          VarianteProducto(color: 'Azul', capacidad: 'Estándar', stock: 3),
        ],
      ),
      ProductoModel(
        id: '',
        nombre: 'Power Bank 20.000 mAh PD 22.5W',
        categoria: 'Accesorios',
        condicion: 'Nuevo',
        precioGs: 240000,
        precioAnteriorGs: 290000,
        imagenUrl:
            'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=600',
        descripcion: 'Carga rápida USB-C y display digital de porcentaje.',
        variantes: [
          VarianteProducto(color: 'Negro', capacidad: '20.000 mAh', stock: 10),
        ],
      ),
    ];

    for (final p in demos) {
      await _db.collection('productos').add(p.toMap());
    }
  }
}
