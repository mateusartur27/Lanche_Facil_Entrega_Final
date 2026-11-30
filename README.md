# Lanche Fácil — Gestão do Cardápio

Aplicativo Flutter que se comunica com uma API REST real, com autenticação por token, upload de arquivos e notificação local. Trabalho Final de Conclusão da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas (Faculdade FANS).

## Tema e objetivo

- **Tema:** loja/catálogo — gestão do cardápio de uma lanchonete.
- **Objetivo:** permitir que a equipe mantenha o cardápio ilustrado e documentado: o funcionário entra com e-mail e senha, consulta os produtos, envia arquivos para uma API real e é avisado quando o envio termina.
- **O que o arquivo enviado representa:** a **foto do produto** (PNG ou JPG), que ilustra o item no cardápio, e a **ficha técnica** (PDF), com as informações de preparo e composição do produto.

## Funcionalidades

- Criar conta, entrar e sair. Código: [entrar](lib/staff/staff_app.dart#L85-L115) · [requisição](lib/staff/staff_api.dart#L98-L121) · [sair](lib/staff/staff_app.dart#L117-L152) · [servidor](cloudflare-api/src/session.js#L22-L70)
- Continuar conectado ao fechar e abrir o app. Código: [sessão guardada](lib/staff/staff_app.dart#L53-L83)
- Consultar os produtos do cardápio. Código: [tela](lib/staff/staff_catalog.dart#L58-L77) · [requisição](lib/staff/staff_api.dart#L144-L153) · [servidor](cloudflare-api/src/catalog.js#L11-L26)
- Enviar a foto (PNG ou JPG) e a ficha técnica (PDF) de um produto, com até 1 MiB (1.048.576 bytes, inclusive). Código: [validação](lib/staff/staff_rules.dart#L50-L69) · [tela](lib/staff/staff_product.dart#L142-L187) · [requisição](lib/staff/staff_api.dart#L155-L177) · [servidor](cloudflare-api/src/catalog.js#L28-L69)
- Ver a foto e baixar a ficha técnica de cada produto, inclusive as enviadas por outras contas (vale o envio mais recente). Código: [foto](lib/staff/staff_product.dart#L91-L106) · [ficha](lib/staff/staff_product.dart#L189-L217) · [requisição](lib/staff/staff_api.dart#L179-L192)
- Receber uma notificação quando o envio termina. Código: [notificação](lib/staff/staff_notifications.dart#L40-L71)
- Dois perfis, escolhidos no cadastro: **funcionário** envia arquivos; **consulta** apenas visualiza. Código: [cadastro](lib/staff/staff_app.dart#L336-L350) · [permissão no servidor](cloudflare-api/src/catalog.js#L29-L32)

## Tecnologias, dependências e versões

| Recurso | Tecnologia | Versão | No código |
|---|---|---|---|
| Framework e linguagem | Flutter e Dart | 3.41.9 e 3.11 | [entrada do app](lib/main.dart#L6-L18) |
| Comunicação HTTP e upload `multipart/form-data` | `dio` | 5.11.1 | [cliente da API](lib/staff/staff_api.dart#L72-L230) |
| Seleção de arquivos | `file_picker` | 12.3.0 | [seletor](lib/staff/staff_file.dart#L28-L40) |
| Notificações locais | `flutter_local_notifications` | 19.5.0 | [serviço](lib/staff/staff_notifications.dart#L4-L72) |
| Armazenamento seguro do token (Bearer) | `flutter_secure_storage` | 10.3.4 | [gravação do token](lib/staff/staff_app.dart#L85-L115) |
| Testes unitários | `flutter_test` | SDK do Flutter | [regras](test/unit/staff_rules_test.dart) · [API](test/unit/staff_api_test.dart) |
| Testes de integração | `integration_test` | SDK do Flutter | [fluxo](integration_test/app_test.dart) · [API local](integration_test/api_local_test.dart) |
| API REST | Cloudflare Workers e banco D1 | Wrangler 4.54.0 | [rotas](cloudflare-api/src/index.js#L5-L50) |
| Compilação Android | JDK e Android SDK | JDK 17 | [build.gradle.kts](android/app/build.gradle.kts) |

A lista completa de dependências está em [pubspec.yaml](pubspec.yaml).

## Instalação e execução

### Aplicativo

**Você precisa de:** Flutter 3.41.9, JDK 17 e Android SDK. Confira com `flutter doctor`; se houver licenças pendentes, rode `flutter doctor --android-licenses`.

Com um emulador aberto ou celular conectado com depuração USB:

```bash
git clone https://github.com/mateusartur27/Lanche_Facil_Entrega_Final.git
cd Lanche_Facil_Entrega_Final
flutter pub get
flutter run
```

### Como criar uma conta

Não há conta pronta nem confirmação por e-mail: cada pessoa cria a sua no próprio app, e ela entra na hora. É preciso ter internet.

1. Toque em **Criar conta**.
2. Digite um e-mail (pode ser inventado) e uma senha de 8 caracteres ou mais.
3. Escolha o tipo de conta:
   - **funcionário** (envia arquivos): deixe a caixa **Conta de consulta** desmarcada;
   - **consulta** (só visualiza): marque a caixa **Conta de consulta**.
4. Toque em **Cadastrar e entrar**.

### Gerar o APK

Na pasta do projeto, depois do `flutter pub get`:

```bash
flutter build apk --release
```

O APK é criado em `build/app/outputs/flutter-apk/app-release.apk`.

**Para instalar:**

- com o celular no cabo (depuração USB) ou um emulador aberto: `flutter install --release`;
- sem cabo: copie o APK para o celular, abra o arquivo e autorize a instalação.

O APK é assinado com a chave de depuração. Se já houver uma versão assinada com outra chave, desinstale antes.

### API

O app já usa a API publicada, então não é preciso instalar nada para executá-lo. O código dela está em [cloudflare-api](cloudflare-api). Para rodá-la no computador (Node.js 22), dentro dessa pasta:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev --port 8787
```

## Configurações

- **Endereço da API:** `https://lanche-facil-etapa3.mateus2002ns.workers.dev` (padrão), definido em [StaffApi](lib/staff/staff_api.dart#L75-L94).
- Para usar outro, passe `--dart-define=STAFF_API_URL=<endereço>`. Com a API local e o emulador:

```bash
flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

- Não há senhas, chaves ou variáveis de ambiente para configurar.

## Como executar os testes

Testes unitários e de tela (sem aparelho):

```bash
flutter test
```

Teste de integração, com emulador aberto ou celular conectado:

```bash
flutter test integration_test/app_test.dart
```

O teste de integração contra a API local está [explicado aqui](docs/TESTES.md#3-como-executar).

Arquivos prontos para testar o limite no aparelho: [`foto-exatamente-1mib.png`](docs/arquivos-teste/foto-exatamente-1mib.png) e [`ficha-exatamente-1mib.pdf`](docs/arquivos-teste/ficha-exatamente-1mib.pdf) (aceitos) e [`foto-1mib-mais-1-byte.png`](docs/arquivos-teste/foto-1mib-mais-1-byte.png) (recusado).

## Organização do projeto

Cada nome abre o trecho comentado.

- [`lib/main.dart`](lib/main.dart#L6-L18) — entrada do app
- [`lib/staff/staff_app.dart`](lib/staff/staff_app.dart#L10-L27) — login, sessão e logout
- [`lib/staff/staff_catalog.dart`](lib/staff/staff_catalog.dart#L8-L45) — cardápio
- [`lib/staff/staff_product.dart`](lib/staff/staff_product.dart#L9-L42) — detalhe do produto e envio de arquivos
- [`lib/staff/staff_api.dart`](lib/staff/staff_api.dart#L72-L230) — comunicação com a API
- [`lib/staff/staff_notifications.dart`](lib/staff/staff_notifications.dart#L4-L72) — notificação local
- [`lib/staff/staff_file.dart`](lib/staff/staff_file.dart#L28-L40) — seleção de arquivos
- [`lib/staff/staff_rules.dart`](lib/staff/staff_rules.dart#L50-L69) — regras de validação, testadas sem tela
- [`lib/config/theme.dart`](lib/config/theme.dart#L3-L122) e [`lib/models/`](lib/models/product.dart) — tema visual e modelo de produto
- [`test/`](test) e [`integration_test/`](integration_test) — testes
- [`docs/`](docs) — documentação, evidências e arquivos de teste
- [`cloudflare-api/`](cloudflare-api) — servidor: [rotas](cloudflare-api/src/index.js#L5-L50) · [sessões](cloudflare-api/src/session.js#L72-L85) · [arquivos](cloudflare-api/src/catalog.js#L28-L69)
- [`assets/`](assets) — ícone e imagem do app
- [`android/`](android) e [`web/`](web) — configuração de cada plataforma

## Alunos e autores

- Rafael Araújo Nascimento
- Mateus Artur Santos

## Documentação

- [Documentação de testes](docs/TESTES.md): estratégia, ambiente, casos, evidências, resultados e limitações.
- [Documentação da API](docs/API.md): endpoints, parâmetros, respostas, status e autenticação.
- [Atendimento ao enunciado](docs/REQUISITOS.md): os 13 requisitos e o fluxo, com links para o código.
- [Roteiro de testes](docs/ROTEIRO.md): passo a passo para conferir o app.
