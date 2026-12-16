import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/services/auth_session.dart';
import '../../personal/data/personal_api.dart';
import '../../personal/data/personal_models.dart';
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

/// Avatar del home: misma galería + `user/update` (foto_facial) que editar perfil.
class _TechnicianAvatar extends StatefulWidget {
  const _TechnicianAvatar();

  @override
  State<_TechnicianAvatar> createState() => _TechnicianAvatarState();
}

class _TechnicianAvatarState extends State<_TechnicianAvatar> {
  final ImagePicker _picker = ImagePicker();
  final PersonalApi _api = PersonalApi();
  final SessionStorage _session = SessionStorage.instance;

  File? _localFile;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    AuthSession.instance.addListener(_onSession);
  }

  @override
  void dispose() {
    AuthSession.instance.removeListener(_onSession);
    super.dispose();
  }

  void _onSession() {
    if (!mounted) return;
    setState(() => _localFile = null);
  }

  Future<void> _changePhoto() async {
    if (_uploading) return;

    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxHeight: 720,
      maxWidth: 720,
      imageQuality: 70,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final base64Image = base64Encode(bytes);

    setState(() {
      _localFile = File(file.path);
      _uploading = true;
    });

    final request = PersonalUpdateRequest(
      nombreUsuario: _session.name,
      phoneNumber: _session.phone,
      correoUsuario: _session.email,
      numeroDocumento: _session.cedula,
      fotoFacial: [base64Image],
    );

    final ok = await _api.updateProfile(request, _session.token);
    if (!mounted) return;

    if (!ok) {
      setState(() {
        _uploading = false;
        _localFile = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se pudo actualizar la foto de perfil'),
        ),
      );
      return;
    }

    final id = _session.idUser;
    String? newUrl;
    if (id > 0) {
      final profile = await _api.getProfile(id);
      newUrl = profile?.imagePerfil;
    }

    if (newUrl != null && newUrl.isNotEmpty) {
      await AuthSession.instance.refreshProfilePreview(imageUrl: newUrl);
    }

    if (!mounted) return;
    setState(() {
      _uploading = false;
      _localFile = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Foto de perfil actualizada'),
      ),
    );
  }

  Widget _avatarImage() {
    if (_localFile != null) {
      return Image.file(_localFile!, fit: BoxFit.cover);
    }
    final url = AuthSession.instance.imageUrl;
    if (url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/sidebar/user.png',
          fit: BoxFit.cover,
        ),
      );
    }
    return Image.asset(
      'assets/images/sidebar/user.png',
      fit: BoxFit.cover,
    );
  }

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
            ),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _avatarImage(),
                  if (_uploading)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _uploading ? null : _changePhoto,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.6),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.white,
                    size: 14,
                  ),
                ),
              ),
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
