import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:lanche_facil/staff/staff_file.dart';
import 'package:lanche_facil/staff/staff_notifications.dart';

/// Credenciais fictícias aceitas apenas por este servidor de teste.
const testEmail = 'funcionario@exemplo.test';
const viewerEmail = 'consulta@exemplo.test';
const testPassword = 'senha-de-teste';

/// Requisição recebida pelo servidor de teste.
class RecordedRequest {
  RecordedRequest(this.method, this.path, this.headers, this.body);

  final String method;
  final String path;
  final Map<String, dynamic> headers;
  final List<int> body;

  String? get authorization => headers['Authorization'] as String?;
  String get contentType => '${headers['content-type']}';
  String get bodyText => latin1.decode(body);
}

/// Imita a API em memória, no nível do HTTP do Dio.
///
/// Assim o `StaffApi` real é exercitado (cabeçalhos, multipart e tratamento de
/// status) sem depender de rede, como recomenda a apostila para testes.
class FakeStaffServer implements HttpClientAdapter {
  final List<RecordedRequest> requests = [];
  final Set<String> _validTokens = {};
  final Map<String, String> _profiles = {};
  Map<String, Object> _attachments = {};
  var _sessions = 0;

  /// Quando definido, o upload responde com este status em vez de salvar.
  int? uploadStatus;

  /// Encerra no servidor todas as sessões emitidas.
  void expireSessions() => _validTokens.clear();

  Iterable<RecordedRequest> get uploads =>
      requests.where((r) => r.method == 'POST' && r.path.contains('/anexos/'));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Consumir o corpo é o que faz o Dio informar o progresso do envio.
    final body = <int>[];
    await requestStream?.forEach(body.addAll);
    final path = options.uri.path;
    final request = RecordedRequest(
      options.method,
      path,
      Map.of(options.headers),
      body,
    );
    requests.add(request);

    if (path == '/auth/login' || path == '/auth/cadastro') {
      final data = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      final email = data['email'] as String;
      if (data['senha'] != testPassword) {
        return _json({'erro': 'E-mail ou senha incorretos.'}, 401);
      }
      final token = 'token-${++_sessions}';
      _validTokens.add(token);
      _profiles[token] = email == viewerEmail || data['perfil'] == 'consulta'
          ? 'consulta'
          : 'funcionario';
      return _json({
        'token': token,
        'email': email,
        'perfil': _profiles[token],
      });
    }

    final token = request.authorization?.replaceFirst('Bearer ', '');
    if (token == null || !_validTokens.contains(token)) {
      return _json({'erro': 'Entre na sua conta para continuar.'}, 401);
    }
    if (path == '/auth/perfil') {
      return _json({'email': testEmail, 'perfil': _profiles[token]});
    }
    if (path == '/auth/logout') {
      _validTokens.remove(token);
      return _json({'encerrada': true});
    }
    if (path == '/produtos') {
      return _json([
        {
          'id': 'salgado',
          'nome': 'Salgado assado',
          'descricao': 'Frango, presunto e queijo.',
          'categoria': 'Salgados',
          'anexos': _attachments,
        },
      ]);
    }
    if (options.method == 'POST' && path.contains('/anexos/')) {
      if (_profiles[token] != 'funcionario') {
        return _json({'erro': 'O envio exige permissão de funcionário.'}, 403);
      }
      final status = uploadStatus;
      if (status != null) return _json({}, status);
      final name = RegExp(
        'filename="([^"]+)"',
      ).firstMatch(request.bodyText)!.group(1)!;
      final saved = {'nome': name, 'tamanho': 4};
      _attachments = {..._attachments, path.split('/').last: saved};
      return _json(saved);
    }
    return _json({'erro': 'Recurso não encontrado.'}, 404);
  }

  ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json; charset=utf-8'],
        },
      );

  @override
  void close({bool force = false}) {}
}

/// Registra as notificações pedidas, sem depender do Android.
class FakeNotifications extends StaffNotifications {
  final List<String> shown = [];

  @override
  bool get supported => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> showSuccess(String product, String attachment) async {
    shown.add('$attachment · $product');
    return true;
  }
}

/// Substitui o seletor do dispositivo por um arquivo conhecido de [size] bytes.
DocumentPicker fakePicker(String name, {int size = 4}) =>
    (extensions) async => PickedDocument(
      name: name,
      size: size,
      read: () async => Uint8List(size),
    );
