import 'package:flutter/material.dart';

import 'mock/in_progress_services.dart';
import 'widgets/in_progress_service_card.dart';

/// Contenido del ROUTER para En curso. El scroll lo aporta el shell.
class EnCursoPage extends StatelessWidget {
  const EnCursoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < inProgressServices.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          InProgressServiceCard(service: inProgressServices[i]),
        ],
      ],
    );
  }
}
