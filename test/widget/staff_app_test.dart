import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanche_facil/staff/staff_api.dart';
import 'package:lanche_facil/staff/staff_app.dart';
import 'package:lanche_facil/staff/staff_file.dart';

import '../support/fake_staff_server.dart';

// Testes de tela: tocam nos botões e conferem o que aparece, sem aparelho.
void main() {
  late FakeStaffServer server;
  late FakeNotifications notifications;

  setUp(() {
    server = FakeStaffServer();
    notifications = FakeNotifications();
    FlutterSecureStorage.setMockInitialValues({});
  });

  // Abre o app com servidor, notificação e seletor de arquivos falsos.
  Future<void> openApp(WidgetTester tester, DocumentPicker picker) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: StaffApp(
          api: StaffApi(adapter: server),
          notifications: notifications,
          pickFile: picker,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> login(WidgetTester tester, [String email = testEmail]) async {
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), testPassword);
    await tapAndSettle(tester, find.byKey(const Key('submit-login')));
  }

  bool uploadEnabled(WidgetTester tester) => tester
      .widget<ButtonStyleButton>(find.byKey(const Key('upload-file')))
      .enabled;

  testWidgets('campos inválidos não geram requisição', (tester) async {
    await openApp(tester, fakePicker('foto.png'));
    await tapAndSettle(tester, find.byKey(const Key('submit-login')));
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(find.text('Use de 8 a 128 caracteres.'), findsOneWidget);
    expect(server.requests, isEmpty);
  });

  testWidgets('arquivo acima do limite mantém o envio bloqueado', (
    tester,
  ) async {
    await openApp(tester, fakePicker('grande.png', size: maxUploadBytes + 1));
    await login(tester);
    await tapAndSettle(tester, find.text('Salgado assado'));
    expect(uploadEnabled(tester), isFalse, reason: 'sem arquivo');

    await tapAndSettle(tester, find.byKey(const Key('select-file')));
    expect(find.text('O arquivo excede o limite de 1 MiB.'), findsOneWidget);
    expect(uploadEnabled(tester), isFalse);
    expect(server.uploads, isEmpty);
  });

  testWidgets('perfil de consulta vê o HTTP 403 e não gera notificação', (
    tester,
  ) async {
    await openApp(tester, fakePicker('foto.png'));
    await login(tester, viewerEmail);
    expect(find.text('Perfil de consulta'), findsOneWidget);
    await tapAndSettle(tester, find.text('Salgado assado'));
    await tapAndSettle(tester, find.byKey(const Key('select-file')));
    await tapAndSettle(tester, find.byKey(const Key('upload-file')));

    expect(find.textContaining('HTTP 403 ·'), findsWidgets);
    expect(notifications.shown, isEmpty);
  });

  testWidgets('marcar "Conta de consulta" cadastra sem permissão de envio', (
    tester,
  ) async {
    await openApp(tester, fakePicker('foto.png'));
    await tapAndSettle(tester, find.text('Criar conta'));
    await tapAndSettle(tester, find.byKey(const Key('viewer-account')));
    await login(tester, 'novo@exemplo.test');

    expect(find.text('Perfil de consulta'), findsOneWidget);
  });

  testWidgets('HTTP 401 durante o upload volta para o login', (tester) async {
    await openApp(tester, fakePicker('foto.png'));
    await login(tester);
    await tapAndSettle(tester, find.text('Salgado assado'));
    await tapAndSettle(tester, find.byKey(const Key('select-file')));
    server.expireSessions();
    await tapAndSettle(tester, find.byKey(const Key('upload-file')));

    expect(find.byKey(const Key('submit-login')), findsOneWidget);
    expect(find.text('Sua sessão expirou. Entre novamente.'), findsOneWidget);
  });
}
