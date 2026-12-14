import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/earnings_services.dart';

class EarningsServiceCard extends StatelessWidget {
  const EarningsServiceCard({super.key, required this.service});

  final EarningsService service;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                service.imagePath,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: AppTextStyles.place.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(service.subtitle, style: AppTextStyles.meta),
                  const SizedBox(height: 4),
                  Text(
                    'Cliente: ${service.clientName}',
                    style: AppTextStyles.meta,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Monto completo de servicio: ${service.fullAmountLabel}',
                    style: AppTextStyles.clientCaption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              service.earningLabel,
              style: AppTextStyles.place.copyWith(
                color: AppColors.badgeGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
