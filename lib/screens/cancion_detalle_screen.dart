// lib/screens/cancion_detalle_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design/design.dart';
import '../models/cancion.dart';
import '../models/usuario.dart';
import '../services/audio_cache_service.dart';
import '../services/cancion_service.dart';
import '../services/player_service.dart';
import '../services/reproduccion_service.dart';
import '../services/usuario_service.dart';
import '../theme/colors.dart';
import '../widgets/cancion_detalle/cancion_hero.dart';
import '../widgets/cancion_detalle/cancion_partitura_fija.dart';
import '../widgets/cancion_detalle/cancion_tab_info.dart';
import '../widgets/cancion_detalle/cancion_tab_letra.dart';
import 'agregar_cancion_screen.dart';
import 'compartir_imagen_screen.dart';
import 'editor_timing_screen.dart';
import 'modo_ensayo_screen.dart';
import 'presentacion_screen.dart';

class CancionDetalleScreen extends StatefulWidget {
  final Cancion cancion;
  final List<Cancion> cola;
  const CancionDetalleScreen({super.key, required this.cancion, this.cola = const []});

  @override
  State<CancionDetalleScreen> createState() => _CancionDetalleScreenState();
}

class _CancionDetalleScreenState extends State<CancionDetalleScreen> {
  final _player = PlayerService();
  Usuario? _usuario;
  int _indiceCola = -1;

  Cancion get _cancionActual => _indiceCola >= 0 && _indiceCola < widget.cola.length
      ? widget.cola[_indiceCola]
      : widget.cancion;

  Future<void> _cambiarCancion(int direccion) async {
    if (widget.cola.isEmpty) return;
    final actual = _indiceCola >= 0 ? _indiceCola : widget.cola.indexWhere((x) => x.id == _cancionActual.id);
    final nuevo = actual + direccion;
    if (nuevo < 0 || nuevo >= widget.cola.length) return;
    final cancionAnterior = _cancionActual;
    final estabaReproduciendo = _player.sonando(cancionAnterior.id);
    final estabaCargada = _player.cancionActualId == cancionAnterior.id;
    setState(() => _indiceCola = nuevo);
    _player.establecerCola(widget.cola, actual: _cancionActual);
    if (estabaCargada) {
      if (_cancionActual.audioUrl.isEmpty) {
        await _player.detener();
        _player.establecerCola(widget.cola, actual: _cancionActual);
      } else {
        await _player.seleccionar(_cancionActual, reproducir: estabaReproduciendo);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _indiceCola = widget.cola.indexWhere((x) => x.id == widget.cancion.id);
    _player.establecerCola(widget.cola, actual: widget.cancion);
    _player.estado.addListener(_sincronizarCancion);
    _cargarUsuario();
  }

  void _sincronizarCancion() {
    final id = _player.estado.value.cancionId;
    if (id == null || !mounted || widget.cola.isEmpty) return;
    final indice = widget.cola.indexWhere((c) => c.id == id);
    if (indice >= 0 && indice != _indiceCola) setState(() => _indiceCola = indice);
  }

  @override
  void dispose() {
    _player.estado.removeListener(_sincronizarCancion);
    super.dispose();
  }

  Future<void> _cargarUsuario() async {
    final u = await UsuarioService().miUsuarioActual();
    if (mounted) setState(() => _usuario = u);
  }

  Future<void> _togglePlay() async {
    final yaSonaba = _player.sonando(_cancionActual.id);
    await _player.toggle(_cancionActual);
    if (_player.sonando(_cancionActual.id) && !yaSonaba) {
      await ReproduccionService.contarUnaVez(_cancionActual.id);
    }
  }

  Future<void> _abrirEditorTiming() async {
    final cancion = _cancionActual;
    try {
      await _player.seleccionar(cancion, reproducir: false);
      var duracion = _player.player.duration;
      if (duracion == null || duracion <= Duration.zero) {
        duracion = await _player.player.durationStream
            .where((valor) => valor != null && valor > Duration.zero)
            .map((valor) => valor!)
            .first
            .timeout(const Duration(seconds: 15));
      }
      final duracionFinal = duracion;
      if (_player.cancionActualId != cancion.id ||
          duracionFinal == null || duracionFinal <= Duration.zero) {
        throw StateError('No se pudo cargar el audio de esta canción.');
      }
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => EditorTimingScreen(
            cancion: cancion,
            duracionAudio: duracionFinal,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Error al abrir el editor de timing: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el editor de timing.')),
      );
    }
  }

  Future<void> _compartir() async {
    final c = _cancionActual;
    final sb = StringBuffer();
    sb.writeln('🎵 *${c.titulo}*');
    if (c.autor.isNotEmpty) sb.writeln('✍️ Autor: ${c.autor}');
    if (c.ritmo.isNotEmpty) sb.writeln('🎶 Ritmo: ${c.ritmo}');
    sb.writeln('\n— Enviado desde Allin Kawsay');

    final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(sb.toString())}');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _borrarCache() async {
    await AudioCacheService().borrar(_cancionActual.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Caché borrado')));
    }
  }

  void _editar() async {
    final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => AgregarCancionScreen(cancion: _cancionActual)));
    if (res == true && mounted) Navigator.pop(context); // Si se editó, cerramos el detalle para actualizar
  }

  void _eliminar() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar canción'),
        content: Text('¿Eliminar "${_cancionActual.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await CancionService().eliminar(_cancionActual.id);
      if (mounted) Navigator.pop(context); // Volvemos a la lista
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _cancionActual;
    final esFavorito = _usuario?.esFavorito(c.id) ?? false;
    final esAdmin = _usuario?.esAdmin ?? false;

    return DefaultTabController(
      length: 2,
      child: ValueListenableBuilder<EstadoPlayer>(
        valueListenable: _player.estado,
        builder: (context, estado, _) {
          final sonando = estado.cancionId == c.id;
          final reproduciendo = sonando && estado.playing;
          final cargando = sonando && estado.cargando;

          return Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -250) _cambiarCancion(1);
                if (velocity > 250) _cambiarCancion(-1);
              },
              child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    elevation: 0,
                    pinned: true,
                    actions: [
                      IconButton(icon: const Icon(Icons.share), onPressed: _compartir),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (v) {
                          if (v == 'presentacion') {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => PresentacionScreen(cancion: c)));
                          } else if (v == 'imagen') {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => CompartirImagenScreen(cancion: c)));
                          } else if (v == 'cache') {
                            _borrarCache();
                          } else if (v == 'editar') {
                            _editar();
                          } else if (v == 'eliminar') {
                            _eliminar();
                          }
                        },
                        itemBuilder: (_) => [
                          if (esAdmin) ...[
                            const PopupMenuItem(value: 'editar', child: Text('Editar Canción')),
                            const PopupMenuItem(value: 'eliminar', child: Text('Eliminar Canción', style: TextStyle(color: Colors.red))),
                            const PopupMenuDivider(),
                          ],
                          const PopupMenuItem(value: 'presentacion', child: Text('Modo Presentación')),
                          const PopupMenuItem(value: 'imagen', child: Text('Compartir Imagen')),
                          const PopupMenuItem(value: 'cache', child: Text('Borrar caché')),
                        ],
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Column(children: [
                        CancionHero(
                          cancion: c,
                          esFavorito: esFavorito,
                          reproduciendo: reproduciendo,
                          cargando: cargando,
                          onToggleFavorito: () async {
                            await UsuarioService().toggleFavorito(c.id);
                            await _cargarUsuario();
                          },
                          onTogglePlay: _togglePlay,
                          onPracticar: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => ModoEnsayoScreen(cancion: c)));
                          },
                          onEditarTiming:
                              esAdmin && c.audioUrl.isNotEmpty
                                  ? _abrirEditorTiming
                                  : null,
                        ),
                        CancionPartituraFija(cancion: c),
                        if (widget.cola.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Sp.sm),
                            child: Text(
                              '${_indiceCola + 1} de ${widget.cola.length} · Desliza para cambiar de canción',
                              style: AppType.captionXs.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45)),
                            ),
                          ),
                      ]),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarDelegate(
                      TabBar(
                        indicatorColor: AppColors.dorado,
                        labelColor: AppColors.granate,
                        unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        labelStyle: AppType.label.copyWith(letterSpacing: 1),
                        tabs: const [
                          Tab(text: 'LETRA'),
                          Tab(text: 'INFO'),
                        ],
                      ),
                      Theme.of(context).scaffoldBackgroundColor,
                    ),
                  ),
                ];
              },
              body: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  CancionTabLetra(cancion: c),
                  CancionTabInfo(cancion: c),
                ],
              ),
              ),
              ),
          );
        },
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _TabBarDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) => false;
}