// lib/screens/agregar_cancion_screen.dart
import 'dart:io';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design/design.dart';
import '../models/bloque_audio.dart';
import '../models/cancion.dart';
import '../models/categoria.dart';
import '../models/numerofonia.dart';
import '../services/cancion_service.dart';
import '../services/player_service.dart';
import '../services/categoria_service.dart';
import '../services/permisos_service.dart';
import '../services/storage_service.dart';
import '../theme/colors.dart';
import 'editor_timing_screen.dart';
import '../widgets/editor_letras.dart';
import '../widgets/editor_numerofonia.dart';
import '../widgets/cancion_form/cancion_form_basico.dart';
import '../widgets/cancion_form/cancion_form_media.dart';

class AgregarCancionScreen extends StatefulWidget {
  final Cancion? cancion;
  final Cancion? borrador;
  final String? referenciaNumerofoniaUrl;
  const AgregarCancionScreen({
    super.key,
    this.cancion,
    this.borrador,
    this.referenciaNumerofoniaUrl,
  });

  @override
  State<AgregarCancionScreen> createState() => _AgregarCancionScreenState();
}

class _AgregarCancionScreenState extends State<AgregarCancionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _autorCtrl = TextEditingController();
  final _ritmoCtrl = TextEditingController();
  final _regionCtrl = TextEditingController();
  final _agrupacionCtrl = TextEditingController();
  final AudioPlayer _previewPlayer = AudioPlayer();
  late final StreamSubscription<PlayerState> _previewSubscription;
  StreamSubscription<List<Categoria>>? _categoriasSub;
  List<String> _agrupacionesGuardadas = [];
  final _tagsCtrl = TextEditingController();
  final _videoCtrl = TextEditingController();

  String _tipo = 'original';
  String _categoriaId = '';
  List<EstrofaNumerofonia> _estrofas = [];
  List<Letra> _letras = [];
  List<BloqueAudio> _setlist = [];
  String? _imagenUrl;
  String? _audioUrl;
  String? _audioNombre;
  String? _audioLocalPath;
  String? _previewSourceKey;

  bool _subiendoImagen = false;
  bool _subiendoAudio = false;
  bool _guardando = false;
  bool _cargandoCategorias = true;
  List<Categoria> _categorias = [];

  @override
  void initState() {
    super.initState();
    _cargarAgrupaciones();
    _previewSubscription = _previewPlayer.playerStateStream.listen((_) { if (mounted) setState(() {}); });
    _categoriasSub = CategoriaService().listar().listen((lista) {
      if (mounted) setState(() { _categorias = lista; _cargandoCategorias = false; });
    });
    final inicial = widget.cancion ?? widget.borrador;
    if (inicial != null) {
      final c = inicial;
      _tituloCtrl.text = c.titulo;
      _autorCtrl.text = c.autor;
      _ritmoCtrl.text = c.ritmo;
      _regionCtrl.text = c.region;
      _agrupacionCtrl.text = c.agrupacionInterprete;
      _tagsCtrl.text = c.tags.join(', ');
      _videoCtrl.text = c.videoUrl;
      _tipo = c.tipo;
      _categoriaId = c.categoriaId;
      _imagenUrl = c.imagenUrl.isNotEmpty ? c.imagenUrl : null;
      _audioUrl = c.audioUrl.isNotEmpty ? c.audioUrl : null;
      _estrofas = c.estrofas.map((e) => e.copy()).toList();
      _letras = c.letras.map((l) => l.copy()).toList();
      _setlist = c.setlist.map((b) => b.copy()).toList();
    }
    if (_letras.isEmpty) _letras.add(Letra());
  }

  Future<void> _cargarAgrupaciones() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _agrupacionesGuardadas = prefs.getStringList('agrupaciones_interpretes') ?? []);
  }

  Future<void> _guardarAgrupacionUsada() async {
    final nombre = _agrupacionCtrl.text.trim();
    if (nombre.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList('agrupaciones_interpretes') ?? [];
    if (!lista.any((x) => x.toLowerCase() == nombre.toLowerCase())) {
      lista.add(nombre);
      lista.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      await prefs.setStringList('agrupaciones_interpretes', lista);
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose(); _autorCtrl.dispose(); _ritmoCtrl.dispose();
    _regionCtrl.dispose(); _agrupacionCtrl.dispose(); _tagsCtrl.dispose(); _videoCtrl.dispose();
    _previewSubscription.cancel();
    _categoriasSub?.cancel();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _subirImagen() async {
    if (!await PermisosService.pedirGaleria(context) || !mounted) return;
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null || !mounted) return;
    setState(() => _subiendoImagen = true);
    try {
      final url = await StorageService().subirFoto(File(x.path), 'imagenes_canciones');
      if (mounted) _imagenUrl = url;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo subir la imagen: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _subiendoImagen = false);
    }
  }

  Future<void> _subirAudio() async {
    if (!await PermisosService.pedirAudio(context) || !mounted) return;
    final res = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (res == null || res.files.single.path == null || !mounted) return;

    final archivo = File(res.files.single.path!);
    setState(() => _subiendoAudio = true);
    try {
      // Primero se sube el archivo; el reproductor conserva la canción anterior
      // hasta que Cloudinary confirme que el nuevo archivo quedó almacenado.
      final url = await StorageService().subirAudio(
        archivo,
        widget.cancion?.id ?? 'nueva',
      );
      if (!mounted) return;

      await _previewPlayer.stop();
      setState(() {
        _audioUrl = url;
        _audioNombre = res.files.single.name;
        _audioLocalPath = archivo.path;
        _previewSourceKey = null;
      });

      // La vista previa usa el archivo local original para evitar problemas
      // de disponibilidad, caché o entrega del CDN durante la carga.
      try {
        await _previewPlayer.setFilePath(archivo.path);
        _previewSourceKey = 'file:${archivo.path}';
      } catch (e) {
        debugPrint('No se pudo preparar la vista previa local: $e');
        // El método de reproducción hará fallback al secure_url.
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo subir el audio: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _subiendoAudio = false);
    }
  }

  Future<void> _alternarPreviewAudio() async {
    if (_audioUrl == null || _audioUrl!.isEmpty) return;
    try {
      if (_previewPlayer.playing) {
        await _previewPlayer.pause();
        return;
      }

      final localPath = _audioLocalPath;
      final usarArchivoLocal = localPath != null && File(localPath).existsSync();
      final sourceKey = usarArchivoLocal ? 'file:$localPath' : 'url:$_audioUrl';

      // No se reutiliza una fuente anterior: cada cambio de archivo fuerza
      // la carga del nuevo audio, incluso si el estado no es idle.
      if (_previewSourceKey != sourceKey) {
        await _previewPlayer.stop();
        if (usarArchivoLocal) {
          try {
            await _previewPlayer.setFilePath(localPath);
            _previewSourceKey = sourceKey;
          } catch (_) {
            // Si el temporal ya no está disponible, reproduce desde Cloudinary.
            await _previewPlayer.setUrl(_audioUrl!);
            _previewSourceKey = 'url:$_audioUrl';
          }
        } else {
          await _previewPlayer.setUrl(_audioUrl!);
          _previewSourceKey = sourceKey;
        }
      }

      if (_previewPlayer.processingState == ProcessingState.completed) {
        await _previewPlayer.seek(Duration.zero);
      }
      await _previewPlayer.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo reproducir la vista previa: $e')),
        );
      }
    }
  }

  Future<void> _abrirEditorEnsayo() async {
    final original = widget.cancion;
    final audioUrl = _audioUrl;
    if (original == null || audioUrl == null || audioUrl.isEmpty) return;

    final cancion = Cancion(
      id: original.id,
      titulo: _tituloCtrl.text.trim(),
      autor: _autorCtrl.text.trim(),
      tipo: _tipo,
      ritmo: _ritmoCtrl.text.trim(),
      region: _regionCtrl.text.trim(),
      agrupacionInterprete: _agrupacionCtrl.text.trim(),
      numerofonia: original.numerofonia,
      estrofas: _estrofas,
      letra: _letras.map((l) => l.texto).join('\n\n'),
      letras: _letras,
      setlist: _setlist,
      imagenUrl: _imagenUrl ?? '',
      audioUrl: audioUrl,
      videoUrl: _videoCtrl.text.trim(),
      descripcion: original.descripcion,
      tags: _tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
      categoriaId: _categoriaId,
      reproducciones: original.reproducciones,
      creadoPor: original.creadoPor,
      creadorNombre: original.creadorNombre,
    );

    try {
      final player = PlayerService();
      await player.seleccionar(cancion, reproducir: false);
      var duracion = player.player.duration;
      if (duracion == null || duracion <= Duration.zero) {
        duracion = await player.player.durationStream
            .where((valor) => valor != null && valor > Duration.zero)
            .map((valor) => valor!)
            .first
            .timeout(const Duration(seconds: 15));
      }
      final duracionFinal = duracion;
      if (player.cancionActualId != cancion.id ||
          duracionFinal <= Duration.zero) {
        throw StateError('No se pudo cargar el audio de esta canción.');
      }
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => EditorTimingScreen(
            cancion: cancion,
            duracionAudio: duracionFinal,
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Error al abrir el editor de ensayo: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el editor de Ensayo.')),
      );
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes iniciar sesión para guardar.')),
      );
      return;
    }
    setState(() => _guardando = true);
    try {
      await _guardarAgrupacionUsada();
      final c = Cancion(
        id: widget.cancion?.id ?? '', titulo: _tituloCtrl.text.trim(), autor: _autorCtrl.text.trim(), tipo: _tipo, ritmo: _ritmoCtrl.text.trim(), region: _regionCtrl.text.trim(), agrupacionInterprete: _agrupacionCtrl.text.trim(), numerofonia: '', estrofas: _estrofas, letra: _letras.map((l) => l.texto).join('\n\n'), letras: _letras, setlist: _setlist, imagenUrl: _imagenUrl ?? '', audioUrl: _audioUrl ?? '', videoUrl: _videoCtrl.text.trim(), descripcion: '', tags: _tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(), categoriaId: _categoriaId, creadoPor: widget.cancion?.creadoPor ?? widget.borrador?.creadoPor ?? user.uid, creadorNombre: widget.cancion?.creadorNombre ?? widget.borrador?.creadorNombre ?? user.displayName ?? 'Admin', reproducciones: widget.cancion?.reproducciones ?? 0,
      );
      if (widget.cancion == null) { await CancionService().agregar(c); } else { await CancionService().actualizar(widget.cancion!.id, c.toMapEditar()); }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la canción: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.cancion == null ? 'Nueva Canción' : 'Editar Canción',
      actions: [
        IconButton(icon: const Icon(Icons.check, color: AppColors.dorado), onPressed: _guardando ? null : _guardar),
      ],
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Sp.lg),
          children: [
            CancionFormBasico(
              tituloCtrl: _tituloCtrl, autorCtrl: _autorCtrl, ritmoCtrl: _ritmoCtrl, regionCtrl: _regionCtrl, agrupacionCtrl: _agrupacionCtrl, agrupacionesGuardadas: _agrupacionesGuardadas, tagsCtrl: _tagsCtrl,
              tipo: _tipo, onTipoChanged: (v) => setState(() => _tipo = v),
              categoriaId: _categoriaId, categorias: _categorias, cargandoCategorias: _cargandoCategorias, onCategoriaChanged: (v) => setState(() => _categoriaId = v ?? ''),
            ),
            const SizedBox(height: Sp.md),
            
            if (widget.referenciaNumerofoniaUrl != null && widget.referenciaNumerofoniaUrl!.isNotEmpty) ...[
              AppCard(
                padding: const EdgeInsets.all(Sp.md),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const SeccionHeader(title: 'Referencia enviada por el colaborador', icon: Icons.image_search, padding: EdgeInsets.zero),
                  const SizedBox(height: Sp.sm),
                  ClipRRect(borderRadius: Rad.rMd, child: Image.network(widget.referenciaNumerofoniaUrl!, fit: BoxFit.contain)),
                  const SizedBox(height: Sp.xs),
                  Text('Usa esta imagen como referencia para reconstruir la numerofonía en el editor siguiente.', style: AppType.captionXs),
                ]),
              ),
              const SizedBox(height: Sp.md),
            ],

            // Editor de Numerofonía
            AppCard(
              padding: const EdgeInsets.all(Sp.lg),
              child: Column(children: [
                const SeccionHeader(title: 'Numerofonía', icon: Icons.grid_on, padding: EdgeInsets.zero),
                const SizedBox(height: Sp.sm),
                EditorNumerofonia(estrofas: _estrofas, onChanged: (v) => _estrofas = v),
              ]),
            ),
            const SizedBox(height: Sp.md),
            
            // Editor de Letras
            AppCard(
              padding: const EdgeInsets.all(Sp.lg),
              child: Column(children: [
                const SeccionHeader(title: 'Letras', icon: Icons.lyrics_outlined, padding: EdgeInsets.zero),
                const SizedBox(height: Sp.sm),
                EditorLetras(letras: _letras),
              ]),
            ),
            const SizedBox(height: Sp.md),
            
            // Multimedia (Audio, Imagen, Video)
            CancionFormMedia(
              imagenUrl: _imagenUrl, audioUrl: _audioUrl, audioNombre: _audioNombre,
              subiendoImagen: _subiendoImagen, subiendoAudio: _subiendoAudio,
              onSubirImagen: _subirImagen, onSubirAudio: _subirAudio,
              onLimpiarImagen: () => setState(() => _imagenUrl = null),
              onLimpiarAudio: () { _previewPlayer.stop(); _previewSourceKey = null; setState(() { _audioUrl = null; _audioNombre = null; _audioLocalPath = null; _setlist = []; }); },
              onPreviewAudio: _alternarPreviewAudio,
              audioReproduciendo: _previewPlayer.playing,
              videoCtrl: _videoCtrl,
            ),
            const SizedBox(height: Sp.md),
            
            // El editor nuevo sustituye al antiguo marcador de Setlist.
            if (widget.cancion != null)
              AppButton(
                label: 'ABRIR EDITOR DE ENSAYO',
                icon: Icons.tune,
                variant: AppButtonVariant.secondary,
                onPressed: _audioUrl != null && _audioUrl!.isNotEmpty
                    ? _abrirEditorEnsayo
                    : null,
              ),
            
            const SizedBox(height: Sp.xxl),
            AppButton(label: _guardando ? 'GUARDANDO...' : 'GUARDAR CANCIÓN', fullWidth: true, loading: _guardando, onPressed: _guardar),
            const SizedBox(height: Sp.xxxl),
          ],
        ),
      ),
    );
  }
}