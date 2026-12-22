import 'package:flutter/material.dart';

import '../../models/timing_letra.dart';

class PanelGrabacionLetras extends StatefulWidget {
  final String cancionId;
  final List<TimingLetra> letras;
  final Duration posicion;
  final bool reproduciendo;
  final ValueChanged<Duration> onSeek;
  final VoidCallback onPlayPause;
  final ValueChanged<TimingLetra> onActualizar;
  final ValueChanged<TimingLetra> onEliminar;
  final ValueChanged<TimingLetra>? onSeleccionar;
  final TimingLetra? letraSeleccionada;

  const PanelGrabacionLetras({
    super.key,
    required this.cancionId,
    required this.letras,
    required this.posicion,
    required this.reproduciendo,
    required this.onSeek,
    required this.onPlayPause,
    required this.onActualizar,
    required this.onEliminar,
    this.onSeleccionar,
    this.letraSeleccionada,
  });

  @override
  State<PanelGrabacionLetras> createState() => _PanelGrabacionLetrasState();
}

class _PanelGrabacionLetrasState extends State<PanelGrabacionLetras> {
  int _foco = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (widget.letras.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'Esta canción no tiene letras registradas.\nAgrégalas primero en "Editar letra".',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          color: colors.primary.withOpacity(0.08),
          child: Row(
            children: [
              const Icon(Icons.touch_app, size: 16),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Selecciona una línea y usa + en la pista para crear su clip.',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: widget.letras.length,
            itemBuilder: (context, index) {
              final letra = widget.letras[index];
              final esFoco = index == _foco;
              final seleccionada = widget.letraSeleccionada?.id == letra.id;
              return InkWell(
                onTap: () {
                  widget.onSeleccionar?.call(letra);
                  setState(() => _foco = index);
                  if (letra.inicio != Duration.zero ||
                      letra.fin != Duration.zero) {
                    widget.onSeek(letra.inicio);
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: seleccionada
                      ? colors.primary.withOpacity(0.15)
                      : esFoco
                          ? colors.primary.withOpacity(0.06)
                          : null,
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: esFoco ? colors.primary : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            color: esFoco ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          letra.texto.isEmpty
                              ? '(línea ${index + 1})'
                              : letra.texto,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                esFoco ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (letra.inicio != Duration.zero ||
                          letra.fin != Duration.zero)
                        Text(
                          '${_fmt(letra.inicio)} → ${_fmt(letra.fin)}',
                          style:
                              const TextStyle(fontSize: 10, color: Colors.grey),
                        )
                      else
                        const Text(
                          'sin marcar',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Reproducir desde aquí',
                        icon: const Icon(Icons.play_arrow, size: 18),
                        onPressed: () {
                          widget.onSeek(letra.inicio);
                          if (!widget.reproduciendo) widget.onPlayPause();
                        },
                      ),
                      IconButton(
                        tooltip: 'Eliminar',
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () => widget.onEliminar(letra),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
