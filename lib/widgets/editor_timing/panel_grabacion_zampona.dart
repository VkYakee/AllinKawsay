import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/zampona_nota.dart';
import '../zampona/zampona_widget.dart';

class PanelGrabacionZampona extends StatefulWidget {
  final bool reproduciendo;
  final VoidCallback onPlayPause;
  final void Function(String notaId, int fila, int posicion) onNotaPresionada;
  final void Function(String notaId)? onNotaLiberada;

  const PanelGrabacionZampona({
    super.key,
    required this.reproduciendo,
    required this.onPlayPause,
    required this.onNotaPresionada,
    this.onNotaLiberada,
  });

  @override
  State<PanelGrabacionZampona> createState() =>
      _PanelGrabacionZamponaState();
}

class _PanelGrabacionZamponaState extends State<PanelGrabacionZampona> {
  final Set<String> _activas = {};

  void _tocar(ZamponaNota nota) {
    if (_activas.contains(nota.id)) return;
    setState(() => _activas.add(nota.id));
    widget.onNotaPresionada(nota.id, nota.fila, nota.posicion);
    HapticFeedback.selectionClick();
  }

  void _soltar(ZamponaNota nota) {
    if (!_activas.remove(nota.id)) return;
    setState(() {});
    widget.onNotaLiberada?.call(nota.id);
  }

  @override
  void dispose() {
    for (final notaId in _activas) {
      widget.onNotaLiberada?.call(notaId);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            color: colors.primary.withOpacity(0.08),
            child: Row(
              children: [
                const Icon(Icons.touch_app, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Mantén tocada cada caña mientras suena.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: widget.onPlayPause,
                  icon: Icon(
                    widget.reproduciendo ? Icons.pause : Icons.play_arrow,
                  ),
                  label: Text(widget.reproduciendo ? 'Pausar' : 'Reproducir'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ZamponaWidget(
              brillando: _activas,
              onTapNota: _tocar,
              onReleaseNota: _soltar,
            ),
          ),
        ],
      ),
    );
  }
}
