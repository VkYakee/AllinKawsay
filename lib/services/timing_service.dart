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

  Future<TimingCancion> cargar(
    String cancionId,
    Duration duracionTotal,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final letrasRaw = prefs.getString('$_prefLetras$cancionId');
    final zamponaRaw = prefs.getString('$_prefZampona$cancionId');
    final tablaRaw = prefs.getString('$_prefTabla$cancionId');

    final letras = letrasRaw == null
        ? <TimingLetra>[]
        : (jsonDecode(letrasRaw) as List)
            .map((json) => TimingLetra.fromJson(json as Map<String, dynamic>))
            .toList();

    final zampona = zamponaRaw == null
        ? <TimingZampona>[]
        : (jsonDecode(zamponaRaw) as List)
            .map(
              (json) => TimingZampona.fromJson(json as Map<String, dynamic>),
            )
            .toList();

    final tabla = tablaRaw == null
        ? <TimingNumerofonia>[]
        : (jsonDecode(tablaRaw) as List)
            .map((json) => TimingNumerofonia.fromJson(json as Map<String, dynamic>))
            .toList();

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
