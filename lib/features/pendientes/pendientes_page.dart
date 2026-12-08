import 'package:flutter/material.dart';

import 'mock/pending_services.dart';
import 'widgets/pending_service_card.dart';

class PendientesPage extends StatelessWidget {
  const PendientesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      itemCount: pendingServices.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return PendingServiceCard(service: pendingServices[index]);
      },
    );
  }
}
