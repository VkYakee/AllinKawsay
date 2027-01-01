import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario.dart';
import 'actividad_service.dart';
import 'onesignal_service.dart';

class UsuarioService {
  final _db = FirebaseFirestore.instance;

  String? miUid() => FirebaseAuth.instance.currentUser?.uid;

  Stream<Usuario?> miUsuario() {
    final uid = miUid();
    if (uid == null) return Stream.value(null);
    return _db
        .collection('usuarios')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? Usuario.fromDoc(doc) : null);
  }

  Future<Usuario?> obtener(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    return doc.exists ? Usuario.fromDoc(doc) : null;
  }

  Future<Usuario?> miUsuarioActual() async {
    final uid = miUid();
    if (uid == null) return null;
    return obtener(uid);
  }

  Future<bool> soyAdmin() async {
    final u = await miUsuarioActual();
    return u?.esAdmin ?? false;
  }

  Future<bool> soyDev() async {
    final u = await miUsuarioActual();
    return u?.esDev ?? false;
  }

  Stream<List<Usuario>> listar() {
    return _db
        .collection('usuarios')
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(Usuario.fromDoc)
            .where((u) => !u.baneado)
            .toList());
  }

  Stream<List<Usuario>> listarBaneados() {
    return _db
        .collection('usuarios')
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map(Usuario.fromDoc)
            .where((u) => u.baneado)
            .toList());
  }

  Future<void> cambiarRol(String uid, String nuevoRol) async {
    final ref = _db.collection('usuarios').doc(uid);
    String nombre = uid;
    String rolAnterior = 'publico';
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError('El usuario ya no existe.');
      final data = snap.data() ?? <String, dynamic>{};
      rolAnterior = (data['rol'] ?? 'publico').toString();
      nombre = (data['nombre'] ?? uid).toString();
      if (rolAnterior == nuevoRol) return;
      const rangos = {'publico': 0, 'miembro': 1, 'admin': 2, 'dev': 3};
      final promocion = (rangos[nuevoRol] ?? -1) > (rangos[rolAnterior] ?? -1);
      tx.update(ref, {
        'rol': nuevoRol,
        if (promocion) 'avisoCambioRol': {
          'id': DateTime.now().microsecondsSinceEpoch.toString(),
          'rolAnterior': rolAnterior,
          'rolNuevo': nuevoRol,
          'visto': false,
          'fecha': FieldValue.serverTimestamp(),
        },
      });
    });
    if (rolAnterior == nuevoRol) return;
    const rangos = {'publico': 0, 'miembro': 1, 'admin': 2, 'dev': 3};
    final promocion = (rangos[nuevoRol] ?? -1) > (rangos[rolAnterior] ?? -1);
    if (promocion) {
      await OneSignalService.enviarAUsuario(
        uid: uid,
        titulo: '¡Tu rol ha subido en ALLIN KAWSAY!',
        mensaje: 'Ahora eres ${_nombreRol(nuevoRol)}. Abre la aplicación para conocer tus nuevas herramientas.',
        datos: {'tipo': 'ascenso_rol', 'rol': nuevoRol},
      );
    }
    ActividadService.registrar(
      'cambiar_rol',
      'Cambió el rol de "$nombre" a ${nuevoRol.toUpperCase()}',
    );
  }

  static String _nombreRol(String rol) {
    switch (rol) {
      case 'miembro': return 'MIEMBRO OFICIAL';
      case 'admin': return 'ADMINISTRADOR';
      case 'dev': return 'DESARROLLADOR';
      default: return 'PÚBLICO';
    }
  }

  Future<void> marcarAvisoRolVisto(String id) async {
    final uid = miUid();
    if (uid == null) return;
    await _db.collection('usuarios').doc(uid).update({
      'avisoCambioRol.visto': true,
    });
  }

  Future<void> actualizarFotoPerfil(String uid, String fotoUrl) {
    return _db.collection('usuarios').doc(uid).update({'fotoUrl': fotoUrl});
  }

  Future<void> actualizarNombre(String uid, String nombre) async {
    await _db.collection('usuarios').doc(uid).update({'nombre': nombre});
    await FirebaseAuth.instance.currentUser?.updateDisplayName(nombre);
    ActividadService.registrar(
      'cambiar_nombre',
      'Cambió su nombre a "$nombre"',
    );
  }

  Future<void> toggleFavorito(String cancionId) async {
    final uid = miUid();
    if (uid == null) return;

    final ref = _db.collection('usuarios').doc(uid);
    final doc = await ref.get();
    final data = doc.data();
    if (data == null) return;

    final List<String> favs = List<String>.from(data['favoritos'] ?? []);
    final yaEsta = favs.contains(cancionId);

    if (yaEsta) {
      await ref.update({
        'favoritos': FieldValue.arrayRemove([cancionId]),
      });
    } else {
      await ref.update({
        'favoritos': FieldValue.arrayUnion([cancionId]),
      });
    }
  }

  Future<void> banear(String uid) async {
    String nombre = uid;
    try {
      final doc = await _db.collection('usuarios').doc(uid).get();
      if (doc.exists) {
        nombre = (doc.data()?['nombre'] ?? uid).toString();
      }
    } catch (_) {}

    await _db.collection('usuarios').doc(uid).update({
      'baneado': true,
      'rol': 'publico',
    });

    ActividadService.registrar(
      'banear_usuario',
      'Suspendió a "$nombre"',
    );
  }

  Future<void> desbanear(String uid) async {
    String nombre = uid;
    try {
      final doc = await _db.collection('usuarios').doc(uid).get();
      if (doc.exists) {
        nombre = (doc.data()?['nombre'] ?? uid).toString();
      }
    } catch (_) {}

    await _db.collection('usuarios').doc(uid).update({
      'baneado': false,
    });

    ActividadService.registrar(
      'desbanear_usuario',
      'Reactivó a "$nombre"',
    );
  }

  Future<void> guardarNota(String cancionId, String texto) =>
      _guardarNotaEn('notasPorCancion', cancionId, texto);

  Future<void> guardarNotaEvento(String eventoId, String texto) =>
      _guardarNotaEn('notasPorEvento', eventoId, texto);

  Future<void> guardarNotaRecuerdo(String recuerdoId, String texto) =>
      _guardarNotaEn('notasPorRecuerdo', recuerdoId, texto);

  Future<void> _guardarNotaEn(
      String campo, String itemId, String texto) async {
    final uid = miUid();
    if (uid == null) return;

    final ref = _db.collection('usuarios').doc(uid);
    if (texto.trim().isEmpty) {
      await ref.update({
        '$campo.$itemId': FieldValue.delete(),
      });
    } else {
      await ref.update({
        '$campo.$itemId': texto.trim(),
      });
    }
  }
}