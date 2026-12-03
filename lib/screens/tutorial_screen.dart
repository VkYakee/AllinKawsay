import 'package:flutter/material.dart';
import '../theme/colors.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const _pages = <_TutorialPageData>[
    _TutorialPageData(
      icon: Icons.library_music_rounded,
      eyebrow: 'DESCUBRE',
      title: 'Tu cancionero sikuri',
      description: 'Encuentra canciones y consulta su numerofonía, letra e información desde una sola pantalla.',
      bullets: ['Busca por título, autor o ritmo', 'Abre una canción para ver su partitura', 'Identifica fácilmente las canciones que aún no tienen audio'],
    ),
    _TutorialPageData(
      icon: Icons.graphic_eq_rounded,
      eyebrow: 'ESCUCHA',
      title: 'La música a tu ritmo',
      description: 'Reproduce los audios disponibles y controla la escucha desde el reproductor de la canción o el mini reproductor.',
      bullets: ['Reproduce y pausa el audio', 'Avanza o vuelve a la canción anterior', 'Toca el mini reproductor para abrir la partitura'],
    ),
    _TutorialPageData(
      icon: Icons.school_rounded,
      eyebrow: 'PRACTICA',
      title: 'Mejora tu interpretación',
      description: 'Entra al modo de práctica desde una canción y utiliza las herramientas disponibles para estudiar sus partes.',
      bullets: ['Consulta la numerofonía mientras practicas', 'Trabaja las estrofas por separado', 'Utiliza las ayudas de práctica de la canción'],
    ),
    _TutorialPageData(
      icon: Icons.people_alt_rounded,
      eyebrow: 'PARTICIPA',
      title: 'Una comunidad que construye',
      description: 'Explora las demás secciones de Allin Kawsay y ayuda a mantener vivo el repertorio sikuri.',
      bullets: ['Consulta eventos y recuerdos', 'Envía propuestas y colaboraciones desde la app', 'Revisa los créditos y agrupaciones colaboradoras'],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _pages.length - 1) {
      Navigator.of(context).pop();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    return Scaffold(
      backgroundColor: AppColors.granateOscuro,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.granate, AppColors.granateOscuro, Color(0xFF16080C)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 18, 8),
                child: Row(
                  children: [
                    const Icon(Icons.music_note_rounded, color: AppColors.dorado, size: 25),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('ALLIN KAWSAY', style: TextStyle(color: AppColors.dorado, fontWeight: FontWeight.w800, letterSpacing: 2))),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('SALTAR', style: TextStyle(color: Colors.white70, letterSpacing: 1))),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _buildPage(_pages[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 26),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _index ? 28 : 7,
                        height: 7,
                        decoration: BoxDecoration(color: i == _index ? AppColors.dorado : Colors.white30, borderRadius: BorderRadius.circular(20)),
                      )),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.dorado, foregroundColor: AppColors.granateOscuro, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
                        onPressed: _next,
                        child: Text(_index == _pages.length - 1 ? 'COMENZAR A EXPLORAR' : 'CONTINUAR', style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${_index + 1} DE ${_pages.length}', style: const TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(_TutorialPageData data) {
    return LayoutBuilder(builder: (context, constraints) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 14, 26, 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.07),
                  border: Border.all(color: AppColors.dorado.withOpacity(0.55), width: 1.4),
                  boxShadow: [BoxShadow(color: AppColors.dorado.withOpacity(0.12), blurRadius: 45, spreadRadius: 8)],
                ),
                child: Icon(data.icon, size: 86, color: AppColors.dorado),
              ),
              const SizedBox(height: 34),
              Text(data.eyebrow, style: const TextStyle(color: AppColors.dorado, fontWeight: FontWeight.w800, letterSpacing: 3, fontSize: 11)),
              const SizedBox(height: 12),
              Text(data.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 29, height: 1.12)),
              const SizedBox(height: 14),
              Text(data.description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.55)),
              const SizedBox(height: 26),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(0.12))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: data.bullets.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.check_circle_rounded, color: AppColors.dorado, size: 19),
                      const SizedBox(width: 11),
                      Expanded(child: Text(item, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.35))),
                    ]),
                  )).toList(),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _TutorialPageData {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
  final List<String> bullets;
  const _TutorialPageData({required this.icon, required this.eyebrow, required this.title, required this.description, required this.bullets});
}
