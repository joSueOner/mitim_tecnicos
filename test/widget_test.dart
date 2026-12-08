import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mitim_tecnicos/app.dart';

void main() {
  testWidgets('Home muestra el centro de ayuda y Pendientes la tarjeta', (
    tester,
  ) async {
    await tester.pumpWidget(const MitimTecnicosApp());

    expect(find.text('Centro de Ayuda'), findsOneWidget);
    expect(find.text('Hola José'), findsOneWidget);
    expect(find.text('En línea'), findsOneWidget);

    await tester.tap(find.text('Pendientes'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Becerra'), findsOneWidget);
    expect(find.text('Servicio electrico'), findsOneWidget);
    expect(find.text('Centro de Ayuda'), findsNothing);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Centro de Ayuda'), findsOneWidget);
  });

  testWidgets('En curso muestra el estado vacío y el atrás vuelve al inicio', (
    tester,
  ) async {
    await tester.pumpWidget(const MitimTecnicosApp());

    await tester.tap(find.text('En curso'));
    await tester.pumpAndSettle();

    expect(find.text('Sin servicios en curso'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Centro de Ayuda'), findsOneWidget);
  });
}
