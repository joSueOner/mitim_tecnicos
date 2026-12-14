import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'count_badge.dart';

class TechnicianHeader extends StatelessWidget {
  const TechnicianHeader({
    super.key,
    required this.name,
    required this.online,
    required this.notificationCount,
    required this.onOnlineChanged,
    this.onMenuPressed,
  });

  final String name;
  final bool online;
  final int notificationCount;
  final ValueChanged<bool> onOnlineChanged;
  final VoidCallback? onMenuPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 25, 40, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text('Hola $name', style: AppTextStyles.greeting),
                    Row(
                      children: [
                        const _TechnicianAvatar(),
                        const Spacer(),
                        IconButton(
                          onPressed: onMenuPressed,
                          tooltip: 'Menú',
                          visualDensity: VisualDensity.compact,
                          icon: Image.asset(
                            'assets/images/icons/menu.png',
                            width: 24,
                            height: 24,
                            color: AppColors.white,
                          ),
                        ),
                        _BellButton(count: notificationCount),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              _OnlineToggle(online: online, onChanged: onOnlineChanged),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechnicianAvatar extends StatelessWidget {
  const _TechnicianAvatar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 2),
              image: const DecorationImage(
                image: AssetImage('assets/examples/image.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1.6),
              ),
              child: const Icon(Icons.add, color: AppColors.white, size: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {},
      tooltip: 'Notificaciones',
      visualDensity: VisualDensity.compact,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Image.asset(
            'assets/images/icons/bell.png',
            width: 24,
            height: 24,
            color: AppColors.white,
          ),
          Positioned(
            right: -8,
            top: -6,
            child: CountBadge(count: count, color: AppColors.badgeRed),
          ),
        ],
      ),
    );
  }
}

class _OnlineToggle extends StatelessWidget {
  const _OnlineToggle({required this.online, required this.onChanged});

  final bool online;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!online),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 36,
            height: 17,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: online ? AppColors.white : const Color(0xFFE8E8E8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: online ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: online ? AppColors.primary : const Color(0xFFBDBDBD),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            online ? 'En línea' : 'Desconectado',
            style: AppTextStyles.onlineLabel.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
