import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lanche_facil/staff/staff_app.dart';
import 'package:lanche_facil/staff/staff_file.dart';

import '../test/support/fake_staff_server.dart' show FakeNotifications;

/// O mesmo fluxo do app contra a própria API, rodando no computador.
///
/// Aqui a rede, a autenticação, o banco e o armazenamento seguro são reais.
/// Só o seletor de arquivos e a notificação, que abrem janelas do Android,
/// são substituídos. Sem `--dart-define=STAFF_API_URL=...` o teste é pulado.
/// O passo a passo para ligar a API está em `docs/TESTES.md`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const apiUrl = String.fromEnvironment('STAFF_API_URL');
  const storage = FlutterSecureStorage();
  const password = 'senha-ficticia-de-teste';

  // Arquivo conhecido: assinatura PNG seguida de zeros, aceito pela API.
  Future<PickedDocument> pickPng(List<String> extensions) async {
    final bytes = Uint8List(2048)..setAll(0, [137, 80, 78, 71, 13, 10, 26, 10]);
    return PickedDocument(
      name: 'foto-de-teste.png',
      size: bytes.length,
      read: () async => bytes,
    );
  }

  testWidgets('API local: cadastro, envio, logout, 401 e 403', (tester) async {
    await storage.deleteAll();
    final notifications = FakeNotifications();
    final run = DateTime.now().millisecondsSinceEpoch;
    final email = 'integracao-$run@exemplo.test';

    // Respostas reais demoram: espera o elemento aparecer antes de seguir.
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 150 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(finder, findsWidgets);
      await tester.pumpAndSettle();
    }

    Future<void> tap(String key) async {
      final finder = find.byKey(Key(key));
      await waitFor(finder);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pump();
    }

    Future<void> fill(String account, String secret) async {
      await waitFor(find.byKey(const Key('email')));
      await tester.enterText(find.byKey(const Key('email')), account);
      await tester.enterText(find.byKey(const Key('password')), secret);
    }

    Future<void> sendPhoto() async {
      await tap('product-cachorro-quente');
      await tap('select-file');
      await waitFor(find.textContaining('foto-de-teste.png · 2.0 KiB'));
      await tap('upload-file');
    }

    await tester.pumpWidget(
      MaterialApp(
        home: StaffApp(notifications: notifications, pickFile: pickPng),
      ),
    );

    // Cadastro de funcionário e envio do arquivo.
    await tap('toggle-signup');
    await fill(email, password);
    await tap('submit-login');
    await waitFor(find.text('Perfil de funcionário'));
    expect(await storage.read(key: 'staff.session'), isNotNull);
    await sendPhoto();
    await waitFor(find.text('Arquivo salvo no servidor.'));
    expect(notifications.shown, hasLength(1));

    // Logout remove o token.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap('logout');
    await waitFor(find.byKey(const Key('submit-login')));
    expect(await storage.read(key: 'staff.session'), isNull);

    // Senha incorreta.
    await fill(email, 'senha-incorreta');
    await tap('submit-login');
    await waitFor(find.textContaining('HTTP 401'));

    // Conta de consulta não envia.
    await tap('toggle-signup');
    await tap('viewer-account');
    await fill('consulta-$run@exemplo.test', password);
    await tap('submit-login');
    await waitFor(find.text('Perfil de consulta'));
    // Vê a foto enviada pela conta de funcionário.
    await waitFor(find.textContaining('· Foto'));
    await sendPhoto();
    await waitFor(find.textContaining('HTTP 403 ·'));
    expect(notifications.shown, hasLength(1));
    await storage.deleteAll();
  }, skip: apiUrl.isEmpty);
}
