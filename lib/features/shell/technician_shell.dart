import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../agenda/agenda_page.dart';
import '../auth/services/auth_session.dart';
import '../business/data/business_api.dart';
import '../completadas/completadas_page.dart';
import '../en_curso/en_curso_page.dart';
import '../ganancias/ganancias_page.dart';
import '../home/home_page.dart';
import '../pendientes/mock/pending_services.dart';
import '../pendientes/pendientes_page.dart';
import '../sidebar/technician_sidebar.dart';
import 'widgets/service_segment_bar.dart';
import 'widgets/technician_bottom_bar.dart';
import 'widgets/technician_header.dart';

enum _ShellSection { home, agenda, ganancias }

/// Marco fijo con bottom bar.
/// Agenda y Ganancias reemplazan el cuerpo y reordenan los accesos laterales.
class TechnicianShell extends StatefulWidget {
  const TechnicianShell({super.key});

  @override
  State<TechnicianShell> createState() => _TechnicianShellState();
}

class _TechnicianShellState extends State<TechnicianShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final BusinessApi _businessApi = BusinessApi();

  bool _online = true;
  bool _onlineBusy = false;
  _ShellSection _section = _ShellSection.home;
  ServiceSegment _routerSegment = ServiceSegment.pendientes;

  @override
  void initState() {
    super.initState();
    _loadOnlineStatus();
  }

  Future<void> _loadOnlineStatus() async {
    final token = AuthSession.instance.token;
    if (token.isEmpty) return;
    final status = await _businessApi.getOnlineStatus(token);
    if (!mounted || status == null) return;
    setState(() => _online = status);
  }

  Future<void> _onOnlineChanged(bool value) async {
    if (_onlineBusy || value == _online) return;
    final token = AuthSession.instance.token;
    if (token.isEmpty) return;

    setState(() => _onlineBusy = true);
    final ok = await _businessApi.setOnlineStatus(token, value);
    if (!mounted) return;

    setState(() {
      _onlineBusy = false;
      if (ok) _online = value;
    });

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('No se pudo cambiar el estado en línea'),
        ),
      );
    }
  }

  bool get _showsHomeBadges => _section == _ShellSection.home;

  TechnicianBottomBarMode get _bottomBarMode => switch (_section) {
        _ShellSection.home => TechnicianBottomBarMode.home,
        _ShellSection.agenda => TechnicianBottomBarMode.agenda,
        _ShellSection.ganancias => TechnicianBottomBarMode.ganancias,
      };

  void _onSegmentSelected(ServiceSegment segment) {
    setState(() => _routerSegment = segment);
  }

  void _goHome() {
    setState(() {
      _section = _ShellSection.home;
      _routerSegment = ServiceSegment.pendientes;
    });
  }

  void _openAgenda() {
    setState(() => _section = _ShellSection.agenda);
  }

  void _openGanancias() {
    setState(() => _section = _ShellSection.ganancias);
  }

  void _onLeftTap() {
    switch (_section) {
      case _ShellSection.home:
        _openAgenda();
      case _ShellSection.agenda:
        _goHome();
      case _ShellSection.ganancias:
        _openAgenda();
    }
  }

  void _onRightTap() {
    switch (_section) {
      case _ShellSection.home:
        _openGanancias();
      case _ShellSection.agenda:
        _openGanancias();
      case _ShellSection.ganancias:
        _goHome();
    }
  }

  void _backFromNested() {
    if (_section != _ShellSection.home) {
      _goHome();
      return;
    }
    if (_routerSegment != ServiceSegment.pendientes) {
      setState(() => _routerSegment = ServiceSegment.pendientes);
    }
  }

  String get _displayFullName {
    final sessionName = AuthSession.instance.fullName.trim();
    if (sessionName.isNotEmpty) return sessionName;
    return technicianPreview.fullName;
  }

  String get _displayFirstName {
    final sessionName = AuthSession.instance.firstName.trim();
    if (sessionName.isNotEmpty) return sessionName;
    return technicianPreview.name;
  }

  @override
  Widget build(BuildContext context) {
    final canPop =
        _section == _ShellSection.home &&
        _routerSegment == ServiceSegment.pendientes;

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backFromNested();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.primary,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.white,
          drawer: TechnicianSidebar(fullName: _displayFullName),
          body: Column(
            children: [
              Expanded(child: _body),
              TechnicianBottomBar(
                mode: _bottomBarMode,
                onLeftTap: _onLeftTap,
                onRightTap: _onRightTap,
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

  Widget get _body {
    switch (_section) {
      case _ShellSection.agenda:
        return AgendaPage(onBack: _goHome);
      case _ShellSection.ganancias:
        return GananciasPage(onBack: _goHome);
      case _ShellSection.home:
        return _buildHomeBody();
    }
  }

  Widget _buildHomeBody() {
    return Column(
      children: [
        TechnicianHeader(
          name: _displayFirstName,
          online: _online,
          notificationCount: technicianPreview.notificationCount,
          onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          onOnlineChanged: _onOnlineChanged,
        ),
        const SizedBox(height: 25),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: ServiceSegmentBar(
            selected: _routerSegment,
            onSelected: _onSegmentSelected,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _routerBody,
                const SizedBox(height: 24),
                const HomePage(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget get _routerBody {
    switch (_routerSegment) {
      case ServiceSegment.pendientes:
        return const PendientesPage();
      case ServiceSegment.enCurso:
        return const EnCursoPage();
      case ServiceSegment.completadas:
        return const CompletadasPage();
    }
  }
}
