import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

import '../../../core/theme/app_colors.dart';
import '../services/auth_controller.dart';
import 'add_email_page.dart';

class VerifyOtpPage extends StatefulWidget {
  const VerifyOtpPage({
    super.key,
    required this.phoneNumber,
    this.fromProfile = false,
  });

  final String phoneNumber;

  /// Flujo desde perfil: valida OTP y vuelve sin login.
  final bool fromProfile;

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  final AuthController _auth = AuthController();
  final TextEditingController _codeController = TextEditingController();

  Duration _countdown = const Duration(seconds: 300);
  Timer? _timer;
  bool _canResend = false;
  bool _codeError = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _countdown = const Duration(seconds: 300);
      _canResend = false;
      _codeError = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = _countdown.inSeconds - 1;
      if (next <= 0) {
        _timer?.cancel();
        setState(() {
          _countdown = Duration.zero;
          _canResend = true;
        });
      } else {
        setState(() => _countdown = Duration(seconds: next));
      }
    });
  }

  String get _timerLabel {
    final m = _countdown.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _countdown.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _onCompleted(String otp) async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _codeError = false;
    });

    if (widget.fromProfile) {
      final outcome =
          await _auth.verifyOtpForProfile(widget.phoneNumber, otp);
      if (!mounted) return;
      setState(() => _loading = false);
      if (outcome == AuthOutcome.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Se actualizó todo correctamente'),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        setState(() => _codeError = true);
      }
      return;
    }

    final outcome = await _auth.verifyOtpAndLogin(widget.phoneNumber, otp);
    if (!mounted) return;
    setState(() => _loading = false);

    switch (outcome) {
      case AuthOutcome.success:
        _auth.goToShell(context);
      case AuthOutcome.needsRegistration:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AddEmailPage(phoneNumber: widget.phoneNumber),
          ),
        );
      case AuthOutcome.failure:
      case AuthOutcome.cancelled:
        setState(() => _codeError = true);
    }
  }

  Future<void> _resend() async {
    if (!_canResend || _loading) return;
    setState(() => _loading = true);
    final outcome = await _auth.sendPhoneOtp(widget.phoneNumber);
    if (!mounted) return;
    setState(() => _loading = false);
    if (outcome == AuthOutcome.success) {
      _codeController.clear();
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Código reenviado.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se pudo reenviar el código.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 20,
        fontFamily: 'DMSans',
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorder),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        title: const Text(
          'Verificación',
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
              Text(
                'Ingresa el código enviado a ${widget.phoneNumber}',
                style: const TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 15,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 28),
              Pinput(
                length: 6,
                controller: _codeController,
                defaultPinTheme: pinTheme,
                focusedPinTheme: pinTheme.copyWith(
                  decoration: pinTheme.decoration!.copyWith(
                    border: Border.all(color: AppColors.primary),
                  ),
                ),
                errorPinTheme: pinTheme.copyWith(
                  decoration: pinTheme.decoration!.copyWith(
                    border: Border.all(color: AppColors.badgeRed),
                  ),
                ),
                forceErrorState: _codeError,
                onCompleted: _onCompleted,
              ),
              if (_codeError) ...[
                const SizedBox(height: 12),
                const Text(
                  'Código incorrecto. Inténtalo de nuevo.',
                  style: TextStyle(
                    color: AppColors.badgeRed,
                    fontFamily: 'DMSans',
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                _canResend ? 'Puedes reenviar el código' : 'Expira en $_timerLabel',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _canResend && !_loading ? _resend : null,
                child: const Text(
                  'Reenviar código',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
