import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/info_version.dart';
import '../version_build.dart';
import 'onesignal_service.dart';
import 'usuario_service.dart';

class UpdateService {
  static final _db = FirebaseFirestore.instance;
  static const _docId = 'ultimaAprobada';

  static Future<InfoVersion?> actual() async {
    try {
      final doc =
          await _db.collection('config').doc(_docId).get();
      if (!doc.exists) return null;
      return InfoVersion.fromDoc(doc);
    } catch (_) {
      return null;
    }
  }

  static Future<InfoVersion?> hayActualizacion() async {
    final info = await actual();
    if (info == null) return null;
    if (info.url.isEmpty) return null;
    if (!info.esMasNueva(VersionBuild.build)) return null;
    return info;
  }

  static bool esMasNuevaQue(int otroBuild) =>
      VersionBuild.build < otroBuild;

  static int get buildInstalado => VersionBuild.build;

  static Future<void> aprobar(InfoVersion info) async {
    final usuario = await UsuarioService().miUsuarioActual();
    if (usuario == null || usuario.baneado || !usuario.esAdmin) {
      throw Exception('Solo un administrador o desarrollador puede aprobar versiones.');
    }
    final uri = Uri.tryParse(info.url);
    if (info.build <= 0 ||
        info.version.trim().isEmpty ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        !uri.path.startsWith('/VkYakee/AllinKawsay/releases/download/')) {
      throw Exception('El enlace del APK no corresponde a un Release válido de Allin Kawsay.');
    }
    await _db
        .collection('config')
        .doc(_docId)
        .set(info.toMap(), SetOptions(merge: false));

    // Enviar notificación push a todos
    final mensaje = info.critica
        ? '⚠️ Actualización obligatoria. Actualizá para seguir usando la app.'
        : '📲 Hay una nueva versión disponible. Tocá para actualizar.';
    OneSignalService.enviarATodos(
      titulo: '🚀 Nueva versión v${info.displayVersion}',
      mensaje: mensaje,
      datos: {
        'tipo': 'actualizacion',
        'build': info.build,
        'version': info.version,
      },
    );
  }

  static Future<void> desactivar() async {
    await _db.collection('config').doc(_docId).delete();
  }
}