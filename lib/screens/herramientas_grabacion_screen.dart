// lib/screens/herramientas_grabacion_screen.dart
import 'package:flutter/material.dart';
import '../design/design.dart';
import '../models/numerofonia.dart';
import '../theme/colors.dart';
import 'grabar_partitura_screen.dart';

class HerramientasGrabacionScreen extends StatefulWidget {
  final List<EstrofaNumerofonia> estrofas;
  const HerramientasGrabacionScreen({super.key, required this.estrofas});

  @override
  State<HerramientasGrabacionScreen> createState() => _HerramientasGrabacionScreenState();
}

class _HerramientasGrabacionScreenState extends State<HerramientasGrabacionScreen> {
  late List<EstrofaNumerofonia> _estrofas;

  @override
  void initState() {
    super.initState();
    _estrofas = widget.estrofas.map((e) => e.copy()).toList();
  }

  Future<void> _grabarPartitura(int index) async {
    final res = await Navigator.push<EstrofaNumerofonia>(
      context,
      MaterialPageRoute(builder: (_) => GrabarPartituraScreen(estrofaInicial: _estrofas[index].copy())),
    );
    if (res != null && mounted) {
      setState(() => _estrofas[index] = res);
    }
  }

@override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Digitar numerofonía con zampoña',
      subtitle: 'Graba la partitura de cada estrofa',
      actions: [
        IconButton(
          icon: const Icon(Icons.check, color: AppColors.dorado),
          onPressed: () => Navigator.pop(context, _estrofas),
          tooltip: 'Guardar cambios',
        ),
      ],
      body: ListView.builder(
        padding: const EdgeInsets.all(Sp.lg),
        itemCount: _estrofas.length,
        itemBuilder: (context, i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: Sp.md),
            child: AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(Sp.sm),
                        decoration: BoxDecoration(color: AppColors.granate.withOpacity(0.1), borderRadius: Rad.rMd),
                        child: Text('E${i + 1}', style: AppType.subtitle.copyWith(color: AppColors.granate)),
                      ),
                      const SizedBox(width: Sp.md),
                      Expanded(
                        child: Text(
                          'Estrofa ${i + 1}',
                          style: AppType.subtitle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.md),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'DIGITAR PARTITURA',
                      icon: Icons.piano,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => _grabarPartitura(i),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}