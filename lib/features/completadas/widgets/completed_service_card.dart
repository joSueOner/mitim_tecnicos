import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../mock/completed_services.dart';

class CompletedServiceCard extends StatefulWidget {
  const CompletedServiceCard({super.key, required this.service});

  final CompletedService service;

  @override
  State<CompletedServiceCard> createState() => _CompletedServiceCardState();
}

class _CompletedServiceCardState extends State<CompletedServiceCard> {
  bool _expanded = false;

  void _toggleDetails() {
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            service.priceLabel,
                            style: AppTextStyles.clientName.copyWith(
                              fontSize: 22,
                            ),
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Sitio del servicio',
                          style: AppTextStyles.cardLabel,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.completedCard,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(18),
                            bottomRight: Radius.circular(18),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          service.statusLabel,
                          style: AppTextStyles.badge.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PlaceField(place: service.place),
                  const SizedBox(height: 16),
                  Text(service.serviceName, style: AppTextStyles.cardLabel),
                  if (_expanded) ...[
                    const SizedBox(height: 16),
                    _DetailGallery(imagePaths: service.imagePaths),
                    const SizedBox(height: 14),
                    _DetailField(label: 'Comentarios:', value: service.comments),
                    const SizedBox(height: 12),
                    _DetailField(label: 'Proveedor:', value: service.provider),
                  ],
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Material(
                color: AppColors.completedCard,
                child: InkWell(
                  onTap: _toggleDetails,
                  child: Center(
                    child: Text(
                      _expanded ? 'Ocultar detalles' : 'Ver detalles',
                      style: AppTextStyles.action.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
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

class _DetailGallery extends StatelessWidget {
  const _DetailGallery({required this.imagePaths});

  final List<String> imagePaths;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < imagePaths.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(imagePaths[i], fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.meta.copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.helpCard,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value,
            style: AppTextStyles.place.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}
