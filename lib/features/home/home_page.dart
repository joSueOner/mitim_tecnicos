import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import 'widgets/help_center_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      children: const [
        Text('Centro de Ayuda', style: AppTextStyles.sectionTitle),
        SizedBox(height: 18),
        HelpCenterCard(),
      ],
    );
  }
}
