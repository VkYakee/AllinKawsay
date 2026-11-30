import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cancion.dart';
import '../models/propuesta_colaboracion.dart';
import 'cancion_service.dart';
import 'usuario_service.dart';

class ColaboracionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _ref => _db.collection('propuestas_colaboracion');

  Stream<List<PropuestaColaboracion>> pendientes() => _ref
      .where('estado', isEqualTo: 'pendiente')
      .snapshots()
      .map((s) => s.docs.map(PropuestaColaboracion.fromDoc).toList());

  Future<void> enviar({
    required String tipo,
    String cancionId = '',
    String cancionTitulo = '',
    String titulo = '',
    String autor = '',
    String letraActual = '',
    String letraSugerida = '',
    String imagenNumerofoniaUrl = '',
    String audioUrl = '',
    String descripcion = '',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Inicia sesión para enviar una colaboración.');
    await _ref.add({
      'tipo': tipo,
      'estado': 'pendiente',
      'cancionId': cancionId,
      'cancionTitulo': cancionTitulo,
      'titulo': titulo.trim(),
      'autor': autor.trim(),
      'letraActual': letraActual,
      'letraSugerida': letraSugerida.trim(),
      'imagenNumerofoniaUrl': imagenNumerofoniaUrl,
      'audioUrl': audioUrl,
      'descripcion': descripcion.trim(),
      'usuarioId': user.uid,
      'usuarioNombre': user.displayName ?? user.email ?? 'Usuario',
      'fecha': FieldValue.serverTimestamp(),
    });
  }

  Future<void> aprobarAplicando(PropuestaColaboracion p) async {
    if (!await UsuarioService().soyAdmin()) throw Exception('Solo un administrador o desarrollador puede aprobar propuestas.');
    switch (p.tipo) {
      case 'correccion_letra':
        final letras = [Letra(texto: p.letraSugerida)];
        await CancionService().actualizar(p.cancionId, {
          'letra': p.letraSugerida,
          'letras': letras.map((l) => l.toMap()).toList(),
        });
        break;
      case 'aporte_audio':
        await CancionService().actualizar(p.cancionId, {'audioUrl': p.audioUrl});
        break;
      case 'correccion_numerofonia':
        // La imagen sirve de referencia; la tabla se reconstruye en el editor oficial.
        await _ref.doc(p.id).update({
          'estado': 'aprobada_para_edicion',
          'revisadaPor': FirebaseAuth.instance.currentUser?.uid,
          'revisadaEn': FieldValue.serverTimestamp(),
        });
        return;
      case 'sugerencia_cancion':
      case 'cancion_inedita':
        final c = Cancion(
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
          imagenUrl: p.imagenNumerofoniaUrl,
          audioUrl: p.audioUrl,
          descripcion: p.descripcion,
          tags: const [],
          creadoPor: FirebaseAuth.instance.currentUser?.uid ?? '',
          creadorNombre: FirebaseAuth.instance.currentUser?.displayName ?? 'Admin',
        );
        await CancionService().agregar(c);
        break;
      default:
        throw Exception('Tipo de propuesta no reconocido.');
    }
    await _ref.doc(p.id).update({
      'estado': 'aprobada',
      'revisadaPor': FirebaseAuth.instance.currentUser?.uid,
      'revisadaEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> marcarAplicada(String id) async {
    if (!await UsuarioService().soyAdmin()) throw Exception('Permiso insuficiente.');
    await _ref.doc(id).update({
      'estado': 'aprobada',
      'revisadaPor': FirebaseAuth.instance.currentUser?.uid,
      'revisadaEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rechazarYEliminar(PropuestaColaboracion p) async {
    if (!await UsuarioService().soyAdmin()) throw Exception('Solo un administrador o desarrollador puede rechazar propuestas.');
    // Elimina el registro y sus referencias. La eliminación física de Cloudinary
    // requiere una función backend con API Secret; nunca se expone ese secreto en la app.
    await _ref.doc(p.id).delete();
  }
}
