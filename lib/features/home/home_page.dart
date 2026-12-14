import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import 'widgets/help_center_card.dart';

/// Bloque fijo del inicio. El scroll lo aporta el shell.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Centro de Ayuda', style: AppTextStyles.sectionTitle),
        SizedBox(height: 18),
        HelpCenterCard(),
      ],
    );
  }
}
