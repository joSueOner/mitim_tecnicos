import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../core/theme/app_colors.dart';
import '../services/auth_controller.dart';
import 'verify_otp_page.dart';

class AddPhonePage extends StatefulWidget {
  const AddPhonePage({
    super.key,
    this.fromProfile = false,
  });

  /// Flujo desde perfil personal (V2 `numberPhone: true`).
  final bool fromProfile;

  @override
  State<AddPhonePage> createState() => _AddPhonePageState();
}

class _AddPhonePageState extends State<AddPhonePage> {
  static const int _maxLength = 10;
  static const String _countryCode = '+507';

  final AuthController _auth = AuthController();
  final TextEditingController _controller = TextEditingController();
  final _mask = MaskTextInputFormatter(
    mask: '####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  bool _loading = false;
  String _input = '';

  bool get _isValid => _input.length >= _maxLength;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _normalizedPhone {
    final digits = _input.replaceAll(RegExp(r'[\s-]'), '');
    return '$_countryCode$digits';
  }

  Future<void> _verify() async {
    if (!_isValid || _loading) return;
    setState(() => _loading = true);
    final phone = _normalizedPhone;
    final outcome = await _auth.sendPhoneOtp(phone);
    if (!mounted) return;
    setState(() => _loading = false);

    if (outcome != AuthOutcome.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se recibió el código OTP. Inténtalo de nuevo.'),
        ),
      );
      return;
    }

    final verified = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => VerifyOtpPage(
          phoneNumber: phone,
          fromProfile: widget.fromProfile,
        ),
      ),
    );
    if (!mounted) return;
    if (widget.fromProfile && verified == true) {
      Navigator.of(context).pop(phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Número de celular',
          style: TextStyle(
            fontFamily: 'DMSans',
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ingresa tu número de Panamá para enviarte un código de verificación.',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 15,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.fieldBorder),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      _countryCode,
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [_mask],
                      onChanged: (value) {
                        setState(() => _input = value);
                      },
                      decoration: InputDecoration(
                        hintText: '6000-0000',
                        hintStyle: const TextStyle(color: AppColors.textMuted),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.fieldBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.fieldBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                      ),
                      style: const TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _isValid && !_loading ? _verify : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.segmentTrack,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Text(
                          'Verificar número',
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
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
