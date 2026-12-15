import 'package:flutter/foundation.dart';
import '../models/producto_model.dart';

class ItemCarrito {
  final ProductoModel producto;
  final VarianteProducto variante;
  int cantidad;

  ItemCarrito({
    required this.producto,
    required this.variante,
    this.cantidad = 1,
  });

  String get claveUnica =>
      '${producto.id}_${variante.color}_${variante.capacidad}';

  double get subtotalUsd => producto.precioUsd * cantidad;
}

class CarritoProvider extends ChangeNotifier {
  final Map<String, ItemCarrito> _items = {};

  List<ItemCarrito> get items => _items.values.toList();

  int get cantidadTotal =>
      _items.values.fold(0, (acc, item) => acc + item.cantidad);

  double get totalUsd =>
      _items.values.fold(0.0, (acc, item) => acc + item.subtotalUsd);

  void agregarProducto(ProductoModel producto, VarianteProducto variante) {
    final key = '${producto.id}_${variante.color}_${variante.capacidad}';
    if (_items.containsKey(key)) {
      if (_items[key]!.cantidad < variante.stock) {
        _items[key]!.cantidad++;
      }
    } else if (variante.stock > 0) {
      _items[key] = ItemCarrito(producto: producto, variante: variante);
    }
    notifyListeners();
  }

  void quitarUnidad(String claveUnica) {
    if (!_items.containsKey(claveUnica)) return;
    if (_items[claveUnica]!.cantidad > 1) {
      _items[claveUnica]!.cantidad--;
    } else {
      _items.remove(claveUnica);
    }
    notifyListeners();
  }

  void eliminarItem(String claveUnica) {
    _items.remove(claveUnica);
    notifyListeners();
  }

  void limpiar() {
    _items.clear();
    notifyListeners();
  }
}
