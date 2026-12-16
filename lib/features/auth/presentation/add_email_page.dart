import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../services/auth_controller.dart';

/// Registro mínimo post-OTP cuando el teléfono no existe en el backend.
class AddEmailPage extends StatefulWidget {
  const AddEmailPage({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  State<AddEmailPage> createState() => _AddEmailPageState();
}

class _AddEmailPageState extends State<AddEmailPage> {
  final AuthController _auth = AuthController();
  final TextEditingController _nameController = TextEditingController();
  bool _acceptedTerms = false;
  bool _loading = false;

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty && _acceptedTerms && !_loading;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _loading = true);
    final outcome = await _auth.registerWithPhone(
      phoneNumber: widget.phoneNumber,
      fullName: _nameController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (outcome == AuthOutcome.success) {
      _auth.goToShell(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text('No se pudo completar el registro.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          foregroundColor: AppColors.textDark,
          title: const Text(
            'Completa tu registro',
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
            child: ListView(
              children: [
                Image.asset(
                  'assets/images/auth/logo-light.png',
                  height: 72,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _nameController,
                  maxLength: 40,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Nombre completo',
                    hintText: 'Juan Pérez',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  style: const TextStyle(fontFamily: 'DMSans'),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  value: _acceptedTerms,
                  onChanged: (value) {
                    setState(() => _acceptedTerms = value ?? false);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Acepto los términos y condiciones',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _canSubmit ? _submit : null,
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
                            'Continuar',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
