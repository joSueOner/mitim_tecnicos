import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mitim_tecnicos/core/theme/app_theme.dart';
import 'package:mitim_tecnicos/features/shell/technician_shell.dart';

Widget _testApp(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('es', 'ES'),
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}

void main() {
  testWidgets('Inicio abre Pendientes con el mock y el Centro de Ayuda', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    expect(find.text('Hola José'), findsOneWidget);
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('Maria Becerra'), findsOneWidget);
    expect(find.text('Servicio electrico'), findsOneWidget);
    expect(find.text('Centro de Ayuda'), findsOneWidget);
  });

  testWidgets('En curso muestra la tarjeta mock y atrás vuelve a Pendientes', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.text('En curso'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Becerra'), findsOneWidget);
    expect(find.text('\$ 950.00'), findsOneWidget);
    expect(find.text('Modificar precio'), findsOneWidget);
    expect(find.text('Confirmar'), findsOneWidget);
    expect(find.text('Centro de Ayuda'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Maria Becerra'), findsOneWidget);
    expect(find.text('Postularme'), findsOneWidget);
    expect(find.text('Confirmar'), findsNothing);
  });

  testWidgets('Completadas muestra la tarjeta mock con precio y estado', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.text('Completadas'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Becerra'), findsOneWidget);
    expect(find.text('\$30.00'), findsOneWidget);
    expect(find.text('Completado'), findsOneWidget);
    expect(find.text('Ver detalles'), findsOneWidget);
    expect(find.text('Centro de Ayuda'), findsOneWidget);

    await tester.ensureVisible(find.text('Ver detalles'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver detalles'));
    await tester.pumpAndSettle();

    expect(find.text('Ocultar detalles'), findsOneWidget);
    expect(find.text('Comentarios:'), findsOneWidget);
    expect(find.text('Proveedor:'), findsOneWidget);
  });

  testWidgets('Agenda abre con mock y Inicio vuelve al home', (tester) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();

    expect(find.text('Agenda de servicios'), findsOneWidget);
    expect(find.text('Generales'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Agenda'), findsNothing);
    expect(find.text('Ganancia'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Centro de Ayuda'), findsOneWidget);
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });

  testWidgets('Menú abre el sidebar con las opciones de perfil', (tester) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.byTooltip('Menú'));
    await tester.pumpAndSettle();

    expect(find.text('José Carrera'), findsOneWidget);
    expect(find.text('Editar perfil personal'), findsOneWidget);
    expect(find.text('Perfil de negocio'), findsOneWidget);
    expect(find.text('Zona de trabajo'), findsOneWidget);
    expect(find.text('Datos bancarios'), findsOneWidget);
    expect(find.text('Habilidades'), findsOneWidget);
    expect(find.text('Soporte'), findsWidgets);
    expect(find.text('Información legal'), findsOneWidget);
    expect(find.text('Cerrar sesión'), findsOneWidget);
    expect(find.text('Eliminar cuenta'), findsOneWidget);
    expect(find.text('Versión 3.0.0'), findsOneWidget);

    await tester.tap(find.text('Perfil de negocio'));
    await tester.pumpAndSettle();
    expect(find.text('Próximamente'), findsOneWidget);
  });

  testWidgets('Preguntas abre el FAQ y atrás vuelve', (tester) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    final preguntasButton = find.widgetWithText(ElevatedButton, 'Preguntas');
    await tester.ensureVisible(preguntasButton);
    await tester.pumpAndSettle();
    await tester.tap(preguntasButton);
    await tester.pumpAndSettle();

    expect(find.text('¿Qué es MITIM?'), findsOneWidget);
    expect(find.text('¿Cómo gestionamos el servicio?'), findsOneWidget);
    expect(find.text('¿Cuánto tiempo dura tu garantía?'), findsOneWidget);

    await tester.tap(find.text('¿Qué es MITIM?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mitim es el punto de encuentro'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Centro de Ayuda'), findsOneWidget);
  });

  testWidgets('Chat abre el diálogo de WhatsApp de July', (tester) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Escríbenos'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('Ganancia abre historial y reordena la bottom bar', (tester) async {
    await tester.pumpWidget(_testApp(const TechnicianShell()));

    await tester.tap(find.text('Ganancia'));
    await tester.pumpAndSettle();

    expect(find.text('Historial de ganancias'), findsOneWidget);
    expect(find.text('Fecha a consultar'), findsOneWidget);
    expect(find.text('Servicios realizados'), findsOneWidget);
    expect(find.text('Mantenimiento'), findsOneWidget);
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Ganancia'), findsNothing);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(find.text('Centro de Ayuda'), findsOneWidget);
    expect(find.text('Ganancia'), findsOneWidget);
    expect(find.text('Inicio'), findsNothing);
  });
}
