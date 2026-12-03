// lib/widgets/cancion_detalle/cancion_tab_info.dart
import 'package:flutter/material.dart';
import '../../design/design.dart';
import '../../models/cancion.dart';
import '../../theme/colors.dart';
import '../../screens/propuesta_colaboracion_screen.dart';

class CancionTabInfo extends StatelessWidget {
  final Cancion cancion;

  const CancionTabInfo({super.key, required this.cancion});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return ListView(
      padding: const EdgeInsets.all(Sp.lg),
      children: [
        AppCard(
          padding: const EdgeInsets.all(Sp.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SeccionHeader(
                title: 'Información',
                icon: Icons.info_outline,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: Sp.md),
              _fila(Icons.person, 'Autor', cancion.autor.isEmpty ? '—' : cancion.autor, onSurface),
              _fila(Icons.category, 'Tipo', cancion.tipo == 'original' ? 'Original' : 'Adaptación', onSurface),
              _fila(Icons.graphic_eq, 'Ritmo', cancion.ritmo.isEmpty ? '—' : cancion.ritmo, onSurface),
              _fila(Icons.place_outlined, 'Lugar', cancion.region.isEmpty ? '—' : cancion.region, onSurface),
              _fila(Icons.groups_outlined, 'Interpretado por', cancion.agrupacionInterprete.isEmpty ? '—' : cancion.agrupacionInterprete, onSurface),
              _fila(Icons.play_arrow, 'Reproducciones', '${cancion.reproducciones}', onSurface),
              _fila(
                cancion.audioUrl.isEmpty ? Icons.music_off : Icons.audiotrack,
                'Audio',
                cancion.audioUrl.isEmpty ? 'Sin Audio Aún' : 'Disponible',
                onSurface,
              ),
            ],
          ),
        ),
        if (cancion.descripcion.isNotEmpty) ...[
          const SizedBox(height: Sp.md),
          AppCard(
            padding: const EdgeInsets.all(Sp.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SeccionHeader(
                  title: 'Descripción',
                  icon: Icons.notes,
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: Sp.md),
                Text(cancion.descripcion, style: AppType.body.copyWith(color: onSurface.withOpacity(0.85))),
              ],
            ),
          ),
        ],
        const SizedBox(height: Sp.md),
        AppCard(
          padding: const EdgeInsets.all(Sp.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SeccionHeader(
                title: '¿Quieres colaborar?',
                icon: Icons.volunteer_activism,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: Sp.sm),
              Text(
                '¿Encontraste un error, tienes un audio, quieres sugerir una canción o compartir una composición inédita?',
                style: AppType.body.copyWith(color: onSurface.withOpacity(0.8)),
              ),
              const SizedBox(height: Sp.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PropuestaColaboracionScreen()),
                  ),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('ENVIAR CORRECCIÓN O COLABORAR'),
                ),
              ),
              const SizedBox(height: Sp.xs),
              Text(
                'Tu aporte será revisado por un administrador o desarrollador antes de publicarse.',
                style: AppType.captionXs.copyWith(color: onSurface.withOpacity(0.55)),
              ),
            ],
          ),
        ),
        const SizedBox(height: Sp.xl),
      ],
    );
  }

  Widget _fila(IconData icono, String label, String valor, Color onSurface) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Sp.sm),
      child: Row(
        children: [
          Icon(icono, size: 18, color: AppColors.granate),
          const SizedBox(width: Sp.md),
          Text('$label: ', style: AppType.subtitle.copyWith(color: onSurface.withOpacity(0.7))),
          Expanded(child: Text(valor, style: AppType.body.copyWith(color: onSurface))),
        ],
      ),
    );
  }
}
