import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Misma disposición que la barra flotante de Clientes:
/// banda de 90 px, botones que sobresalen y el central más alto.
class TechnicianBottomBar extends StatelessWidget {
  const TechnicianBottomBar({
    super.key,
    this.agendaBadge,
    this.earningsBadge,
  });

  final int? agendaBadge;
  final int? earningsBadge;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 90,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                top: -12,
                left: 50,
                child: _FloatingItem(
                  asset: 'assets/images/navicons/calendar.png',
                  iconSize: 30,
                  label: 'Agenda',
                  badgeCount: agendaBadge ?? 0,
                  badgeColor: AppColors.badgeRed,
                ),
              ),
              Positioned(
                top: -22,
                left: 0,
                right: 0,
                child: Center(
                  child: _FloatingItem(
                    asset: 'assets/images/navicons/whatsapp.png',
                    iconSize: 34,
                    label: 'Chat',
                    isCenter: true,
                  ),
                ),
              ),
              Positioned(
                top: -12,
                right: 50,
                child: _FloatingItem(
                  asset: 'assets/images/navicons/mony.png',
                  iconSize: 28,
                  label: 'Ganancia',
                  badgeCount: earningsBadge ?? 0,
                  badgeColor: AppColors.badgeGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingItem extends StatelessWidget {
  const _FloatingItem({
    required this.asset,
    required this.iconSize,
    required this.label,
    this.isCenter = false,
    this.badgeCount = 0,
    this.badgeColor = AppColors.badgeRed,
  });

  final String asset;
  final double iconSize;
  final String label;
  final bool isCenter;
  final int badgeCount;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final size = isCenter ? 72.0 : 56.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(40),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: !isCenter ? 0.35 : 1,
                    ),
                    borderRadius: BorderRadius.circular(40),
                    border: isCenter
                        ? Border.all(color: AppColors.white, width: 4)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                      if (isCenter)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      asset,
                      width: iconSize,
                      height: iconSize,
                      color: AppColors.white,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        badgeCount > 9 ? '9+' : '$badgeCount',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyles.navLabel),
      ],
    );
  }
}
