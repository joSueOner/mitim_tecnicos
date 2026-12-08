import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/shell/technician_shell.dart';

class MitimTecnicosApp extends StatelessWidget {
  const MitimTecnicosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MITIM Técnicos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const TechnicianShell(),
    );
  }
}
