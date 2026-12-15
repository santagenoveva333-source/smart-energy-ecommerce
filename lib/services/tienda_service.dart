import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import '../models/producto_model.dart';
import '../providers/carrito_provider.dart';

class TiendaService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  static List<ProductoModel>? _cacheCatalogo;

  Future<List<ProductoModel>> cargarCatalogoBase() async {
    if (_cacheCatalogo != null) return _cacheCatalogo!;
    try {
      final raw =
          await rootBundle.loadString('assets/catalogo_smart_energy.json');
      final List<dynamic> lista = jsonDecode(raw) as List<dynamic>;
      _cacheCatalogo = lista
          .map((e) =>
              ProductoModel.fromCatalogoJson(Map<String, dynamic>.from(e)))
          .toList();
      return _cacheCatalogo!;
    } catch (_) {
      return [];
    }
  }

  Stream<ConfigTienda> streamConfigTienda() {
    return _db
        .collection('configuracion')
        .doc('tienda')
        .snapshots()
        .map((doc) => ConfigTienda.fromMap(doc.data()));
  }

  Future<void> guardarConfigTienda(ConfigTienda config) async {
    await _db
        .collection('configuracion')
        .doc('tienda')
        .set(config.toMap(), SetOptions(merge: true));
  }

  Stream<List<ProductoModel>> streamProductosPropiosActivos() {
    return _db
        .collection('productos')
        .where('activo', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ProductoModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  Stream<List<ProductoModel>> streamTodosProductosPropios() {
    return _db.collection('productos').snapshots().map((snap) => snap.docs
        .map((doc) => ProductoModel.fromFirestore(doc.id, doc.data()))
        .toList());
  }

  Future<String> subirImagenProducto(
      Uint8List bytes, String nombreArchivo) async {
    final ext = nombreArchivo.contains('.')
        ? nombreArchivo.split('.').last.toLowerCase()
        : 'jpg';
    final contentType = ext == 'png'
        ? 'image/png'
        : ext == 'webp'
            ? 'image/webp'
            : 'image/jpeg';
    final limpio = nombreArchivo.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final ref = _storage
        .ref()
        .child('productos/${DateTime.now().millisecondsSinceEpoch}_$limpio');
    final snapshot = await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> guardarProducto(ProductoModel producto) async {
    if (producto.id.isEmpty) {
      await _db.collection('productos').add(producto.toMap());
    } else {
      await _db
          .collection('productos')
          .doc(producto.id)
          .update(producto.toMap());
    }
  }

  Future<void> eliminarProducto(String id) async {
    await _db.collection('productos').doc(id).delete();
  }

  Future<String> crearPedido({
    required Map<String, dynamic> cliente,
    required List<ItemCarrito> items,
    required double subtotalUsd,
    required double costoEnvioUsd,
    required int cotizacionUsd,
    required String tipoEntrega,
  }) async {
    final totalUsd =
        ((subtotalUsd + costoEnvioUsd) * 100).roundToDouble() / 100.0;
    final totalGs = convertirUsdAGs(totalUsd, cotizacionUsd);

    final docRef = await _db.collection('pedidos').add({
      'cliente': cliente,
      'items': items
          .map((i) => {
                'producto_id': i.producto.id,
                'codigo': i.producto.codigo,
                'nombre': i.producto.nombre,
                'marca': i.producto.marca,
                'categoria': i.producto.categoria,
                'color': i.variante.color,
                'capacidad': i.variante.capacidad,
                'cantidad': i.cantidad,
                'precio_unitario_usd': i.producto.precioUsd,
              })
          .toList(),
      'subtotal_usd': subtotalUsd,
      'costo_envio_usd': costoEnvioUsd,
      'total_usd': totalUsd,
      'total_gs': totalGs,
      'cotizacion_usd': cotizacionUsd,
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
}
