import 'package:flutter/material.dart';
import '../design/design.dart';
import '../models/cancion.dart';
import '../models/propuesta_colaboracion.dart';
import '../services/cancion_service.dart';
import '../services/colaboracion_service.dart';
import 'agregar_cancion_screen.dart';

class PropuestasAdminScreen extends StatelessWidget {
  const PropuestasAdminScreen({super.key});

  String _nombreTipo(String tipo) {
    switch (tipo) {
      case 'correccion_numerofonia': return 'Corrección de numerofonía';
      case 'correccion_letra': return 'Corrección de letra';
      case 'aporte_audio': return 'Aporte de audio';
      case 'sugerencia_cancion': return 'Sugerencia de canción';
      case 'cancion_inedita': return 'Canción inédita';
      default: return 'Colaboración';
    }
  }

  Future<void> _aprobar(BuildContext context, PropuestaColaboracion p) async {
    try {
      if (p.tipo == 'correccion_numerofonia') {
        final canciones = await CancionService().listar().first;
        Cancion? actual;
        for (final c in canciones) { if (c.id == p.cancionId) { actual = c; break; } }
        final seleccionada = actual;
        if (seleccionada == null) throw Exception('La canción original ya no existe.');
        final guardado = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AgregarCancionScreen(cancion: seleccionada, referenciaNumerofoniaUrl: p.imagenNumerofoniaUrl)));
        if (guardado == true) {
          await ColaboracionService().marcarAplicada(p.id);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Partitura actualizada y propuesta aprobada.')));
        }
        return;
      }

      if (p.tipo == 'sugerencia_cancion' || p.tipo == 'cancion_inedita') {
        final borrador = Cancion(
          id: '',
          titulo: p.titulo,
          autor: p.autor,
          tipo: p.tipo == 'cancion_inedita' ? 'original' : 'adaptacion',
          ritmo: '',
          region: '',
          numerofonia: '',
          estrofas: const [],
          letra: p.letraSugerida,
          letras: p.letraSugerida.trim().isEmpty ? const [] : [Letra(texto: p.letraSugerida)],
          imagenUrl: '',
          audioUrl: p.audioUrl,
          descripcion: p.descripcion,
          tags: const [],
          creadoPor: p.usuarioId,
          creadorNombre: p.usuarioNombre,
        );
        final guardado = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => AgregarCancionScreen(borrador: borrador, referenciaNumerofoniaUrl: p.imagenNumerofoniaUrl)));
        if (guardado == true) {
          await ColaboracionService().marcarAplicada(p.id);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Canción agregada y propuesta aprobada.')));
        }
        return;
      }

      await ColaboracionService().aprobarAplicando(p);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Propuesta aprobada y aplicada.')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo aprobar: $e')));
    }
  }

  Future<void> _rechazar(BuildContext context, PropuestaColaboracion p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar colaboración'),
        content: const Text('Se eliminará la propuesta de Firestore. Los archivos subidos a Cloudinary requieren una función segura del servidor para borrarse físicamente; esta versión aún no puede eliminarlos del almacenamiento. ¿Continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Rechazar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ColaboracionService().rechazarYEliminar(p);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Propuesta eliminada de la base de datos.')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo rechazar: $e')));
    }
  }

  void _detalle(BuildContext context, PropuestaColaboracion p) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_nombreTipo(p.tipo)),
        content: SingleChildScrollView(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enviado por: ${p.usuarioNombre}'),
            if (p.cancionTitulo.isNotEmpty) Text('Canción: ${p.cancionTitulo}'),
            if (p.titulo.isNotEmpty) Text('Título: ${p.titulo}'),
            if (p.autor.isNotEmpty) Text('Autor: ${p.autor}'),
            if (p.descripcion.isNotEmpty) Text('\n${p.descripcion}'),
            if (p.letraActual.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('LETRA ACTUAL', style: TextStyle(fontWeight: FontWeight.bold)),
              SelectableText(p.letraActual),
            ],
            if (p.letraSugerida.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('LETRA SUGERIDA', style: TextStyle(fontWeight: FontWeight.bold)),
              SelectableText(p.letraSugerida),
            ],
            if (p.imagenNumerofoniaUrl.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('IMAGEN DE NUMEROFONÍA', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Image.network(p.imagenNumerofoniaUrl, errorBuilder: (_, __, ___) => const Text('No se pudo cargar la imagen.')),
            ],
            if (p.audioUrl.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Audio adjunto'),
              SelectableText(p.audioUrl),
            ],
          ],
        )),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Colaboraciones pendientes')),
      body: StreamBuilder<List<PropuestaColaboracion>>(
        stream: ColaboracionService().pendientes(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('No hay colaboraciones pendientes.'));
          return ListView.builder(
            padding: const EdgeInsets.all(Sp.lg),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final p = items[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: Sp.md),
                child: AppCard(
                padding: const EdgeInsets.all(Sp.md),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_nombreTipo(p.tipo), style: AppType.subtitle),
                  const SizedBox(height: 4),
                  Text(p.cancionTitulo.isNotEmpty ? p.cancionTitulo : p.titulo, style: AppType.body),
                  Text('Por ${p.usuarioNombre}', style: AppType.captionXs),
                  const SizedBox(height: Sp.sm),
                  if (p.imagenNumerofoniaUrl.isNotEmpty)
                    ClipRRect(borderRadius: Rad.rMd, child: Image.network(p.imagenNumerofoniaUrl, height: 110, width: double.infinity, fit: BoxFit.cover)),
                  if (p.letraSugerida.isNotEmpty)
                    Text(p.letraSugerida, maxLines: 3, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: Sp.sm),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    OutlinedButton(onPressed: () => _detalle(context, p), child: const Text('Ver propuesta')),
                    FilledButton(onPressed: () => _aprobar(context, p), child: const Text('Revisar / aprobar')),
                    TextButton(onPressed: () => _rechazar(context, p), child: const Text('Rechazar')),
                  ]),
                ]),
              ));
            },
          );
        },
      ),
    );
  }
}
