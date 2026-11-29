import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lanche_facil/staff/staff_api.dart';
import 'package:lanche_facil/staff/staff_app.dart';

import '../test/support/fake_staff_server.dart';

/// Fluxo principal no dispositivo: login → seleção → upload → notificação →
/// reabertura → logout.
///
/// A interface, a navegação, o cliente HTTP e o armazenamento seguro são os
/// reais. A rede, o seletor e a notificação usam dados controlados para o teste
/// não depender de uma API externa nem de janelas do Android.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const storage = FlutterSecureStorage();

  testWidgets('login, upload com notificação, sessão guardada e logout', (
    tester,
  ) async {
    await storage.deleteAll();
    final server = FakeStaffServer();
    final notifications = FakeNotifications();

    Widget app() => MaterialApp(
      key: UniqueKey(),
      home: StaffApp(
        api: StaffApi(adapter: server),
        notifications: notifications,
        pickFile: fakePicker('foto-de-teste.png'),
      ),
    );

    // Espera a interface estabilizar, inclusive o canal nativo do armazenamento.
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(finder, findsWidgets);
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(app());
    await waitFor(find.byKey(const Key('submit-login')));

    await tester.enterText(find.byKey(const Key('email')), testEmail);
    await tester.enterText(find.byKey(const Key('password')), testPassword);
    await tap(find.byKey(const Key('submit-login')));

    await waitFor(find.text('Perfil de funcionário'));
    expect(await storage.read(key: 'staff.session'), 'token-1');

    await tap(find.text('Salgado assado'));
    await tap(find.byKey(const Key('select-file')));
    await waitFor(find.textContaining('foto-de-teste.png · 4 B'));
    await tap(find.byKey(const Key('upload-file')));

    await waitFor(find.text('Arquivo salvo no servidor.'));
    expect(server.uploads.single.authorization, 'Bearer token-1');
    expect(notifications.shown, ['Foto do produto · Salgado assado']);

    // Recria o app: a sessão guardada abre a área protegida sem pedir a senha.
    await tester.pumpWidget(app());
    await waitFor(find.text('Perfil de funcionário'));

    await tap(find.byKey(const Key('logout')));
    await waitFor(find.byKey(const Key('submit-login')));
    expect(await storage.read(key: 'staff.session'), isNull);
    expect(find.text('Salgado assado'), findsNothing);
  });
  // Monta o app com dados controlados, sem sessão guardada.
  Future<FakeStaffServer> openApp(WidgetTester tester) async {
    await storage.deleteAll();
    final server = FakeStaffServer();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: StaffApp(
          api: StaffApi(adapter: server),
          notifications: FakeNotifications(),
          pickFile: fakePicker('foto-de-teste.png'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), password);
    await tapKey(tester, 'submit-login');
  }

  testWidgets('senha incorreta mostra HTTP 401 e não abre a área restrita', (
    tester,
  ) async {
    await openApp(tester);
    await signIn(tester, testEmail, 'senha-errada');

    expect(find.textContaining('HTTP 401'), findsOneWidget);
    expect(find.text('Perfil de funcionário'), findsNothing);
    expect(await storage.read(key: 'staff.session'), isNull);
  });

  testWidgets('usuário sem permissão recebe HTTP 403 no envio', (tester) async {
    final server = await openApp(tester);
    await signIn(tester, viewerEmail, testPassword);
    await tapKey(tester, 'product-salgado');
    await tapKey(tester, 'select-file');
    await tapKey(tester, 'upload-file');

    expect(find.textContaining('HTTP 403 ·'), findsOneWidget);
    expect(find.text('Arquivo salvo no servidor.'), findsNothing);
    expect(server.uploads, hasLength(1));
  });
}
