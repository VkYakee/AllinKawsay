// lib/services/github_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ReleaseInfo {
  final int id;
  final String tag;
  final String nombre;
  final String notas;
  final DateTime? fecha;
  final bool prerelease;
  final String urlApk;
  final int tamanoBytes;
  final int build;

  ReleaseInfo({
    required this.id,
    required this.tag,
    required this.nombre,
    required this.notas,
    this.fecha,
    required this.prerelease,
    required this.urlApk,
    required this.tamanoBytes,
    required this.build,
  });

  bool get tieneApk => urlApk.isNotEmpty;
  String get tamanoMb => (tamanoBytes / 1048576).toStringAsFixed(2);
  String get versionLegible {
    final raw = tag.startsWith('v') ? tag.substring(1) : tag;
    final parts = raw.split('.');
    return parts.length >= 3 ? parts.take(3).join('.') : raw;
  }

  factory ReleaseInfo.fromJson(Map<String, dynamic> j) {
    final tag = (j['tag_name'] ?? '').toString();
    final assets = (j['assets'] as List?) ?? [];
    String urlApk = '';
    int tamano = 0;
    for (final asset in assets) {
      if ((asset['name'] ?? '').toString() == 'AllinKawsay.apk') {
        urlApk = (asset['browser_download_url'] ?? '').toString();
        tamano = (asset['size'] is int) ? asset['size'] as int : 0;
        break;
      }
    }
    final parts = tag.replaceFirst(RegExp(r'^v'), '').split('.');
    final build = parts.length == 4 ? int.tryParse(parts[3]) ?? 0 : 0;
    return ReleaseInfo(
      id: j['id'] as int? ?? 0,
      tag: tag,
      nombre: (j['name'] ?? tag).toString(),
      notas: (j['body'] ?? '').toString(),
      fecha: DateTime.tryParse((j['published_at'] ?? '').toString()),
      prerelease: j['prerelease'] == true,
      urlApk: urlApk,
      tamanoBytes: tamano,
      build: build,
    );
  }
}

class GithubService {
  static const _repo = 'VkYakee/AllinKawsay';

  // El repositorio es público: las consultas de lectura no necesitan un token.
  // Nunca se lee un token de GitHub desde Firestore ni desde el cliente Android.
  static const Map<String, String> _headers = {
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
    'User-Agent': 'AllinKawsay-App',
  };

  static Future<List<ReleaseInfo>> listarReleases({int limite = 20}) async {
    final url = 'https://api.github.com/repos/$_repo/releases?per_page=$limite';
    final response = await http.get(Uri.parse(url), headers: _headers);
    if (response.statusCode != 200) {
      if (response.statusCode == 403) {
        throw Exception('Límite de peticiones a GitHub alcanzado. Intenta más tarde.');
      }
      throw Exception('GitHub Error: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as List;
    return data
        .map((release) => ReleaseInfo.fromJson(release as Map<String, dynamic>))
        .toList();
  }

  static Future<List<ReleaseInfo>> listarEstables({int limite = 20}) async {
    final releases = await listarReleases(limite: limite);
    return releases.where((release) => !release.prerelease).toList();
  }

  static Future<List<ReleaseInfo>> listarTodas({int limite = 30}) =>
      listarReleases(limite: limite);
}
