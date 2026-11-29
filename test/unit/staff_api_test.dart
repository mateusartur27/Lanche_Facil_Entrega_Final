import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lanche_facil/staff/staff_api.dart';

import '../support/fake_staff_server.dart';

// Testa o cliente HTTP real do app contra um servidor falso em memória.
void main() {
  late FakeStaffServer server;
  late StaffApi api;

  setUp(() {
    server = FakeStaffServer();
    api = StaffApi(adapter: server);
  });

  Future<String> login([String email = testEmail]) async =>
      (await api.signIn(email, testPassword, signup: false)).token;

  // Espera que a chamada falhe com o código HTTP informado.
  Matcher apiError(int status) =>
      throwsA(isA<StaffApiError>().having((e) => e.status, 'status', status));

  Future<Attachment> send(
    String token, [
    void Function(int, int)? onProgress,
  ]) => api.upload(
    token,
    'salgado',
    AttachmentKind.photo,
    'foto.png',
    Uint8List.fromList([1, 2, 3, 4]),
    onProgress ?? (_, _) {},
  );

  test('login envia as credenciais e recebe o token', () async {
    final result = await api.signIn(testEmail, testPassword, signup: false);
    expect(result.token, isNotEmpty);
    expect(result.profile.canUpload, isTrue);
    expect(server.requests.single.path, '/auth/login');
    expect(server.requests.single.method, 'POST');
  });

  test('senha incorreta vira erro HTTP 401', () {
    expect(api.signIn(testEmail, 'senha-errada', signup: false), apiError(401));
  });

  test('cadastro de consulta cria uma conta sem permissão de envio', () async {
    final result = await api.signIn(
      'novo@exemplo.test',
      testPassword,
      signup: true,
      viewer: true,
    );
    expect(result.profile.canUpload, isFalse);
    expect(server.requests.single.bodyText, contains('"perfil":"consulta"'));
  });

  test('rotas protegidas levam Authorization: Bearer', () async {
    final token = await login();
    await api.catalog(token);
    expect(server.requests.last.authorization, 'Bearer $token');
  });

  test(
    'upload usa POST multipart/form-data, Bearer e informa o progresso',
    () async {
      final token = await login();
      final progress = <double>[];
      final saved = await send(
        token,
        (sent, total) => progress.add(uploadFraction(sent, total)),
      );

      final request = server.uploads.single;
      expect(request.method, 'POST');
      expect(request.path, '/produtos/salgado/anexos/foto');
      expect(request.authorization, 'Bearer $token');
      expect(request.contentType, startsWith('multipart/form-data'));
      expect(request.bodyText, contains('name="arquivo"'));
      expect(request.bodyText, contains('filename="foto.png"'));
      expect(progress.last, 1);
      expect(saved.name, 'foto.png');
    },
  );

  test('o progresso avança por etapas em um arquivo grande', () async {
    final progress = <double>[];
    await api.upload(
      await login(),
      'salgado',
      AttachmentKind.photo,
      'foto.png',
      Uint8List(200 * 1024),
      (sent, total) => progress.add(uploadFraction(sent, total)),
    );

    // Há valores intermediários, em ordem crescente, e o último é 100%.
    expect(progress.where((p) => p > 0.1 && p < 0.9), isNotEmpty);
    expect(progress, orderedEquals([...progress]..sort()));
    expect(progress.last, 1);
  });

  test('perfil de consulta recebe HTTP 403 no upload', () async {
    expect(send(await login(viewerEmail)), apiError(403));
  });

  test('logout revoga o token: o uso seguinte recebe 401', () async {
    final token = await login();
    await api.logout(token);
    expect(api.catalog(token), apiError(401));
  });
}
