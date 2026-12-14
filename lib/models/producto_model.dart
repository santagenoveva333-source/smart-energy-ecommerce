String formatearGs(int monto) {
  final str = monto.toString();
  final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return 'Gs. ${str.replaceAllMapped(reg, (m) => '${m[1]}.')}';
}

class VarianteProducto {
  final String color;
  final String capacidad;
  final int stock;

  VarianteProducto({
    required this.color,
    required this.capacidad,
    required this.stock,
  });

  factory VarianteProducto.fromMap(Map<String, dynamic> map) {
    return VarianteProducto(
      color: map['color'] ?? 'Único',
      capacidad: map['capacidad'] ?? 'Estándar',
      stock: (map['stock'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toMap() => {
        'color': color,
        'capacidad': capacidad,
        'stock': stock,
      };
}

class ProductoModel {
  final String id;
  final String nombre;
  final String categoria;
  final String condicion;
  final int precioGs;
  final int? precioAnteriorGs;
  final String imagenUrl;
  final String descripcion;
  final List<VarianteProducto> variantes;
  final bool activo;

  ProductoModel({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.condicion,
    required this.precioGs,
    this.precioAnteriorGs,
    required this.imagenUrl,
    this.descripcion = '',
    required this.variantes,
    this.activo = true,
  });

  int get stockTotal => variantes.fold(0, (sum, v) => sum + v.stock);

  factory ProductoModel.fromFirestore(String id, Map<String, dynamic> data) {
    final rawVariantes = (data['variantes'] as List<dynamic>? ?? []);
    return ProductoModel(
      id: id,
      nombre: data['nombre'] ?? '',
      categoria: data['categoria'] ?? 'Accesorios',
      condicion: data['condicion'] ?? 'Nuevo',
      precioGs: (data['precio_gs'] ?? 0) as int,
      precioAnteriorGs: data['precio_anterior_gs'] as int?,
      imagenUrl: data['imagen_url'] ?? '',
      descripcion: data['descripcion'] ?? '',
      variantes: rawVariantes
          .map((v) => VarianteProducto.fromMap(Map<String, dynamic>.from(v)))
          .toList(),
      activo: data['activo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'categoria': categoria,
        'condicion': condicion,
        'precio_gs': precioGs,
        'precio_anterior_gs': precioAnteriorGs,
        'imagen_url': imagenUrl,
        'descripcion': descripcion,
        'variantes': variantes.map((v) => v.toMap()).toList(),
        'activo': activo,
      };
}
