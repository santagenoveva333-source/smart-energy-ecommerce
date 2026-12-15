import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto_model.dart';
import '../providers/carrito_provider.dart';
import '../services/tienda_service.dart';
import '../widgets/producto_imagen.dart';

class TiendaScreen extends StatefulWidget {
  const TiendaScreen({super.key});

  @override
  State<TiendaScreen> createState() => _TiendaScreenState();
}

class _TiendaScreenState extends State<TiendaScreen> {
  final TiendaService _service = TiendaService();
  final TextEditingController _busquedaCtrl = TextEditingController();

  List<ProductoModel> _catalogoBase = [];
  bool _cargandoCatalogo = true;

  String _marcaSeleccionada = 'Todas';
  String _categoriaSeleccionada = 'Todas';
  String _busqueda = '';
  String _orden = 'destacados';
  int _limiteVisible = 36;

  @override
  void initState() {
    super.initState();
    _iniciarCatalogo();
  }

  Future<void> _iniciarCatalogo() async {
    final items = await _service.cargarCatalogoBase();
    if (mounted) {
      setState(() {
        _catalogoBase = items;
        _cargandoCatalogo = false;
      });
    }
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<String> _obtenerMarcasOrdenadas(Map<String, int> conteoMarcas) {
    final lista = conteoMarcas.keys.toList();
    lista.sort((a, b) {
      if (a == 'OTRAS MARCAS') return 1;
      if (b == 'OTRAS MARCAS') return -1;
      final idxA = marcasDestacadasOrden.indexOf(a);
      final idxB = marcasDestacadasOrden.indexOf(b);
      if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
      if (idxA != -1) return -1;
      if (idxB != -1) return 1;
      return (conteoMarcas[b] ?? 0).compareTo(conteoMarcas[a] ?? 0);
    });
    return lista;
  }

  List<String> _obtenerCategoriasOrdenadas(Map<String, int> conteoCats) {
    final lista = conteoCats.keys.toList();
    lista.sort((a, b) {
      final idxA = ordenCategoriasPrioridad.indexOf(a);
      final idxB = ordenCategoriasPrioridad.indexOf(b);
      if (idxA != -1 && idxB != -1) return idxA.compareTo(idxB);
      if (idxA != -1) return -1;
      if (idxB != -1) return 1;
      return a.compareTo(b);
    });
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();
    final ancho = MediaQuery.of(context).size.width;
    final columnas = ancho > 1200
        ? 5
        : ancho > 900
            ? 4
            : ancho > 620
                ? 3
                : 2;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.bolt, color: Color(0xFF00E676), size: 26),
            SizedBox(width: 6),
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
      body: StreamBuilder<ConfigTienda>(
        stream: _service.streamConfigTienda(),
        builder: (context, configSnap) {
          final config = configSnap.data ?? const ConfigTienda();

          return StreamBuilder<List<ProductoModel>>(
            stream: _service.streamProductosPropiosActivos(),
            builder: (context, propiosSnap) {
              if (_cargandoCatalogo) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF00C853)),
                      SizedBox(height: 12),
                      Text('Cargando catálogo Smart Energy...'),
                    ],
                  ),
                );
              }

              final propios = propiosSnap.data ?? [];
              final ocultas = config.categoriasOcultas.toSet();

              // Unimos productos propios (arriba) + catálogo completo del Excel
              final List<ProductoModel> todosVisibles = [
                ...propios.where((p) => !ocultas.contains(p.categoria)),
                ..._catalogoBase.where((p) => !ocultas.contains(p.categoria)),
              ];

              // 1. Conteo de marcas disponibles
              final Map<String, int> conteoMarcas = {};
              for (final p in todosVisibles) {
                conteoMarcas[p.marca] = (conteoMarcas[p.marca] ?? 0) + 1;
              }
              final marcasOrdenadas = _obtenerMarcasOrdenadas(conteoMarcas);
              final marcasRapidas = marcasOrdenadas.take(14).toList();

              if (_marcaSeleccionada != 'Todas' &&
                  !conteoMarcas.containsKey(_marcaSeleccionada)) {
                _marcaSeleccionada = 'Todas';
              }

              // 2. Categorías dinámicas DENTRO de la marca seleccionada
              final List<ProductoModel> porMarca = _marcaSeleccionada == 'Todas'
                  ? todosVisibles
                  : todosVisibles
                      .where((p) => p.marca == _marcaSeleccionada)
                      .toList();

              final Map<String, int> conteoCats = {};
              for (final p in porMarca) {
                conteoCats[p.categoria] = (conteoCats[p.categoria] ?? 0) + 1;
              }
              final categoriasOrdenadas =
                  _obtenerCategoriasOrdenadas(conteoCats);

              final categoriaActiva = (_categoriaSeleccionada != 'Todas' &&
                      conteoCats.containsKey(_categoriaSeleccionada))
                  ? _categoriaSeleccionada
                  : 'Todas';

              // 3. Filtrado final (Marca + Categoría + Búsqueda)
              final terminos = _busqueda
                  .trim()
                  .toLowerCase()
                  .split(RegExp(r'\s+'))
                  .where((t) => t.isNotEmpty)
                  .toList();

              final List<ProductoModel> filtrados = porMarca.where((p) {
                if (categoriaActiva != 'Todas' &&
                    p.categoria != categoriaActiva) {
                  return false;
                }
                if (terminos.isEmpty) return true;
                final texto =
                    '${p.nombre} ${p.marca} ${p.categoria} ${p.codigo}'
                        .toLowerCase();
                for (final t in terminos) {
                  if (!texto.contains(t)) return false;
                }
                return true;
              }).toList();

              // 4. Ordenamiento
              if (_orden == 'menor_precio') {
                filtrados.sort((a, b) =>
                    a.precioFinalGs(config).compareTo(b.precioFinalGs(config)));
              } else if (_orden == 'mayor_precio') {
                filtrados.sort((a, b) =>
                    b.precioFinalGs(config).compareTo(a.precioFinalGs(config)));
              } else if (_orden == 'az') {
                filtrados.sort((a, b) => a.nombre.compareTo(b.nombre));
              }

              final totalFiltrados = filtrados.length;
              final mostrados = filtrados.take(_limiteVisible).toList();

              return Column(
                children: [
                  // Buscador superior
                  Container(
                    color: const Color(0xFF0F172A),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: TextField(
                      controller: _busquedaCtrl,
                      onChanged: (v) => setState(() {
                        _busqueda = v;
                        _limiteVisible = 36;
                      }),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText:
                            'Buscar entre ${todosVisibles.length} productos (iPhone, JBL, código...)',
                        hintStyle: const TextStyle(color: Colors.white54),
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.white54),
                        suffixIcon: _busqueda.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close,
                                    color: Colors.white70),
                                onPressed: () {
                                  _busquedaCtrl.clear();
                                  setState(() {
                                    _busqueda = '';
                                    _limiteVisible = 36;
                                  });
                                },
                              )
                            : null,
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

                  // NIVEL 1: MARCAS
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                '1. MARCAS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              InkWell(
                                onTap: () => _abrirDirectorioMarcas(
                                  context,
                                  marcasOrdenadas,
                                  conteoMarcas,
                                ),
                                child: Text(
                                  'Ver todas (${marcasOrdenadas.length}) ▾',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF00A152),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 44,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('Todas (${todosVisibles.length})'),
                                  selected: _marcaSeleccionada == 'Todas',
                                  selectedColor: const Color(0xFF0F172A),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    color: _marcaSeleccionada == 'Todas'
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) => setState(() {
                                    _marcaSeleccionada = 'Todas';
                                    _categoriaSeleccionada = 'Todas';
                                    _limiteVisible = 36;
                                  }),
                                ),
                              ),
                              if (_marcaSeleccionada != 'Todas' &&
                                  !marcasRapidas.contains(_marcaSeleccionada))
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(
                                        '$_marcaSeleccionada (${conteoMarcas[_marcaSeleccionada] ?? 0})'),
                                    selected: true,
                                    selectedColor: const Color(0xFF0F172A),
                                    labelStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) {},
                                  ),
                                ),
                              ...marcasRapidas.map((marca) {
                                final sel = marca == _marcaSeleccionada;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(
                                        '$marca (${conteoMarcas[marca] ?? 0})'),
                                    selected: sel,
                                    selectedColor: const Color(0xFF0F172A),
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      color:
                                          sel ? Colors.white : Colors.black87,
                                      fontWeight: sel
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                    onSelected: (_) => setState(() {
                                      _marcaSeleccionada = marca;
                                      _categoriaSeleccionada = 'Todas';
                                      _limiteVisible = 36;
                                    }),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // NIVEL 2: CATEGORÍAS DENTRO DE LA MARCA SELECCIONADA
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border(
                        bottom: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                    padding: const EdgeInsets.only(top: 6, bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _marcaSeleccionada == 'Todas'
                                ? '2. CATEGORÍAS'
                                : '2. CATEGORÍAS EN $_marcaSeleccionada',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 44,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            scrollDirection: Axis.horizontal,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text('Todas (${porMarca.length})'),
                                  selected: categoriaActiva == 'Todas',
                                  selectedColor: const Color(0xFF00C853),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    color: categoriaActiva == 'Todas'
                                        ? Colors.black
                                        : Colors.black87,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  onSelected: (_) => setState(() {
                                    _categoriaSeleccionada = 'Todas';
                                    _limiteVisible = 36;
                                  }),
                                ),
                              ),
                              ...categoriasOrdenadas.map((cat) {
                                final sel = cat == categoriaActiva;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text('$cat (${conteoCats[cat]})'),
                                    selected: sel,
                                    selectedColor: const Color(0xFF00C853),
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      color:
                                          sel ? Colors.black : Colors.black87,
                                      fontWeight: sel
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                    onSelected: (_) => setState(() {
                                      _categoriaSeleccionada = cat;
                                      _limiteVisible = 36;
                                    }),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Barra de resumen y orden
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$totalFiltrados productos encontrados',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _orden,
                            isDense: true,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF0F172A),
                              fontWeight: FontWeight.w600,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'destacados',
                                child: Text('Orden: Destacados'),
                              ),
                              DropdownMenuItem(
                                value: 'menor_precio',
                                child: Text('Menor precio'),
                              ),
                              DropdownMenuItem(
                                value: 'mayor_precio',
                                child: Text('Mayor precio'),
                              ),
                              DropdownMenuItem(
                                value: 'az',
                                child: Text('Nombre A-Z'),
                              ),
                            ],
                            onChanged: (v) => setState(() => _orden = v!),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Grilla paginada de productos
                  Expanded(
                    child: mostrados.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off,
                                    size: 56, color: Colors.grey),
                                const SizedBox(height: 10),
                                const Text(
                                    'No encontramos productos con ese filtro.'),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: () {
                                    _busquedaCtrl.clear();
                                    setState(() {
                                      _marcaSeleccionada = 'Todas';
                                      _categoriaSeleccionada = 'Todas';
                                      _busqueda = '';
                                    });
                                  },
                                  child: const Text('Limpiar filtros'),
                                ),
                              ],
                            ),
                          )
                        : CustomScrollView(
                            slivers: [
                              SliverPadding(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 0, 12, 16),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columnas,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    mainAxisExtent: 328,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final prod = mostrados[index]
                                          .conPrecioCalculado(config);
                                      return _TarjetaProducto(
                                        producto: prod,
                                        onSeleccionar: () =>
                                            _mostrarDetalleProducto(
                                                context, prod),
                                      );
                                    },
                                    childCount: mostrados.length,
                                  ),
                                ),
                              ),
                              if (mostrados.length < totalFiltrados)
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 24, left: 16, right: 16),
                                    child: Center(
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF0F172A),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 24, vertical: 14),
                                        ),
                                        onPressed: () => setState(
                                            () => _limiteVisible += 36),
                                        icon: const Icon(Icons.expand_more),
                                        label: Text(
                                          'Cargar más (${totalFiltrados - mostrados.length} restantes)',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              );
            },
          );
        },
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

  void _abrirDirectorioMarcas(
    BuildContext context,
    List<String> marcas,
    Map<String, int> conteo,
  ) {
    String filtroMarca = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final visibles = marcas
              .where((m) => m.toLowerCase().contains(filtroMarca.toLowerCase()))
              .toList();

          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.72,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Todas las Marcas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (v) => setModalState(() => filtroMarca = v),
                    decoration: const InputDecoration(
                      hintText: 'Buscar marca (ej. Apple, Samsung, JBL...)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: visibles.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final m = visibles[index];
                        final sel = m == _marcaSeleccionada;
                        return ListTile(
                          title: Text(
                            m,
                            style: TextStyle(
                              fontWeight:
                                  sel ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                          trailing: Chip(
                            label: Text('${conteo[m] ?? 0}'),
                            visualDensity: VisualDensity.compact,
                          ),
                          selected: sel,
                          onTap: () {
                            setState(() {
                              _marcaSeleccionada = m;
                              _categoriaSeleccionada = 'Todas';
                              _limiteVisible = 36;
                            });
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _mostrarDetalleProducto(BuildContext context, ProductoModel producto) {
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ProductoImagen(
                          url: producto.imagenUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Chip(
                          label: Text(producto.marca,
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.bold)),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(producto.categoria,
                              style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(producto.condicion,
                              style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatearGs(producto.precioGs),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00A152),
                      ),
                    ),
                    if (producto.codigo.isNotEmpty)
                      Text(
                        'Código: ${producto.codigo}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    if (producto.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(producto.descripcion,
                          style: const TextStyle(color: Colors.black54)),
                    ],
                    if (producto.variantes.length > 1) ...[
                      const SizedBox(height: 14),
                      const Text('Elegí opción:',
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
                                : (_) =>
                                    setModalState(() => seleccionada = v),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00C853),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed:
                            (seleccionada == null || seleccionada!.stock <= 0)
                                ? null
                                : () {
                                    context
                                        .read<CarritoProvider>()
                                        .agregarProducto(
                                            producto, seleccionada!);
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
                        label: const Text(
                          'Agregar al carrito',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14)),
                            subtitle: Text(
                                '${item.producto.marca} • ${formatearGs(item.subtotalGs)}'),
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
                                        'Tu orden #$pedidoId fue guardada correctamente.\n\nPróximo paso: botón directo de pago con Pagopar.',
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

    return InkWell(
      onTap: onSeleccionar,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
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
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.all(8),
                    child: ProductoImagen(
                      url: producto.imagenUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      producto.marca,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (!esNuevo)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade700,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        producto.condicion,
                        style: const TextStyle(
                          fontSize: 10,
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
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.categoria,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF00A152),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      producto.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        height: 1.2,
                      ),
                    ),
                    const Spacer(),
                    if (producto.precioAnteriorGs != null &&
                        producto.precioAnteriorGs! > 0)
                      Text(
                        formatearGs(producto.precioAnteriorGs!),
                        style: const TextStyle(
                          fontSize: 11,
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
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed:
                            producto.stockTotal > 0 ? onSeleccionar : null,
                        child: const Text(
                          'Ver / Comprar',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
