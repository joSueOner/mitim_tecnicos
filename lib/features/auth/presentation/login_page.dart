import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../services/auth_controller.dart';
import 'add_phone_page.dart';
import 'admin/login_admin_page.dart';
import 'widgets/login_method_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthController _auth = AuthController();
  String _appVersion = '';
  bool _loading = false;
  DateTime _adminPressStarted = DateTime.now();

  static const Color _gradientStart = Color(0xFF3754A8);
  static const Color _gradientEnd = Color(0xFF212E55);
  static const Color _loginButton = Color(0xFF292252);
  static const Color _zenAccent = Color(0xFF9BB4F0);

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _appVersion = info.version);
  }

  Future<void> _onGoogle() async {
    if (_loading) return;
    setState(() => _loading = true);
    final outcome = await _auth.loginWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);

    if (outcome == AuthOutcome.cancelled) return;
    if (outcome == AuthOutcome.success) {
      _auth.goToShell(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.red,
        content: Text('No se pudo iniciar sesión con Google.'),
      ),
    );
  }

  void _onPhone() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddPhonePage()),
    );
  }

  void _goToLoginAdmin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginAdminPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_gradientStart, _gradientEnd],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    const SizedBox(height: 80),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          'assets/images/auth/logo-light.png',
                          width: 240,
                        ),
                        Positioned(
                          right: 50,
                          top: 50,
                          child: GestureDetector(
                            onLongPressStart: (_) {
                              _adminPressStarted = DateTime.now();
                            },
                            onLongPressEnd: (_) {
                              final seconds = DateTime.now()
                                  .difference(_adminPressStarted)
                                  .inSeconds;
                              if (seconds >= 2) {
                                _goToLoginAdmin();
                              }
                            },
                            child: Container(
                              height: 60,
                              width: 60,
                              color: Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 15,
                          fontFamily: 'DMSans',
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          TextSpan(text: 'EL '),
                          TextSpan(
                            text: 'ZEN ',
                            style: TextStyle(color: _zenAccent),
                          ),
                          TextSpan(text: 'DE TU HOGAR'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 140),
                    const Text(
                      'Elige el método de ingreso',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LoginMethodButton(
                      width: width - 80,
                      backgroundColor: AppColors.white,
                      textColor: const Color(0xFF2A2A2A),
                      text: 'Ingresa con Google',
                      onPressed: _loading ? null : _onGoogle,
                      leading: Row(
                        children: [
                          const SizedBox(width: 16),
                          Image.asset(
                            'assets/images/icons/google.png',
                            width: 20,
                          ),
                        ],
                      ),
                      trailing: Row(
                        children: [
                          Image.asset('assets/images/icons/next_dark.png'),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    LoginMethodButton(
                      width: width - 80,
                      backgroundColor: _loginButton,
                      textColor: AppColors.white,
                      text: 'Ingresa con tu celular',
                      onPressed: _loading ? null : _onPhone,
                      leading: Row(
                        children: [
                          const SizedBox(width: 16),
                          Image.asset(
                            'assets/images/icons/phone.png',
                            width: 20,
                          ),
                        ],
                      ),
                      trailing: Row(
                        children: [
                          Image.asset('assets/images/icons/next_white.png'),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    if (_appVersion.isNotEmpty)
                      Text(
                        'Versión: $_appVersion',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontFamily: 'DMSans',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
              if (_loading)
                const ColoredBox(
                  color: Color(0x66000000),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
