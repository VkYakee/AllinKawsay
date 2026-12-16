// lib/widgets/cancion_detalle/cancion_hero.dart
import 'package:flutter/material.dart';
import '../../design/design.dart';
import '../../models/cancion.dart';
import '../../services/player_service.dart';
import '../../theme/colors.dart';

class CancionHero extends StatelessWidget {
  final Cancion cancion;
  final bool esFavorito;
  final bool reproduciendo;
  final bool cargando;
  final VoidCallback onToggleFavorito;
  final VoidCallback onTogglePlay;
  final VoidCallback onPracticar;
  final VoidCallback? onEditarTiming;

  const CancionHero({
    super.key,
    required this.cancion,
    required this.esFavorito,
    required this.reproduciendo,
    required this.cargando,
    required this.onToggleFavorito,
    required this.onTogglePlay,
    required this.onPracticar,
    this.onEditarTiming,
  });

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.md, Sp.xl, Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cancion.titulo,
                      style: AppType.h1.copyWith(color: onSurface, fontSize: 26, letterSpacing: -0.5),
                    ),
                    if (cancion.autor.isNotEmpty) ...[
                      const SizedBox(height: Sp.xs),
                      Text(
                        cancion.autor,
                        style: AppType.subtitle.copyWith(
                          color: onSurface.withOpacity(0.6),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  esFavorito ? Icons.favorite : Icons.favorite_border,
                  color: esFavorito ? AppColors.granate : onSurface.withOpacity(0.3),
                  size: 28,
                ),
                onPressed: onToggleFavorito,
              ),
            ],
          ),
          const SizedBox(height: Sp.sm),
          Row(
            children: [
              if (cancion.ritmo.isNotEmpty)
                AppBadge(
                  label: cancion.ritmo,
                  icon: Icons.graphic_eq,
                  variant: AppBadgeVariant.granate,
                ),
              const Spacer(),
              if (cancion.tieneNumerofonia)
                TextButton.icon(
                  onPressed: onPracticar,
                  icon: const Icon(Icons.school, size: 18),
                  label: const Text('PRACTICAR'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.granate),
                ),
              if (onEditarTiming != null)
                PopupMenuButton<String>(
                  tooltip: 'Más opciones de ensayo',
                  icon: const Icon(Icons.more_horiz, size: 22),
                  onSelected: (value) {
                    if (value == 'editar_ensayo') onEditarTiming!.call();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'editar_ensayo',
                      child: Text('Editar ensayo'),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: Sp.lg),
          // Botón de Play tipo Píldora
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: cancion.audioUrl.isEmpty ? null : onTogglePlay,
              icon: cancion.audioUrl.isEmpty
                  ? const Icon(Icons.music_off_rounded, size: 24)
                  : cargando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.dorado, strokeWidth: 2))
                  : Icon(reproduciendo ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
              label: Text(
                cancion.audioUrl.isEmpty ? 'SIN AUDIO AÚN' : (reproduciendo ? 'PAUSAR AUDIO' : 'ESCUCHAR AUDIO'),
                style: AppType.label.copyWith(fontSize: 14, letterSpacing: 1.2),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: cancion.audioUrl.isEmpty ? AppColors.granate.withOpacity(0.45) : AppColors.granate,
                foregroundColor: AppColors.dorado,
                shape: RoundedRectangleBorder(borderRadius: Rad.rPill),
                elevation: 4,
                shadowColor: AppColors.granate.withOpacity(0.5),
              ),
            ),
          ),
          if (cancion.audioUrl.isNotEmpty) ...[
            const SizedBox(height: Sp.sm),
            _ControlesProgresoAudio(cancionId: cancion.id),
          ],
        ],
      ),
    );
  }
}

class _ControlesProgresoAudio extends StatelessWidget {
  final String cancionId;
  const _ControlesProgresoAudio({required this.cancionId});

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
        if (estado.cancionId != cancionId) return const SizedBox.shrink();
        return StreamBuilder<Duration>(
          stream: service.player.positionStream,
          initialData: service.player.position,
          builder: (context, snap) {
            final pos = snap.data ?? Duration.zero;
            final total = service.player.duration ?? Duration.zero;
            final max = total.inMilliseconds > 0 ? total.inMilliseconds.toDouble() : 1.0;
            final value = pos.inMilliseconds.clamp(0, max.toInt()).toDouble();
            return Column(children: [
              Row(children: [
                IconButton(
                  tooltip: 'Retroceder 10 segundos',
                  icon: const Icon(Icons.replay_10_rounded),
                  color: AppColors.granate,
                  onPressed: () => service.saltar(const Duration(seconds: -10)),
                ),
                Expanded(child: Slider(
                  min: 0, max: max, value: value,
                  activeColor: AppColors.granate,
                  inactiveColor: AppColors.granate.withOpacity(0.15),
                  onChanged: total == Duration.zero ? null : (v) => service.seekTo(Duration(milliseconds: v.round())),
                )),
                IconButton(
                  tooltip: 'Avanzar 10 segundos',
                  icon: const Icon(Icons.forward_10_rounded),
                  color: AppColors.granate,
                  onPressed: () => service.saltar(const Duration(seconds: 10)),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.sm),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_tiempo(pos), style: AppType.captionXs),
                  Text(_tiempo(total), style: AppType.captionXs),
                ]),
              ),
            ]);
          },
        );
      },
    );
  }
}