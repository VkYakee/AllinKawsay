import 'version_build.dart';

/// Versión pública de Allin Kawsay.
/// El número de compilación se conserva internamente para Android y CI,
/// pero nunca se agrega al nombre visible de la versión.
class AppVersion {
  static const String major = '1';
  static const String minor = '0';
  static const String patch = '0';

  static const int build = VersionBuild.build;

  static String get display => short;
  static String get full => short;
  static String get short => '$major.$minor.$patch';
}
