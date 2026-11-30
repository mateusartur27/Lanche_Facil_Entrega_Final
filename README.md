# Lanche Fácil — Gestão do Cardápio

Trabalho Final de Conclusão da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas (Faculdade FANS).

- **Tema:** loja/catálogo — gestão do cardápio de uma lanchonete.
- **Objetivo:** permitir que a equipe mantenha o cardápio ilustrado e documentado: o funcionário entra com e-mail e senha, consulta os produtos, envia arquivos para uma API real e é avisado quando o envio termina.
- **O que o arquivo enviado representa:** a **foto do produto** (PNG ou JPG), que ilustra o item no cardápio, e a **ficha técnica** (PDF), com as informações de preparo e composição do produto.

Documentos: [documentação de testes](docs/TESTES.md) · [documentação da API](docs/API.md)

**Alunos e autores:** Rafael Araújo Nascimento e Mateus Artur Santos.

1. [Requisitos funcionais](#1-requisitos-funcionais)
2. [Tecnologias e recursos](#2-tecnologias-e-recursos)
3. [Fluxo esperado da aplicação](#3-fluxo-esperado-da-aplicação)
4. [Como gerar o APK](#4-como-gerar-o-apk)
5. [Testes e documentação](#5-testes-e-documentação)
6. [Informações adicionais](#6-informações-adicionais)
7. [Roteiro de testes](#7-roteiro-de-testes)

## 1. Requisitos funcionais

Todos os requisitos estão implementados. A coluna **Teste** indica o passo do [roteiro de testes](#7-roteiro-de-testes).

| Nº | Requisito | Como cumprimos | Código | Teste |
|---|---|---|---|---|
| ✅ 01 | **Tela de login:** campos de e-mail e senha para autenticação | Formulário com os dois campos, validados antes do envio; serve para entrar e criar conta (de funcionário ou de consulta) | [Formulário de login](lib/staff/staff_app.dart#L203-L395) | 7, 8 |
| ✅ 02 | **Autenticação por token:** enviar as credenciais a uma API e receber um token | O app envia e-mail e senha; a API confere e devolve um token | [Envio no app](lib/staff/staff_api.dart#L90-L113) · [Emissão na API](cloudflare-api/src/session.js#L62-L70) | 8 |
| ✅ 03 | **Armazenamento do token:** estratégia adequada para dados sensíveis | Token guardado no armazenamento seguro do Android (`flutter_secure_storage`) | [Gravação](lib/staff/staff_app.dart#L85-L115) · [Leitura ao reabrir](lib/staff/staff_app.dart#L53-L83) | 9 |
| ✅ 04 | **Requisições autenticadas:** `Authorization: Bearer` nos endpoints protegidos | Perfil, cardápio, envio, download e logout levam o cabeçalho | [Cabeçalho Bearer](lib/staff/staff_api.dart#L189-L191) · [Validação na API](cloudflare-api/src/session.js#L72-L85) | 9, 13 |
| ✅ 05 | **Controle de acesso** conforme autenticação e permissões | Sem sessão, só aparece o login. A conta de consulta, escolhida no cadastro, não consegue enviar | [Tela conforme a sessão](lib/staff/staff_app.dart#L186-L199) · [Permissão na API](cloudflare-api/src/catalog.js#L29-L32) | 15 |
| ✅ 06 | **Seleção de arquivos** PDF, PNG ou JPG com o seletor do aparelho | Seletor do Android filtrado pelo tipo de anexo | [Seletor](lib/staff/staff_file.dart#L28-L40) · [Formatos aceitos](lib/staff/staff_rules.dart#L13-L31) | 13, 14 |
| ✅ 07 | **Informações do arquivo:** nome e tamanho antes do envio | Aparecem logo abaixo do botão de seleção | [Nome e tamanho](lib/staff/staff_product.dart#L328-L335) | 13 |
| ✅ 08 | **Validação:** impedir envio sem arquivo ou acima do limite | Limite definido: **1 MiB** (1.048.576 bytes). Um arquivo com exatamente esse tamanho é aceito. O botão Enviar fica desabilitado sem arquivo válido; a API também recusa | [Regra](lib/staff/staff_rules.dart#L50-L69) · [Botão](lib/staff/staff_product.dart#L337-L343) · [Na API](cloudflare-api/src/catalog.js#L37-L45) | 11, 12 |
| ✅ 09 | **Upload para API** com `POST` e `multipart/form-data` | Envio no campo `arquivo`; a API grava no banco | [Envio](lib/staff/staff_api.dart#L147-L169) · [Recebimento](cloudflare-api/src/catalog.js#L28-L69) | 13, 14, 17 |
| ✅ 10 | **Progresso do upload:** indicador visual | Barra de progresso com percentual | [Cálculo](lib/staff/staff_product.dart#L148-L153) · [Envio em blocos](lib/staff/staff_api.dart#L224-L240) · [Barra](lib/staff/staff_product.dart#L351-L360) | 13 |
| ✅ 11 | **Tratamento de respostas**, incluindo HTTP 200, 401 e 403 | 200 confirma o envio; 401 volta ao login; 403 mostra falta de permissão | [Erros](lib/staff/staff_api.dart#L202-L221) · [401 na tela](lib/staff/staff_product.dart#L69-L78) · [Respostas da API](cloudflare-api/src/index.js#L43-L48) | 8, 13, 15 |
| ✅ 12 | **Notificação** local de documento enviado | "Arquivo enviado com sucesso", depois que a API confirma | [Notificação](lib/staff/staff_notifications.dart#L40-L71) · [Chamada](lib/staff/staff_product.dart#L161-L170) | 10, 13, 14 |
| ✅ 13 | **Logout:** remover o token e bloquear as áreas protegidas | Apaga o token do aparelho, revoga no servidor e volta ao login | [No app](lib/staff/staff_app.dart#L117-L152) · [Na API](cloudflare-api/src/session.js#L87-L91) | 16 |

## 2. Tecnologias e recursos

| Pedido | O que usamos | Código |
|---|---|---|
| ✅ **Framework e linguagem:** Flutter e Dart | Flutter 3.41.9 e Dart 3.11 | [pubspec.yaml](pubspec.yaml) · [Entrada do app](lib/main.dart) |
| ✅ **Seleção de arquivos:** `file_picker` | `file_picker` 12.3.0 | [Seletor](lib/staff/staff_file.dart#L28-L40) |
| ✅ **Comunicação HTTP:** Dio ou http | `dio` 5.11.1 | [Cliente da API](lib/staff/staff_api.dart#L64-L113) |
| ✅ **Upload:** `multipart/form-data` | `FormData` do Dio | [Envio](lib/staff/staff_api.dart#L147-L169) |
| ✅ **Notificações locais:** `flutter_local_notifications` | Versão 19.5.0 | [Serviço de notificação](lib/staff/staff_notifications.dart) |
| ✅ **Autenticação:** token de acesso (Bearer) | Token que expira em 24 horas, guardado com `flutter_secure_storage` 10.3.4 | [Bearer](lib/staff/staff_api.dart#L189-L191) · [Sessões na API](cloudflare-api/src/session.js) |
| ✅ **Testes unitários:** `flutter_test` | Incluído no SDK | [test](test) |
| ✅ **Testes de integração:** `integration_test` | Incluído no SDK | [integration_test](integration_test) |
| ✅ **Backend:** API REST com autenticação e upload | API própria em Cloudflare Workers com banco D1 ([rotas](docs/API.md)) | [Rotas](cloudflare-api/src/index.js) · [Banco](cloudflare-api/schema.sql) |

## 3. Fluxo esperado da aplicação

| Passo pedido | Como o app faz | Código | Teste |
|---|---|---|---|
| ✅ **1. Login do usuário:** informa e-mail e senha, enviados para a API | Botão **Entrar** (ou **Criar conta**) envia os dados para `/auth/login` ou `/auth/cadastro` | [Tela](lib/staff/staff_app.dart#L231-L246) · [Requisição](lib/staff/staff_api.dart#L90-L113) | 8 |
| ✅ **2. Recebimento do token:** o app recebe e armazena | Guarda o token com segurança antes de abrir o cardápio | [Recebe e grava](lib/staff/staff_app.dart#L85-L115) | 8, 9 |
| ✅ **3. Seleção do arquivo:** escolhe o arquivo e confere nome e tamanho | No produto, escolhe foto ou ficha técnica; o app valida e mostra os dados | [Seleção](lib/staff/staff_product.dart#L97-L129) · [Nome e tamanho](lib/staff/staff_product.dart#L328-L335) | 11, 13 |
| ✅ **4. Envio para a API:** `POST multipart/form-data` com o token | Botão **Enviar**, com barra de progresso | [Tela](lib/staff/staff_product.dart#L131-L154) · [Requisição](lib/staff/staff_api.dart#L147-L169) | 13, 14 |
| ✅ **5. Notificação de conclusão** após o sucesso da API | O aviso só aparece depois da resposta de sucesso | [Após a confirmação](lib/staff/staff_product.dart#L155-L170) | 13, 14 |

As requisições são reais: o app usa a API publicada em `https://lanche-facil-etapa3.mateus2002ns.workers.dev`, sem simulação de login ou de upload.

## 4. Como gerar o APK

**Você precisa de:** Flutter 3.41.9, JDK 17 e Android SDK. Confira com `flutter doctor`; se houver licenças pendentes, rode `flutter doctor --android-licenses`.

```bash
git clone https://github.com/mateusartur27/Lanche_Facil_Entrega_Final.git
cd Lanche_Facil_Entrega_Final
flutter pub get
flutter build apk --release
```

O APK é criado em `build/app/outputs/flutter-apk/app-release.apk`.

**Para instalar:**

- com o celular no cabo (depuração USB) ou um emulador aberto: `flutter install --release`;
- sem cabo: copie o APK para o celular, abra o arquivo e autorize a instalação.

O APK é assinado com a chave de depuração. Se já houver uma versão assinada com outra chave, desinstale antes.

## 5. Testes e documentação

O que o enunciado do trabalho final pede além do aplicativo. Os casos, as evidências, os resultados e as limitações estão em **[docs/TESTES.md](docs/TESTES.md)**.

### Testes unitários

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Pelo menos duas regras de negócio | Validação do arquivo, validação do login e mensagens dos códigos HTTP, em funções sem tela | [staff_rules.dart](lib/staff/staff_rules.dart) |
| ✅ Cenário válido | Ex.: PDF de 1 MB e formatos aceitos | [Teste](test/unit/staff_rules_test.dart#L15-L29) |
| ✅ Cenário de limite | Ex.: exatamente 1 MiB passa e 1 byte a mais não | [Teste](test/unit/staff_rules_test.dart#L31-L40) |
| ✅ Cenário inválido | Ex.: arquivo vazio ou formato não aceito | [Teste](test/unit/staff_rules_test.dart#L42-L51) |
| ✅ Mesmo três cenários na segunda regra | Login e mensagens HTTP | [Login](test/unit/staff_rules_test.dart#L54-L76) · [HTTP](test/unit/staff_rules_test.dart#L78-L93) |

### Teste de integração

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Fluxo importante, com as ações do usuário | Login, área restrita, envio, mensagem de sucesso, sessão e logout | [Fluxo principal](integration_test/app_test.dart#L21-L81) |
| ✅ Cenário de erro | Senha incorreta (401) e usuário sem permissão (403) | [Erros](integration_test/app_test.dart#L117-L138) |
| ✅ `Key` nos componentes principais | Campos, botões e itens do cardápio | [Exemplo](integration_test/app_test.dart#L54-L78) |
| ✅ Seletor nativo isolado | Substituído no teste; solução explicada na documentação | [Estratégia](docs/TESTES.md#1-estratégia) |
| ✅ Sem depender de API pública | Servidor simulado, e outro teste contra a própria API local | [API local](integration_test/api_local_test.dart) · [Como rodar](docs/TESTES.md#3-como-executar) |

### Documentação

| Pedido | Onde |
|---|---|
| ✅ README: tema, objetivo e o que o arquivo representa | [Início](#lanche-fácil--gestão-do-cardápio) |
| ✅ Funcionalidades, instalação, execução e configuração do endereço da API | [Item 6](#6-informações-adicionais) |
| ✅ Tecnologias e versões | [Item 2](#2-tecnologias-e-recursos) · [pubspec.yaml](pubspec.yaml) |
| ✅ Como executar os testes | [Abaixo](#como-executar-os-testes) |
| ✅ Organização das pastas, módulos e autores | [Organização](#organização-do-projeto) · início deste README |
| ✅ Documentação da API | [docs/API.md](docs/API.md) |
| ✅ Documentação de testes (estratégia, ambiente, casos, evidências, resultados e limitações) | [docs/TESTES.md](docs/TESTES.md) |
| ✅ Comentários `///` | [Exemplo](lib/staff/staff_rules.dart#L50-L69) · `dart doc` |
| ✅ Código da API no repositório e histórico de commits | [cloudflare-api](cloudflare-api) · [commits](https://github.com/mateusartur27/Lanche_Facil_Entrega_Final/commits/main) |

### Como executar os testes

```bash
flutter test
flutter test integration_test/app_test.dart
```

O primeiro roda sem aparelho. O segundo precisa de um emulador aberto ou celular conectado. O teste contra a API local está [explicado aqui](docs/TESTES.md#3-como-executar).

## 6. Informações adicionais

### Funcionalidades

- Criar conta, entrar e sair.
- Continuar conectado ao fechar e abrir o app.
- Consultar os produtos do cardápio.
- Enviar a foto (PNG ou JPG) e a ficha técnica (PDF) de um produto, com até 1 MiB (1.048.576 bytes, inclusive).
- Ver a foto enviada e baixar a ficha técnica.
- Receber uma notificação quando o envio termina.
- Dois perfis, escolhidos no cadastro: **funcionário** envia arquivos; **consulta** apenas visualiza.

### Como executar

Com o projeto baixado (veja o [item 4](#4-como-gerar-o-apk)) e um emulador aberto ou celular conectado com depuração USB:

```bash
flutter pub get
flutter run
```

O app já vem apontado para a API publicada, então não é preciso configurar nada.

### Endereço da API e execução local

- Endereço padrão: `https://lanche-facil-etapa3.mateus2002ns.workers.dev`.
- Para usar outro, passe `--dart-define=STAFF_API_URL=<endereço>` em `flutter run` ou `flutter build apk`.

Para rodar a API no computador (Node.js 22), dentro de `cloudflare-api`:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev --port 8787
```

Depois, na raiz do projeto, com o emulador aberto:

```bash
flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

### Como criar uma conta

Não há conta pronta nem confirmação por e-mail: cada pessoa cria a sua no próprio app, e ela entra na hora. É preciso ter internet.

1. Toque em **Criar conta**.
2. Digite um e-mail (pode ser inventado) e uma senha de 8 caracteres ou mais.
3. Escolha o tipo de conta:
   - **funcionário** (envia arquivos): deixe a caixa **Conta de consulta** desmarcada;
   - **consulta** (só visualiza): marque a caixa **Conta de consulta**.
4. Toque em **Cadastrar e entrar**.

### Organização do projeto

- `lib/main.dart` — entrada do app
- `lib/staff/staff_app.dart` — login, sessão e logout
- `lib/staff/staff_catalog.dart` e `staff_product.dart` — cardápio e envio de arquivos
- `lib/staff/staff_api.dart` — comunicação com a API
- `lib/staff/staff_notifications.dart` — notificação local
- `lib/staff/staff_file.dart` — seleção de arquivos
- `lib/staff/staff_rules.dart` — regras de validação, testadas sem tela
- `test/` e `integration_test/` — testes
- `lib/config/theme.dart` e `lib/models/` — tema visual e modelo de produto
- `docs/` — [TESTES.md](docs/TESTES.md), [API.md](docs/API.md), evidências e arquivos para o teste do limite
- `cloudflare-api/` — servidor
- `assets/` — ícone e imagem do app
- `android/` e `web/` — configuração de cada plataforma

## 7. Roteiro de testes

Siga os passos na ordem. Eles testam tudo o que está neste README.

**Antes de começar**

- Faça o item [4. Como gerar o APK](#4-como-gerar-o-apk) até `flutter pub get`.
- Abra um emulador Android ou conecte um celular com depuração USB.
- Tenha internet. O passo 5 também usa o Node.js 22.
- Coloque no aparelho os arquivos de [docs/arquivos-teste](docs/arquivos-teste), mais uma foto e um PDF seus, menores que 1 MiB. No emulador, arraste os arquivos para a janela dele.

| Arquivo | Tamanho | O app deve |
|---|---|---|
| `foto-exatamente-1mib.png` | 1.048.576 bytes | aceitar |
| `ficha-exatamente-1mib.pdf` | 1.048.576 bytes | aceitar |
| `foto-1mib-mais-1-byte.png` | 1.048.577 bytes | recusar |

### Parte 1 — No terminal

**1. Analisar o código**

```bash
flutter analyze
```

Esperado: `No issues found!`

**2. Testes unitários e de tela**

```bash
flutter test
```

Esperado: `All tests passed!`

**3. Teste de integração** (com o emulador ou celular ligado)

```bash
flutter test integration_test/app_test.dart
```

Esperado: `All tests passed!`

Para o teste contra a API local, siga [estes comandos](docs/TESTES.md#3-como-executar). Esperado: `All tests passed!`

**4. Documentação do código**

```bash
dart doc
```

Esperado: `Success!` e as páginas em `doc/api/index.html`.

**5. API real**

```bash
node test/staff_api_smoke.mjs
```

Esperado: `Fluxo de autenticação, autorização e arquivos verificado.`

**6. Gerar o APK e instalar**

```bash
flutter build apk --release
flutter install --release
```

Esperado: o app **Lanche Fácil** aparece no aparelho.

### Parte 2 — No aplicativo

Os passos seguem a ordem do [fluxo esperado](#3-fluxo-esperado-da-aplicação) e testam também o restante dos requisitos:

| Fluxo pedido | Passos |
|---|---|
| 1. Login do usuário | 7, 8 |
| 2. Recebimento do token | 8, 9 |
| 3. Seleção do arquivo | 11 a 14 |
| 4. Envio para a API | 12 a 14 |
| 5. Notificação de conclusão | 10, 12 a 14 |
| Permissões, logout e arquivos salvos | 15 a 17 |

**7. Campos vazios**\
Toque em **Entrar** sem preencher nada.\
Esperado: aparecem os avisos de e-mail e senha.

**8. Cadastro e login**\
Toque em **Criar conta**, digite um e-mail inventado (ex.: `avaliacao.seunome@exemplo.test`) e uma senha de 8 caracteres ou mais, deixe **Conta de consulta** desmarcada e toque em **Cadastrar e entrar**. Depois toque em **Sair**, volte para **Entrar**, tente a senha errada e em seguida a certa.\
Esperado: senha errada mostra **HTTP 401**; a certa abre o cardápio com **Perfil de funcionário**.

**9. Sessão guardada**\
Feche o app pela tela de apps recentes e abra de novo.\
Esperado: entra direto, sem pedir senha.

**10. Permissão de notificação**\
Abra **Cachorro-quente**, toque em **Ativar notificações** e permita.\
Esperado: **Notificações ativadas.**

**11. Validação**\
Veja o botão **Enviar** antes de escolher um arquivo. Depois escolha `foto-1mib-mais-1-byte.png`.\
Esperado: o botão fica desabilitado; o app avisa do limite e continua bloqueando o envio.

**12. Arquivo com exatamente 1 MiB**\
Em **Foto do produto**, escolha `foto-exatamente-1mib.png` e toque em **Enviar**. Em **Ficha técnica**, faça o mesmo com `ficha-exatamente-1mib.pdf`.\
Esperado: os dois são aceitos, com **Arquivo salvo no servidor.** e a notificação.

**13. Enviar uma foto**\
Em **Foto do produto**, escolha a sua foto, confira o nome e o tamanho e toque em **Enviar**.\
Esperado: barra de progresso (rápida em redes boas), mensagem **Arquivo salvo no servidor.**, foto no produto e notificação **Arquivo enviado com sucesso**.

**14. Enviar a ficha técnica**\
Selecione **Ficha técnica**, envie o seu PDF e toque no ícone de baixar.\
Esperado: a ficha aparece pelo nome, o PDF baixado é o mesmo e chega outra notificação.

**15. Conta de consulta (sem permissão)**\
Toque em **Sair** e em **Criar conta**. Use outro e-mail inventado, **marque a caixa Conta de consulta** e toque em **Cadastrar e entrar**. Abra um produto, escolha um arquivo e toque em **Enviar**.\
Esperado: **Perfil de consulta** e erro **HTTP 403**; nada é salvo.

**16. Logout**\
Toque em **Sair**, use o botão Voltar e reabra o app.\
Esperado: continua na tela de login.

**17. Arquivos continuam no servidor**\
Entre com a conta do passo 8 e abra **Cachorro-quente**.\
Esperado: a foto e a ficha dos passos 13 e 14 continuam lá.
