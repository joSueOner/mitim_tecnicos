import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import 'placeholder_menu_page.dart';

/// Menú lateral mock, misma disposición que Proveedores V2.
class TechnicianSidebar extends StatelessWidget {
  const TechnicianSidebar({
    super.key,
    required this.fullName,
    this.appVersion = '3.0.0',
  });

  final String fullName;
  final String appVersion;

  static const Color _textColor = Color(0xFF393939);
  static const double _iconSize = 18;

  static const TextStyle _optionStyle = TextStyle(
    color: _textColor,
    fontSize: 15,
    fontFamily: 'DMSans',
    fontWeight: FontWeight.w500,
  );

  void _openPlaceholder(BuildContext context, String title) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlaceholderMenuPage(title: title),
      ),
    );
  }

  Future<void> _openSupport() async {
    final uri = Uri.parse('https://wa.me/50768840000');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        const textStyle = TextStyle(
          color: _textColor,
          fontSize: 16,
          fontFamily: 'DMSans',
          fontWeight: FontWeight.w500,
        );
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('¿Estás seguro que', style: textStyle),
              const Text('deseas cerrar sesión?', style: textStyle),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Navigator.of(dialogContext).pop(),
                    child: const Text(
                      'Sí, cerrar sesión',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFCB2D2D),
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    height: 30,
                    width: 90,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('No', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          title: const Text(
            'Eliminar cuenta',
            style: TextStyle(
              fontFamily: 'DMSans',
              fontWeight: FontWeight.w700,
              color: _textColor,
            ),
          ),
          content: const Text(
            'Esta acción estará disponible cuando se migre el flujo de cuenta.',
            style: TextStyle(
              fontFamily: 'DMSans',
              fontWeight: FontWeight.w400,
              color: _textColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF7F7F7),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 32, right: 16, bottom: 8),
          child: ListView(
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/images/sidebar/user.png',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: const TextStyle(
                            color: _textColor,
                            fontSize: 17,
                            fontFamily: 'DMSans',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () =>
                              _openPlaceholder(context, 'Editar perfil personal'),
                          child: const Text(
                            'Editar perfil personal',
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 10,
                              decoration: TextDecoration.underline,
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              const SizedBox(height: 12),
              _SidebarItem(
                asset: 'assets/images/sidebar/briefcase.png',
                label: 'Perfil de negocio',
                onTap: () => _openPlaceholder(context, 'Perfil de negocio'),
              ),
              _SidebarItem(
                asset: 'assets/images/sidebar/location.png',
                label: 'Zona de trabajo',
                onTap: () => _openPlaceholder(context, 'Zona de trabajo'),
              ),
              _SidebarItem(
                asset: 'assets/images/sidebar/bank.png',
                label: 'Datos bancarios',
                onTap: () => _openPlaceholder(context, 'Datos bancarios'),
              ),
              _SidebarItem(
                asset: 'assets/images/sidebar/ingreso.png',
                label: 'Habilidades',
                onTap: () => _openPlaceholder(context, 'Habilidades'),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              const SizedBox(height: 12),
              _SidebarItem(
                asset: 'assets/images/sidebar/headphone.png',
                label: 'Soporte',
                onTap: () async {
                  Navigator.of(context).pop();
                  await _openSupport();
                },
              ),
              _SidebarItem(
                asset: 'assets/images/sidebar/gdpr.png',
                label: 'Información legal',
                onTap: () => _openPlaceholder(context, 'Información legal'),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFE0E0E0)),
              const SizedBox(height: 12),
              _SidebarItem(
                asset: 'assets/images/sidebar/logout.png',
                label: 'Cerrar sesión',
                onTap: () => _confirmLogout(context),
              ),
              _SidebarItem(
                asset: 'assets/images/sidebar/close.png',
                label: 'Eliminar cuenta',
                onTap: () => _confirmDeleteAccount(context),
              ),
              const SizedBox(height: 48),
              Center(
                child: Text(
                  'Versión $appVersion',
                  style: _optionStyle.copyWith(
                    color: const Color(0xFF9E9E9E),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Image.asset(
              asset,
              height: TechnicianSidebar._iconSize,
              width: TechnicianSidebar._iconSize,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TechnicianSidebar._optionStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
