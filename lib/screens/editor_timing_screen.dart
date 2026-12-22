import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/cancion.dart';
import '../models/timing_cancion.dart';
import '../models/timing_letra.dart';
import '../models/timing_zampona.dart';
import '../models/timing_numerofonia.dart';
import '../widgets/visor_numerofonia.dart';
import '../services/audio_waveform_service.dart';
import '../services/player_service.dart';
import '../services/timing_service.dart';
import '../widgets/editor_timing/panel_grabacion_letras.dart';
import '../widgets/editor_timing/panel_grabacion_zampona.dart';
import '../widgets/editor_timing/timeline_editor.dart';

List<TimingLetra> extraerLineas(Cancion cancion) {
  final textos = cancion.letras.isNotEmpty
      ? cancion.letras.map((letra) => letra.texto).toList()
      : cancion.letra.trim().isEmpty
          ? <String>[]
          : [cancion.letra];
  final lineas = <TimingLetra>[];

  for (var estrofaIndex = 0; estrofaIndex < textos.length; estrofaIndex++) {
    for (final linea in textos[estrofaIndex].split(RegExp(r'\r?\n'))) {
      final texto = linea.trim();
      if (texto.isEmpty) continue;

      final lineaIndex = lineas.length;
      lineas.add(
        TimingLetra(
          id: '${cancion.id}_linea_$lineaIndex',
          texto: texto,
          inicio: Duration.zero,
          fin: Duration.zero,
          lineaIndex: lineaIndex,
          estrofaIndex: estrofaIndex,
        ),
      );
    }
  }
  return lineas;
}

enum ModoEdicion { letras, zampona, numerofonia }

class EditorTimingScreen extends StatefulWidget {
  final Cancion cancion;
  final Duration duracionAudio;

  const EditorTimingScreen({
    super.key,
    required this.cancion,
    required this.duracionAudio,
  });

  @override
  State<EditorTimingScreen> createState() => _EditorTimingScreenState();
}

class _EditorTimingScreenState extends State<EditorTimingScreen> {
  final _player = PlayerService().player;
  final _timingService = TimingService();
  final _waveformService = AudioWaveformService();

  late TimingCancion _timing;
  ModoEdicion _modo = ModoEdicion.letras;

  Duration _posicion = Duration.zero;
  bool _reproduciendo = false;
  double _velocidad = 1.0;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  double _pixelsPerSecond = 60.0;
  static const _minPps = 20.0;
  static const _maxPps = 400.0;

  bool _snap = false;
  final Duration _gridMs = const Duration(milliseconds: 100);

  final List<TimingCancion> _historial = [];
  final List<TimingCancion> _futuro = [];

  TimingLetra? _letraSel;
  TimingZampona? _zamponaSel;
  TimingNumerofonia? _tablaSel;
  int _estrofaTabla = 0;
  bool _cargando = true;
  String? _errorCarga;
  List<double> _waveformSamples = const [];
  bool _cargandoWaveform = true;
  String? _errorWaveform;
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    _cargar();
    _cargarFormaDeOnda();
    _posSub = _player.createPositionStream(
      steps: 120,
      minPeriod: const Duration(milliseconds: 8),
      maxPeriod: const Duration(milliseconds: 24),
    ).listen((d) {
      if (mounted) setState(() => _posicion = d);
    });
    _playerStateSub = _player.playerStateStream.listen((state) {
      if (mounted) setState(() => _reproduciendo = state.playing);
    });
  }

  Future<void> _cargarFormaDeOnda() async {
    if (!_cargandoWaveform && mounted) {
      setState(() {
        _cargandoWaveform = true;
        _errorWaveform = null;
      });
    }
    if (widget.cancion.audioUrl.isEmpty) {
      if (mounted) {
        setState(() {
          _errorWaveform = 'Esta canción no tiene audio disponible.';
          _cargandoWaveform = false;
        });
      }
      return;
    }

    try {
      final samples = await _waveformService.extraer(
        cancionId: widget.cancion.id,
        audioUrl: widget.cancion.audioUrl,
      );
      if (!mounted) return;
      setState(() {
        _waveformSamples = samples;
        _cargandoWaveform = false;
        _errorWaveform = null;
      });
    } catch (error, stackTrace) {
      debugPrint('Error al extraer forma de onda: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _errorWaveform = 'No se pudo extraer la forma de onda del audio.';
        _cargandoWaveform = false;
      });
    }
  }

  Future<void> _cargar() async {
    try {
      final tieneLetrasGuardadas =
          await _timingService.tieneLetrasGuardadas(widget.cancion.id);
      final timing = await _timingService.cargar(
        widget.cancion.id,
        widget.duracionAudio,
      );
      final letras = tieneLetrasGuardadas
          ? (List<TimingLetra>.from(timing.letras)
            ..sort((a, b) => a.lineaIndex.compareTo(b.lineaIndex)))
          : _crearTimingsLetras();
      if (!mounted) return;
      setState(() {
        _timing = timing.copyWith(letras: letras);
        _cargando = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Error al cargar timing: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _errorCarga = 'No se pudo cargar el timing guardado.';
        _cargando = false;
      });
    }
  }

  List<TimingLetra> _crearTimingsLetras() => extraerLineas(widget.cancion);

  @override
  void dispose() {
    final savePending = _saveDebounce?.isActive ?? false;
    _saveDebounce?.cancel();
    if (savePending) {
      unawaited(
        _timingService.guardar(widget.cancion.id, _timing).catchError(
          (Object error, StackTrace stackTrace) {
            debugPrint('Error al guardar timing al cerrar: $error\n$stackTrace');
          },
        ),
      );
    }
    _posSub?.cancel();
    _playerStateSub?.cancel();
    _player.pause();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_reproduciendo) {
      await _player.pause();
      if (mounted) setState(() => _reproduciendo = false);
    } else {
      await _player.setSpeed(_velocidad);
      await _player.seek(_posicion);
      try {
        await _player.play();
      } catch (error, stackTrace) {
        debugPrint('Error al reproducir audio en editor: $error\n$stackTrace');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo reproducir el audio.')),
        );
      }
    }
  }

  Future<void> _seek(Duration d) async {
    final clamped = Duration(
      milliseconds: d.inMilliseconds
          .clamp(0, widget.duracionAudio.inMilliseconds)
          .toInt(),
    );
    setState(() => _posicion = clamped);
    await _player.seek(clamped);
  }

  void _cambiarVelocidad(double v) {
    setState(() => _velocidad = v);
    if (_reproduciendo) _player.setSpeed(v);
  }

  void _zoom(double factor) {
    setState(() {
      _pixelsPerSecond = (_pixelsPerSecond * factor)
          .clamp(_minPps, _maxPps)
          .toDouble();
    });
  }

  void _snapshot() {
    _historial.add(_timing);
    if (_historial.length > 50) _historial.removeAt(0);
    _futuro.clear();
  }

  void _undo() {
    if (_historial.isEmpty) return;
    setState(() {
      _futuro.add(_timing);
      _timing = _historial.removeLast();
      _letraSel = null;
      _zamponaSel = null;
      _tablaSel = null;
    });
    _autoGuardar();
  }

  void _redo() {
    if (_futuro.isEmpty) return;
    setState(() {
      _historial.add(_timing);
      _timing = _futuro.removeLast();
      _letraSel = null;
      _zamponaSel = null;
      _tablaSel = null;
    });
    _autoGuardar();
  }

  void _actualizarLetra(TimingLetra nueva) {
    _snapshot();
    final nuevas = _timing.letras
        .map((letra) => letra.id == nueva.id ? nueva : letra)
        .toList();
    setState(() {
      _timing = _timing.copyWith(letras: nuevas);
      if (_letraSel?.id == nueva.id) _letraSel = nueva;
    });
    _autoGuardar();
  }

  void _eliminarLetra(TimingLetra letra) {
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(
        letras: _timing.letras.where((item) => item.id != letra.id).toList(),
      );
      _letraSel = null;
    });
    _autoGuardar();
  }

  Future<void> _crearClipLetra() async {
    final pendientes = _timing.letras
        .where(
          (letra) =>
              letra.inicio == Duration.zero && letra.fin == Duration.zero,
        )
        .toList()
      ..sort((a, b) => a.lineaIndex.compareTo(b.lineaIndex));
    TimingLetra? seleccionadaPendiente;
    for (final pendiente in pendientes) {
      if (pendiente.id == _letraSel?.id) {
        seleccionadaPendiente = pendiente;
        break;
      }
    }
    final lineaBase =
        seleccionadaPendiente ?? (pendientes.isEmpty ? null : pendientes.first);
    final controller = TextEditingController(text: lineaBase?.texto ?? '');

    final texto = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Añadir clip de letra'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Texto de la línea',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Crear clip'),
          ),
        ],
      ),
    );
    controller.dispose();

    final textoLimpio = texto?.trim();
    if (!mounted || textoLimpio == null || textoLimpio.isEmpty) return;

    final totalMs = widget.duracionAudio.inMilliseconds;
    if (totalMs <= 0) return;
    var inicioMs = _snapDuration(_posicion)
        .inMilliseconds
        .clamp(0, totalMs)
        .toInt();
    if (inicioMs >= totalMs) {
      inicioMs = (totalMs - 200).clamp(0, totalMs).toInt();
    }
    final finMs = (inicioMs + 2000).clamp(0, totalMs).toInt();
    final inicio = Duration(milliseconds: inicioMs);
    final fin = Duration(milliseconds: finMs);
    final clip = lineaBase == null
        ? TimingLetra(
            id: '${widget.cancion.id}_${DateTime.now().microsecondsSinceEpoch}',
            texto: textoLimpio,
            inicio: inicio,
            fin: fin,
            lineaIndex: _timing.letras.fold<int>(
              0,
              (maximo, letra) =>
                  letra.lineaIndex >= maximo ? letra.lineaIndex + 1 : maximo,
            ),
          )
        : lineaBase.copyWith(
            texto: textoLimpio,
            inicio: inicio,
            fin: fin,
          );

    _snapshot();
    final nuevas = List<TimingLetra>.from(_timing.letras);
    final index = nuevas.indexWhere((letra) => letra.id == clip.id);
    if (index >= 0) {
      nuevas[index] = clip;
    } else {
      nuevas.add(clip);
    }
    setState(() {
      _timing = _timing.copyWith(letras: nuevas);
      _letraSel = clip;
    });
    _autoGuardar();
  }

  void _agregarZampona(TimingZampona nota) {
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(
        zampona: [..._timing.zampona, nota]
          ..sort((a, b) => a.inicio.compareTo(b.inicio)),
      );
    });
    _autoGuardar();
  }

  void _actualizarZampona(TimingZampona nota) {
    if (!mounted) return;
    _snapshot();
    final nuevas = _timing.zampona
        .map((item) => item.id == nota.id ? nota : item)
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    setState(() {
      _timing = _timing.copyWith(zampona: nuevas);
      if (_zamponaSel?.id == nota.id) _zamponaSel = nota;
    });
    _autoGuardar();
  }

  void _eliminarZampona(TimingZampona nota) {
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(
        zampona: _timing.zampona.where((item) => item.id != nota.id).toList(),
      );
      _zamponaSel = null;
    });
    _autoGuardar();
  }

  void _agregarTimingTabla(int estrofa, int columna, bool fila7, int notaIndex) {
    final inicio = _snapDuration(_posicion);
    final item = TimingNumerofonia(
      id: 'tabla_${DateTime.now().microsecondsSinceEpoch}',
      estrofa: estrofa, columna: columna, esFila7: fila7,
      notaIndex: notaIndex, inicio: inicio,
      fin: inicio + const Duration(milliseconds: 220),
    );
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(
        tabla: [..._timing.tabla, item]..sort((a, b) => a.inicio.compareTo(b.inicio)),
      );
      _tablaSel = item;
    });
    _autoGuardar();
  }

  void _actualizarTimingTabla(TimingNumerofonia item) {
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(
        tabla: _timing.tabla.map((e) => e.id == item.id ? item : e).toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio)),
      );
      _tablaSel = item;
    });
    _autoGuardar();
  }

  void _eliminarTimingTabla(TimingNumerofonia item) {
    _snapshot();
    setState(() {
      _timing = _timing.copyWith(tabla: _timing.tabla.where((e) => e.id != item.id).toList());
      _tablaSel = null;
    });
    _autoGuardar();
  }

  Widget _buildPanelNumerofonia() {
    final estrofas = widget.cancion.estrofas.where((e) => !e.vacia).toList();
    if (estrofas.isEmpty) {
      return const Center(child: Text('Esta canción todavía no tiene tabla de numerofonía.'));
    }
    final index = _estrofaTabla.clamp(0, estrofas.length - 1).toInt();
    final estrofa = estrofas[index];
    final activa = _tablaSel == null ? null : CeldaActiva(
      estrofa: 0, columna: _tablaSel!.columna,
      esFila7: _tablaSel!.esFila7, notaIndex: _tablaSel!.notaIndex,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(children: [
            const Text('Estrofa'),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: index,
              items: List.generate(estrofas.length, (i) =>
                DropdownMenuItem(value: i, child: Text('Estrofa ${i + 1}'))),
              onChanged: (v) => setState(() { _estrofaTabla = v ?? 0; _tablaSel = null; }),
            ),
            const Spacer(),
            Text('${_timing.tabla.length} clips', style: Theme.of(context).textTheme.labelSmall),
          ]),
        ),
        Expanded(child: SingleChildScrollView(
          child: Column(children: [
            FittedBox(fit: BoxFit.scaleDown, child: VisorNumerofonia(
              estrofas: [estrofa], escala: 0.9, celdaActiva: activa,
            )),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (var col = 0; col < estrofa.columnas.length; col++) ...[
                if (estrofa.columnas[col].nota7.trim().isNotEmpty)
                  _botonNotaTabla(index, col, true, estrofa.columnas[col].nota7),
                if (estrofa.columnas[col].nota6.trim().isNotEmpty)
                  _botonNotaTabla(index, col, false, estrofa.columnas[col].nota6),
              ],
            ]),
            if (_tablaSel != null)
              TextButton.icon(
                onPressed: () => _eliminarTimingTabla(_tablaSel!),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar clip seleccionado'),
              ),
          ]),
        )),
      ],
    );
  }

  Widget _botonNotaTabla(int estrofa, int columna, bool fila7, String valor) {
    final color = fila7 ? const Color(0xFF4A90E2) : const Color(0xFF7ED321);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      ),
      onPressed: () {
        final existentes = _timing.tabla.where((e) =>
          e.estrofa == estrofa && e.columna == columna && e.esFila7 == fila7);
        final notaIndex = existentes.length;
        _agregarTimingTabla(estrofa, columna, fila7, notaIndex);
      },
      child: Text('${fila7 ? '7' : '6'} · ${valor.trim()}'),
    );
  }

  void _autoGuardar() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), () async {
      try {
        await _timingService.guardar(widget.cancion.id, _timing);
      } catch (error, stackTrace) {
        debugPrint('Error al guardar timing: $error\n$stackTrace');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el timing.')),
        );
      }
    });
  }

  Duration _snapDuration(Duration d) {
    if (!_snap) return d;
    final ms = d.inMilliseconds;
    final gridMs = _gridMs.inMilliseconds;
    return Duration(milliseconds: (ms / gridMs).round() * gridMs);
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_errorCarga != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorCarga!),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _cargando = true;
                    _errorCarga = null;
                  });
                  _cargar();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Editar timing · ${widget.cancion.titulo}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _historial.isEmpty ? null : _undo,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: _futuro.isEmpty ? null : _redo,
          ),
          IconButton(
            tooltip: 'Guardar',
            icon: const Icon(Icons.save_outlined),
            onPressed: () async {
              _saveDebounce?.cancel();
              try {
                await _timingService.guardar(widget.cancion.id, _timing);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Timing guardado')),
                );
              } catch (error, stackTrace) {
                debugPrint('Error al guardar timing: $error\n$stackTrace');
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No se pudo guardar el timing.')),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildModoSelector(),
          Expanded(
            child: TimelineEditor(
              duracionTotal: widget.duracionAudio,
              posicion: _posicion,
              letras: _timing.letras,
              zampona: _timing.zampona,
              tabla: _timing.tabla,
              tablaSeleccionada: _tablaSel,
              onSeleccionarTabla: (item) => setState(() => _tablaSel = item),
              onActualizarTabla: _actualizarTimingTabla,
              pixelsPerSecond: _pixelsPerSecond,
              letraSeleccionada: _letraSel,
              zamponaSeleccionada: _zamponaSel,
              waveformSamples: _waveformSamples,
              waveformLoading: _cargandoWaveform,
              waveformError: _errorWaveform,
              onSeek: _seek,
              onSeleccionarLetra: (letra) => setState(() => _letraSel = letra),
              onSeleccionarZampona: (nota) =>
                  setState(() => _zamponaSel = nota),
              onActualizarLetra: _actualizarLetra,
              onActualizarZampona: _actualizarZampona,
              onAgregarLetra: _crearClipLetra,
              onReintentarWaveform: _cargarFormaDeOnda,
            ),
          ),
          _buildTransporte(),
          _buildPanelEdicion(),
        ],
      ),
    );
  }

  Widget _buildModoSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _chipModo('Letras', ModoEdicion.letras, Icons.text_fields),
          const SizedBox(width: 8),
          _chipModo('Zampoña', ModoEdicion.zampona, Icons.music_note),
          const SizedBox(width: 8),
          _chipModo('Tabla', ModoEdicion.numerofonia, Icons.grid_on),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(_snap ? Icons.grid_on : Icons.grid_off),
            tooltip: 'Snap',
            onPressed: () => setState(() => _snap = !_snap),
          ),
          if (_zamponaSel != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar nota seleccionada',
              onPressed: () => _eliminarZampona(_zamponaSel!),
            ),
          TextButton(
            onPressed: _timing.zampona.isEmpty
                ? null
                : () {
                    _snapshot();
                    setState(() {
                      _timing = _timing.copyWith(zampona: []);
                      _zamponaSel = null;
                    });
                    _autoGuardar();
                  },
            child: const Text('Limpiar zampoña'),
          ),
        ],
      ),
    );
  }

  Widget _chipModo(String texto, ModoEdicion modo, IconData icono) {
    final seleccionado = _modo == modo;
    return ChoiceChip(
      avatar: Icon(icono, size: 18),
      label: Text(texto),
      selected: seleccionado,
      onSelected: (_) => setState(() => _modo = modo),
    );
  }

  Widget _buildTransporte() {
    final posTxt = _fmt(_posicion);
    final totalTxt = _fmt(widget.duracionAudio);
    final colors = Theme.of(context).colorScheme;
    final totalMs = widget.duracionAudio.inMilliseconds;
    final safeMax = totalMs > 0 ? totalMs.toDouble() : 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              min: 0,
              max: safeMax,
              value: _posicion.inMilliseconds
                  .clamp(0, safeMax.toInt())
                  .toDouble(),
              onChanged: totalMs > 0
                  ? (v) => _seek(Duration(milliseconds: v.round()))
                  : null,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: () => _seek(Duration.zero),
                ),
                IconButton(
                  iconSize: 36,
                  icon: Icon(
                    _reproduciendo ? Icons.pause_circle : Icons.play_circle,
                  ),
                  onPressed: _togglePlay,
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: () => _seek(widget.duracionAudio),
                ),
                const SizedBox(width: 8),
                Text(
                  '$posTxt / $totalTxt',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<double>(
                  value: _velocidad,
                  items: const [
                    DropdownMenuItem(value: 0.5, child: Text('0.5×')),
                    DropdownMenuItem(value: 0.75, child: Text('0.75×')),
                    DropdownMenuItem(value: 1.0, child: Text('1×')),
                  ],
                  onChanged: (v) {
                    if (v != null) _cambiarVelocidad(v);
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.zoom_out),
                  onPressed: () => _zoom(0.7),
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in),
                  onPressed: () => _zoom(1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelEdicion() {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: _modo == ModoEdicion.numerofonia
          ? _buildPanelNumerofonia()
          : _modo == ModoEdicion.letras
          ? PanelGrabacionLetras(
              cancionId: widget.cancion.id,
              letras: _timing.letras,
              posicion: _posicion,
              reproduciendo: _reproduciendo,
              onSeek: _seek,
              onPlayPause: _togglePlay,
              onActualizar: _actualizarLetra,
              onEliminar: _eliminarLetra,
              letraSeleccionada: _letraSel,
              onSeleccionar: (letra) => setState(() => _letraSel = letra),
            )
          : PanelGrabacionZampona(
              reproduciendo: _reproduciendo,
              onPlayPause: _togglePlay,
              onNotaPresionada: (notaId, fila, posicion) {
                final ahora = _snapDuration(_posicion);
                _agregarZampona(
                  TimingZampona(
                    id: '${DateTime.now().microsecondsSinceEpoch}',
                    notaId: notaId,
                    fila: fila,
                    posicion: posicion,
                    inicio: ahora,
                    fin: ahora + const Duration(milliseconds: 220),
                  ),
                );
              },
              onNotaLiberada: (notaId) {
                for (final nota in _timing.zampona.reversed) {
                  if (nota.notaId == notaId) {
                    if (_posicion > nota.inicio) {
                      _actualizarZampona(nota.copyWith(fin: _posicion));
                    }
                    break;
                  }
                }
              },
            ),
    );
  }

  String _fmt(Duration duration) {
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final ms =
        (duration.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return '$m:$s.$ms';
  }
}
