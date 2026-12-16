import 'dart:convert';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio_cache_service.dart';

class AudioWaveformService {
  static const _sampleCount = 1200;
  static const _cacheKeyPrefix = 'audio_waveform_';

  Future<List<double>> extraer({
    required String cancionId,
    required String audioUrl,
  }) async {
    if (audioUrl.isEmpty) {
      throw ArgumentError.value(audioUrl, 'audioUrl', 'No puede estar vacío.');
    }

    final preferences = await SharedPreferences.getInstance();
    final cacheKey = '$_cacheKeyPrefix$cancionId';
    final cachedData = preferences.getString(cacheKey);
    if (cachedData != null) {
      final cached = _leerCache(cachedData, audioUrl);
      if (cached != null) return cached;
    }

    var audioPath = await AudioCacheService().rutaDe(cancionId);
    if (audioPath == null) {
      final downloaded =
          await AudioCacheService().descargarAhora(cancionId, audioUrl);
      if (!downloaded) {
        throw StateError('No se pudo descargar el audio para analizarlo.');
      }
      audioPath = await AudioCacheService().rutaDe(cancionId);
    }
    if (audioPath == null) {
      throw StateError('El audio descargado no está disponible en caché.');
    }

    final controller = PlayerController();
    late final List<double> samples;
    try {
      samples = await controller.extractWaveformData(
        path: audioPath,
        noOfSamples: _sampleCount,
      );
    } finally {
      controller.dispose();
    }

    if (samples.isEmpty || samples.any((sample) => !sample.isFinite)) {
      throw StateError('El audio no produjo muestras válidas de forma de onda.');
    }

    final payload = jsonEncode({
      'audioUrl': audioUrl,
      'sampleCount': _sampleCount,
      'samples': samples,
    });
    final saved = await preferences.setString(cacheKey, payload);
    if (!saved) {
      debugPrint('No se pudo guardar la forma de onda de $cancionId en caché.');
    }
    return samples;
  }

  List<double>? _leerCache(String encoded, String audioUrl) {
    try {
      final json = jsonDecode(encoded);
      if (json is! Map<String, dynamic> ||
          json['audioUrl'] != audioUrl ||
          json['sampleCount'] != _sampleCount ||
          json['samples'] is! List) {
        return null;
      }
      final samples = (json['samples'] as List)
          .whereType<num>()
          .map((sample) => sample.toDouble())
          .toList();
      if (samples.length != _sampleCount ||
          samples.any((sample) => !sample.isFinite)) {
        return null;
      }
      return samples;
    } on FormatException catch (error) {
      debugPrint('Caché de forma de onda inválida: $error');
      return null;
    }
  }
}
