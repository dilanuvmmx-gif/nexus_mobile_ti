import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexus_mobile_ti/main.dart';
import 'package:nexus_mobile_ti/models/ticket.dart';
import 'package:nexus_mobile_ti/screens/home_shell.dart';
import 'package:nexus_mobile_ti/services/auth_service.dart';
import 'package:nexus_mobile_ti/services/theme_controller.dart';
import 'package:nexus_mobile_ti/services/ticket_repository.dart';
import 'package:nexus_mobile_ti/theme/app_theme.dart';

void main() {
  setUp(() {
    AuthService.instance.resetSecurityState();
    ThemeController.instance.setThemeMode(ThemeMode.dark);
  });

  test('SHA-256 matches standard FIPS 180-4 test vector', () {
    expect(
      AuthService.sha256Hex('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
  });

  test('TicketRepository assigns unique monotonic IDs even after deletions',
      () async {
    final first = await TicketRepository.instance.createTicket(
      serviceId: 'srv-01',
      serviceTitle: 'Test A',
      branch: 'Matriz Polanco - CDMX',
      visitDate: DateTime(2026, 12, 28),
      urgency: TicketUrgency.baja,
      notes: 'Prueba de folio único A',
    );
    await TicketRepository.instance.deleteTicket(first.id);
    final second = await TicketRepository.instance.createTicket(
      serviceId: 'srv-01',
      serviceTitle: 'Test B',
      branch: 'Matriz Polanco - CDMX',
      visitDate: DateTime(2026, 12, 28),
      urgency: TicketUrgency.media,
      notes: 'Prueba de folio único B',
    );
    expect(second.id, isNot(equals(first.id)));
    await TicketRepository.instance.deleteTicket(second.id);
  });

  test('AuthService rejects invalid credentials and locks after 5 attempts',
      () async {
    for (var i = 1; i <= 4; i++) {
      final res = await AuthService.instance.signIn(
        email: 'ramirez@nexusti.mx',
        password: 'WrongPassword$i',
      );
      expect(res.success, isFalse);
      expect(res.attemptsLeft, 5 - i);
      expect(AuthService.instance.isAuthenticated, isFalse);
    }

    final locked = await AuthService.instance.signIn(
      email: 'ramirez@nexusti.mx',
      password: 'WrongPassword5',
    );
    expect(locked.success, isFalse);
    expect(AuthService.instance.isLockedOut, isTrue);
  });

  test('AuthService accepts only authorized credentials', () async {
    final res = await AuthService.instance.signIn(
      email: 'ramirez@nexusti.mx',
      password: 'Nexus#2026!',
    );
    expect(res.success, isTrue);
    expect(AuthService.instance.isAuthenticated, isTrue);
    AuthService.instance.signOut();
    expect(AuthService.instance.isAuthenticated, isFalse);
  });

  testWidgets('Default theme is dark OLED black and toggles to light mode',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NexusMobileApp());
    final ctx = tester.element(find.byType(Scaffold));
    expect(Theme.of(ctx).scaffoldBackgroundColor, AppTheme.darkBg);

    await tester.tap(find.byTooltip('Cambiar a modo claro'));
    await tester.pumpAndSettle();

    final ctxLight = tester.element(find.byType(Scaffold));
    expect(Theme.of(ctxLight).scaffoldBackgroundColor, AppTheme.lightBg);
  });

  testWidgets('HomeShell blocks unauthenticated access',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    expect(find.text('Iniciar Sesión Segura'), findsOneWidget);
  });

  testWidgets('Full mobile viewport (390x844) login, tabs, edit dialog, logout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NexusMobileApp());
    await tester.pumpAndSettle();

    expect(find.text('ramirez@nexusti.mx'), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ramirez@nexusti.mx',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Nexus#2026!',
    );
    await tester.tap(find.text('Iniciar Sesión Segura'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Catálogo de Servicios TI'), findsOneWidget);
    expect(find.text('Monitoreo en vivo'), findsOneWidget);

    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('Seguimiento de Tickets'), findsOneWidget);

    // Probar diálogo de edición sin error de dispose
    await tester.tap(find.byTooltip('Editar ticket').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).last,
      'Notas actualizadas desde prueba',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.textContaining('Notas actualizadas desde prueba'), findsOneWidget);

    // Ir a Perfil y verificar cierre de sesión
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Modo Oscuro (Fondo negro)'), findsOneWidget);

    final logoutBtn = find.text('Cerrar Sesión Segura');
    await tester.scrollUntilVisible(
      logoutBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(logoutBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar Sesión Segura'), findsOneWidget);
  });
}
