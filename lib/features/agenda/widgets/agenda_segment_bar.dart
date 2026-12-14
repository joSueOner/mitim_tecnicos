import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

enum AgendaSegment { generales, recurrentes, crearNuevo }

class AgendaSegmentBar extends StatelessWidget {
  const AgendaSegmentBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AgendaSegment selected;
  final ValueChanged<AgendaSegment> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _Segment(
            label: 'Generales',
            selected: selected == AgendaSegment.generales,
            onTap: () => onSelected(AgendaSegment.generales),
          ),
          _Segment(
            label: 'Recurrentes',
            selected: selected == AgendaSegment.recurrentes,
            onTap: () => onSelected(AgendaSegment.recurrentes),
          ),
          _Segment(
            label: '+ Crear nuevo',
            selected: selected == AgendaSegment.crearNuevo,
            onTap: () => onSelected(AgendaSegment.crearNuevo),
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
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
