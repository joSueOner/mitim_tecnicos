import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/session_storage.dart';
import '../../core/theme/app_colors.dart';
import '../auth/data/auth_api.dart';
import '../auth/services/auth_session.dart';
import '../auth/services/logout_hooks.dart';
import '../bank/presentation/bank_account_page.dart';
import '../business/data/business_api.dart';
import '../business/presentation/business_profile_page.dart';
import '../legal/presentation/legal_info_page.dart';
import '../personal/data/personal_api.dart';
import '../personal/presentation/personal_profile_page.dart';
import '../skills/presentation/skills_page.dart';
import '../workplace/presentation/work_zone_page.dart';

/// Menú lateral, misma disposición y gates que Proveedores V2.
class TechnicianSidebar extends StatefulWidget {
  const TechnicianSidebar({
    super.key,
    required this.fullName,
    this.appVersion = '3.0.0',
  });

  final String fullName;
  final String appVersion;

  @override
  State<TechnicianSidebar> createState() => _TechnicianSidebarState();
}

class _TechnicianSidebarState extends State<TechnicianSidebar> {
  static const Color _textColor = Color(0xFF393939);
  static const double _iconSize = 18;

  static const TextStyle _optionStyle = TextStyle(
    color: _textColor,
    fontSize: 15,
    fontFamily: 'DMSans',
    fontWeight: FontWeight.w500,
  );

  final SessionStorage _session = SessionStorage.instance;

  bool _hasBusinessId = false;
  bool _allowBankData = false;

  @override
  void initState() {
    super.initState();
    _hasBusinessId = _session.idBusiness > 0;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      _resolveBusiness(),
      _resolveBankAccess(),
    ]);
  }

  Future<void> _resolveBusiness() async {
    if (_session.idBusiness > 0) {
      if (mounted) setState(() => _hasBusinessId = true);
      return;
    }
    final token = _session.token;
    if (token.isEmpty) return;
    final profile = await BusinessApi().getProfile(token);
    if (!mounted) return;
    if (profile != null && profile.idNegocio > 0) {
      await _session.setIdBusiness(profile.idNegocio);
      setState(() => _hasBusinessId = true);
    }
  }

  Future<void> _resolveBankAccess() async {
    final id = _session.idUser;
    if (id <= 0) return;
    final profile = await PersonalApi().getProfile(id);
    if (!mounted || profile == null) return;
    setState(() => _allowBankData = profile.estado);
    if (profile.imagePerfil.isNotEmpty) {
      await AuthSession.instance.refreshProfilePreview(
        imageUrl: profile.imagePerfil,
        name: profile.nombreUsuario,
      );
    }
  }

  Future<void> _openSupport() async {
    final uri = Uri.parse('https://wa.me/50768840000');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _bankTap(BuildContext context) {
    if (!_allowBankData) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Recuerde que necesita agendar una cita con MITIM antes de utilizar la sección de cuentas bancarias.',
          ),
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BankAccountPage(),
      ),
    );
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
                    onTap: () async {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).pop();
                      final session = AuthSession.instance;
                      final jwt = session.token;
                      final id = session.idUser;
                      try {
                        if (jwt.isNotEmpty && id > 0) {
                          await AuthApi().logout(jwt: jwt, idUser: id);
                        }
                      } catch (_) {}
                      try {
                        await logoutExtraHook?.call();
                      } catch (_) {}
                      await session.clear();
                    },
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
    final motiveController = TextEditingController();
    var canDelete = false;
    var deleting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (_, setLocal) {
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
                  fontSize: 16,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lamentamos que hayas decidido darte de baja.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '¿Por qué motivo deseas eliminar tu cuenta?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: motiveController,
                    maxLength: 300,
                    minLines: 4,
                    maxLines: 6,
                    onChanged: (value) {
                      setLocal(() => canDelete = value.trim().isNotEmpty);
                    },
                    decoration: InputDecoration(
                      hintText: 'Escriba su motivo',
                      filled: true,
                      fillColor: const Color(0xFFF7F7F7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(fontFamily: 'DMSans', fontSize: 13),
                  ),
                ],
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                Column(
                  children: [
                    SizedBox(
                      width: 200,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: !canDelete || deleting
                            ? null
                            : () async {
                                setLocal(() => deleting = true);
                                final session = AuthSession.instance;
                                final ok = await AuthApi().deleteAccount(
                                  jwt: session.token,
                                  motivo: motiveController.text.trim(),
                                );
                                if (!context.mounted) return;
                                if (!ok) {
                                  setLocal(() => deleting = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: Colors.red,
                                      content: Text(
                                        'No se pudo eliminar la cuenta. Inténtalo de nuevo.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                Navigator.of(dialogContext).pop();
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                                try {
                                  await logoutExtraHook?.call();
                                } catch (_) {}
                                await session.clear();
                              },
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFFCB2D2D),
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: const Color(0xFFCB2D2D)
                              .withValues(alpha: 0.4),
                          shape: const StadiumBorder(),
                        ),
                        child: deleting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Text(
                                'Eliminar',
                                style: TextStyle(
                                  fontFamily: 'DMSans',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed: deleting
                          ? null
                          : () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        'No deseo eliminar la cuenta',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'DMSans',
                          color: Color(0xFFCB2D2D),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );

    motiveController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF7F7F7),
      child: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.only(top: 20, left: 32, right: 16, bottom: 8),
          child: ListView(
            children: [
              Row(
                children: [
                  const ClipOval(
                    child: _SidebarAvatar(size: 56),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.fullName,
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
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PersonalProfilePage(),
                              ),
                            );
                          },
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
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const BusinessProfilePage(fromProfile: true),
                    ),
                  );
                },
              ),
              if (_hasBusinessId) ...[
                _SidebarItem(
                  asset: 'assets/images/sidebar/location.png',
                  label: 'Zona de trabajo',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const WorkZonePage(fromProfile: true),
                      ),
                    );
                  },
                ),
                _SidebarItem(
                  asset: 'assets/images/sidebar/bank.png',
                  label: 'Datos bancarios',
                  onTap: () => _bankTap(context),
                ),
                _SidebarItem(
                  asset: 'assets/images/sidebar/ingreso.png',
                  label: 'Habilidades',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SkillsPage(),
                      ),
                    );
                  },
                ),
              ],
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
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LegalInfoPage(),
                    ),
                  );
                },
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
                  'Versión ${widget.appVersion}',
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

class _SidebarAvatar extends StatelessWidget {
  const _SidebarAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final url = AuthSession.instance.imageUrl;
    if (url.isNotEmpty) {
      return Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/sidebar/user.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return Image.asset(
      'assets/images/sidebar/user.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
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
              height: _TechnicianSidebarState._iconSize,
              width: _TechnicianSidebarState._iconSize,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: _TechnicianSidebarState._optionStyle,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
