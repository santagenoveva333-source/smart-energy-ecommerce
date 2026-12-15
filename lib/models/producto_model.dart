String formatearUsd(double monto) {
  final fixed = monto.toStringAsFixed(2);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final decPart = parts[1];
  final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  final conMiles = intPart.replaceAllMapped(reg, (m) => '${m[1]},');
  return 'US\$ $conMiles.$decPart';
}

String formatearGs(int monto) {
  final str = monto.toString();
  final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  return 'Gs. ${str.replaceAllMapped(reg, (m) => '${m[1]}.')}';
}

double calcularPrecioUsdConMargen(
  double precioBaseUsd,
  double margenPorcentaje,
) {
  final total = precioBaseUsd * (1.0 + (margenPorcentaje / 100.0));
  return (total * 100).roundToDouble() / 100.0;
}

int convertirUsdAGs(double precioUsd, int cotizacionUsd) {
  final bruto = precioUsd * cotizacionUsd;
  final redondeado = ((bruto / 1000.0).round()) * 1000;
  return redondeado < 1000 ? 1000 : redondeado;
}

const List<String> ordenCategoriasPrioridad = [
  'Celulares',
  'Audio y Parlantes',
  'Notebooks y PCs',
  'Tablets',
  'Relojes y Wearables',
  'Consolas y Gaming',
  'Hardware PC',
  'Periféricos',
  'Monitores y TV',
  'Drones y Cámaras',
  'Accesorios y Energía',
  'Almacenamiento',
  'Redes y WiFi',
  'Hogar y Movilidad',
  'Impresión y 3D',
  'Perfumería',
  'Cosmética y Cuidado',
  'Otros',
];

const List<String> marcasDestacadasOrden = [
  'SAMSUNG',
  'XIAOMI',
  'APPLE',
  'HONOR',
  'MOTOROLA',
  'JBL',
  'SONY',
  'NINTENDO',
  'REDRAGON',
  'CORSAIR',
  'ASUS',
  'DJI',
  'GARMIN',
  'TP-LINK',
  'HP',
  'LOGITECH',
  'RAZER',
  'XBOX',
  'CREALITY',
  'INTEL',
  'KINGSTON',
  'SANDISK',
  'MSI',
  'GIGABYTE',
  'LATTAFA',
  'MAISON ALHAMBRA',
  'ARMAF',
];

class ConfigTienda {
  final int cotizacionUsd;
  final double margenPorcentaje;
  final List<String> categoriasOcultas;

  const ConfigTienda({
    this.cotizacionUsd = 7800,
    this.margenPorcentaje = 20.0,
    this.categoriasOcultas = const [],
  });

  factory ConfigTienda.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const ConfigTienda();
    return ConfigTienda(
      cotizacionUsd: (data['cotizacion_usd'] as num?)?.toInt() ?? 7800,
      margenPorcentaje:
          (data['margen_porcentaje'] as num?)?.toDouble() ?? 20.0,
      categoriasOcultas:
          List<String>.from(data['categorias_ocultas'] ?? const []),
    );
  }

  Map<String, dynamic> toMap() => {
        'cotizacion_usd': cotizacionUsd,
        'margen_porcentaje': margenPorcentaje,
        'categorias_ocultas': categoriasOcultas,
      };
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

  VarianteProducto copyWith({
    String? color,
    String? capacidad,
    int? stock,
  }) {
    return VarianteProducto(
      color: color ?? this.color,
      capacidad: capacidad ?? this.capacidad,
      stock: stock ?? this.stock,
    );
  }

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
  final String codigo;
  final String nombre;
  final String marca;
  final String categoria;
  final String condicion;
  final double precioUsd;
  final double? precioAnteriorUsd;
  final int precioGsLegacy;
  final String imagenUrl;
  final String descripcion;
  final List<VarianteProducto> variantes;
  final bool activo;
  final bool esCatalogoBase;

  ProductoModel({
    required this.id,
    this.codigo = '',
    required this.nombre,
    this.marca = 'SMART ENERGY',
    required this.categoria,
    required this.condicion,
    required this.precioUsd,
    this.precioAnteriorUsd,
    this.precioGsLegacy = 0,
    required this.imagenUrl,
    this.descripcion = '',
    required this.variantes,
    this.activo = true,
    this.esCatalogoBase = false,
  });

  int get stockTotal => variantes.fold(0, (sum, v) => sum + v.stock);

  double precioFinalUsd(ConfigTienda config) {
    if (esCatalogoBase) {
      return calcularPrecioUsdConMargen(precioUsd, config.margenPorcentaje);
    }
    if (precioUsd > 0) return precioUsd;
    if (precioGsLegacy > 0 && config.cotizacionUsd > 0) {
      return ((precioGsLegacy / config.cotizacionUsd) * 100).roundToDouble() /
          100.0;
    }
    return 0.0;
  }

  ProductoModel conPrecioCalculado(ConfigTienda config) {
    return ProductoModel(
      id: id,
      codigo: codigo,
      nombre: nombre,
      marca: marca,
      categoria: categoria,
      condicion: condicion,
      precioUsd: precioFinalUsd(config),
      precioAnteriorUsd: precioAnteriorUsd,
      precioGsLegacy: precioGsLegacy,
      imagenUrl: imagenUrl,
      descripcion: descripcion,
      variantes: variantes,
      activo: activo,
      esCatalogoBase: esCatalogoBase,
    );
  }

  factory ProductoModel.fromCatalogoJson(Map<String, dynamic> data) {
    final cod = (data['id'] ?? '').toString();
    final usd = (data['p'] as num?)?.toDouble() ?? 0.0;
    return ProductoModel(
      id: 'cat_$cod',
      codigo: cod,
      nombre: (data['n'] ?? '').toString(),
      marca: (data['m'] ?? 'OTRAS MARCAS').toString(),
      categoria: (data['c'] ?? 'Otros').toString(),
      condicion: (data['k'] ?? 'Nuevo').toString(),
      precioUsd: usd,
      imagenUrl: (data['u'] ?? '').toString(),
      descripcion: 'Código #$cod • Disponible para envío a todo el país.',
      variantes: [
        VarianteProducto(color: 'Estándar', capacidad: 'Original', stock: 10),
      ],
      activo: true,
      esCatalogoBase: true,
    );
  }

  factory ProductoModel.fromFirestore(String id, Map<String, dynamic> data) {
    final rawVariantes = (data['variantes'] as List<dynamic>? ?? []);
    final usd = (data['precio_usd'] as num?)?.toDouble() ?? 0.0;
    final antUsd = (data['precio_anterior_usd'] as num?)?.toDouble();
    final gsLegacy = (data['precio_gs'] as num?)?.toInt() ?? 0;

    return ProductoModel(
      id: id,
      codigo: (data['codigo'] ?? id.substring(0, id.length > 6 ? 6 : id.length))
          .toString(),
      nombre: data['nombre'] ?? '',
      marca: (data['marca'] ?? 'SMART ENERGY').toString().toUpperCase(),
      categoria: data['categoria'] ?? 'Accesorios y Energía',
      condicion: data['condicion'] ?? 'Nuevo',
      precioUsd: usd > 0 ? usd : (gsLegacy > 0 ? gsLegacy / 7800.0 : 0.0),
      precioAnteriorUsd: antUsd,
      precioGsLegacy: gsLegacy,
      imagenUrl: data['imagen_url'] ?? '',
      descripcion: data['descripcion'] ?? '',
      variantes: rawVariantes.isNotEmpty
          ? rawVariantes
              .map(
                  (v) => VarianteProducto.fromMap(Map<String, dynamic>.from(v)))
              .toList()
          : [VarianteProducto(color: 'Único', capacidad: 'Estándar', stock: 5)],
      activo: data['activo'] ?? true,
      esCatalogoBase: false,
    );
  }

  Map<String, dynamic> toMap() => {
        'codigo': codigo,
        'nombre': nombre,
        'marca': marca.toUpperCase(),
        'categoria': categoria,
        'condicion': condicion,
        'precio_usd': precioUsd,
        'precio_anterior_usd': precioAnteriorUsd,
        'imagen_url': imagenUrl,
        'descripcion': descripcion,
        'variantes': variantes.map((v) => v.toMap()).toList(),
        'activo': activo,
      };
}
