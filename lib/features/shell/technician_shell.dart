import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../home/home_page.dart';
import '../pendientes/mock/pending_services.dart';
import '../pendientes/pendientes_page.dart';
import 'widgets/service_segment_bar.dart';
import 'widgets/technician_bottom_bar.dart';
import 'widgets/technician_header.dart';

enum _ShellBody { help, pendientes, enCurso, completadas }

/// Marco compartido de Home y Pendientes.
///
/// En Inicio el chip Pendientes se muestra activo, como en la maqueta.
/// Pulsarlo abre la lista. El botón atrás vuelve al centro de ayuda.
class TechnicianShell extends StatefulWidget {
  const TechnicianShell({super.key});

  @override
  State<TechnicianShell> createState() => _TechnicianShellState();
}

class _TechnicianShellState extends State<TechnicianShell> {
  bool _online = true;
  _ShellBody _body = _ShellBody.help;

  ServiceSegment get _selectedSegment {
    switch (_body) {
      case _ShellBody.help:
      case _ShellBody.pendientes:
        return ServiceSegment.pendientes;
      case _ShellBody.enCurso:
        return ServiceSegment.enCurso;
      case _ShellBody.completadas:
        return ServiceSegment.completadas;
    }
  }

  bool get _showsHomeBadges => _body == _ShellBody.help;

  void _onSegmentSelected(ServiceSegment segment) {
    setState(() {
      switch (segment) {
        case ServiceSegment.pendientes:
          _body = _ShellBody.pendientes;
        case ServiceSegment.enCurso:
          _body = _ShellBody.enCurso;
        case ServiceSegment.completadas:
          _body = _ShellBody.completadas;
      }
    });
  }

  void _backToHelp() {
    setState(() => _body = _ShellBody.help);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _body == _ShellBody.help,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHelp();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.primary,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Column(
            children: [
              TechnicianHeader(
                name: technicianPreview.name,
                online: _online,
                notificationCount: technicianPreview.notificationCount,
                onOnlineChanged: (value) {
                  setState(() => _online = value);
                },
              ),
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                ),
                child: ServiceSegmentBar(
                  selected: _selectedSegment,
                  onSelected: _onSegmentSelected,
                ),
              ),
              Expanded(child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),
                child: _section,
              )),
              TechnicianBottomBar(
                agendaBadge: _showsHomeBadges
                    ? technicianPreview.agendaBadge
                    : null,
                earningsBadge: _showsHomeBadges
                    ? technicianPreview.earningsBadge
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get _section {
    switch (_body) {
      case _ShellBody.help:
        return const HomePage();
      case _ShellBody.pendientes:
        return const PendientesPage();
      case _ShellBody.enCurso:
        return const _EmptyServices(message: 'Sin servicios en curso');
      case _ShellBody.completadas:
        return const _EmptyServices(message: 'Sin servicios completados');
    }
  }
}

class _EmptyServices extends StatelessWidget {
  const _EmptyServices({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(message, style: AppTextStyles.emptyState));
  }
}
