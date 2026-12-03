import 'package:flutter/material.dart';
import '../theme/colors.dart';

class TutorialPlayProtectScreen extends StatelessWidget {
  const TutorialPlayProtectScreen({super.key});

  static const _steps = <_InstallStep>[
    _InstallStep('Descarga desde el canal oficial', 'Obtén el APK desde la página o repositorio oficial de Allin Kawsay. Comprueba que el archivo se haya descargado completamente.', 'play_protect_01.png', Icons.download_rounded),
    _InstallStep('Abre el archivo APK', 'Entra en Descargas o en el gestor de archivos y toca AllinKawsay.apk. Android puede pedirte permiso para instalar aplicaciones desde esa fuente.', 'play_protect_02.png', Icons.folder_open_rounded),
    _InstallStep('Autoriza únicamente esa fuente', 'Si Android lo solicita, abre Ajustes y activa “Permitir desde esta fuente” para el navegador o gestor de archivos que estás utilizando. No desactives Play Protect globalmente.', 'play_protect_03.png', Icons.settings_outlined),
    _InstallStep('Revisa el aviso de seguridad', 'Lee el mensaje que muestra Google Play Protect. Si solo indica que la aplicación no se reconoce, continúa únicamente si verificaste que el APK procede del canal oficial y confías en su origen.', 'play_protect_04.png', Icons.shield_outlined),
    _InstallStep('Finaliza y vuelve a proteger el dispositivo', 'Completa la instalación si Android ofrece una opción segura para continuar. Después puedes desactivar “Permitir desde esta fuente”. Mantén Play Protect activado.', 'play_protect_05.png', Icons.check_circle_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Instalación y Play Protect'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.granate, AppColors.granateOscuro]), borderRadius: BorderRadius.circular(22)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.phonelink_setup_rounded, color: AppColors.dorado, size: 34),
              SizedBox(height: 12),
              Text('Guía de instalación', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              SizedBox(height: 7),
              Text('Sigue los pasos de acuerdo con los avisos que aparezcan en tu teléfono. Las pantallas pueden variar según la versión de Android y la marca del dispositivo.', style: TextStyle(color: Colors.white70, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),
          ...List.generate(_steps.length, (i) => _stepCard(context, i, _steps[i])),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.red.withOpacity(.07), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.red.withOpacity(.25))),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 10),
              Expanded(child: Text('Si Play Protect indica que la aplicación está bloqueada o identifica una amenaza, no fuerces la instalación ni desactives la protección. Cancela y solicita una versión revisada por el equipo de Allin Kawsay.', style: TextStyle(fontSize: 13, height: 1.45))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(BuildContext context, int index, _InstallStep step) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.dorado.withOpacity(.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(children: [
            Container(width: 32, height: 32, alignment: Alignment.center, decoration: const BoxDecoration(color: AppColors.granate, shape: BoxShape.circle), child: Text('${index + 1}', style: const TextStyle(color: AppColors.dorado, fontWeight: FontWeight.w800))),
            const SizedBox(width: 11),
            Expanded(child: Text(step.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800))),
          ]),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(step.description, style: TextStyle(color: fg.withOpacity(.72), height: 1.45, fontSize: 13))),
        const SizedBox(height: 13),
        ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
          child: Image.asset(
            'Main Assets/Tutorial/${step.image}',
            width: double.infinity,
            height: 190,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Container(
              width: double.infinity,
              height: 150,
              color: AppColors.granate.withOpacity(.06),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(step.icon, color: AppColors.granate, size: 38),
                const SizedBox(height: 8),
                Text('Imagen del paso ${index + 1}', style: TextStyle(color: fg.withOpacity(.55), fontSize: 12)),
                const SizedBox(height: 3),
                Text(step.image, style: TextStyle(color: fg.withOpacity(.38), fontSize: 10)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _InstallStep {
  final String title;
  final String description;
  final String image;
  final IconData icon;
  const _InstallStep(this.title, this.description, this.image, this.icon);
}
