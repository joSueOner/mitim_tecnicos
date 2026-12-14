import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/agenda_services.dart';

class AgendaServiceCard extends StatelessWidget {
  const AgendaServiceCard({super.key, required this.service});

  final AgendaService service;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ServiceThumb(imagePath: service.imagePath),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: AppTextStyles.place.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF3A4A3A),
                    ),
                  ),
                  Text(service.subtitle, style: AppTextStyles.meta),
                  const SizedBox(height: 8),
                  Text(service.clientLabel, style: AppTextStyles.clientCaption),
                  Text(
                    service.clientName,
                    style: AppTextStyles.place.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoChip(
                  icon: Icons.attach_money,
                  iconColor: AppColors.badgeGreen,
                  label: service.priceLabel,
                ),
                const SizedBox(height: 8),
                _InfoChip(
                  icon: Icons.access_time,
                  iconColor: AppColors.primary,
                  label: service.timeLabel,
                ),
                const SizedBox(height: 8),
                _InfoChip(
                  icon: Icons.location_on,
                  iconColor: AppColors.badgeRed,
                  label: service.place,
                  maxWidth: 110,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceThumb extends StatelessWidget {
  const _ServiceThumb({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
                color: AppColors.clientAvatarBackground,
              ),
              child: const Icon(
                Icons.person,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.maxWidth,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth ?? 90),
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.meta.copyWith(
              color: AppColors.textDark,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
