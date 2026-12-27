// lib/widgets/comunes/mini_player.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/cancion.dart';
import '../../screens/cancion_detalle_screen.dart';
import '../../design/design.dart';
import '../../services/player_service.dart';
import '../../theme/colors.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  Future<void> _abrirDetalle(BuildContext context, PlayerService service, EstadoPlayer estado) async {
    final id = estado.cancionId;
    if (id == null) return;
    Cancion? cancion;
    final cola = service.cola;
    for (final item in cola) { if (item.id == id) { cancion = item; break; } }
    if (cancion == null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('canciones').doc(id).get();
        if (!doc.exists || !context.mounted) return;
        cancion = Cancion.fromDoc(doc);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo cargar la canción.')),
          );
        }
        return;
      }
    }
    if (!context.mounted) return;
    final canciones = cola.isNotEmpty ? cola : <Cancion>[cancion];
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CancionDetalleScreen(cancion: cancion!, cola: canciones)));
  }

  String _tiempo(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final service = PlayerService();
    return ValueListenableBuilder<EstadoPlayer>(
      valueListenable: service.estado,
      builder: (context, estado, _) {
        if (estado.cancionId == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.sm),
          child: ClipRRect(
            borderRadius: Rad.rLg,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(Sp.md, 6, Sp.sm, 4),
                  decoration: BoxDecoration(
                    color: AppColors.granateOscuro.withOpacity(0.92),
                    borderRadius: Rad.rLg,
                    border: Border.all(color: AppColors.dorado.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: Rad.rSm,
                              onTap: () => _abrirDetalle(context, service, estado),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.gradienteDorado,
                                      borderRadius: Rad.rSm,
                                    ),
                                    child: const Icon(
                                      Icons.music_note,
                                      color: AppColors.granate,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: Sp.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          estado.cancionTitulo ?? 'Reproduciendo',
                                          style: AppType.subtitle.copyWith(color: AppColors.dorado),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          'Allin Kawsay',
                                          style: AppType.captionXs.copyWith(
                                            color: AppColors.dorado.withOpacity(0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Canción anterior',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.skip_previous_rounded, color: AppColors.dorado, size: 28),
                            onPressed: service.puedeAnterior ? service.anterior : null,
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              estado.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: AppColors.dorado,
                              size: 30,
                            ),
                            onPressed: () => estado.playing
                                ? service.player.pause()
                                : service.player.play(),
                          ),
                          IconButton(
                            tooltip: 'Siguiente canción',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.skip_next_rounded, color: AppColors.dorado, size: 28),
                            onPressed: service.puedeSiguiente ? service.siguiente : null,
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close, color: Colors.white54, size: 19),
                            onPressed: service.detener,
                          ),
                        ],
                      ),
                      StreamBuilder<Duration>(
                        stream: service.player.positionStream,
                        initialData: service.player.position,
                        builder: (context, snap) {
                          final pos = snap.data ?? Duration.zero;
                          final total = service.player.duration ?? Duration.zero;
                          final max = total.inMilliseconds > 0
                              ? total.inMilliseconds.toDouble()
                              : 1.0;
                          final value = pos.inMilliseconds.clamp(0, max.toInt()).toDouble();
                          return Row(
                            children: [
                              Text(
                                _tiempo(pos),
                                style: AppType.captionXs.copyWith(
                                  color: AppColors.dorado.withOpacity(0.8),
                                ),
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 2,
                                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                                    activeTrackColor: AppColors.dorado,
                                    inactiveTrackColor: AppColors.dorado.withOpacity(0.25),
                                    thumbColor: AppColors.dorado,
                                  ),
                                  child: Slider(
                                    min: 0,
                                    max: max,
                                    value: value,
                                    onChanged: total == Duration.zero
                                        ? null
                                        : (v) => service.seekTo(
                                              Duration(milliseconds: v.round()),
                                            ),
                                  ),
                                ),
                              ),
                              Text(
                                _tiempo(total),
                                style: AppType.captionXs.copyWith(
                                  color: AppColors.dorado.withOpacity(0.8),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}