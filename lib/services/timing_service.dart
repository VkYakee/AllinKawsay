import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/timing_cancion.dart';
import '../models/timing_letra.dart';
import '../models/timing_zampona.dart';
import '../models/timing_numerofonia.dart';

class TimingService {
  static const _prefLetras = 'timing_letras_';
  static const _prefZampona = 'timing_zampona_';
  static const _prefTabla = 'timing_numerofonia_';

  Future<bool> tieneLetrasGuardadas(String cancionId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('$_prefLetras$cancionId');
  }

  List<T> _decodificarLista<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null) return <T>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <T>[];
      return decoded
          .whereType<Map>()
          .map((item) => fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<TimingCancion> cargar(
    String cancionId,
    Duration duracionTotal,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final letrasRaw = prefs.getString('$_prefLetras$cancionId');
    final zamponaRaw = prefs.getString('$_prefZampona$cancionId');
    final tablaRaw = prefs.getString('$_prefTabla$cancionId');

    final letras = _decodificarLista(letrasRaw, TimingLetra.fromJson);
    final zampona = _decodificarLista(zamponaRaw, TimingZampona.fromJson);
    final tabla = _decodificarLista(tablaRaw, TimingNumerofonia.fromJson);

    return TimingCancion(
      letras: letras,
      zampona: zampona,
      tabla: tabla,
      duracionTotal: duracionTotal,
    );
  }

  Future<void> guardar(String cancionId, TimingCancion timing) async {
    final prefs = await SharedPreferences.getInstance();
    final letrasGuardadas = await prefs.setString(
      '$_prefLetras$cancionId',
      jsonEncode(timing.letras.map((timing) => timing.toJson()).toList()),
    );
    if (!letrasGuardadas) {
      throw StateError('No se pudieron guardar los timings de letras.');
    }

    final zamponaGuardada = await prefs.setString(
      '$_prefZampona$cancionId',
      jsonEncode(timing.zampona.map((timing) => timing.toJson()).toList()),
    );
    if (!zamponaGuardada) {
      throw StateError('No se pudieron guardar los timings de zampoña.');
    }

    final tablaGuardada = await prefs.setString(
      '$_prefTabla$cancionId',
      jsonEncode(timing.tabla.map((item) => item.toJson()).toList()),
    );
    if (!tablaGuardada) {
      throw StateError('No se pudieron guardar los timings de numerofonía.');
    }
  }
}
