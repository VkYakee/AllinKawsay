import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/usuario_service.dart';
import '../theme/colors.dart';

/// Escucha el ascenso guardado en el perfil y presenta el reconocimiento
/// una sola vez en el dispositivo del usuario.
class AvisoAscensoRol extends StatefulWidget {
  final Widget child;
  const AvisoAscensoRol({super.key, required this.child});

  @override
  State<AvisoAscensoRol> createState() => _AvisoAscensoRolState();
}

class _AvisoAscensoRolState extends State<AvisoAscensoRol> {
  StreamSubscription? _sub;
  bool _mostrando = false;
  String? _ultimoId;

  @override
  void initState() {
    super.initState();
    _sub = UsuarioService().miUsuario().listen((usuario) {
      if (usuario == null || _mostrando) return;
      _leerAviso(usuario.uid);
    });
  }

  Future<void> _leerAviso(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('usuarios').doc(uid).get();
    if (!mounted || !doc.exists || _mostrando) return;
    final aviso = doc.data()?['avisoCambioRol'];
    if (aviso is! Map || aviso['visto'] == true) return;
    final id = (aviso['id'] ?? '').toString();
    if (id.isEmpty || id == _ultimoId) return;
    _ultimoId = id;
    _mostrando = true;
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Ascenso de rol',
      barrierColor: Colors.black.withOpacity(0.78),
      transitionDuration: const Duration(milliseconds: 520),
      pageBuilder: (context, animation, secondaryAnimation) => _DialogoAscenso(
        rolAnterior: (aviso['rolAnterior'] ?? 'publico').toString(),
        rolNuevo: (aviso['rolNuevo'] ?? 'miembro').toString(),
        onClose: () async {
          await UsuarioService().marcarAvisoRolVisto(id);
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(opacity: animation, child: ScaleTransition(scale: curved, child: child));
      },
    );
    _mostrando = false;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _DialogoAscenso extends StatefulWidget {
  final String rolAnterior;
  final String rolNuevo;
  final Future<void> Function() onClose;
  const _DialogoAscenso({required this.rolAnterior, required this.rolNuevo, required this.onClose});

  @override
  State<_DialogoAscenso> createState() => _DialogoAscensoState();
}

class _DialogoAscensoState extends State<_DialogoAscenso> with SingleTickerProviderStateMixin {
  late final AnimationController _brillo;
  bool _verTutorial = false;

  static const _pasos = [
    ('01', 'Prepara la información', 'Antes de crear una canción, reúne el título, autor o compositor, ritmo, lugar de procedencia y agrupación que la interpreta. Si no conoces algún dato, no inventes: déjalo sin completar.'),
    ('02', 'Crea una canción', 'Entra al Cancionero y pulsa el botón + para abrir Nueva Canción. Escribe un título claro y completa los datos básicos. Selecciona el tipo y la categoría que correspondan.'),
    ('03', 'Construye la numerofonía', 'En la sección Numerofonía agrega las estrofas y registra las notas siguiendo el sistema de numerofonía usado por tu agrupación. Revisa el orden, las repeticiones y que cada fila corresponda a la frase musical correcta.'),
    ('04', 'Añade la letra', 'En Letras escribe el texto por estrofas, respetando palabras, repeticiones y signos. Separa cada estrofa para que la lectura y el canto sean más cómodos. Si la canción no tiene letra, no agregues texto de relleno.'),
    ('05', 'Adjunta imagen y audio', 'En Multimedia puedes añadir una imagen legible de referencia y el audio de la interpretación. Selecciona un archivo de audio desde tu dispositivo y espera a que termine la carga. Reproduce la vista previa para comprobar que sea el archivo correcto y que se escuche completo.'),
    ('06', 'Revisa y guarda', 'Comprueba título, autor, lugar, agrupación, numerofonía, letra y multimedia. Corrige errores antes de pulsar GUARDAR CANCIÓN. No cierres la pantalla mientras se está guardando.'),
    ('07', 'Buenas prácticas', 'Publica material relacionado con el Sikuri y respeta la autoría. Usa grabaciones que tengas permiso de compartir, identifica correctamente a la agrupación intérprete y evita duplicar canciones ya registradas. Si solo tienes una propuesta o material incompleto, consulta el canal de colaboración disponible en la aplicación.'),
  ];

  @override
  void initState() {
    super.initState();
    _brillo = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _brillo.dispose();
    super.dispose();
  }

  String _nombre(String rol) {
    switch (rol) {
      case 'miembro': return 'MIEMBRO OFICIAL';
      case 'admin': return 'ADMINISTRADOR';
      case 'dev': return 'DESARROLLADOR';
      default: return 'PÚBLICO';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.rolNuevo == 'dev' ? Colors.cyanAccent : AppColors.dorado;
    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.all(18),
            constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
            decoration: BoxDecoration(
              color: const Color(0xFF171217),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color.withOpacity(0.7), width: 1.4),
              boxShadow: [BoxShadow(color: color.withOpacity(0.22), blurRadius: 35, spreadRadius: 3)],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AnimatedBuilder(
                  animation: _brillo,
                  builder: (_, child) => Transform.scale(scale: 1 + _brillo.value * 0.055, child: child),
                  child: Container(
                    width: 94, height: 94,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.13), border: Border.all(color: color, width: 2)),
                    child: Icon(Icons.workspace_premium_rounded, size: 54, color: color),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('¡HAS SUBIDO DE RANGO!', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                const SizedBox(height: 8),
                const Text('Tu participación en ALLIN KAWSAY tiene un nuevo nivel.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.4)),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: _rango(_nombre(widget.rolAnterior), Colors.white54)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.arrow_forward_rounded, color: Colors.white70)),
                  Expanded(child: _rango(_nombre(widget.rolNuevo), color)),
                ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.055), borderRadius: BorderRadius.circular(18)),
                  child: const Column(children: [
                    Text('¿QUÉ CAMBIA AHORA?', style: TextStyle(color: AppColors.dorado, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    SizedBox(height: 8),
                    Text('Tu nuevo rol habilita herramientas y responsabilidades adicionales dentro de la aplicación. Algunas opciones aparecerán automáticamente según los permisos asignados a tu cuenta.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.45)),
                  ]),
                ),
                const SizedBox(height: 18),
                Align(alignment: Alignment.centerLeft, child: Text('GUÍA PARA APORTAR CANCIONES', style: TextStyle(color: color, fontWeight: FontWeight.bold, letterSpacing: .7))),
                const SizedBox(height: 6),
                Text(_verTutorial ? 'Sigue estos pasos para registrar canciones completas y útiles para toda la comunidad.' : 'Aprende a registrar una canción con numerofonía, letra, imagen y audio.', style: const TextStyle(color: Colors.white70)),
                TextButton.icon(
                  onPressed: () => setState(() => _verTutorial = !_verTutorial),
                  icon: Icon(_verTutorial ? Icons.keyboard_arrow_up : Icons.menu_book_rounded, color: color),
                  label: Text(_verTutorial ? 'OCULTAR TUTORIAL' : 'ABRIR TUTORIAL COMPLETO', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ),
                if (_verTutorial) ..._pasos.map((p) => Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.045), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.18))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.$1, style: TextStyle(color: color, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.$2, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(p.$3, style: const TextStyle(color: Colors.white70, height: 1.4)),
                    ])),
                  ]),
                )),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: color, foregroundColor: const Color(0xFF211719), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  onPressed: widget.onClose,
                  child: const Text('ENTENDIDO, CONTINUAR', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .5)),
                )),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rango(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    decoration: BoxDecoration(color: color.withOpacity(.10), borderRadius: BorderRadius.circular(13), border: Border.all(color: color.withOpacity(.45))),
    child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
  );
}
