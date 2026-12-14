import 'package:flutter/material.dart';

import 'mock/completed_services.dart';
import 'widgets/completed_service_card.dart';

/// Contenido del ROUTER para Completadas. El scroll lo aporta el shell.
class CompletadasPage extends StatelessWidget {
  const CompletadasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < completedServices.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          CompletedServiceCard(service: completedServices[i]),
        ],
      ],
    );
  }
}
