import 'package:flutter/material.dart';
import '../theme/colors.dart';
import 'tutorial_screen.dart';
import 'tutorial_play_protect_screen.dart';

class TutorialesScreen extends StatelessWidget {
  const TutorialesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Tutoriales y ayuda'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          const Text('¿Qué necesitas aprender?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Selecciona una guía. Cada tutorial tiene un propósito diferente.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(.65), height: 1.45)),
          const SizedBox(height: 24),
          _TutorialChoice(
            icon: Icons.explore_rounded,
            title: 'Conoce Allin Kawsay',
            subtitle: 'Aprende a usar el cancionero, escuchar música, practicar y explorar la aplicación.',
            tag: 'GUÍA DE LA APLICACIÓN',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TutorialScreen())),
          ),
          const SizedBox(height: 16),
          _TutorialChoice(
            icon: Icons.verified_user_outlined,
            title: 'Instalar la aplicación',
            subtitle: 'Guía visual para instalar el APK y entender los avisos de Android y Google Play Protect.',
            tag: 'GUÍA DE INSTALACIÓN',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TutorialPlayProtectScreen())),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.dorado.withOpacity(.10), borderRadius: BorderRadius.circular(18)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined, color: AppColors.doradoOscuro),
              SizedBox(width: 12),
              Expanded(child: Text('Mantén Google Play Protect activado. Instala únicamente el APK obtenido desde los canales oficiales de Allin Kawsay y no continúes si Android indica que la aplicación está bloqueada por seguridad.', style: TextStyle(fontSize: 13, height: 1.45))),
            ]),
          ),
        ],
      ),
    );
  }
}

class _TutorialChoice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String tag;
  final VoidCallback onTap;
  const _TutorialChoice({required this.icon, required this.title, required this.subtitle, required this.tag, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 54, height: 54, decoration: BoxDecoration(color: AppColors.granate.withOpacity(.09), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: AppColors.granate, size: 28)),
            const SizedBox(width: 15),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tag, style: const TextStyle(color: AppColors.doradoOscuro, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              const SizedBox(height: 5),
              Text(title, style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              Text(subtitle, style: TextStyle(color: fg.withOpacity(.68), fontSize: 13, height: 1.4)),
              const SizedBox(height: 12),
              const Row(children: [Text('ABRIR GUÍA', style: TextStyle(color: AppColors.granate, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)), SizedBox(width: 5), Icon(Icons.arrow_forward_rounded, color: AppColors.granate, size: 16)]),
            ])),
          ]),
        ),
      ),
    );
  }
}
