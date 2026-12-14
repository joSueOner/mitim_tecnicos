import 'package:flutter/material.dart';

import 'mock/pending_services.dart';
import 'widgets/pending_service_card.dart';

/// Contenido del ROUTER para Pendientes. El scroll lo aporta el shell.
class PendientesPage extends StatelessWidget {
  const PendientesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < pendingServices.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          PendingServiceCard(service: pendingServices[i]),
        ],
      ],
    );
  }
}
