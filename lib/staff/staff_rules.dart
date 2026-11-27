/// Regras de negócio da gestão do cardápio.
///
/// São funções puras: não dependem de tela, rede ou plugin, e por isso podem ser
/// verificadas com testes unitários (`test/unit/staff_rules_test.dart`).
library;

/// Tamanho máximo de um anexo definido pelo grupo: 1 MiB.
const int maxUploadBytes = 1024 * 1024;

/// Maior nome de arquivo aceito pela API.
const int maxFileNameLength = 160;

/// Tipos de anexo aceitos, com o trecho da rota, o rótulo e as extensões.
enum AttachmentKind {
  /// Foto do produto em PNG ou JPG.
  photo('foto', 'Foto do produto', ['png', 'jpg', 'jpeg']),

  /// Ficha técnica em PDF.
  sheet('ficha', 'Ficha técnica', ['pdf']);

  const AttachmentKind(this.path, this.label, this.extensions);

  /// Último trecho da rota `/produtos/{id}/anexos/{path}`.
  final String path;

  /// Nome mostrado na interface e na notificação.
  final String label;

  /// Extensões que o seletor de arquivos oferece, em minúsculas.
  final List<String> extensions;
}

/// Retorna a mensagem de erro do e-mail, ou `null` quando ele é válido.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.length > 254 ||
      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Informe um e-mail válido.';
  }
  return null;
}

/// Retorna a mensagem de erro da senha, ou `null` quando ela tem de 8 a 128
/// caracteres.
String? validatePassword(String? value) {
  final length = value?.length ?? 0;
  return length < 8 || length > 128 ? 'Use de 8 a 128 caracteres.' : null;
}

/// Confere um arquivo antes do envio.
///
/// [name] é o nome com extensão, [size] o tamanho em bytes e [kind] o tipo de
/// anexo escolhido. Retorna `null` quando o arquivo pode ser enviado, ou a
/// mensagem que explica a recusa.
String? validateAttachment({
  required String name,
  required int size,
  required AttachmentKind kind,
}) {
  if (size <= 0) return 'O arquivo está vazio.';
  if (size > maxUploadBytes) return 'O arquivo excede o limite de 1 MiB.';
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (!kind.extensions.contains(extension) || name.length > maxFileNameLength) {
    return 'Escolha um arquivo em um dos formatos indicados e com nome de até '
        '$maxFileNameLength caracteres.';
  }
  return null;
}

/// Converte bytes transmitidos em uma fração de 0 a 1 para a barra de progresso.
///
/// Um [total] desconhecido (zero ou negativo) é tratado como início do envio.
double uploadFraction(int sent, int total) =>
    total <= 0 ? 0 : (sent / total).clamp(0.0, 1.0).toDouble();

/// Formata um tamanho em bytes para leitura: `512 B` ou `1.5 KiB`.
String formatSize(int bytes) =>
    bytes < 1024 ? '$bytes B' : '${(bytes / 1024).toStringAsFixed(1)} KiB';

/// Mensagem padrão para um código HTTP quando a API não envia a própria.
///
/// [status] é `null` quando não houve resposta (sem conexão, por exemplo).
String httpErrorMessage(int? status) => switch (status) {
  401 => 'Sua sessão expirou. Entre novamente.',
  403 => 'Seu perfil não tem permissão para esta operação.',
  404 => 'Arquivo ou produto não encontrado.',
  413 => 'O arquivo excede o limite de 1 MiB.',
  429 => 'Muitas tentativas. Aguarde um minuto.',
  int code when code >= 500 => 'O servidor está indisponível. Tente novamente.',
  _ => 'Falha de comunicação. Verifique a conexão e tente novamente.',
};
