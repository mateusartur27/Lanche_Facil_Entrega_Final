# Lanche Fácil — Gestão do Cardápio (Entrega Final)

Aplicativo Flutter da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas, na Faculdade FANS. O funcionário entra com e-mail e senha, consulta os produtos e envia fotos e fichas técnicas para uma API real. O Android exibe uma notificação local quando a API confirma o envio.

Esta entrega reúne os 13 requisitos do trabalho da Etapa 3 e o que pede a apostila de **Testes de Software e Documentação Técnica**: testes unitários, teste de integração e documentação.

## Funcionalidades

- Cadastro e login com e-mail e senha, com token de acesso (Bearer).
- Sessão guardada no armazenamento seguro do Android e logout com revogação no servidor.
- Dois perfis: **funcionário** envia arquivos; **consulta** apenas visualiza (o upload recebe HTTP 403).
- Seleção de PNG, JPG (foto) ou PDF (ficha técnica) de até 1 MiB, com nome e tamanho antes do envio.
- Upload `multipart/form-data` com barra de progresso.
- Notificação local de envio concluído.
- Download da ficha técnica.

## Tecnologias e versões

| Item | Versão ou escolha |
|---|---|
| Flutter / Dart | 3.41.9 / 3.11 |
| Java | JDK 17 |
| Android | SDK 36 |
| HTTP e upload | `dio` ^5.9 |
| Seleção de arquivos | `file_picker` ^12.3 |
| Notificação local | `flutter_local_notifications` 19.5.0 |
| Token | `flutter_secure_storage` ^10 |
| Testes | `flutter_test` e `integration_test` |
| Backend | Cloudflare Workers com banco D1 |

## Como executar

1. Instale o Flutter 3.41.9, o JDK 17 e o Android SDK. Confira com `flutter doctor`.
2. Clone o repositório:

   ```bash
   git clone https://github.com/mateusartur27/Lanche_Facil_Entrega_Final.git
   cd Lanche_Facil_Entrega_Final
   ```

3. Baixe as dependências: `flutter pub get`
4. Inicie um emulador ou conecte um celular com depuração USB e execute: `flutter run`

Para ver no navegador: `flutter run -d chrome`. No navegador o token fica só em memória e não há notificação local; avalie o trabalho no Android.

Se preferir não compilar, baixe o APK em [Releases](../../releases/latest).

### Configuração da API

O app usa por padrão a API publicada em `https://lanche-facil-etapa3.mateus2002ns.workers.dev`, sem nenhuma configuração. Para apontar para outro endereço:

```bash
flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

Cadastre-se pelo próprio app com um e-mail fictício, como `avaliacao.seunome@exemplo.test`, e uma senha de 8 a 128 caracteres. Não há confirmação por e-mail. A conta de consulta, usada para testar o bloqueio, é `consulta@lanchefacil.test` com a senha `ConsultaFANS2026!` (conta de demonstração, sem dados reais).

## Como gerar o APK

1. Rode `flutter doctor` e confira a seção **Android toolchain**. Se houver licenças pendentes: `flutter doctor --android-licenses`.
2. Na raiz do projeto (onde está o `pubspec.yaml`):

   ```bash
   flutter pub get
   flutter build apk --release
   ```

3. O arquivo sai em `build/app/outputs/flutter-apk/app-release.apk`.
4. Instale no aparelho:
   - com cabo e depuração USB: `adb install -r build/app/outputs/flutter-apk/app-release.apk`;
   - ou copie o arquivo para o celular, abra-o e autorize a instalação por essa origem.

Opcional: `flutter build apk --release --split-per-abi` gera um APK menor por arquitetura (use o `app-arm64-v8a-release.apk` na maioria dos celulares).

O APK de avaliação é assinado com a chave de depuração. Se já houver instalada uma versão assinada com outra chave, desinstale-a antes.

Cada envio para a branch `main` também compila o APK no GitHub Actions (aba **Actions** → execução mais recente → artefato `lanche-facil-apk`).

## Como executar os testes

| Tipo | Comando | Precisa de aparelho? |
|---|---|---|
| Unitários e de interface | `flutter test` | Não |
| Integração | `flutter test integration_test/app_test.dart` | Sim, emulador ou celular Android |
| API real (HTTP) | `node test/staff_api_smoke.mjs` | Não (Node.js 22 e internet) |
| Análise estática | `flutter analyze` | Não |

| Arquivo | O que verifica |
|---|---|
| [staff_rules_test.dart](test/unit/staff_rules_test.dart) | Regras sem interface, com cenários válidos, de limite e inválidos: arquivo, e-mail, senha, progresso e mensagens HTTP. |
| [staff_api_test.dart](test/unit/staff_api_test.dart) | Login, cabeçalho Bearer, POST multipart, progresso, 401, 403 e revogação no logout. |
| [staff_app_test.dart](test/widget/staff_app_test.dart) | Telas: validação dos campos, limite de tamanho, bloqueio 403 e volta ao login no 401. |
| [app_test.dart](integration_test/app_test.dart) | Fluxo completo no Android: login → seleção → upload → notificação → reabertura → logout. |
| [staff_api_smoke.mjs](test/staff_api_smoke.mjs) | A API publicada, de ponta a ponta, com contas fictícias novas. |

Os testes do Flutter usam um [servidor de teste em memória](test/support/fake_staff_server.dart), para não depender da internet. O cliente HTTP do app é o real. As requisições reais são verificadas pelo `staff_api_smoke.mjs` e pelo roteiro manual abaixo.

## Roteiro de testes

### Parte 1 — Testes automatizados

| Nº | O que executar | Resultado esperado |
|---|---|---|
| A1 | `flutter pub get` e `flutter analyze` | `No issues found!` |
| A2 | `flutter test` | `All tests passed!` |
| A3 | Com o emulador aberto, `flutter test integration_test/app_test.dart` | `All tests passed!` |
| A4 | `node test/staff_api_smoke.mjs` | Lista de status 200, 400, 401, 403, 404, 413 e 415 e a mensagem `Fluxo de autenticação, autorização e arquivos verificado.` |
| A5 | `dart doc` | Documentação HTML gerada em `doc/api/index.html` |

### Parte 2 — Roteiro manual no Android

Separe uma foto PNG ou JPG e um PDF de até **1 MiB** e um arquivo acima de 1 MiB. Para enviar arquivos ao emulador, arraste-os para a janela dele ou use `adb push foto.png /sdcard/Download/`.

| Passo | O que fazer | Resultado esperado | Requisitos |
|---|---|---|---|
| **1. Campos** | Toque em **Entrar** com os campos vazios. | Mensagens de e-mail e senha; nada é enviado. | 01 |
| **2. Cadastro e login** | Toque em **Criar conta** e cadastre um e-mail de teste. Toque em **Sair**, tente uma senha errada e depois a certa. | O cadastro entra na hora. Senha errada mostra **HTTP 401**. Com a certa, aparece **Perfil de funcionário** e o cardápio. | 01, 02, 11 |
| **3. Sessão guardada** | Feche o app pela tela de recentes e abra de novo. | Abre a gestão sem pedir senha. | 03, 04 |
| **4. Permissão** | Abra um produto e toque em **Ativar notificações**; conceda a permissão. | Aparece **Notificações ativadas.** | 12 |
| **5. Validação** | Olhe o botão **Enviar** sem escolher arquivo. Depois selecione o arquivo acima de 1 MiB. | Botão desabilitado. Aviso de limite e envio continua bloqueado. | 08 |
| **6. Foto** | Em **Foto do produto**, selecione o PNG/JPG, confira nome e tamanho e toque em **Enviar**. Abra as notificações. | Barra de progresso, **Arquivo salvo no servidor.**, foto no produto e notificação **Arquivo enviado com sucesso**. | 04, 06, 07, 09, 10, 11, 12 |
| **7. Ficha técnica** | Selecione **Ficha técnica**, envie um PDF e depois toque no ícone de baixar. | A ficha aparece pelo nome, o PDF baixado é o enviado e há nova notificação. | 06, 09, 12 |
| **8. Controle de acesso** | Saia e entre com a conta de consulta. Selecione um arquivo válido e toque em **Enviar**. | Aparece **Perfil de consulta** e o envio retorna **HTTP 403**. Nada é salvo. | 05, 11 |
| **9. Logout** | Toque em **Sair**, use o botão Voltar e reabra o app. | Fica na tela de login. | 13 |
| **10. Persistência no servidor** | Entre com a conta do passo 2 e abra o produto. | Foto e ficha continuam lá. | 09 |

A barra de progresso é rápida em redes boas; um arquivo próximo de 1 MiB numa rede lenta facilita a observação. O token expira em 24 horas: depois disso, a próxima ação responde 401 e o app volta ao login.

No navegador, **F12 → Console**, filtre por `[Lanche Fácil]` para ver método, rota e status de cada resposta.

## Onde encontrar cada requisito

| Nº | Requisito | Implementação | Teste automatizado |
|---|---|---|---|
| 01 | Tela de login | [staff_app.dart](lib/staff/staff_app.dart) | interface, integração |
| 02 | Autenticação por token | [staff_api.dart](lib/staff/staff_api.dart), [session.js](cloudflare-api/src/session.js) | unitário, API |
| 03 | Armazenamento do token | [staff_app.dart](lib/staff/staff_app.dart) | integração |
| 04 | `Authorization: Bearer` | [staff_api.dart](lib/staff/staff_api.dart) | unitário, integração |
| 05 | Controle de acesso | [session.js](cloudflare-api/src/session.js), [catalog.js](cloudflare-api/src/catalog.js) | unitário, interface, API |
| 06 | Seleção de PDF, PNG e JPG | [staff_file.dart](lib/staff/staff_file.dart) | unitário; seletor real no roteiro manual |
| 07 | Nome e tamanho do arquivo | [staff_product.dart](lib/staff/staff_product.dart) | integração |
| 08 | Validação de seleção e tamanho | [staff_rules.dart](lib/staff/staff_rules.dart), [catalog.js](cloudflare-api/src/catalog.js) | unitário, interface, API |
| 09 | POST multipart/form-data | [staff_api.dart](lib/staff/staff_api.dart) | unitário, API |
| 10 | Progresso do upload | [staff_product.dart](lib/staff/staff_product.dart) | unitário; barra no roteiro manual |
| 11 | HTTP 200, 401 e 403 | [staff_api.dart](lib/staff/staff_api.dart), [index.js](cloudflare-api/src/index.js) | unitário, interface, API |
| 12 | Notificação local | [staff_notifications.dart](lib/staff/staff_notifications.dart) | integração (chamada); aviso real no roteiro manual |
| 13 | Logout | [staff_app.dart](lib/staff/staff_app.dart), [session.js](cloudflare-api/src/session.js) | unitário, integração, API |

## Onde encontrar o que pede a apostila

| Item | Onde |
|---|---|
| Regra de negócio testável sem interface | [staff_rules.dart](lib/staff/staff_rules.dart) |
| Testes unitários (válido, limite e inválido) | [test/unit](test/unit) |
| Teste de integração de um fluxo importante | [integration_test](integration_test) |
| Comentários de documentação `///` e `dart doc` | [lib](lib) |
| README com objetivo, execução, testes, pastas e serviços | este arquivo |
| Documentação da API | seção abaixo |

## API

Endereço base: `https://lanche-facil-etapa3.mateus2002ns.workers.dev`. As rotas protegidas exigem `Authorization: Bearer <token>`.

| Método e rota | Envio | Resposta de sucesso (200) | Erros |
|---|---|---|---|
| `POST /auth/cadastro` | JSON `{email, senha}` | `{token, email, perfil}` | 400, 409, 429 |
| `POST /auth/login` | JSON `{email, senha}` | `{token, email, perfil}` | 400, 401, 429 |
| `GET /auth/perfil` | Bearer | `{email, perfil}` | 401 |
| `POST /auth/logout` | Bearer | `{encerrada: true}` | 401 |
| `GET /produtos` | Bearer | lista de produtos com `anexos` | 401 |
| `POST /produtos/{id}/anexos/{foto\|ficha}` | Bearer, multipart, campo `arquivo` | `{nome, tamanho}` | 400, 401, 403, 404, 413, 415 |
| `GET /produtos/{id}/anexos/{foto\|ficha}` | Bearer | bytes do arquivo | 401, 404 |

Os erros vêm como `{"erro": "mensagem"}`. As senhas são derivadas com PBKDF2 e sal aleatório; o servidor guarda apenas o hash do token, que expira em 24 horas.

### Backend local (opcional)

Em `cloudflare-api`, com Node.js 22 ou superior:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev
```

Na raiz, use `flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787` (emulador). Para criar o perfil de consulta local, cadastre a conta no app e rode em `cloudflare-api`:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --command "UPDATE usuarios SET perfil = 'consulta' WHERE email = 'consulta@lanchefacil.test'"
```

## Organização

| Pasta ou arquivo | Conteúdo |
|---|---|
| `lib/main.dart` | Entrada do app e tema |
| `lib/staff/` | Telas (`staff_app`, `staff_catalog`, `staff_product`), serviços (`staff_api`, `staff_notifications`, `staff_file`) e regras (`staff_rules`) |
| `lib/models/` | Modelo de produto |
| `lib/config/` | Tema |
| `test/` | Testes unitários, de interface, servidor de teste e teste da API real |
| `integration_test/` | Teste de integração |
| `cloudflare-api/` | API REST e esquema do banco |
| `android/`, `web/` | Plataformas |

## Autores

Rafael Araújo Nascimento e Mateus Artur Santos — Faculdade FANS.
