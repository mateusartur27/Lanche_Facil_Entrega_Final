# Lanche Fácil — Gestão do Cardápio

Aplicativo Flutter que se comunica com uma API REST real, com autenticação por token, upload de arquivos e notificação local. Trabalho Final de Conclusão da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas (Faculdade FANS).

## Tema e objetivo

- **Tema:** loja/catálogo — gestão do cardápio de uma lanchonete.
- **Objetivo:** permitir que a equipe mantenha o cardápio ilustrado e documentado: o funcionário entra com e-mail e senha, consulta os produtos, envia arquivos para uma API real e é avisado quando o envio termina.
- **O que o arquivo enviado representa:** a **foto do produto** (PNG ou JPG), que ilustra o item no cardápio, e a **ficha técnica** (PDF), com as informações de preparo e composição do produto.

## Funcionalidades

- Criar conta, entrar e sair.
- Continuar conectado ao fechar e abrir o app.
- Consultar os produtos do cardápio.
- Enviar a foto (PNG ou JPG) e a ficha técnica (PDF) de um produto, com até 1 MiB (1.048.576 bytes, inclusive).
- Ver a foto enviada e baixar a ficha técnica.
- Receber uma notificação quando o envio termina.
- Dois perfis, escolhidos no cadastro: **funcionário** envia arquivos; **consulta** apenas visualiza.

## Tecnologias, dependências e versões

| Recurso | Tecnologia | Versão |
|---|---|---|
| Framework e linguagem | Flutter e Dart | 3.41.9 e 3.11 |
| Comunicação HTTP e upload `multipart/form-data` | `dio` | 5.11.1 |
| Seleção de arquivos | `file_picker` | 12.3.0 |
| Notificações locais | `flutter_local_notifications` | 19.5.0 |
| Armazenamento seguro do token (Bearer) | `flutter_secure_storage` | 10.3.4 |
| Testes unitários | `flutter_test` | SDK do Flutter |
| Testes de integração | `integration_test` | SDK do Flutter |
| API REST | Cloudflare Workers e banco D1 | Wrangler 4.54.0 |
| Compilação Android | JDK e Android SDK | JDK 17 |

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

- **Endereço da API:** `https://lanche-facil-etapa3.mateus2002ns.workers.dev` (padrão).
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

## Organização do projeto

- `lib/main.dart` — entrada do app
- `lib/staff/staff_app.dart` — login, sessão e logout
- `lib/staff/staff_catalog.dart` e `staff_product.dart` — cardápio e envio de arquivos
- `lib/staff/staff_api.dart` — comunicação com a API
- `lib/staff/staff_notifications.dart` — notificação local
- `lib/staff/staff_file.dart` — seleção de arquivos
- `lib/staff/staff_rules.dart` — regras de validação, testadas sem tela
- `test/` e `integration_test/` — testes
- `lib/config/theme.dart` e `lib/models/` — tema visual e modelo de produto
- `docs/` — [TESTES.md](docs/TESTES.md), [API.md](docs/API.md), requisitos, roteiro, evidências e arquivos de teste
- `cloudflare-api/` — servidor
- `assets/` — ícone e imagem do app
- `android/` e `web/` — configuração de cada plataforma

## Alunos e autores

- Rafael Araújo Nascimento
- Mateus Artur Santos

## Documentação

- [Documentação de testes](docs/TESTES.md): estratégia, ambiente, casos, evidências, resultados e limitações.
- [Documentação da API](docs/API.md): endpoints, parâmetros, respostas, status e autenticação.
- [Atendimento ao enunciado](docs/REQUISITOS.md): os 13 requisitos e o fluxo, com links para o código.
- [Roteiro de testes](docs/ROTEIRO.md): passo a passo para conferir o app.
