# Lanche Fácil — Gestão do Cardápio

Aplicativo Flutter da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas (Faculdade FANS). O funcionário entra com e-mail e senha, consulta os produtos, envia fotos (PNG ou JPG) e fichas técnicas (PDF) para uma API real e recebe uma notificação no Android quando o envio termina.

**Autores:** Rafael Araújo Nascimento e Mateus Artur Santos.

1. [Requisitos funcionais](#1-requisitos-funcionais)
2. [Tecnologias e recursos](#2-tecnologias-e-recursos)
3. [Fluxo esperado da aplicação](#3-fluxo-esperado-da-aplicação)
4. [Como gerar o APK](#4-como-gerar-o-apk)
5. [Testes de software e documentação técnica](#5-testes-de-software-e-documentação-técnica)
6. [Informações adicionais](#6-informações-adicionais)

## 1. Requisitos funcionais

Todos os requisitos estão implementados. A coluna **Teste** indica o passo do [roteiro de testes](#roteiro-de-testes).

| Nº | Requisito | Como cumprimos | Código | Teste |
|---|---|---|---|---|
| ✅ 01 | **Tela de login:** campos de e-mail e senha para autenticação | Formulário com os dois campos, validados antes do envio; serve para entrar e criar conta | [Formulário de login](lib/staff/staff_app.dart#L193-L367) | 7, 8 |
| ✅ 02 | **Autenticação por token:** enviar as credenciais a uma API e receber um token | O app envia e-mail e senha; a API confere e devolve um token | [Envio no app](lib/staff/staff_api.dart#L90-L106) · [Emissão na API](cloudflare-api/src/session.js#L60-L68) | 8 |
| ✅ 03 | **Armazenamento do token:** estratégia adequada para dados sensíveis | Token guardado no armazenamento seguro do Android (`flutter_secure_storage`) | [Gravação](lib/staff/staff_app.dart#L85-L105) · [Leitura ao reabrir](lib/staff/staff_app.dart#L53-L83) | 9 |
| ✅ 04 | **Requisições autenticadas:** `Authorization: Bearer` nos endpoints protegidos | Perfil, cardápio, envio, download e logout levam o cabeçalho | [Cabeçalho Bearer](lib/staff/staff_api.dart#L179-L181) · [Validação na API](cloudflare-api/src/session.js#L70-L83) | 9, 12 |
| ✅ 05 | **Controle de acesso** conforme autenticação e permissões | Sem sessão, só aparece o login. O perfil de consulta não consegue enviar | [Tela conforme a sessão](lib/staff/staff_app.dart#L176-L189) · [Permissão na API](cloudflare-api/src/catalog.js#L29-L32) | 14 |
| ✅ 06 | **Seleção de arquivos** PDF, PNG ou JPG com o seletor do aparelho | Seletor do Android filtrado pelo tipo de anexo | [Seletor](lib/staff/staff_file.dart#L28-L40) · [Formatos aceitos](lib/staff/staff_rules.dart#L13-L31) | 12, 13 |
| ✅ 07 | **Informações do arquivo:** nome e tamanho antes do envio | Aparecem logo abaixo do botão de seleção | [Nome e tamanho](lib/staff/staff_product.dart#L327-L334) | 12 |
| ✅ 08 | **Validação:** impedir envio sem arquivo ou acima do limite | Limite definido: **1 MiB**. O botão Enviar fica desabilitado sem arquivo válido; a API também recusa | [Regra](lib/staff/staff_rules.dart#L50-L69) · [Botão](lib/staff/staff_product.dart#L336-L342) · [Na API](cloudflare-api/src/catalog.js#L37-L45) | 11 |
| ✅ 09 | **Upload para API** com `POST` e `multipart/form-data` | Envio no campo `arquivo`; a API grava no banco | [Envio](lib/staff/staff_api.dart#L140-L159) · [Recebimento](cloudflare-api/src/catalog.js#L28-L69) | 12, 13, 16 |
| ✅ 10 | **Progresso do upload:** indicador visual | Barra de progresso com percentual | [Cálculo](lib/staff/staff_product.dart#L148-L153) · [Envio em blocos](lib/staff/staff_api.dart#L214-L230) · [Barra](lib/staff/staff_product.dart#L350-L359) | 12 |
| ✅ 11 | **Tratamento de respostas**, incluindo HTTP 200, 401 e 403 | 200 confirma o envio; 401 volta ao login; 403 mostra falta de permissão | [Erros](lib/staff/staff_api.dart#L192-L211) · [401 na tela](lib/staff/staff_product.dart#L69-L78) · [Respostas da API](cloudflare-api/src/index.js#L43-L48) | 8, 12, 14 |
| ✅ 12 | **Notificação** local de documento enviado | "Arquivo enviado com sucesso", depois que a API confirma | [Notificação](lib/staff/staff_notifications.dart#L40-L71) · [Chamada](lib/staff/staff_product.dart#L161-L170) | 10, 12, 13 |
| ✅ 13 | **Logout:** remover o token e bloquear as áreas protegidas | Apaga o token do aparelho, revoga no servidor e volta ao login | [No app](lib/staff/staff_app.dart#L107-L142) · [Na API](cloudflare-api/src/session.js#L85-L89) | 15 |

## 2. Tecnologias e recursos

| Pedido | O que usamos | Código |
|---|---|---|
| ✅ **Framework e linguagem:** Flutter e Dart | Flutter 3.41.9 e Dart 3.11 | [pubspec.yaml](pubspec.yaml) · [Entrada do app](lib/main.dart) |
| ✅ **Seleção de arquivos:** `file_picker` | `file_picker` ^12.3 | [Seletor](lib/staff/staff_file.dart#L28-L40) |
| ✅ **Comunicação HTTP:** Dio ou http | `dio` ^5.9 | [Cliente da API](lib/staff/staff_api.dart#L64-L106) |
| ✅ **Upload:** `multipart/form-data` | `FormData` do Dio | [Envio](lib/staff/staff_api.dart#L140-L159) |
| ✅ **Notificações locais:** `flutter_local_notifications` | Versão 19.5.0 | [Serviço de notificação](lib/staff/staff_notifications.dart) |
| ✅ **Autenticação:** token de acesso (Bearer) | Token que expira em 24 horas, guardado com `flutter_secure_storage` | [Bearer](lib/staff/staff_api.dart#L179-L181) · [Sessões na API](cloudflare-api/src/session.js) |
| ✅ **Backend:** API REST com autenticação e upload | API própria em Cloudflare Workers com banco D1 ([rotas](docs/API.md)) | [Rotas](cloudflare-api/src/index.js) · [Banco](cloudflare-api/schema.sql) |

## 3. Fluxo esperado da aplicação

| Passo pedido | Como o app faz | Código | Teste |
|---|---|---|---|
| ✅ **1. Login do usuário:** informa e-mail e senha, enviados para a API | Botão **Entrar** (ou **Criar conta**) envia os dados para `/auth/login` ou `/auth/cadastro` | [Tela](lib/staff/staff_app.dart#L220-L235) · [Requisição](lib/staff/staff_api.dart#L90-L106) | 8 |
| ✅ **2. Recebimento do token:** o app recebe e armazena | Guarda o token com segurança antes de abrir o cardápio | [Recebe e grava](lib/staff/staff_app.dart#L85-L105) | 8, 9 |
| ✅ **3. Seleção do documento:** escolhe o arquivo e confere nome e tamanho | No produto, escolhe foto ou ficha técnica; o app valida e mostra os dados | [Seleção](lib/staff/staff_product.dart#L97-L129) · [Nome e tamanho](lib/staff/staff_product.dart#L327-L334) | 11, 12 |
| ✅ **4. Envio para a API:** `POST multipart/form-data` com o token | Botão **Enviar**, com barra de progresso | [Tela](lib/staff/staff_product.dart#L131-L154) · [Requisição](lib/staff/staff_api.dart#L140-L159) | 12, 13 |
| ✅ **5. Notificação de conclusão** após o sucesso da API | O aviso só aparece depois da resposta de sucesso | [Após a confirmação](lib/staff/staff_product.dart#L155-L170) | 12, 13 |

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

## 5. Testes de software e documentação técnica

Entregas da atividade prática da apostila **Testes de Software e Documentação Técnica**.

### Etapa 1: testes unitários

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Identificar uma regra de negócio executável sem interface | Validação do arquivo antes do envio (tamanho, formato e nome), além de e-mail, senha e progresso | [Regras](lib/staff/staff_rules.dart#L50-L69) |
| ✅ Organizar a regra em função ou classe testável | Funções puras em um arquivo separado das telas | [staff_rules.dart](lib/staff/staff_rules.dart) |
| ✅ Cenário válido | PNG, JPG, JPEG e PDF no tipo correto são aceitos | [Teste](test/unit/staff_rules_test.dart#L15-L20) |
| ✅ Cenário de limite | Exatamente 1 MiB passa e 1 byte a mais não; nome com 160 e 161 caracteres | [Teste](test/unit/staff_rules_test.dart#L22-L31) |
| ✅ Cenário inválido | Arquivo vazio e formato não aceito são recusados | [Teste](test/unit/staff_rules_test.dart#L33-L42) |
| ✅ Executar `flutter test` e corrigir falhas | Todos os testes passam; também há testes da API e das telas | [test](test) |

### Etapa 2: teste de integração

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Escolher um fluxo importante | Login, envio de arquivo, notificação, sessão guardada e logout | [app_test.dart](integration_test/app_test.dart#L21-L81) |
| ✅ Executar as principais ações do fluxo | Preenche o login, escolhe o produto e o arquivo, envia, reabre e sai | [Ações](integration_test/app_test.dart#L54-L78) |
| ✅ Verificar resultado visível ou mudança de estado | Confere mensagens na tela, token guardado e removido, requisição e notificação | [Verificações](integration_test/app_test.dart#L61-L80) |
| ✅ Executar em emulador ou dispositivo | Executado em emulador Android | Comando abaixo |

O teste usa um [servidor controlado](test/support/fake_staff_server.dart), para não depender de uma API externa, como a apostila recomenda.

### Etapa 3: documentação técnica

| Pedido | Como cumprimos | Onde |
|---|---|---|
| ✅ `README.md` na raiz do projeto | Este arquivo | [README.md](README.md) |
| ✅ Objetivo e funcionalidades | Apresentação no topo e lista de funcionalidades | [Funcionalidades](#funcionalidades) |
| ✅ Tecnologias, dependências e como executar | Tabela de tecnologias e instruções | [Item 2](#2-tecnologias-e-recursos) · [Como executar](#como-executar) · [pubspec.yaml](pubspec.yaml) |
| ✅ Como executar os testes unitários e de integração | Comandos abaixo e roteiro completo | [Roteiro](#roteiro-de-testes) |
| ✅ Organização das pastas e principais serviços | Lista de pastas e arquivos | [Organização](#organização-do-projeto) |
| ✅ Comentários `///` e `dart doc` | Classes e métodos principais comentados | [Exemplo](lib/staff/staff_rules.dart#L50-L69) · `dart doc` |
| ✅ Documentação da API | Endereço, rotas, envio, respostas, erros e autenticação | [docs/API.md](docs/API.md) |

### Como executar os testes

```bash
flutter test
flutter test integration_test/app_test.dart
```

O primeiro roda sem aparelho. O segundo precisa de um emulador aberto ou celular conectado.

## 6. Informações adicionais

### Funcionalidades

- Criar conta, entrar e sair.
- Continuar conectado ao fechar e abrir o app.
- Consultar os produtos do cardápio.
- Enviar a foto (PNG ou JPG) e a ficha técnica (PDF) de um produto, com até 1 MiB.
- Ver a foto enviada e baixar a ficha técnica.
- Receber uma notificação quando o envio termina.
- Dois perfis: **funcionário** envia arquivos; **consulta** apenas visualiza.

### Como executar

Com o projeto baixado (veja o [item 4](#4-como-gerar-o-apk)) e um emulador aberto ou celular conectado com depuração USB:

```bash
flutter pub get
flutter run
```

**Não existe conta pronta para configurar:** no app, toque em **Criar conta**, use um e-mail inventado e uma senha de 8 caracteres ou mais e toque em **Cadastrar e entrar**. A conta entra na hora, sem confirmação por e-mail. É preciso ter internet.

### Roteiro de testes

Siga os passos na ordem. Eles testam tudo o que está neste README.

**Antes de começar**

- Faça o item [4. Como gerar o APK](#4-como-gerar-o-apk) até `flutter pub get`.
- Abra um emulador Android ou conecte um celular com depuração USB.
- Tenha internet. O passo 5 também usa o Node.js 22.
- Separe uma foto e um PDF de até 1 MiB, e uma foto **acima** de 1 MiB. No emulador, arraste os arquivos para a janela dele.

#### Parte 1 — No terminal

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

#### Parte 2 — No aplicativo

**7. Campos vazios**\
Toque em **Entrar** sem preencher nada.\
Esperado: aparecem os avisos de e-mail e senha.

**8. Cadastro e login**\
Toque em **Criar conta**, digite um e-mail inventado (ex.: `avaliacao.seunome@exemplo.test`) e uma senha de 8 caracteres ou mais, e toque em **Cadastrar e entrar**. Depois toque em **Sair**, volte para **Entrar**, tente a senha errada e em seguida a certa.\
Esperado: senha errada mostra **HTTP 401**; a certa abre o cardápio com **Perfil de funcionário**.

**9. Sessão guardada**\
Feche o app pela tela de apps recentes e abra de novo.\
Esperado: entra direto, sem pedir senha.

**10. Permissão de notificação**\
Abra **Cachorro-quente**, toque em **Ativar notificações** e permita.\
Esperado: **Notificações ativadas.**

**11. Validação**\
Veja o botão **Enviar** antes de escolher um arquivo. Depois escolha a foto acima de 1 MiB.\
Esperado: o botão fica desabilitado; o app avisa do limite e continua bloqueando o envio.

**12. Enviar uma foto**\
Em **Foto do produto**, escolha a foto menor, confira o nome e o tamanho e toque em **Enviar**.\
Esperado: barra de progresso (rápida em redes boas), mensagem **Arquivo salvo no servidor.**, foto no produto e notificação **Arquivo enviado com sucesso**.

**13. Enviar a ficha técnica**\
Selecione **Ficha técnica**, envie o PDF e toque no ícone de baixar.\
Esperado: a ficha aparece pelo nome, o PDF baixado é o mesmo e chega outra notificação.

**14. Usuário sem permissão**\
Toque em **Sair** e entre com `consulta@lanchefacil.test`, senha `ConsultaFANS2026!` (conta de demonstração). Abra um produto, escolha um arquivo e toque em **Enviar**.\
Esperado: **Perfil de consulta** e erro **HTTP 403**; nada é salvo.

**15. Logout**\
Toque em **Sair**, use o botão Voltar e reabra o app.\
Esperado: continua na tela de login.

**16. Arquivos continuam no servidor**\
Entre com a conta do passo 8 e abra **Cachorro-quente**.\
Esperado: a foto e a ficha continuam lá.

### Organização do projeto

- `lib/main.dart` — entrada do app
- `lib/staff/staff_app.dart` — login, sessão e logout
- `lib/staff/staff_catalog.dart` e `staff_product.dart` — cardápio e envio de arquivos
- `lib/staff/staff_api.dart` — comunicação com a API
- `lib/staff/staff_notifications.dart` — notificação local
- `lib/staff/staff_file.dart` — seleção de arquivos
- `lib/staff/staff_rules.dart` — regras de validação, testadas sem tela
- `test/` e `integration_test/` — testes
- `cloudflare-api/` — servidor

Não é preciso configurar nada para executar. Endereço, rotas da API e como rodar o servidor no computador estão em [docs/API.md](docs/API.md).
