import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreditosScreen extends StatelessWidget {
  final bool mostrarContinuar;

  const CreditosScreen({super.key, this.mostrarContinuar = false});

  static const Color granate = Color(0xFF741329);
  static const Color dorado = Color(0xFFD6B34A);
  static const String _directorioLogos = 'Main Assets/logos/';

  Future<List<String>> _cargarLogos() async {
    try {
      final manifiesto = await rootBundle.loadString('AssetManifest.json');
      final contenido = jsonDecode(manifiesto);
      if (contenido is! Map<String, dynamic>) return const [];

      final archivos = contenido.keys
          .where((ruta) => ruta.startsWith(_directorioLogos))
          .where((ruta) => RegExp(r'\.(png|jpe?g|webp|gif|svg)$', caseSensitive: false).hasMatch(ruta))
          .where((ruta) => !ruta.endsWith('/'))
          .toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      return archivos;
    } catch (_) {
      return const [];
    }
  }

  String _nombreDesdeRuta(String ruta) {
    final archivo = ruta.split('/').last;
    final nombre = archivo.replaceFirst(RegExp(r'\.[^.]+$'), '');
    return nombre
        .replaceAll(RegExp(r'[_-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(' ')
        .map((palabra) => palabra.isEmpty
            ? palabra
            : '${palabra[0].toUpperCase()}${palabra.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final texto = oscuro ? Colors.white : const Color(0xFF292329);
    final superficie = oscuro ? const Color(0xFF191719) : Colors.white;

    return Scaffold(
      backgroundColor: oscuro ? Colors.black : const Color(0xFFF5F1EA),
      appBar: AppBar(
        title: const Text('CRÉDITOS'),
        centerTitle: true,
        automaticallyImplyLeading: !mostrarContinuar,
      ),
      body: SafeArea(
        child: FutureBuilder<List<String>>(
          future: _cargarLogos(),
          builder: (context, snapshot) {
            final logos = snapshot.data ?? const <String>[];
            final logoPrincipal = logos.cast<String?>().firstWhere(
                  (ruta) => ruta != null &&
                      RegExp(r'allin|kawsay', caseSensitive: false)
                          .hasMatch(ruta.split('/').last),
                  orElse: () => null,
                );

            return LayoutBuilder(
              builder: (context, constraints) {
                final ancho = constraints.maxWidth;
                final columnas = ancho >= 900 ? 4 : ancho >= 600 ? 3 : 2;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      Container(
                        width: 116,
                        height: 116,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: dorado, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: granate.withOpacity(.14),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: logoPrincipal != null
                              ? Image.asset(logoPrincipal, fit: BoxFit.contain)
                              : Image.asset(
                                  'docs/logo.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.music_note_rounded,
                                    size: 58,
                                    color: granate,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'ALLIN KAWSAY',
                        style: TextStyle(
                          color: granate,
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Con el trabajo oficial de ALLIN KAWSAY y la colaboración de integrantes de distintas agrupaciones musicales del Sikuri Peruano.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: texto.withOpacity(.82),
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 16),
                        decoration: BoxDecoration(
                          color: granate,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              'AGRADECIMIENTO ESPECIAL',
                              style: TextStyle(
                                color: dorado,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'A quienes comparten sus conocimientos, experiencia y compromiso con la música sikuri.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'AGRUPACIONES Y COLABORADORES',
                          style: TextStyle(
                            color: granate,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(color: granate),
                        )
                      else if (logos.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: superficie,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: dorado.withOpacity(.45)),
                          ),
                          child: Text(
                            'Aún no se encontraron logotipos en Main Assets/logos/. Añade allí los archivos de imagen para que aparezcan automáticamente en esta sección.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: texto.withOpacity(.75),
                              height: 1.45,
                            ),
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: logos.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columnas,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: ancho < 380 ? .92 : 1.05,
                          ),
                          itemBuilder: (context, index) {
                            final ruta = logos[index];
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: superficie,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: dorado.withOpacity(.48)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withOpacity(oscuro ? .12 : .045),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Image.asset(
                                        ruta,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.broken_image_outlined,
                                          color: granate,
                                          size: 42,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _nombreDesdeRuta(ruta),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: texto,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 24),
                      Text(
                        'Por mantener viva nuestra música, cultura y hermandad sikuri.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: texto.withOpacity(.7),
                          fontSize: 13,
                          height: 1.45,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      if (mostrarContinuar) ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: granate,
                              foregroundColor: dorado,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'CONTINUAR',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
