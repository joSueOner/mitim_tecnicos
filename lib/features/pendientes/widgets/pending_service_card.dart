import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/pending_services.dart';

class PendingServiceCard extends StatelessWidget {
  const PendingServiceCard({super.key, required this.service});

  final PendingService service;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _ClientAvatar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service.clientLabel, style: AppTextStyles.clientCaption),
                      const SizedBox(height: 2),
                      Text(service.clientName, style: AppTextStyles.clientName),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _MetaRow(icon: Icons.calendar_today_outlined, label: service.dateLabel),
            const SizedBox(height: 8),
            _MetaRow(icon: Icons.access_time, label: service.timeLabel),
            const SizedBox(height: 16),
            const Text('Sitio del servicio', style: AppTextStyles.cardLabel),
            const SizedBox(height: 8),
            _PlaceField(place: service.place),
            const SizedBox(height: 16),
            Text(service.serviceName, style: AppTextStyles.cardLabel),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(child: _OutlineAction(label: 'Ver detalles')),
                SizedBox(width: 12),
                Expanded(child: _FilledAction(label: 'Postularme')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientAvatar extends StatelessWidget {
  const _ClientAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.clientAvatarBackground,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.supportButton, width: 2),
      ),
      child: const Icon(Icons.person, color: AppColors.primary, size: 32),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: AppTextStyles.meta)),
      ],
    );
  }
}

class _PlaceField extends StatelessWidget {
  const _PlaceField({required this.place});

  final String place;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: AppColors.badgeRed, size: 22),
            const SizedBox(width: 8),
            Expanded(child: Text(place, style: AppTextStyles.place)),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textDark,
          side: const BorderSide(color: Color(0xFFE4E4E4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: AppTextStyles.action,
        ),
        child: Text(label),
      ),
    );
  }
}

class _FilledAction extends StatelessWidget {
  const _FilledAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: AppTextStyles.action,
        ),
        child: Text(label),
      ),
    );
  }
}
