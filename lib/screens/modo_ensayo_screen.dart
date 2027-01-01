// lib/screens/modo_ensayo_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../design/design.dart';
import '../models/bloque_audio.dart';
import '../models/cancion.dart';
import '../models/numerofonia.dart';
import '../models/timing_cancion.dart';
import '../models/timing_letra.dart';
import '../models/timing_zampona.dart';
import '../models/timing_numerofonia.dart';
import '../models/zampona_nota.dart';
import '../services/player_service.dart';
import '../services/timing_service.dart';
import '../services/zampona_service.dart';
import '../theme/colors.dart';
import '../widgets/visor_numerofonia.dart';
import '../widgets/ensayo/controles_ensayo.dart';
import '../widgets/ensayo/guia_visual_ensayo.dart';
import '../widgets/zampona/tool_scaffold.dart';
import '../widgets/zampona/zampona_widget.dart';

class ModoEnsayoScreen extends StatefulWidget {
  final Cancion cancion;
  const ModoEnsayoScreen({super.key, required this.cancion});

  @override
  State<ModoEnsayoScreen> createState() => _ModoEnsayoScreenState();
}

class _EventoEnsayo {
  final int columna;
  final bool esFila7;
  final int notaIndex;
  final String idNota;
  final int inicioMs;
  final int finMs;
  _EventoEnsayo({
    required this.columna,
    required this.esFila7,
    required this.notaIndex,
    required this.idNota,
    required this.inicioMs,
    required this.finMs,
  });
}

class _NotaPartitura {
  final int columna;
  final bool esFila7;
  final int notaIndex;
  final String idNota;

  const _NotaPartitura({
    required this.columna,
    required this.esFila7,
    required this.notaIndex,
    required this.idNota,
  });
}

class _ModoEnsayoScreenState extends State<ModoEnsayoScreen> {
  final _player = PlayerService().player;
  final _service = ZamponaService();
  bool _cargando = true;
  double _velocidad = 1.0;
  bool _bucle = true;
  int _bloqueActual = -1;
  final Set<String> _notasManual = {};
  
  CeldaActiva? _celdaActiva;
  String? _notaSonando;
  int _lineaLetraActiva = 0;
  TimingLetra? _letraTimingActiva;
  TimingNumerofonia? _tablaActiva;
  TimingCancion _timing = const TimingCancion();
  String? _errorTiming;
  
  late List<BloqueAudio> _bloques;
  List<_EventoEnsayo> _eventosDelBloque = [];
  Duration _pos = Duration.zero;
  Duration? _duracion;
  StreamSubscription<Duration>? _subPos;
  StreamSubscription<Duration?>? _subDuracion;
  StreamSubscription<PlayerState>? _subEstado;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _bloques = widget.cancion.setlist;
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    try {
      await _player.stop();
      if (widget.cancion.audioUrl.isNotEmpty) {
        final tag = MediaItem(id: 'ensayo_${widget.cancion.id}', title: 'Ensayo: ${widget.cancion.titulo}', artist: 'Allin Kawsay');
        await _player.setAudioSource(AudioSource.uri(Uri.parse(widget.cancion.audioUrl), tag: tag));
        await _player.setLoopMode(_bucle ? LoopMode.one : LoopMode.off);

        _subPos = _player.createPositionStream(
          steps: 120,
          minPeriod: const Duration(milliseconds: 8),
          maxPeriod: const Duration(milliseconds: 24),
        ).listen((p) {
          _pos = p;
          _actualizarEstado();
        });
        _subDuracion = _player.durationStream.listen((d) {
          if (mounted) setState(() => _duracion = d);
        });
        _subEstado = _player.playerStateStream.listen((_) {
          if (mounted) setState(() {});
        });
      }
    } catch (e) {
      debugPrint('Error al cargar audio: $e');
    }
    try {
      final timing = await TimingService().cargar(
        widget.cancion.id,
        _player.duration ?? Duration.zero,
      );
      _timing = timing.copyWith(
        letras: timing.letras
            .where(
              (letra) =>
                  letra.inicio != Duration.zero || letra.fin != Duration.zero,
            )
            .toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio)),
        zampona: List<TimingZampona>.from(timing.zampona)
          ..sort((a, b) => a.inicio.compareTo(b.inicio)),
        tabla: List<TimingNumerofonia>.from(timing.tabla)
          ..sort((a, b) => a.inicio.compareTo(b.inicio)),
      );
    } catch (e, stackTrace) {
      debugPrint('Error al cargar timing de ensayo: $e\n$stackTrace');
      _errorTiming = 'No se pudieron cargar los timings guardados.';
    }
    if (_bloques.isEmpty) {
      _calcularEventosGlobales();
    } else {
      final indiceBloque = _getBloqueIndex(_pos);
      if (indiceBloque >= 0) {
        _bloqueActual = indiceBloque;
        _calcularEventosDelBloque(_bloques[indiceBloque]);
      }
    }
    _tablaActiva = _tablaTimingEn(_pos);
    _letraTimingActiva = _letraTimingEn(_pos);
    if (mounted) {
      setState(() => _cargando = false);
      if (_errorTiming != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_errorTiming!)),
        );
      }
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _subPos?.cancel();
    _subDuracion?.cancel();
    _subEstado?.cancel();
    _player.setLoopMode(LoopMode.off);
    _player.pause();
    _service.detener();
    super.dispose();
  }

  int _getBloqueIndex(Duration pos) {
    final ms = pos.inMilliseconds;
    for (int i = 0; i < _bloques.length; i++) {
      if (_bloques[i].inicioMs <= ms) {
        if (i == _bloques.length - 1) return i;
        if (_bloques[i + 1].inicioMs > ms) return i;
      }
    }
    return -1;
  }

  void _actualizarEstado() {
    final idx = _getBloqueIndex(_pos);
    
    bool necesitaRedibujar = false;

    if (idx != _bloqueActual) {
      _bloqueActual = idx;
      _celdaActiva = null;
      _notaSonando = null;
      _lineaLetraActiva = 0;
      necesitaRedibujar = true;
      if (idx >= 0) {
        _calcularEventosDelBloque(_bloques[idx]);
      } else if (_bloques.isEmpty) {
        _calcularEventosGlobales();
      } else {
        _eventosDelBloque = [];
      }
    }

    final msActual = _pos.inMilliseconds;

    _EventoEnsayo? eventoActual;
    for (final ev in _eventosDelBloque) {
      if (msActual >= ev.inicioMs && msActual < ev.finMs) {
        eventoActual = ev;
        break;
      }
    }

    if (eventoActual != null) {
      final celda = eventoActual.columna < 0
          ? null
          : CeldaActiva(
              estrofa: 0,
              columna: eventoActual.columna,
              esFila7: eventoActual.esFila7,
              notaIndex: eventoActual.notaIndex,
            );
      if (_celdaActiva?.columna != celda?.columna ||
          _celdaActiva?.esFila7 != celda?.esFila7 ||
          _celdaActiva?.notaIndex != celda?.notaIndex ||
          _notaSonando != eventoActual.idNota) {
        _celdaActiva = celda;
        _notaSonando = eventoActual.idNota;
        necesitaRedibujar = true;
      }
    } else {
      if (_celdaActiva != null || _notaSonando != null) {
        _celdaActiva = null;
        _notaSonando = null;
        necesitaRedibujar = true;
      }
    }

    if (idx >= 0 &&
        _timing.letras.isEmpty &&
        _bloques[idx].conLetra &&
        _bloques[idx].letraTimingsMs.isNotEmpty) {
      int linea = 0;
      for (int i = 0; i < _bloques[idx].letraTimingsMs.length; i++) {
        if (msActual >= _bloques[idx].letraTimingsMs[i]) {
          linea = i;
        } else {
          break;
        }
      }
      if (linea != _lineaLetraActiva) {
        _lineaLetraActiva = linea;
        necesitaRedibujar = true;
      }
    }

    final nuevaTabla = _tablaTimingEn(_pos);
    if (nuevaTabla?.id != _tablaActiva?.id) {
      _tablaActiva = nuevaTabla;
      necesitaRedibujar = true;
    }

    final nuevaLetraTiming = _letraTimingEn(_pos);
    if (nuevaLetraTiming?.id != _letraTimingActiva?.id) {
      _letraTimingActiva = nuevaLetraTiming;
      necesitaRedibujar = true;
    }

    if (necesitaRedibujar && mounted) {
      setState(() {});
    }
  }

  void _tocarNotaManual(ZamponaNota nota) {
    unawaited(_service.tocar(nota.id));
    setState(() => _notasManual.add(nota.id));
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _notasManual.remove(nota.id));
    });
  }

  void _calcularEventosDelBloque(BloqueAudio bloque) {
    _eventosDelBloque = [];
    final secuenciaNotas = _secuenciaNotasDelBloque(bloque);
    final inicioBloque = bloque.inicioMs;
    final indiceBloque = _bloques.indexOf(bloque);
    final finBloque = indiceBloque >= 0 && indiceBloque + 1 < _bloques.length
        ? _bloques[indiceBloque + 1].inicioMs
        : _duracion?.inMilliseconds ?? 0;

    final timingNuevo = _timing.zampona
        .where(
          (timing) =>
              timing.inicio.inMilliseconds >= inicioBloque &&
              (finBloque <= inicioBloque ||
                  timing.inicio.inMilliseconds < finBloque),
        )
        .toList()
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    if (timingNuevo.isNotEmpty) {
      var indiceNota = 0;
      for (final timing in timingNuevo) {
        while (indiceNota < secuenciaNotas.length &&
            secuenciaNotas[indiceNota].idNota != timing.notaId) {
          indiceNota++;
        }
        final nota = indiceNota < secuenciaNotas.length
            ? secuenciaNotas[indiceNota++]
            : null;
        _eventosDelBloque.add(
          _EventoEnsayo(
            columna: nota?.columna ?? -1,
            esFila7: timing.fila == 7,
            notaIndex: nota?.notaIndex ?? 0,
            idNota: timing.notaId,
            inicioMs: timing.inicio.inMilliseconds,
            finMs: timing.fin.inMilliseconds,
          ),
        );
      }
      return;
    }

    // 🚀 FALLBACK PARA BIS: Si no tiene timing, busca el bloque anterior con la misma estrofa
    List<int> timingsToUse = bloque.timingsMs;
    if (timingsToUse.isEmpty) {
      final currentIndex = _bloques.indexOf(bloque);
      for (int i = currentIndex - 1; i >= 0; i--) {
        if (_bloques[i].estrofaRef == bloque.estrofaRef && _bloques[i].timingsMs.isNotEmpty) {
          timingsToUse = _bloques[i].timingsMs;
          break;
        }
      }
    }

    if (timingsToUse.isEmpty || secuenciaNotas.isEmpty) return;

    for (int i = 0; i < secuenciaNotas.length; i++) {
      if (i >= timingsToUse.length) break;
      
      final inicio = timingsToUse[i];
      final fin = (i + 1 < timingsToUse.length) ? timingsToUse[i + 1] : inicio + 400;

      _eventosDelBloque.add(_EventoEnsayo(
        columna: secuenciaNotas[i].columna,
        esFila7: secuenciaNotas[i].esFila7,
        notaIndex: secuenciaNotas[i].notaIndex,
        idNota: secuenciaNotas[i].idNota,
        inicioMs: inicio,
        finMs: fin,
      ));
    }
  }

  List<_NotaPartitura> _secuenciaNotasDelBloque(BloqueAudio bloque) {
    if (!bloque.tieneVisual) return [];
    final estrofas = widget.cancion.estrofas.where((e) => !e.vacia).toList();
    if (bloque.estrofaRef < 0 || bloque.estrofaRef >= estrofas.length) return [];
    final estrofa = estrofas[bloque.estrofaRef];
    final notas = <_NotaPartitura>[];

    for (var columna = 0; columna < estrofa.columnas.length; columna++) {
      final columnaNotas = estrofa.columnas[columna];
      final fila7 = columnaNotas.nota7.trim();
      for (var index = 0; index < fila7.length; index++) {
        notas.add(
          _NotaPartitura(
            columna: columna,
            esFila7: true,
            notaIndex: index,
            idNota: 'fila7_${fila7[index]}',
          ),
        );
      }
      final fila6 = columnaNotas.nota6.trim();
      for (var index = 0; index < fila6.length; index++) {
        notas.add(
          _NotaPartitura(
            columna: columna,
            esFila7: false,
            notaIndex: index,
            idNota: 'fila6_${fila6[index]}',
          ),
        );
      }
    }
    return notas;
  }

  void _calcularEventosGlobales() {
    _eventosDelBloque = _timing.zampona
        .map(
          (timing) => _EventoEnsayo(
            columna: -1,
            esFila7: timing.fila == 7,
            notaIndex: 0,
            idNota: timing.notaId,
            inicioMs: timing.inicio.inMilliseconds,
            finMs: timing.fin.inMilliseconds,
          ),
        )
        .toList()
      ..sort((a, b) => a.inicioMs.compareTo(b.inicioMs));
  }

  TimingNumerofonia? _tablaTimingEn(Duration posicion) {
    for (final item in _timing.tabla) {
      if (posicion >= item.inicio && posicion < item.fin) return item;
    }
    return null;
  }

  TimingLetra? _letraTimingEn(Duration posicion) {
    for (final letra in _timing.letras) {
      if (posicion >= letra.inicio && posicion < letra.fin) {
        return letra;
      }
    }
    return null;
  }

  String get _letraActual {
    if (_timing.letras.isNotEmpty) return _letraTimingActiva?.texto ?? '';
    final b = _bloqueActual >= 0 && _bloqueActual < _bloques.length ? _bloques[_bloqueActual] : null;
    if (b == null || !b.conLetra || !widget.cancion.tieneLetra) return '';
    final lineas = widget.cancion.letras.first.texto.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lineas.isEmpty) return '';
    return lineas[_lineaLetraActiva.clamp(0, lineas.length - 1).toInt()];
  }

  List<EstrofaNumerofonia> get _estrofasAMostrar {
    final estrofas = widget.cancion.estrofas.where((e) => !e.vacia).toList();
    if (_tablaActiva != null && _tablaActiva!.estrofa >= 0 && _tablaActiva!.estrofa < estrofas.length) {
      return [estrofas[_tablaActiva!.estrofa]];
    }
    if (_bloqueActual < 0 || _bloqueActual >= _bloques.length) return [];
    final bloque = _bloques[_bloqueActual];
    if (!bloque.tieneVisual) return [];
    if (bloque.estrofaRef < 0 || bloque.estrofaRef >= estrofas.length) return [];
    return [estrofas[bloque.estrofaRef]];
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator(color: AppColors.dorado)));

    return ToolScaffold(
      titulo: widget.cancion.titulo,
      subtitulo: 'Modo ensayo táctil',
      onCerrar: () { _player.pause(); Navigator.pop(context); },
      backgroundColor: const Color(0xFF14080A),
      body: Container(
        color: const Color(0xFF14080A),
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(Sp.sm),
                padding: const EdgeInsets.all(Sp.sm),
                decoration: BoxDecoration(
                  color: AppColors.granateOscuro,
                  borderRadius: Rad.rMd,
                  border: Border.all(color: AppColors.dorado.withOpacity(0.3)),
                ),
                child: Center(
                  child: _estrofasAMostrar.isEmpty
                      ? Text(
                          'Esperando partitura…',
                          style: AppType.caption.copyWith(
                            color: AppColors.dorado.withOpacity(0.7),
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: VisorNumerofonia(
                            estrofas: _estrofasAMostrar,
                            escala: 1.2,
                            fondoOscuro: true,
                            celdaActiva: _timing.tabla.isEmpty
                                ? _celdaActiva
                                : (_tablaActiva == null
                                    ? null
                                    : CeldaActiva(estrofa: 0, columna: _tablaActiva!.columna, esFila7: _tablaActiva!.esFila7, notaIndex: _tablaActiva!.notaIndex)),
                          ),
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 64,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.md,
                    vertical: Sp.xs,
                  ),
                  decoration: BoxDecoration(
                    color: _letraTimingActiva == null
                        ? Colors.transparent
                        : AppColors.granate.withOpacity(0.7),
                    borderRadius: Rad.rPill,
                    border: _letraTimingActiva == null
                        ? null
                        : Border.all(
                            color: AppColors.dorado.withOpacity(0.65),
                          ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _letraActual.isEmpty
                          ? '♪ (Sin letra en este momento) ♪'
                          : _letraActual,
                      key: ValueKey(_letraTimingActiva?.id ?? _letraActual),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body.copyWith(
                        color: AppColors.dorado,
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.sm),
              child: ControlesEnsayo(
                reproduciendo: _player.playing,
                velocidad: _velocidad,
                bucle: _bucle,
                posMs: _pos.inMilliseconds.toDouble(),
                totalMs: (_duracion?.inMilliseconds ?? 1).toDouble(),
                onPlay: () async {
                  if (_player.processingState == ProcessingState.completed) {
                    await _player.seek(Duration.zero);
                  }
                  _player.play();
                },
                onPause: () => _player.pause(),
                onStop: () {
                  _player.pause();
                  _player.seek(Duration.zero);
                },
                onToggleBucle: () {
                  final nuevoBucle = !_bucle;
                  setState(() => _bucle = nuevoBucle);
                  _player.setLoopMode(nuevoBucle ? LoopMode.one : LoopMode.off);
                },
                onVelocidad: (v) {
                  setState(() => _velocidad = v);
                  _player.setSpeed(v);
                },
                onSeek: (v) => _player.seek(Duration(milliseconds: v.toInt())),
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(Sp.sm, Sp.sm, Sp.sm, Sp.md),
                padding: const EdgeInsets.all(Sp.xs),
                decoration: BoxDecoration(
                  color: const Color(0xFF24060D),
                  borderRadius: Rad.rMd,
                  border: Border.all(
                    color: AppColors.dorado.withOpacity(0.25),
                  ),
                ),
                child: GuiaVisualEnsayo(
                  zampona: _timing.zampona,
                  tabla: _timing.tabla,
                  posicion: _pos,
                  duracion: _duracion ?? Duration.zero,
                  notaActiva: _notaSonando,
                  onTapNota: _tocarNotaManual,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}