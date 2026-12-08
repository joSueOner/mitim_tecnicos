import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HelpCenterCard extends StatelessWidget {
  const HelpCenterCard({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.helpCard,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.fromLTRB(18, 22, 18, 22),
        child: Column(
          children: [
            _HelpButton(
              label: 'Preguntas',
              background: AppColors.primary,
              foreground: AppColors.white,
            ),
            SizedBox(height: 14),
            _HelpButton(
              label: 'Tutorial',
              background: AppColors.white,
              foreground: AppColors.primary,
              elevation: 1,
            ),
            SizedBox(height: 14),
            _HelpButton(
              label: 'Soporte',
              background: AppColors.supportButton,
              foreground: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({
    required this.label,
    required this.background,
    required this.foreground,
    this.elevation = 0,
  });

  final String label;
  final Color background;
  final Color foreground;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          elevation: elevation,
          shadowColor: Colors.black26,
          backgroundColor: background,
          foregroundColor: foreground,
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.helpButton,
        ),
        child: Text(label),
      ),
    );
  }
}
