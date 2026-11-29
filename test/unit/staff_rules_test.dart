import 'package:flutter_test/flutter_test.dart';
import 'package:lanche_facil/staff/staff_rules.dart';

// Etapa 1 da apostila: testes das regras, sem tela, rede ou aparelho.
// Cada grupo cobre cenários válidos, de limite e inválidos.
void main() {
  group('Validação do arquivo antes do envio', () {
    String? check(String name, int size, [AttachmentKind? kind]) =>
        validateAttachment(
          name: name,
          size: size,
          kind: kind ?? AttachmentKind.photo,
        );

    test('cenário válido: PNG, JPG, JPEG e PDF no tipo correto', () {
      expect(check('foto.png', 2000), isNull);
      expect(check('foto.JPG', 2000), isNull);
      expect(check('foto.jpeg', 2000), isNull);
      expect(check('ficha.pdf', 2000, AttachmentKind.sheet), isNull);
    });

    test('cenário de limite: exatamente 1 MiB passa e 1 byte a mais não', () {
      expect(check('foto.png', maxUploadBytes), isNull);
      expect(check('foto.png', maxUploadBytes + 1), contains('limite'));
      expect(check('foto.png', 1), isNull);
    });

    test('cenário de limite: nome com 160 e 161 caracteres', () {
      expect(check('${'a' * 156}.png', 10), isNull);
      expect(check('${'a' * 157}.png', 10), isNotNull);
    });

    test('cenário inválido: arquivo vazio', () {
      expect(check('foto.png', 0), 'O arquivo está vazio.');
    });

    test('cenário inválido: formato não aceito ou no tipo errado', () {
      expect(check('planilha.xlsx', 10), isNotNull);
      expect(check('sem_extensao', 10), isNotNull);
      expect(check('ficha.pdf', 10), isNotNull);
      expect(check('foto.png', 10, AttachmentKind.sheet), isNotNull);
    });
  });

  group('Validação do login', () {
    test('aceita e-mail válido e recusa os incompletos', () {
      expect(validateEmail(' pessoa@exemplo.test '), isNull);
      expect(validateEmail('pessoa@exemplo'), isNotNull);
      expect(validateEmail(''), isNotNull);
      expect(validateEmail(null), isNotNull);
    });

    test('senha deve ter de 8 a 128 caracteres', () {
      expect(validatePassword('1234567'), isNotNull);
      expect(validatePassword('12345678'), isNull);
      expect(validatePassword('a' * 128), isNull);
      expect(validatePassword('a' * 129), isNotNull);
    });
  });

  group('Progresso, tamanho e mensagens HTTP', () {
    test('o progresso fica entre 0 e 1', () {
      expect(uploadFraction(0, 100), 0);
      expect(uploadFraction(50, 100), 0.5);
      expect(uploadFraction(120, 100), 1);
      expect(uploadFraction(10, -1), 0);
    });

    test('formata bytes e KiB', () {
      expect(formatSize(512), '512 B');
      expect(formatSize(1536), '1.5 KiB');
    });

    test('401, 403, erro do servidor e falta de conexão', () {
      expect(httpErrorMessage(401), contains('sessão expirou'));
      expect(httpErrorMessage(403), contains('permissão'));
      expect(httpErrorMessage(503), contains('indisponível'));
      expect(httpErrorMessage(null), contains('conexão'));
    });
  });
}
