import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto_model.dart';
import '../providers/carrito_provider.dart';
import '../services/tienda_service.dart';
import '../theme/smart_energy_theme.dart';
import '../widgets/marca_logo.dart';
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

    return StreamBuilder<ConfigTienda>(
      stream: _service.streamConfigTienda(),
      builder: (context, configSnap) {
        final config = configSnap.data ?? const ConfigTienda();

        return Scaffold(
          backgroundColor: SmartEnergyColors.bgDark,
          appBar: AppBar(
            backgroundColor: SmartEnergyColors.bgDark,
            foregroundColor: SmartEnergyColors.silver,
            toolbarHeight: 62,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: SmartEnergyColors.electricBlue.withValues(alpha: 0.7),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: SmartEnergyColors.electricBlue.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      'assets/brand/smart_energy_icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.bolt,
                        color: SmartEnergyColors.electricBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFFFFFFFF),
                          Color(0xFFB8D8FF),
                          Color(0xFF7CB8FF),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'SMART ENERGY',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          letterSpacing: 2.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Text(
                      'TECNOLOGÍA PREMIUM • PRECIOS EN USD',
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.2,
                        color: SmartEnergyColors.cyanGlow,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Panel Administrador',
                icon: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: SmartEnergyColors.silver,
                ),
                onPressed: () => Navigator.pushNamed(context, '/admin'),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    tooltip: 'Ver Carrito',
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: SmartEnergyColors.silver,
                    ),
                    onPressed: () => _abrirCarrito(context, config),
                  ),
                  if (carrito.cantidadTotal > 0)
                    Positioned(
                      right: 6,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              SmartEnergyColors.cobalt,
                              SmartEnergyColors.electricBlue,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: SmartEnergyColors.electricBlue
                                  .withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Text(
                          '${carrito.cantidadTotal}',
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
              const SizedBox(width: 8),
            ],
          ),
          body: StreamBuilder<List<ProductoModel>>(
            stream: _service.streamProductosPropiosActivos(),
            builder: (context, propiosSnap) {
              if (_cargandoCatalogo) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                          color: SmartEnergyColors.electricBlue),
                      SizedBox(height: 12),
                      Text(
                        'Cargando catálogo Smart Energy...',
                        style: TextStyle(color: SmartEnergyColors.silver),
                      ),
                    ],
                  ),
                );
              }

              final propios = propiosSnap.data ?? [];
              final ocultas = config.categoriasOcultas.toSet();

              final List<ProductoModel> todosVisibles = [
                ...propios.where((p) => !ocultas.contains(p.categoria)),
                ..._catalogoBase.where((p) => !ocultas.contains(p.categoria)),
              ];

              // 1. Marcas disponibles
              final Map<String, int> conteoMarcas = {};
              for (final p in todosVisibles) {
                conteoMarcas[p.marca] = (conteoMarcas[p.marca] ?? 0) + 1;
              }
              final marcasOrdenadas = _obtenerMarcasOrdenadas(conteoMarcas);
              final marcasRapidas = marcasOrdenadas.take(18).toList();

              if (_marcaSeleccionada != 'Todas' &&
                  !conteoMarcas.containsKey(_marcaSeleccionada)) {
                _marcaSeleccionada = 'Todas';
              }

              // 2. Categorías dinámicas dentro de la marca seleccionada
              final List<ProductoModel> porMarca =
                  _marcaSeleccionada == 'Todas'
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

              // 3. Filtrado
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

              // 4. Ordenamiento en USD
              if (_orden == 'menor_precio') {
                filtrados.sort((a, b) => a
                    .precioFinalUsd(config)
                    .compareTo(b.precioFinalUsd(config)));
              } else if (_orden == 'mayor_precio') {
                filtrados.sort((a, b) => b
                    .precioFinalUsd(config)
                    .compareTo(a.precioFinalUsd(config)));
              } else if (_orden == 'az') {
                filtrados.sort((a, b) => a.nombre.compareTo(b.nombre));
              }

              final totalFiltrados = filtrados.length;
              final mostrados = filtrados.take(_limiteVisible).toList();

              return Column(
                children: [
                  // Buscador con línea de brillo azul eléctrico
                  Container(
                    decoration: const BoxDecoration(
                      color: SmartEnergyColors.bgDark,
                      border: Border(
                        bottom: BorderSide(
                          color: SmartEnergyColors.border,
                          width: 1,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                    child: TextField(
                      controller: _busquedaCtrl,
                      onChanged: (v) => setState(() {
                        _busqueda = v;
                        _limiteVisible = 36;
                      }),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText:
                            'Buscar entre ${todosVisibles.length} productos (iPhone, Samsung, JBL, código...)',
                        hintStyle: const TextStyle(
                            color: SmartEnergyColors.steel, fontSize: 13),
                        prefixIcon: const Icon(Icons.search,
                            color: SmartEnergyColors.electricBlue),
                        suffixIcon: _busqueda.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close,
                                    color: SmartEnergyColors.steel),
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
                        fillColor: SmartEnergyColors.surfaceElevated,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: SmartEnergyColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: SmartEnergyColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: SmartEnergyColors.electricBlue,
                              width: 1.5),
                        ),
                      ),
                    ),
                  ),

                  // NIVEL 1: BARRA PREMIUM DE LOGOS DE MARCAS (COMPACTA)
                  Container(
                    color: SmartEnergyColors.surface,
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.verified_outlined,
                                      size: 13,
                                      color: SmartEnergyColors.cyanGlow),
                                  SizedBox(width: 5),
                                  Text(
                                    'MARCAS OFICIALES',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: SmartEnergyColors.steel,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () => _abrirDirectorioMarcas(
                                  context,
                                  marcasOrdenadas,
                                  conteoMarcas,
                                ),
                                child: Text(
                                  'Todas las marcas (${marcasOrdenadas.length}) ▾',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: SmartEnergyColors.cyanGlow,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 48,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            scrollDirection: Axis.horizontal,
                            children: [
                              _BotonLogoMarca(
                                tooltip: 'Todas las marcas',
                                seleccionado: _marcaSeleccionada == 'Todas',
                                cantidad: todosVisibles.length,
                                onTap: () => setState(() {
                                  _marcaSeleccionada = 'Todas';
                                  _categoriaSeleccionada = 'Todas';
                                  _limiteVisible = 36;
                                }),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.grid_view_rounded,
                                      size: 16,
                                      color: _marcaSeleccionada == 'Todas'
                                          ? Colors.white
                                          : SmartEnergyColors.cyanGlow,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'TODAS',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: _marcaSeleccionada == 'Todas'
                                            ? Colors.white
                                            : SmartEnergyColors.silver,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_marcaSeleccionada != 'Todas' &&
                                  !marcasRapidas.contains(_marcaSeleccionada))
                                _BotonLogoMarca(
                                  tooltip: _marcaSeleccionada,
                                  seleccionado: true,
                                  cantidad:
                                      conteoMarcas[_marcaSeleccionada] ?? 0,
                                  onTap: () {},
                                  child: MarcaLogo(
                                    marca: _marcaSeleccionada,
                                    seleccionado: true,
                                  ),
                                ),
                              ...marcasRapidas.map((marca) {
                                final sel = marca == _marcaSeleccionada;
                                return _BotonLogoMarca(
                                  tooltip:
                                      '$marca (${conteoMarcas[marca] ?? 0} productos)',
                                  seleccionado: sel,
                                  cantidad: conteoMarcas[marca] ?? 0,
                                  onTap: () => setState(() {
                                    _marcaSeleccionada = marca;
                                    _categoriaSeleccionada = 'Todas';
                                    _limiteVisible = 36;
                                  }),
                                  child: MarcaLogo(
                                    marca: marca,
                                    seleccionado: sel,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // NIVEL 2: CATEGORÍAS DENTRO DE LA MARCA
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF070E1F),
                      border: Border(
                        top: BorderSide(color: SmartEnergyColors.border),
                        bottom: BorderSide(color: SmartEnergyColors.border),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: SizedBox(
                      height: 36,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        scrollDirection: Axis.horizontal,
                        children: [
                          _PillCategoria(
                            label: _marcaSeleccionada == 'Todas'
                                ? 'Todas (${porMarca.length})'
                                : 'Todo $_marcaSeleccionada (${porMarca.length})',
                            seleccionado: categoriaActiva == 'Todas',
                            onTap: () => setState(() {
                              _categoriaSeleccionada = 'Todas';
                              _limiteVisible = 36;
                            }),
                          ),
                          ...categoriasOrdenadas.map((cat) {
                            final sel = cat == categoriaActiva;
                            return _PillCategoria(
                              label: '$cat (${conteoCats[cat]})',
                              seleccionado: sel,
                              onTap: () => setState(() {
                                _categoriaSeleccionada = cat;
                                _limiteVisible = 36;
                              }),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  // Barra de conteo y ordenamiento
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$totalFiltrados productos • Precios en Dólares (USD)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: SmartEnergyColors.steel,
                            ),
                          ),
                        ),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _orden,
                            dropdownColor: SmartEnergyColors.surfaceElevated,
                            isDense: true,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: SmartEnergyColors.cyanGlow,
                              fontWeight: FontWeight.w600,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'destacados',
                                child: Text('Orden: Destacados'),
                              ),
                              DropdownMenuItem(
                                value: 'menor_precio',
                                child: Text('Menor precio US\$'),
                              ),
                              DropdownMenuItem(
                                value: 'mayor_precio',
                                child: Text('Mayor precio US\$'),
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

                  // Grilla de productos
                  Expanded(
                    child: mostrados.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off,
                                    size: 56, color: SmartEnergyColors.steel),
                                const SizedBox(height: 10),
                                const Text(
                                  'No encontramos productos con ese filtro.',
                                  style: TextStyle(
                                      color: SmartEnergyColors.silver),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: SmartEnergyColors.cyanGlow,
                                    side: const BorderSide(
                                        color: SmartEnergyColors.electricBlue),
                                  ),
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
                                    mainAxisExtent: 332,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final prod = mostrados[index]
                                          .conPrecioCalculado(config);
                                      return _TarjetaProducto(
                                        producto: prod,
                                        onSeleccionar: () =>
                                            _mostrarDetalleProducto(
                                                context, prod, config),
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
                                              SmartEnergyColors.surfaceElevated,
                                          foregroundColor:
                                              SmartEnergyColors.cyanGlow,
                                          side: const BorderSide(
                                              color: SmartEnergyColors
                                                  .electricBlue),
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
          ),
          bottomNavigationBar: carrito.cantidadTotal > 0
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            SmartEnergyColors.cobalt,
                            SmartEnergyColors.electricBlue,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: SmartEnergyColors.electricBlue
                                .withValues(alpha: 0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _abrirCarrito(context, config),
                        child: Text(
                          'Ver Carrito (${carrito.cantidadTotal}) • ${formatearUsd(carrito.totalUsd)}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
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
      backgroundColor: SmartEnergyColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final visibles = marcas
              .where((m) => m.toLowerCase().contains(filtroMarca.toLowerCase()))
              .toList();

          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.74,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Todas las Marcas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: SmartEnergyColors.silver,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    onChanged: (v) => setModalState(() => filtroMarca = v),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Buscar marca (ej. Apple, Samsung, Honor...)',
                      prefixIcon: Icon(Icons.search,
                          color: SmartEnergyColors.electricBlue),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: visibles.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: SmartEnergyColors.border),
                      itemBuilder: (_, index) {
                        final m = visibles[index];
                        final sel = m == _marcaSeleccionada;
                        return ListTile(
                          leading: Container(
                            width: 68,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sel
                                  ? SmartEnergyColors.cobalt
                                  : SmartEnergyColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: sel
                                    ? SmartEnergyColors.cyanGlow
                                    : SmartEnergyColors.border,
                              ),
                            ),
                            child: MarcaLogo(
                              marca: m,
                              seleccionado: sel,
                              compacto: true,
                            ),
                          ),
                          title: Text(
                            m,
                            style: TextStyle(
                              color: sel
                                  ? SmartEnergyColors.cyanGlow
                                  : SmartEnergyColors.silver,
                              fontWeight:
                                  sel ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: SmartEnergyColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${conteo[m] ?? 0}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: SmartEnergyColors.steel,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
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

  void _mostrarDetalleProducto(
    BuildContext context,
    ProductoModel producto,
    ConfigTienda config,
  ) {
    VarianteProducto? seleccionada =
        producto.variantes.isNotEmpty ? producto.variantes.first : null;
    final refGs = convertirUsdAGs(producto.precioUsd, config.cotizacionUsd);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SmartEnergyColors.surface,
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
                        height: 190,
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ProductoImagen(
                          url: producto.imagenUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: SmartEnergyColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: SmartEnergyColors.electricBlue
                                    .withValues(alpha: 0.5)),
                          ),
                          child: MarcaLogo(
                            marca: producto.marca,
                            compacto: true,
                          ),
                        ),
                        Chip(
                          backgroundColor: SmartEnergyColors.surfaceElevated,
                          side: const BorderSide(color: SmartEnergyColors.border),
                          label: Text(producto.categoria,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: SmartEnergyColors.cyanGlow)),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          backgroundColor: SmartEnergyColors.surfaceElevated,
                          side: const BorderSide(color: SmartEnergyColors.border),
                          label: Text(producto.condicion,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: SmartEnergyColors.silver)),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: SmartEnergyColors.silver,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatearUsd(producto.precioUsd),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: SmartEnergyColors.cyanGlow,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '(Ref. ≈ ${formatearGs(refGs)})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SmartEnergyColors.steel,
                          ),
                        ),
                      ],
                    ),
                    if (producto.codigo.isNotEmpty)
                      Text(
                        'Código: ${producto.codigo}',
                        style: const TextStyle(
                            fontSize: 12, color: SmartEnergyColors.steel),
                      ),
                    if (producto.descripcion.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(producto.descripcion,
                          style: const TextStyle(
                              color: SmartEnergyColors.steel)),
                    ],
                    if (producto.variantes.length > 1) ...[
                      const SizedBox(height: 14),
                      const Text('Elegí opción:',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: SmartEnergyColors.silver)),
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
                            selectedColor: SmartEnergyColors.cobalt,
                            onSelected: sinStock
                                ? null
                                : (_) =>
                                    setModalState(() => seleccionada = v),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 18),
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
                                        backgroundColor:
                                            SmartEnergyColors.surfaceElevated,
                                        content: Text(
                                          '${producto.nombre} agregado al carrito',
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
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

  void _abrirCarrito(BuildContext context, ConfigTienda config) {
    final nombreCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final direccionCtrl = TextEditingController();
    final rucCtrl = TextEditingController();
    String tipoEntrega = 'Retiro en tienda';
    bool enviando = false;

    double costoEnvioUsd(String tipo) {
      if (tipo == 'Delivery local') return 3.0;
      if (tipo == 'Encomienda nacional') return 5.0;
      return 0.0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SmartEnergyColors.surface,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final carrito = ctx.watch<CarritoProvider>();
            final envioUsd = costoEnvioUsd(tipoEntrega);
            final totalFinalUsd = carrito.totalUsd + envioUsd;
            final totalRefGs =
                convertirUsdAGs(totalFinalUsd, config.cotizacionUsd);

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
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: SmartEnergyColors.silver,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (carrito.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Tu carrito está vacío',
                            style: TextStyle(color: SmartEnergyColors.steel),
                          ),
                        ),
                      )
                    else ...[
                      ...carrito.items.map((item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              item.producto.nombre,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                color: SmartEnergyColors.silver,
                              ),
                            ),
                            subtitle: Text(
                              '${item.producto.marca} • ${formatearUsd(item.subtotalUsd)}',
                              style: const TextStyle(
                                color: SmartEnergyColors.cyanGlow,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline,
                                      color: SmartEnergyColors.steel),
                                  onPressed: () =>
                                      carrito.quitarUnidad(item.claveUnica),
                                ),
                                Text(
                                  '${item.cantidad}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: SmartEnergyColors.electricBlue),
                                  onPressed: () => carrito.agregarProducto(
                                      item.producto, item.variante),
                                ),
                              ],
                            ),
                          )),
                      const Divider(color: SmartEnergyColors.border),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Método de entrega',
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: tipoEntrega,
                            dropdownColor: SmartEnergyColors.surfaceElevated,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: 'Retiro en tienda',
                                child: Text('Retiro en tienda (Gratis)'),
                              ),
                              DropdownMenuItem(
                                value: 'Delivery local',
                                child: Text('Delivery local (+ US\$ 3.00)'),
                              ),
                              DropdownMenuItem(
                                value: 'Encomienda nacional',
                                child: Text(
                                    'Encomienda a todo el país (+ US\$ 5.00)'),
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
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: telefonoCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp / Teléfono *',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: direccionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad y Dirección de entrega',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: rucCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Cédula o RUC para factura',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total a pagar:',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: SmartEnergyColors.silver,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatearUsd(totalFinalUsd),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: SmartEnergyColors.cyanGlow,
                                ),
                              ),
                              Text(
                                'Ref. ≈ ${formatearGs(totalRefGs)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: SmartEnergyColors.steel,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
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
                                    subtotalUsd: carrito.totalUsd,
                                    costoEnvioUsd: envioUsd,
                                    cotizacionUsd: config.cotizacionUsd,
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
                                        'Tu orden #$pedidoId por ${formatearUsd(totalFinalUsd)} fue guardada correctamente.\n\nPróximo paso: botón directo de pago con Pagopar.',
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
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                )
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

class _BotonLogoMarca extends StatelessWidget {
  final String tooltip;
  final bool seleccionado;
  final int cantidad;
  final VoidCallback onTap;
  final Widget child;

  const _BotonLogoMarca({
    required this.tooltip,
    required this.seleccionado,
    required this.cantidad,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minWidth: 58),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: seleccionado
                  ? const LinearGradient(
                      colors: [
                        SmartEnergyColors.cobalt,
                        SmartEnergyColors.electricBlue,
                      ],
                    )
                  : null,
              color: seleccionado ? null : SmartEnergyColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: seleccionado
                    ? SmartEnergyColors.cyanGlow
                    : SmartEnergyColors.border,
                width: seleccionado ? 1.4 : 1,
              ),
              boxShadow: seleccionado
                  ? [
                      BoxShadow(
                        color: SmartEnergyColors.electricBlue
                            .withValues(alpha: 0.4),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: child,
                ),
                Positioned(
                  right: -4,
                  top: -2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: seleccionado
                          ? Colors.black.withValues(alpha: 0.35)
                          : SmartEnergyColors.bgDark,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$cantidad',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: seleccionado
                            ? Colors.white
                            : SmartEnergyColors.steel,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillCategoria extends StatelessWidget {
  final String label;
  final bool seleccionado;
  final VoidCallback onTap;

  const _PillCategoria({
    required this.label,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: seleccionado
                ? SmartEnergyColors.electricBlue.withValues(alpha: 0.2)
                : SmartEnergyColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: seleccionado
                  ? SmartEnergyColors.cyanGlow
                  : SmartEnergyColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: seleccionado ? FontWeight.bold : FontWeight.w500,
              color: seleccionado
                  ? SmartEnergyColors.cyanGlow
                  : SmartEnergyColors.steel,
            ),
          ),
        ),
      ),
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
          color: SmartEnergyColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SmartEnergyColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(13)),
                  child: Container(
                    height: 152,
                    width: double.infinity,
                    color: SmartEnergyColors.cardImageBg,
                    padding: const EdgeInsets.all(8),
                    child: ProductoImagen(
                      url: producto.imagenUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: SmartEnergyColors.bgDark.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: SmartEnergyColors.electricBlue
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: MarcaLogo(
                      marca: producto.marca,
                      compacto: true,
                    ),
                  ),
                ),
                if (!esNuevo)
                  Positioned(
                    top: 7,
                    right: 7,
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
                          fontSize: 9.5,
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
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.categoria,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: SmartEnergyColors.cyanGlow,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      producto.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                        height: 1.2,
                        color: SmartEnergyColors.silver,
                      ),
                    ),
                    const Spacer(),
                    if (producto.precioAnteriorUsd != null &&
                        producto.precioAnteriorUsd! > 0)
                      Text(
                        formatearUsd(producto.precioAnteriorUsd!),
                        style: const TextStyle(
                          fontSize: 11,
                          color: SmartEnergyColors.steel,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      formatearUsd(producto.precioUsd),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            SmartEnergyColors.cobalt,
                            SmartEnergyColors.electricBlue,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          minimumSize: const Size(0, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed:
                            producto.stockTotal > 0 ? onSeleccionar : null,
                        child: const Text(
                          'Ver / Comprar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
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
