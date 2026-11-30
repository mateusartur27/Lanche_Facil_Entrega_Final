import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;

import '../models/product.dart';
import 'staff_rules.dart';

export 'staff_rules.dart';

/// Metadados de um anexo já gravado no servidor.
class Attachment {
  /// Lê o nome e o tamanho devolvidos pela API.
  Attachment.fromJson(Map<String, dynamic> json)
    : name = json['nome'] as String,
      size = json['tamanho'] as int;

  /// Nome original do arquivo.
  final String name;

  /// Tamanho em bytes.
  final int size;
}

/// Item do catálogo: o produto e os anexos atuais, visíveis a todas as contas.
class CatalogEntry {
  /// Lê um item de `GET /produtos`.
  CatalogEntry.fromJson(Map<String, dynamic> json)
    : product = Product.fromJson(json),
      attachments = {
        for (final field in (json['anexos'] as Map<String, dynamic>).entries)
          AttachmentKind.values.firstWhere((kind) => kind.path == field.key):
              Attachment.fromJson(field.value as Map<String, dynamic>),
      };

  /// Dados do produto exibidos no cardápio.
  final Product product;

  /// Anexos já enviados por esta conta, por tipo.
  final Map<AttachmentKind, Attachment> attachments;
}

/// Dados da conta autenticada.
class StaffProfile {
  /// Lê o perfil devolvido pelo cadastro, login ou `/auth/perfil`.
  StaffProfile.fromJson(Map<String, dynamic> json)
    : email = json['email'] as String,
      canUpload = json['perfil'] == 'funcionario';

  /// E-mail da conta conectada.
  final String email;

  /// `true` para o perfil `funcionario`; `consulta` só visualiza.
  final bool canUpload;
}

/// Falha de uma chamada à API, com o código HTTP quando houve resposta.
class StaffApiError implements Exception {
  /// Cria o erro com o status HTTP (ou `null`) e a mensagem para a tela.
  const StaffApiError(this.status, this.message);

  /// Código HTTP; `null` quando não houve resposta.
  final int? status;

  /// Mensagem pronta para mostrar à pessoa.
  final String message;

  @override
  String toString() => status == null ? message : 'HTTP $status · $message';
}

/// Centraliza os pedidos à API para as telas receberem dados e erros já
/// interpretados.
class StaffApi {
  /// Cria o cliente HTTP.
  ///
  /// O endereço vem de `--dart-define=STAFF_API_URL=...`. [adapter] permite que
  /// os testes respondam às requisições sem acessar a rede.
  StaffApi({HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          baseUrl: const String.fromEnvironment(
            'STAFF_API_URL',
            defaultValue:
                'https://lanche-facil-etapa3.mateus2002ns.workers.dev',
          ),
          // Limites de espera para o app não ficar travado sem resposta.
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 25),
          sendTimeout: const Duration(seconds: 25),
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;

  /// O mesmo formulário escolhe a rota de cadastro ou login. As duas emitem um token.
  ///
  /// No cadastro, [viewer] cria uma conta de consulta, que não envia arquivos.
  Future<({String token, StaffProfile profile})> signIn(
    String email,
    String password, {
    required bool signup,
    bool viewer = false,
  }) async {
    final data = await _call(
      () => _dio.post<Map<String, dynamic>>(
        signup ? '/auth/cadastro' : '/auth/login',
        data: {
          'email': email,
          'senha': password,
          if (signup && viewer) 'perfil': 'consulta',
        },
      ),
    );
    return (
      token: data['token'] as String,
      profile: StaffProfile.fromJson(data),
    );
  }

  /// Valida um token guardado com `GET /auth/perfil`.
  Future<StaffProfile> profile(String token) async {
    final data = await _call(
      () => _dio.get<Map<String, dynamic>>(
        '/auth/perfil',
        options: _bearer(token),
      ),
    );
    return StaffProfile.fromJson(data);
  }

  /// Revoga o token no servidor.
  Future<void> logout(String token) async {
    await _call(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/logout',
        options: _bearer(token),
      ),
    );
  }

  /// Lista os produtos do cardápio e seus anexos.
  Future<List<CatalogEntry>> catalog(String token) async {
    final data = await _call(
      () => _dio.get<List<dynamic>>('/produtos', options: _bearer(token)),
    );
    // Converte cada item do JSON em um objeto usado pelas telas.
    return data
        .map((item) => CatalogEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Envia os bytes no campo multipart 'arquivo'. O Dio informa quantos bytes foram transmitidos.
  Future<Attachment> upload(
    String token,
    String productId,
    AttachmentKind kind,
    String filename,
    Uint8List bytes,
    ProgressCallback onProgress,
  ) async {
    final data = await _call(
      () => _dio.post<Map<String, dynamic>>(
        _attachmentPath(productId, kind),
        // O envio espera mais que as outras chamadas: 1 MiB demora em rede lenta.
        options: _bearer(token)
          ..sendTimeout = const Duration(seconds: 90)
          ..receiveTimeout = const Duration(seconds: 90),
        // O Dio monta o multipart e define o separador entre as partes da requisição.
        data: FormData.fromMap({'arquivo': _chunkedFile(bytes, filename)}),
        onSendProgress: onProgress,
      ),
    );
    return Attachment.fromJson(data);
  }

  /// Baixa os bytes do anexo atual de um produto.
  Future<Uint8List> download(
    String token,
    String productId,
    AttachmentKind kind,
  ) async {
    final bytes = await _call(
      () => _dio.get<List<int>>(
        _attachmentPath(productId, kind),
        options: _bearer(token)..responseType = ResponseType.bytes,
      ),
    );
    return Uint8List.fromList(bytes);
  }

  String _attachmentPath(String productId, AttachmentKind kind) =>
      '/produtos/${Uri.encodeComponent(productId)}/anexos/${kind.path}';

  // Apresenta o token da sessão no cabeçalho exigido pelas rotas protegidas.
  Options _bearer(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  // Registra apenas os dados necessários para identificar a resposta no console.
  void _logHttp(RequestOptions request, int? status) {
    if (!kIsWeb) return;
    final result = status == null ? 'sem resposta HTTP' : 'HTTP $status';
    debugPrint(
      '[Lanche Fácil] ${request.method} ${request.uri.path} → $result',
    );
  }

  // Preserva o status HTTP e transforma falhas da API em mensagens para a interface.
  Future<T> _call<T>(Future<Response<T>> Function() send) async {
    try {
      final response = await send();
      _logHttp(response.requestOptions, response.statusCode);
      final data = response.data;
      if (data == null) {
        throw const StaffApiError(null, 'Resposta vazia da API.');
      }
      return data;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      _logHttp(error.requestOptions, status);
      final data = error.response?.data;
      if (data is Map && data['erro'] is String) {
        throw StaffApiError(status, data['erro'] as String);
      }
      throw StaffApiError(status, httpErrorMessage(status));
    }
  }
}

// Entrega o arquivo ao Dio em blocos de 16 KiB. O progresso é informado a cada
// bloco; com o arquivo inteiro de uma vez, o percentual saltaria de 0 a 100.
MultipartFile _chunkedFile(Uint8List bytes, String filename) {
  const size = 16 * 1024;
  return MultipartFile.fromStream(
    () => Stream.fromIterable([
      for (var start = 0; start < bytes.length; start += size)
        Uint8List.sublistView(
          bytes,
          start,
          start + size < bytes.length ? start + size : bytes.length,
        ),
    ]),
    bytes.length,
    filename: filename,
  );
}
