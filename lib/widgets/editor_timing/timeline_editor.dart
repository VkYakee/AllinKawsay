import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/timing_letra.dart';
import '../../models/timing_zampona.dart';
import '../../models/timing_numerofonia.dart';

class TimelineEditor extends StatefulWidget {
  final Duration duracionTotal;
  final Duration posicion;
  final List<TimingLetra> letras;
  final List<TimingZampona> zampona;
  final List<TimingNumerofonia> tabla;
  final TimingNumerofonia? tablaSeleccionada;
  final double pixelsPerSecond;
  final TimingLetra? letraSeleccionada;
  final TimingZampona? zamponaSeleccionada;
  final List<double> waveformSamples;
  final bool waveformLoading;
  final String? waveformError;

  final ValueChanged<Duration> onSeek;
  final ValueChanged<TimingLetra> onSeleccionarLetra;
  final ValueChanged<TimingZampona> onSeleccionarZampona;
  final ValueChanged<TimingLetra> onActualizarLetra;
  final ValueChanged<TimingZampona> onActualizarZampona;
  final ValueChanged<TimingNumerofonia> onSeleccionarTabla;
  final ValueChanged<TimingNumerofonia> onActualizarTabla;
  final VoidCallback onAgregarLetra;
  final VoidCallback onReintentarWaveform;

  const TimelineEditor({
    super.key,
    required this.duracionTotal,
    required this.posicion,
    required this.letras,
    required this.zampona,
    this.tabla = const [],
    this.tablaSeleccionada,
    required this.pixelsPerSecond,
    required this.onSeek,
    required this.onSeleccionarLetra,
    required this.onSeleccionarZampona,
    required this.onActualizarLetra,
    required this.onActualizarZampona,
    required this.onSeleccionarTabla,
    required this.onActualizarTabla,
    required this.onAgregarLetra,
    required this.onReintentarWaveform,
    this.letraSeleccionada,
    this.zamponaSeleccionada,
    this.waveformSamples = const [],
    this.waveformLoading = false,
    this.waveformError,
  });

  @override
  State<TimelineEditor> createState() => _TimelineEditorState();
}

class _TimelineEditorState extends State<TimelineEditor> {
  final _scroll = ScrollController();
  double _dragStartX = 0;
  Duration _dragStartPos = Duration.zero;
  double _clipDragDeltaPx = 0;
  Duration _clipStart = Duration.zero;
  Duration _clipEnd = Duration.zero;

  @override
  void didUpdateWidget(covariant TimelineEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.posicion != widget.posicion) {
      _autoScrollPlayhead();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _autoScrollPlayhead() {
    if (!_scroll.hasClients) return;
    final px = _timeToPx(widget.posicion);
    final viewportW = _scroll.position.viewportDimension;
    final offset = _scroll.offset;
    const anchor = 0.30;
    final target = px - viewportW * anchor;
    if (target > offset + 4 || target < offset - 4) {
      _scroll.jumpTo(
        target.clamp(0.0, _scroll.position.maxScrollExtent).toDouble(),
      );
    }
  }

  double _timeToPx(Duration d) =>
      d.inMilliseconds / 1000.0 * widget.pixelsPerSecond;

  Duration _pxToTime(double px) =>
      Duration(milliseconds: (px / widget.pixelsPerSecond * 1000).round());

  double get _totalPx => _timeToPx(widget.duracionTotal) + 40;

  void _onScrubStart(DragStartDetails details) {
    _dragStartX = details.localPosition.dx;
    _dragStartPos = widget.posicion;
  }

  void _onScrubUpdate(DragUpdateDetails details) {
    final dx = details.localPosition.dx - _dragStartX;
    final dtMs = (dx / widget.pixelsPerSecond * 1000).round();
    widget.onSeek(_dragStartPos + Duration(milliseconds: dtMs));
  }

  void _startClipDrag(Duration inicio, Duration fin) {
    _clipDragDeltaPx = 0;
    _clipStart = inicio;
    _clipEnd = fin;
  }

  Duration _clipDragDelta() => Duration(
        milliseconds:
            (_clipDragDeltaPx / widget.pixelsPerSecond * 1000).round(),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          height: 28,
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              onHorizontalDragStart: _onScrubStart,
              onHorizontalDragUpdate: _onScrubUpdate,
              onTapDown: (details) {
                final scrollOffset = _scroll.hasClients ? _scroll.offset : 0.0;
                widget.onSeek(_pxToTime(details.localPosition.dx + scrollOffset));
              },
              child: CustomPaint(
                painter: _ReglaPainter(
                  pixelsPerSecond: widget.pixelsPerSecond,
                  scrollOffset: _scroll.hasClients ? _scroll.offset : 0,
                  duracionTotal: widget.duracionTotal,
                  color: colors.onSurfaceVariant.withOpacity(0.5),
                ),
                size: Size(constraints.maxWidth, 28),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 34,
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.graphic_eq, size: 18, color: colors.tertiary),
                    const SizedBox(width: 4),
                    const Text('Audio'),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.subtitles_outlined,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 4),
                    const Text('Letras'),
                    IconButton(
                      tooltip: 'Añadir clip en el playhead',
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints.tightFor(width: 30, height: 30),
                      padding: EdgeInsets.zero,
                      onPressed: widget.onAgregarLetra,
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
              Expanded(child: Row(children: [Icon(Icons.music_note, size: 16, color: colors.secondary), const SizedBox(width: 4), const Flexible(child: Text('Zampoña'))])),
              Expanded(child: Row(children: [Icon(Icons.grid_on, size: 16, color: colors.tertiary), const SizedBox(width: 4), const Flexible(child: Text('Tabla'))])),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: math.max(_totalPx, constraints.maxWidth).toDouble(),
                height: constraints.maxHeight,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 54,
                      child: _buildAudioTrack(colors),
                    ),
                    Positioned(
                      top: 60,
                      left: 0,
                      right: 0,
                      height: 66,
                      child: _buildTrackLetras(colors),
                    ),
                    Positioned(
                      top: 134,
                      left: 0,
                      right: 0,
                      height: 56,
                      child: _buildTrackZampona(),
                    ),
                    Positioned(top: 194, left: 0, right: 0, height: 48, child: _buildTrackTabla()),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: _timeToPx(widget.posicion),
                      child: IgnorePointer(
                        child: Container(width: 2, color: colors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAudioTrack(ColorScheme colors) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.45),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: colors.outlineVariant.withOpacity(0.6)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _WaveformPainter(
              samples: widget.waveformSamples,
              color: colors.tertiary.withOpacity(0.85),
            ),
          ),
          if (widget.waveformLoading)
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withOpacity(0.78),
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Descargando y analizando audio…',
                      style: TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            )
          else if (widget.waveformError != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withOpacity(0.9),
              ),
              child: Center(
                child: TextButton.icon(
                  onPressed: widget.onReintentarWaveform,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(
                    widget.waveformError!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrackLetras(ColorScheme colors) {
    final widgets = <Widget>[];
    for (final letra in widget.letras) {
      final left = _timeToPx(letra.inicio);
      final width = math.max(_timeToPx(letra.fin) - left, 8.0).toDouble();
      final seleccionada = widget.letraSeleccionada?.id == letra.id;
      final tieneDuracion = letra.fin > letra.inicio;

      widgets.add(
        Positioned(
          left: left,
          top: 0,
          width: width,
          height: 60,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: seleccionada
                  ? colors.primary
                  : colors.primary.withOpacity(0.65),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: seleccionada ? Colors.white : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: tieneDuracion ? 9 : 0,
                  right: tieneDuracion ? 9 : 0,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onSeleccionarLetra(letra),
                    onHorizontalDragStart: (_) {
                      _startClipDrag(letra.inicio, letra.fin);
                      widget.onSeleccionarLetra(letra);
                    },
                    onHorizontalDragUpdate: (details) {
                      _clipDragDeltaPx += details.delta.dx;
                      final duracion = _clipEnd - _clipStart;
                      final maxInicio = math.max(
                        0,
                        widget.duracionTotal.inMilliseconds -
                            duracion.inMilliseconds,
                      );
                      final inicioMs = (_clipStart.inMilliseconds +
                              _clipDragDelta().inMilliseconds)
                          .clamp(0, maxInicio)
                          .toInt();
                      final inicio = Duration(milliseconds: inicioMs);
                      widget.onActualizarLetra(
                        letra.copyWith(
                          inicio: inicio,
                          fin: inicio + duracion,
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 4,
                      ),
                      child: Text(
                        letra.texto,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: seleccionada ? Colors.white : colors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                if (tieneDuracion) ...[
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 9,
                    child: _resizeHandle(
                      colors.primary,
                      onStart: () {
                        _startClipDrag(letra.inicio, letra.fin);
                        widget.onSeleccionarLetra(letra);
                      },
                      onUpdate: (details) {
                        _clipDragDeltaPx += details.delta.dx;
                        final maxInicio =
                            math.max(0, _clipEnd.inMilliseconds - 1);
                        final inicioMs = (_clipStart.inMilliseconds +
                                _clipDragDelta().inMilliseconds)
                            .clamp(0, maxInicio)
                            .toInt();
                        widget.onActualizarLetra(
                          letra.copyWith(
                            inicio: Duration(milliseconds: inicioMs),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 9,
                    child: _resizeHandle(
                      colors.primary,
                      onStart: () {
                        _startClipDrag(letra.inicio, letra.fin);
                        widget.onSeleccionarLetra(letra);
                      },
                      onUpdate: (details) {
                        _clipDragDeltaPx += details.delta.dx;
                        final totalMs = widget.duracionTotal.inMilliseconds;
                        final minFin = _clipStart.inMilliseconds + 1;
                        final maxFin = math.max(minFin, totalMs);
                        final finMs = (_clipEnd.inMilliseconds +
                                _clipDragDelta().inMilliseconds)
                            .clamp(minFin, maxFin)
                            .toInt();
                        widget.onActualizarLetra(
                          letra.copyWith(fin: Duration(milliseconds: finMs)),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Stack(children: widgets);
  }

  Widget _buildTrackZampona() {
    final widgets = <Widget>[];
    for (final nota in widget.zampona) {
      final left = _timeToPx(nota.inicio);
      final width = math.max(_timeToPx(nota.fin) - left, 6.0).toDouble();
      final seleccionada = widget.zamponaSeleccionada?.id == nota.id;
      final color =
          nota.fila == 6 ? const Color(0xFF4A90E2) : const Color(0xFF7ED321);
      final tieneDuracion = nota.fin > nota.inicio;

      widgets.add(
        Positioned(
          left: left,
          top: nota.fila == 6 ? 4 : 30,
          width: width,
          height: 22,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
              border: seleccionada
                  ? Border.all(color: Colors.white, width: 1.5)
                  : null,
            ),
            child: Stack(
              children: [
                Positioned(
                  left: tieneDuracion ? 8 : 0,
                  right: tieneDuracion ? 8 : 0,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onSeleccionarZampona(nota),
                    onHorizontalDragStart: (_) {
                      _startClipDrag(nota.inicio, nota.fin);
                      widget.onSeleccionarZampona(nota);
                    },
                    onHorizontalDragUpdate: (details) {
                      _clipDragDeltaPx += details.delta.dx;
                      final duracion = _clipEnd - _clipStart;
                      final maxInicio = math.max(
                        0,
                        widget.duracionTotal.inMilliseconds -
                            duracion.inMilliseconds,
                      );
                      final inicioMs = (_clipStart.inMilliseconds +
                              _clipDragDelta().inMilliseconds)
                          .clamp(0, maxInicio)
                          .toInt();
                      final inicio = Duration(milliseconds: inicioMs);
                      widget.onActualizarZampona(
                        nota.copyWith(
                          inicio: inicio,
                          fin: inicio + duracion,
                        ),
                      );
                    },
                    child: Center(
                      child: Text(
                        '${nota.fila}·${nota.posicion}',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                if (tieneDuracion) ...[
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 8,
                    child: _resizeHandle(
                      color,
                      onStart: () {
                        _startClipDrag(nota.inicio, nota.fin);
                        widget.onSeleccionarZampona(nota);
                      },
                      onUpdate: (details) {
                        _clipDragDeltaPx += details.delta.dx;
                        final maxInicio =
                            math.max(0, _clipEnd.inMilliseconds - 1);
                        final inicioMs = (_clipStart.inMilliseconds +
                                _clipDragDelta().inMilliseconds)
                            .clamp(0, maxInicio)
                            .toInt();
                        widget.onActualizarZampona(
                          nota.copyWith(
                            inicio: Duration(milliseconds: inicioMs),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 8,
                    child: _resizeHandle(
                      color,
                      onStart: () {
                        _startClipDrag(nota.inicio, nota.fin);
                        widget.onSeleccionarZampona(nota);
                      },
                      onUpdate: (details) {
                        _clipDragDeltaPx += details.delta.dx;
                        final totalMs = widget.duracionTotal.inMilliseconds;
                        final minFin = _clipStart.inMilliseconds + 1;
                        final maxFin = math.max(minFin, totalMs);
                        final finMs = (_clipEnd.inMilliseconds +
                                _clipDragDelta().inMilliseconds)
                            .clamp(minFin, maxFin)
                            .toInt();
                        widget.onActualizarZampona(
                          nota.copyWith(fin: Duration(milliseconds: finMs)),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return Stack(children: widgets);
  }

  Widget _buildTrackTabla() {
    final widgets = <Widget>[];
    for (final item in widget.tabla) {
      final left = _timeToPx(item.inicio);
      final width = math.max(_timeToPx(item.fin) - left, 9.0).toDouble();
      final selected = widget.tablaSeleccionada?.id == item.id;
      final color = item.esFila7 ? const Color(0xFF4A90E2) : const Color(0xFF7ED321);
      widgets.add(Positioned(
        left: left, top: 5, width: width, height: 34,
        child: GestureDetector(
          onTap: () => widget.onSeleccionarTabla(item),
          onHorizontalDragStart: (_) { _startClipDrag(item.inicio, item.fin); widget.onSeleccionarTabla(item); },
          onHorizontalDragUpdate: (details) {
            _clipDragDeltaPx += details.delta.dx;
            final duration = _clipEnd - _clipStart;
            final maxStart = math.max(0, widget.duracionTotal.inMilliseconds - duration.inMilliseconds);
            final startMs = (_clipStart.inMilliseconds + _clipDragDelta().inMilliseconds).clamp(0, maxStart).toInt();
            final start = Duration(milliseconds: startMs);
            widget.onActualizarTabla(item.copyWith(inicio: start, fin: start + duration));
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? color : color.withOpacity(0.72),
              borderRadius: BorderRadius.circular(4),
              border: selected ? Border.all(color: Colors.white, width: 1.5) : null,
            ),
            child: Text('${item.estrofa + 1}·${item.columna + 1}', style: const TextStyle(fontSize: 9, color: Colors.white)),
          ),
        ),
      ));
    }
    return Stack(children: widgets);
  }

  Widget _resizeHandle(
    Color color, {
    required VoidCallback onStart,
    required ValueChanged<DragUpdateDetails> onUpdate,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => onStart(),
      onHorizontalDragUpdate: onUpdate,
      child: Center(
        child: Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(2),
            boxShadow: [BoxShadow(color: color, blurRadius: 4)],
          ),
        ),
      ),
    );
  }
}

class _ReglaPainter extends CustomPainter {
  final double pixelsPerSecond;
  final double scrollOffset;
  final Duration duracionTotal;
  final Color color;

  _ReglaPainter({
    required this.pixelsPerSecond,
    required this.scrollOffset,
    required this.duracionTotal,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    final inicio = scrollOffset / pixelsPerSecond;
    final fin = math.min(
      (scrollOffset + size.width) / pixelsPerSecond,
      duracionTotal.inMilliseconds / 1000,
    );
    final stepSeg = _paso(pixelsPerSecond);
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (double t = (inicio / stepSeg).floor() * stepSeg;
        t <= fin;
        t += stepSeg) {
      if (t < 0) continue;
      final x = t * pixelsPerSecond - scrollOffset;
      canvas.drawLine(
        Offset(x, size.height - 6),
        Offset(x, size.height),
        paint,
      );
      textPainter.text = TextSpan(
        text: _fmt(Duration(milliseconds: (t * 1000).round())),
        style: TextStyle(fontSize: 9, color: color),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x + 2, 0));
    }
  }

  double _paso(double pps) {
    if (pps > 200) return 0.5;
    if (pps > 100) return 1;
    if (pps > 50) return 2;
    return 5;
  }

  String _fmt(Duration duration) {
    final m = duration.inMinutes.toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  bool shouldRepaint(covariant _ReglaPainter oldDelegate) =>
      oldDelegate.scrollOffset != scrollOffset ||
      oldDelegate.pixelsPerSecond != pixelsPerSecond ||
      oldDelegate.duracionTotal != duracionTotal ||
      oldDelegate.color != color;
}

class _WaveformPainter extends CustomPainter {
  final List<double> samples;
  final Color color;

  _WaveformPainter({required this.samples, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;
    final midY = size.height / 2;
    final barWidth =
        math.max(1.0, size.width / samples.length * 0.55).toDouble();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    for (var index = 0; index < samples.length; index++) {
      final amplitude = samples[index].abs().clamp(0.025, 1.0).toDouble();
      final height = amplitude * size.height * 0.88;
      final x = (index / samples.length) * size.width;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, midY),
            width: barWidth,
            height: height,
          ),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) =>
      oldDelegate.color != color ||
      !identical(oldDelegate.samples, samples);
}
