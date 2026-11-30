import 'package:flutter/material.dart';

class CreditosScreen extends StatelessWidget {
  final bool mostrarContinuar;

  const CreditosScreen({super.key, this.mostrarContinuar = false});

  static const Color granate = Color(0xFF741329);
  static const Color dorado = Color(0xFFD6B34A);

  static const List<_Colaborador> colaboradores = [
    _Colaborador('Sikuris Huarihuma Rosaspata', 'SH'),
    _Colaborador('Wiñay Qhantati Ururi', 'WQ'),
    _Colaborador('Qhantati Ururi de Conima', 'QU'),
    _Colaborador('14 de Septiembre de Moho', '14'),
    _Colaborador('AJP Puno', 'AJP'),
    _Colaborador('Los Intercontinentales Aymaras de Huancané', 'IA'),
  ];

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;
            final columnas = ancho >= 600 ? 3 : 2;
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
                      child: Image.asset(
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
                  Text(
                    'ALLIN KAWSAY',
                    style: TextStyle(
                      color: granate,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Con la colaboración principal de',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: texto.withOpacity(.78),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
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
                        SizedBox(height: 4),
                        Text(
                          'A nuestros hermanos sikuris y agrupaciones',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: colaboradores.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columnas,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: ancho < 380 ? 1.05 : 1.18,
                    ),
                    itemBuilder: (context, index) {
                      final item = colaboradores[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: superficie,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: dorado.withOpacity(.48)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(oscuro ? .12 : .045),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: granate.withOpacity(.09),
                                border: Border.all(color: dorado, width: 1.5),
                              ),
                              child: Text(
                                item.sigla,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: granate,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.nombre,
                              textAlign: TextAlign.center,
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
                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Colaborador {
  final String nombre;
  final String sigla;
  const _Colaborador(this.nombre, this.sigla);
}
