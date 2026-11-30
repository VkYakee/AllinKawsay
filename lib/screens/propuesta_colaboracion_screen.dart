import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cancion.dart';
import '../services/cancion_service.dart';
import '../services/colaboracion_service.dart';
import '../services/storage_service.dart';

class PropuestaColaboracionScreen extends StatefulWidget {
  const PropuestaColaboracionScreen({super.key});

  @override
  State<PropuestaColaboracionScreen> createState() => _PropuestaColaboracionScreenState();
}

class _PropuestaColaboracionScreenState extends State<PropuestaColaboracionScreen> {
  static const _tipos = <(String, String, IconData, String)>[
    ('correccion_numerofonia', 'Corregir numerofonía', Icons.grid_on, 'Envía una foto clara de la partitura correcta.'),
    ('correccion_letra', 'Corregir letra', Icons.lyrics_outlined, 'Compara la letra actual y escribe la versión sugerida.'),
    ('aporte_audio', 'Aportar audio', Icons.audio_file, 'Sube el audio que falta o una versión mejor.'),
    ('sugerencia_cancion', 'Sugerir una canción', Icons.library_music, 'Propón una canción para incorporar al cancionero.'),
    ('cancion_inedita', 'Compartir canción inédita', Icons.music_note, 'Comparte una composición propia para revisión.'),
  ];

  final _titulo = TextEditingController();
  final _autor = TextEditingController();
  final _letra = TextEditingController();
  final _descripcion = TextEditingController();
  String? _tipo;
  String? _cancionId;
  String _letraActual = '';
  String? _imagenUrl;
  String? _audioUrl;
  String? _imagenNombre;
  String? _audioNombre;
  bool _subiendoImagen = false;
  bool _subiendoAudio = false;
  bool _enviando = false;

  (String, String, IconData, String)? get _tipoSeleccionado {
    for (final item in _tipos) {
      if (item.$1 == _tipo) return item;
    }
    return null;
  }

  Cancion? _buscarCancion(List<Cancion> canciones, String? id) {
    for (final c in canciones) {
      if (c.id == id) return c;
    }
    return null;
  }
\n  bool get _esCorreccion => _tipo == 'correccion_numerofonia' || _tipo == 'correccion_letra' || _tipo == 'aporte_audio';
  bool get _necesitaImagen => _tipo == 'correccion_numerofonia' || _tipo == 'sugerencia_cancion' || _tipo == 'cancion_inedita';
  bool get _necesitaAudio => _tipo == 'aporte_audio' || _tipo == 'sugerencia_cancion' || _tipo == 'cancion_inedita';

  @override
  void dispose() {
    _titulo.dispose();
    _autor.dispose();
    _letra.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _subirImagen() async {
    if (FirebaseAuth.instance.currentUser == null) { _mensaje('Inicia sesión antes de enviar una colaboración.'); return; }
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
    if (file == null) return;
    setState(() => _subiendoImagen = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonimo';
      final url = await StorageService().subirFoto(File(file.path), 'propuestas/$uid');
      if (!mounted) return;
      setState(() { _imagenUrl = url; _imagenNombre = file.name; });
    } catch (e) {
      _mensaje('No se pudo subir la imagen: $e');
    } finally {
      if (mounted) setState(() => _subiendoImagen = false);
    }
  }

  Future<void> _subirAudio() async {
    if (FirebaseAuth.instance.currentUser == null) { _mensaje('Inicia sesión antes de enviar una colaboración.'); return; }
    final file = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (file == null || file.files.single.path == null) return;
    setState(() => _subiendoAudio = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonimo';
      final url = await StorageService().subirAudio(File(file.files.single.path!), 'propuestas/$uid');
      if (!mounted) return;
      setState(() { _audioUrl = url; _audioNombre = file.files.single.name; });
    } catch (e) {
      _mensaje('No se pudo subir el audio: $e');
    } finally {
      if (mounted) setState(() => _subiendoAudio = false);
    }
  }

  void _mensaje(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _enviar() async {
    if (_tipo == null) { _mensaje('Primero elige qué deseas aportar.'); return; }
    if (_esCorreccion && (_cancionId == null || _cancionId!.isEmpty)) { _mensaje('Selecciona la canción que deseas corregir.'); return; }
    if (_necesitaImagen && (_imagenUrl == null || _imagenUrl!.isEmpty)) { _mensaje('Adjunta la imagen de numerofonía.'); return; }
    if (_tipo == 'correccion_letra' && _letra.text.trim().isEmpty) { _mensaje('Escribe la letra sugerida.'); return; }
    if (_tipo == 'aporte_audio' && (_audioUrl == null || _audioUrl!.isEmpty)) { _mensaje('Selecciona el audio que deseas aportar.'); return; }
    if ((_tipo == 'sugerencia_cancion' || _tipo == 'cancion_inedita') && _titulo.text.trim().isEmpty) { _mensaje('Escribe el título de la canción.'); return; }

    setState(() => _enviando = true);
    try {
      final canciones = _esCorreccion ? await CancionService().listar().first : <Cancion>[];
      final cancion = _buscarCancion(canciones, _cancionId);
      await ColaboracionService().enviar(
        tipo: _tipo!,
        cancionId: _cancionId ?? '',
        cancionTitulo: cancion?.titulo ?? '',
        titulo: _titulo.text,
        autor: _autor.text,
        letraActual: _letraActual,
        letraSugerida: _letra.text,
        imagenNumerofoniaUrl: _imagenUrl ?? '',
        audioUrl: _audioUrl ?? '',
        descripcion: _descripcion.text,
      );
      if (!mounted) return;
      _mensaje('Propuesta enviada. Un administrador o desarrollador la revisará.');
      Navigator.pop(context);
    } catch (e) {
      _mensaje('No se pudo enviar la propuesta: $e');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tipoActual = _tipoSeleccionado;
    return Scaffold(
      appBar: AppBar(title: const Text('Colaborar con el cancionero')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('¿Qué deseas aportar?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Elige una opción. Tu aporte no se publicará hasta que el equipo lo revise y apruebe.'),
          const SizedBox(height: 16),
          ..._tipos.map((t) => Card(
            child: RadioListTile<String>(
              value: t.$1,
              groupValue: _tipo,
              onChanged: (v) => setState(() {
                _tipo = v;
                _titulo.clear();
                _autor.clear();
                _letra.clear();
                _descripcion.clear();
                _cancionId = null;
                _letraActual = '';
                _imagenUrl = null;
                _audioUrl = null;
              }),
              secondary: Icon(t.$3),
              title: Text(t.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(t.$4),
            ),
          )),
          if (tipoActual != null) ...[
            const SizedBox(height: 20),
            Text(tipoActual.$2, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (_esCorreccion) ...[
              const SizedBox(height: 12),
              StreamBuilder<List<Cancion>>(
                stream: CancionService().listar(),
                builder: (context, snap) {
                  final songs = snap.data ?? [];
                  return DropdownButtonFormField<String>(
                    value: _cancionId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Canción del cancionero'),
                    items: songs.map((c) => DropdownMenuItem(value: c.id, child: Text(c.titulo, overflow: TextOverflow.ellipsis))).toList(),
                    onChanged: (id) {
                      final c = _buscarCancion(songs, id);
                      setState(() {
                        _cancionId = id;
                        _letraActual = c?.letras.map((l) => l.texto).join('\n\n') ?? '';
                      });
                    },
                  );
                },
              ),
            ],
            if (_tipo == 'correccion_letra') ...[
              const SizedBox(height: 12),
              _campo('Letra actual', initial: _letraActual, enabled: false, maxLines: 5),
              const SizedBox(height: 12),
              _campo('Letra corregida o sugerida', controller: _letra, maxLines: 7),
            ],
            if (_tipo == 'sugerencia_cancion' || _tipo == 'cancion_inedita') ...[
              const SizedBox(height: 12),
              _campo('Título de la canción *', controller: _titulo),
              const SizedBox(height: 12),
              _campo('Autor / compositor', controller: _autor),
              const SizedBox(height: 12),
              _campo('Letra (opcional)', controller: _letra, maxLines: 7),
              const SizedBox(height: 12),
              _campo('Información adicional', controller: _descripcion, maxLines: 3),
            ],
            if (_necesitaImagen) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _subiendoImagen ? null : _subirImagen,
                icon: const Icon(Icons.image_outlined),
                label: Text(_subiendoImagen ? 'Subiendo imagen…' : (_imagenUrl == null ? 'Adjuntar imagen de numerofonía' : 'Cambiar imagen: $_imagenNombre')),
              ),
              if (_imagenUrl != null) ...[
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(_imagenUrl!, height: 180, fit: BoxFit.contain)),
              ],
            ],
            if (_necesitaAudio) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _subiendoAudio ? null : _subirAudio,
                icon: const Icon(Icons.audio_file),
                label: Text(_subiendoAudio ? 'Subiendo audio…' : (_audioUrl == null ? 'Adjuntar audio (opcional)' : 'Cambiar audio: $_audioNombre')),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _enviando || _subiendoImagen || _subiendoAudio ? null : _enviar,
              icon: _enviando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
              label: Text(_enviando ? 'Enviando…' : 'Enviar para revisión'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _campo(String label, {TextEditingController? controller, String initial = '', bool enabled = true, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initial : null,
      enabled: enabled,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), alignLabelWithHint: maxLines > 1),
    );
  }
}
