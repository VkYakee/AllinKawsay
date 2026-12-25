import 'package:flutter/material.dart';
import '../../design/design.dart';
import '../../theme/colors.dart';

class LoginHero extends StatelessWidget {
  const LoginHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.dorado.withOpacity(0.8), width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.dorado.withOpacity(0.25),
                blurRadius: 28,
                spreadRadius: 4,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'docs/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.granate,
                child: const Icon(Icons.music_note, color: AppColors.dorado, size: 46),
              ),
            ),
          ),
        ),
        const SizedBox(height: Sp.xl),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'ALLIN KAWSAY',
              maxLines: 1,
              style: AppType.h1.copyWith(
                color: AppColors.dorado,
                letterSpacing: 5,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: Sp.xs),
        Text(
          'Bienvenido a la app oficial',
          textAlign: TextAlign.center,
          style: AppType.bodySm.copyWith(
            color: AppColors.dorado.withOpacity(0.8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: Sp.xs),
        Text(
          'C.I.A.C. Allin Kawsay · Juliaca - Perú',
          textAlign: TextAlign.center,
          style: AppType.captionXs.copyWith(
            color: AppColors.dorado.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}
