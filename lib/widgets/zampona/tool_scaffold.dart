// lib/widgets/zampona/tool_scaffold.dart
import 'package:flutter/material.dart';
import '../../design/design.dart';
import '../../theme/colors.dart';

class ToolScaffold extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final VoidCallback onCerrar;
  final Widget body;
  final Widget? bottomBar;
  final List<Widget>? actions;
  final Color backgroundColor;

  const ToolScaffold({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.onCerrar,
    required this.body,
    this.bottomBar,
    this.actions,
    this.backgroundColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.sm, Sp.sm, Sp.sm, Sp.xs),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.dorado),
                    onPressed: onCerrar,
                  ),
                  const SizedBox(width: Sp.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo, style: AppType.subtitle.copyWith(color: AppColors.dorado)),
                        Text(subtitulo, style: AppType.captionXs.copyWith(color: AppColors.dorado.withOpacity(0.5))),
                      ],
                    ),
                  ),
                  if (actions != null) ...actions!,
                ],
              ),
            ),
            Expanded(child: body),
            if (bottomBar != null)
              Container(
                padding: const EdgeInsets.all(Sp.md),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  border: Border(top: BorderSide(color: AppColors.dorado.withOpacity(0.15))),
                ),
                child: bottomBar!,
              ),
          ],
        ),
      ),
    );
  }
}