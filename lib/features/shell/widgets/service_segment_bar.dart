import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

enum ServiceSegment { pendientes, enCurso, completadas }

class ServiceSegmentBar extends StatelessWidget {
  const ServiceSegmentBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ServiceSegment selected;
  final ValueChanged<ServiceSegment> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _Segment(
            label: 'Pendientes',
            selected: selected == ServiceSegment.pendientes,
            onTap: () => onSelected(ServiceSegment.pendientes),
          ),
          _Segment(
            label: 'En curso',
            selected: selected == ServiceSegment.enCurso,
            onTap: () => onSelected(ServiceSegment.enCurso),
          ),
          _Segment(
            label: 'Completadas',
            selected: selected == ServiceSegment.completadas,
            onTap: () => onSelected(ServiceSegment.completadas),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.segment.copyWith(
                color: selected ? AppColors.white : AppColors.segmentIdleText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
