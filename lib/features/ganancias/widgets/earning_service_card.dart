import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/earnings_services.dart';

class EarningServiceCard extends StatelessWidget {
  const EarningServiceCard({super.key, required this.service});

  final EarningService service;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                service.imagePath,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.category,
                    style: AppTextStyles.place.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    service.serviceType,
                    style: AppTextStyles.meta.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cliente: ${service.clientName}',
                    style: AppTextStyles.place.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Monto completo de servicio: '
                    '\$${service.serviceAmount.toStringAsFixed(0)}',
                    style: AppTextStyles.meta.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '+ \$${service.earningAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontFamily: 'DMSans',
                color: AppColors.badgeGreen,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
