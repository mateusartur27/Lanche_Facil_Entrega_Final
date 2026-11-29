import 'package:flutter_test/flutter_test.dart';
import 'package:lanche_facil/staff/staff_rules.dart';

// Testes das regras de negócio, sem tela, rede ou aparelho. Cada regra tem
// cenários válido, de limite e inválido, e nenhum teste depende de outro.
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

    test('cenário válido: PDF de 1 MB (1.000.000 bytes)', () {
      // Preparação
      const size = 1000 * 1000;
      // Execução
      final problem = check('ficha.pdf', size, AttachmentKind.sheet);
      // Verificação
      expect(problem, isNull);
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
    test(
      'cenário válido: e-mail completo e senha com 8 caracteres ou mais',
      () {
        expect(validateEmail(' pessoa@exemplo.test '), isNull);
        expect(validatePassword('abcdefghij'), isNull);
      },
    );

    test('cenário de limite: senha com 7, 8, 128 e 129 caracteres', () {
      expect(validatePassword('a' * 7), isNotNull);
      expect(validatePassword('a' * 8), isNull);
      expect(validatePassword('a' * 128), isNull);
      expect(validatePassword('a' * 129), isNotNull);
    });

    test('cenário inválido: e-mail incompleto, vazio ou ausente', () {
      expect(validateEmail('pessoa@exemplo'), isNotNull);
      expect(validateEmail(''), isNotNull);
      expect(validateEmail(null), isNotNull);
      expect(validatePassword(null), isNotNull);
    });
  });

  group('Mensagens para os códigos HTTP', () {
    test('cenário válido: 401 e 403 têm mensagens próprias', () {
      expect(httpErrorMessage(401), contains('sessão expirou'));
      expect(httpErrorMessage(403), contains('permissão'));
    });

    test('cenário de limite: 500 é erro do servidor e 499 não', () {
      expect(httpErrorMessage(500), contains('indisponível'));
      expect(httpErrorMessage(499), isNot(contains('indisponível')));
    });

    test('cenário inválido: sem resposta ou código desconhecido', () {
      expect(httpErrorMessage(null), contains('conexão'));
      expect(httpErrorMessage(418), contains('Falha de comunicação'));
    });
  });

  group('Progresso e tamanho exibidos', () {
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
  });
}
