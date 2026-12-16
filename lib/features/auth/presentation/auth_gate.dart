import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../shell/technician_shell.dart';
import '../services/auth_session.dart';
import 'login_page.dart';

/// Decide entre Login y Shell según la sesión persistida.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    AuthSession.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthSession.instance,
      builder: (context, _) {
        final session = AuthSession.instance;
        if (!session.ready) {
          return const Scaffold(
            backgroundColor: AppColors.white,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (session.isLoggedIn) {
          return const TechnicianShell();
        }
        return const LoginPage();
      },
    );
  }
}
