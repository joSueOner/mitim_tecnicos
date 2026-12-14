import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/in_progress_services.dart';

class InProgressServiceCard extends StatelessWidget {
  const InProgressServiceCard({super.key, required this.service});

  final InProgressService service;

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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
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
                            Text(
                              service.clientLabel,
                              style: AppTextStyles.clientCaption,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              service.clientName,
                              style: AppTextStyles.clientName,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _MetaRow(
                              icon: Icons.calendar_today_outlined,
                              label: service.dateLabel,
                            ),
                            const SizedBox(height: 8),
                            _MetaRow(
                              icon: Icons.access_time,
                              label: service.timeLabel,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IntrinsicWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              service.priceLabel,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.clientName.copyWith(
                                fontSize: 22,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  service.priceCaption,
                                  style: AppTextStyles.clientCaption,
                                ),
                                Text(
                                  service.currencyLabel,
                                  style: AppTextStyles.clientCaption.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Sitio del servicio',
                          style: AppTextStyles.cardLabel,
                        ),
                      ),
                      _ModifyPriceButton(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PlaceField(place: service.place),
                  const SizedBox(height: 16),
                  Text(service.serviceName, style: AppTextStyles.cardLabel),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 2,
                        shadowColor: Colors.black26,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: AppTextStyles.action,
                      ),
                      child: const Text('Confirmar'),
                    ),
                  ),
                ],
              ),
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

class _ModifyPriceButton extends StatelessWidget {
  const _ModifyPriceButton();

  static const _shape = BorderRadius.only(
    topLeft: Radius.circular(18),
    bottomRight: Radius.circular(18),
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.helpCard,
      elevation: 2,
      shadowColor: Colors.black26,
      borderRadius: _shape,
      child: InkWell(
        onTap: () {},
        borderRadius: _shape,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Modificar precio',
                style: AppTextStyles.clientCaption.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: AppColors.textDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
