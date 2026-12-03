import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/info_version.dart';
import '../version_build.dart';
import 'onesignal_service.dart';
import 'usuario_service.dart';

class UpdateService {
  static final _db = FirebaseFirestore.instance;
  static const _docId = 'ultimaAprobada';
  static const _repo = 'VkYakee/AllinKawsay';

  static Future<InfoVersion?> actual() async {
    try {
      final doc = await _db.collection('config').doc(_docId).get();
      if (!doc.exists) return null;
      final info = InfoVersion.fromDoc(doc);
      return _esEnlaceAprobadoValido(info) ? info : null;
    } catch (_) {
      return null;
    }
  }

  static bool _esEnlaceAprobadoValido(InfoVersion info) {
    final uri = Uri.tryParse(info.url);
    if (uri == null || uri.scheme != 'https' || uri.host != 'github.com' ||
        uri.query.isNotEmpty || uri.fragment.isNotEmpty) return false;
    final p = uri.pathSegments;
    if (p.length != 6 || p[0] != 'VkYakee' || p[1] != 'AllinKawsay' ||
        p[2] != 'releases' || p[3] != 'download' ||
        p[5] != 'AllinKawsay.apk') return false;
    final parts = p[4].replaceFirst(RegExp(r'^v'), '').split('.');
    if (parts.length != 4) return false;
    return int.tryParse(parts[3]) == info.build &&
        parts.take(3).join('.') == info.displayVersion && info.build > 0;
  }

  static Future<InfoVersion?> hayActualizacion() async {
    final info = await actual();
    if (info == null || !info.esMasNueva(VersionBuild.build)) return null;
    return info;
  }

  static bool esMasNuevaQue(int otroBuild) => VersionBuild.build < otroBuild;
  static int get buildInstalado => VersionBuild.build;

  /// Registra solo un APK que existe como asset del Release oficial indicado.
  static Future<void> aprobar(InfoVersion info) async {
    final usuario = await UsuarioService().miUsuarioActual();
    if (usuario == null || usuario.baneado || !usuario.esAdmin) {
      throw Exception('Solo un administrador o desarrollador puede aprobar versiones.');
    }
    if (!_esEnlaceAprobadoValido(info)) {
      throw Exception('El enlace no coincide con el formato oficial de versión/build de Allin Kawsay.');
    }
    final uri = Uri.parse(info.url);
    final tag = uri.pathSegments[4];
    final response = await http.get(
      Uri.https('api.github.com', '/repos/$_repo/releases/tags/$tag'),
      headers: const {
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'AllinKawsay-App',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('No se pudo verificar el Release en GitHub (\${response.statusCode}).');
    }
    final release = jsonDecode(response.body) as Map<String, dynamic>;
    if (release['draft'] == true || release['tag_name'] != tag) {
      throw Exception('El lanzamiento no está disponible para aprobación.');
    }
    final assets = (release['assets'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((asset) => asset['name'] == 'AllinKawsay.apk')
        .toList();
    if (assets.isEmpty || assets.first['browser_download_url'] != info.url ||
        (assets.first['size'] is num && (assets.first['size'] as num) <= 0)) {
      throw Exception('El APK no coincide con el archivo adjunto al Release.');
    }
    await _db.collection('config').doc(_docId).set(
      info.toMap(), SetOptions(merge: false),
    );
    final mensaje = info.critica
        ? 'Actualización obligatoria. Actualiza para seguir usando la app.'
        : 'Hay una nueva versión disponible. Ya puedes actualizar.';
    OneSignalService.enviarATodos(
      titulo: 'Nueva versión v\${info.displayVersion}',
      mensaje: mensaje,
      datos: {'tipo': 'actualizacion', 'build': info.build, 'version': info.version},
    );
  }

  static Future<void> desactivar() async {
    final usuario = await UsuarioService().miUsuarioActual();
    if (usuario == null || usuario.baneado || !usuario.esAdmin) {
      throw Exception('Solo un administrador o desarrollador puede retirar la versión aprobada.');
    }
    await _db.collection('config').doc(_docId).delete();
  }
}