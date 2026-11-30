# Atendimento ao enunciado

Onde cada pedido do Trabalho Final está no projeto. Voltar ao [README](../README.md).

## 1. Requisitos funcionais

Todos os requisitos estão implementados. A coluna **Teste** indica o passo do [roteiro de testes](ROTEIRO.md).

| Nº | Requisito | Como cumprimos | Código | Teste |
|---|---|---|---|---|
| ✅ 01 | **Tela de login:** campos de e-mail e senha para autenticação | Formulário com os dois campos, validados antes do envio; serve para entrar e criar conta (de funcionário ou de consulta) | [Formulário de login](../lib/staff/staff_app.dart#L203-L395) | 7, 8 |
| ✅ 02 | **Autenticação por token:** enviar as credenciais a uma API e receber um token | O app envia e-mail e senha; a API confere e devolve um token | [Envio no app](../lib/staff/staff_api.dart#L98-L121) · [Emissão na API](../cloudflare-api/src/session.js#L62-L70) | 8 |
| ✅ 03 | **Armazenamento do token:** estratégia adequada para dados sensíveis | Token guardado no armazenamento seguro do Android (`flutter_secure_storage`) | [Gravação](../lib/staff/staff_app.dart#L85-L115) · [Leitura ao reabrir](../lib/staff/staff_app.dart#L53-L83) | 9 |
| ✅ 04 | **Requisições autenticadas:** `Authorization: Bearer` nos endpoints protegidos | Perfil, cardápio, envio, download e logout levam o cabeçalho | [Cabeçalho Bearer](../lib/staff/staff_api.dart#L197-L199) · [Validação na API](../cloudflare-api/src/session.js#L72-L85) | 9, 13 |
| ✅ 05 | **Controle de acesso** conforme autenticação e permissões | Sem sessão, só aparece o login. A conta de consulta, escolhida no cadastro, não consegue enviar | [Tela conforme a sessão](../lib/staff/staff_app.dart#L186-L199) · [Permissão na API](../cloudflare-api/src/catalog.js#L29-L32) | 15 |
| ✅ 06 | **Seleção de arquivos** PDF, PNG ou JPG com o seletor do aparelho | Seletor do Android filtrado pelo tipo de anexo | [Seletor](../lib/staff/staff_file.dart#L28-L40) · [Formatos aceitos](../lib/staff/staff_rules.dart#L13-L31) | 13, 14 |
| ✅ 07 | **Informações do arquivo:** nome e tamanho antes do envio | Aparecem logo abaixo do botão de seleção | [Nome e tamanho](../lib/staff/staff_product.dart#L339-L346) | 13 |
| ✅ 08 | **Validação:** impedir envio sem arquivo ou acima do limite | Limite definido: **1 MiB** (1.048.576 bytes). Um arquivo com exatamente esse tamanho é aceito. O botão Enviar fica desabilitado sem arquivo válido; a API também recusa | [Regra](../lib/staff/staff_rules.dart#L50-L69) · [Botão](../lib/staff/staff_product.dart#L348-L354) · [Na API](../cloudflare-api/src/catalog.js#L37-L45) | 11, 12 |
| ✅ 09 | **Upload para API** com `POST` e `multipart/form-data` | Envio no campo `arquivo`; a API grava no banco | [Envio](../lib/staff/staff_api.dart#L155-L177) · [Recebimento](../cloudflare-api/src/catalog.js#L28-L69) | 13, 14, 17 |
| ✅ 10 | **Progresso do upload:** indicador visual | Barra de progresso com percentual | [Cálculo](../lib/staff/staff_product.dart#L159-L164) · [Envio em blocos](../lib/staff/staff_api.dart#L232-L248) · [Barra](../lib/staff/staff_product.dart#L362-L371) | 13 |
| ✅ 11 | **Tratamento de respostas**, incluindo HTTP 200, 401 e 403 | 200 confirma o envio; 401 volta ao login; 403 mostra falta de permissão | [Erros](../lib/staff/staff_api.dart#L210-L229) · [401 na tela](../lib/staff/staff_product.dart#L80-L89) · [Respostas da API](../cloudflare-api/src/index.js#L43-L48) | 8, 13, 15 |
| ✅ 12 | **Notificação** local de documento enviado | "Arquivo enviado com sucesso", depois que a API confirma | [Notificação](../lib/staff/staff_notifications.dart#L40-L71) · [Chamada](../lib/staff/staff_product.dart#L172-L181) | 10, 13, 14 |
| ✅ 13 | **Logout:** remover o token e bloquear as áreas protegidas | Apaga o token do aparelho, revoga no servidor e volta ao login | [No app](../lib/staff/staff_app.dart#L117-L152) · [Na API](../cloudflare-api/src/session.js#L87-L91) | 16 |

## 2. Tecnologias e recursos

| Pedido | O que usamos | Código |
|---|---|---|
| ✅ **Framework e linguagem:** Flutter e Dart | Flutter 3.41.9 e Dart 3.11 | [pubspec.yaml](../pubspec.yaml) · [Entrada do app](../lib/main.dart) |
| ✅ **Seleção de arquivos:** `file_picker` | `file_picker` 12.3.0 | [Seletor](../lib/staff/staff_file.dart#L28-L40) |
| ✅ **Comunicação HTTP:** Dio ou http | `dio` 5.11.1 | [Cliente da API](../lib/staff/staff_api.dart#L72-L121) |
| ✅ **Upload:** `multipart/form-data` | `FormData` do Dio | [Envio](../lib/staff/staff_api.dart#L155-L177) |
| ✅ **Notificações locais:** `flutter_local_notifications` | Versão 19.5.0 | [Serviço de notificação](../lib/staff/staff_notifications.dart) |
| ✅ **Autenticação:** token de acesso (Bearer) | Token que expira em 24 horas, guardado com `flutter_secure_storage` 10.3.4 | [Bearer](../lib/staff/staff_api.dart#L197-L199) · [Sessões na API](../cloudflare-api/src/session.js) |
| ✅ **Testes unitários:** `flutter_test` | Incluído no SDK | [test](../test) |
| ✅ **Testes de integração:** `integration_test` | Incluído no SDK | [integration_test](../integration_test) |
| ✅ **Backend:** API REST com autenticação e upload | API própria em Cloudflare Workers com banco D1 ([rotas](API.md)) | [Rotas](../cloudflare-api/src/index.js) · [Banco](../cloudflare-api/schema.sql) |

## 3. Fluxo esperado da aplicação

| Passo pedido | Como o app faz | Código | Teste |
|---|---|---|---|
| ✅ **1. Login do usuário:** informa e-mail e senha, enviados para a API | Botão **Entrar** (ou **Criar conta**) envia os dados para `/auth/login` ou `/auth/cadastro` | [Tela](../lib/staff/staff_app.dart#L231-L246) · [Requisição](../lib/staff/staff_api.dart#L98-L121) | 8 |
| ✅ **2. Recebimento do token:** o app recebe e armazena | Guarda o token com segurança antes de abrir o cardápio | [Recebe e grava](../lib/staff/staff_app.dart#L85-L115) | 8, 9 |
| ✅ **3. Seleção do arquivo:** escolhe o arquivo e confere nome e tamanho | No produto, escolhe foto ou ficha técnica; o app valida e mostra os dados | [Seleção](../lib/staff/staff_product.dart#L108-L140) · [Nome e tamanho](../lib/staff/staff_product.dart#L339-L346) | 11, 13 |
| ✅ **4. Envio para a API:** `POST multipart/form-data` com o token | Botão **Enviar**, com barra de progresso | [Tela](../lib/staff/staff_product.dart#L142-L165) · [Requisição](../lib/staff/staff_api.dart#L155-L177) | 13, 14 |
| ✅ **5. Notificação de conclusão** após o sucesso da API | O aviso só aparece depois da resposta de sucesso | [Após a confirmação](../lib/staff/staff_product.dart#L166-L181) | 13, 14 |

As requisições são reais: o app usa a API publicada em `https://lanche-facil-etapa3.mateus2002ns.workers.dev`, sem simulação de login ou de upload.

## 4. Testes, documentação e entrega

O que o enunciado do trabalho final pede além do aplicativo. Os casos, as evidências, os resultados e as limitações estão em **[TESTES.md](TESTES.md)**.

### Testes unitários

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Pelo menos duas regras de negócio | Validação do arquivo, validação do login e mensagens dos códigos HTTP, em funções sem tela | [staff_rules.dart](../lib/staff/staff_rules.dart) |
| ✅ Cenário válido | Ex.: PDF de 1 MB e formatos aceitos | [Teste](../test/unit/staff_rules_test.dart#L15-L29) |
| ✅ Cenário de limite | Ex.: exatamente 1 MiB passa e 1 byte a mais não | [Teste](../test/unit/staff_rules_test.dart#L31-L40) |
| ✅ Cenário inválido | Ex.: arquivo vazio ou formato não aceito | [Teste](../test/unit/staff_rules_test.dart#L42-L51) |
| ✅ Mesmo três cenários na segunda regra | Login e mensagens HTTP | [Login](../test/unit/staff_rules_test.dart#L54-L76) · [HTTP](../test/unit/staff_rules_test.dart#L78-L93) |

### Teste de integração

| Pedido | Como cumprimos | Código |
|---|---|---|
| ✅ Fluxo importante, com as ações do usuário | Login, área restrita, envio, mensagem de sucesso, sessão e logout | [Fluxo principal](../integration_test/app_test.dart#L21-L81) |
| ✅ Cenário de erro | Senha incorreta (401) e usuário sem permissão (403) | [Erros](../integration_test/app_test.dart#L117-L138) |
| ✅ `Key` nos componentes principais | Campos, botões e itens do cardápio | [Exemplo](../integration_test/app_test.dart#L54-L78) |
| ✅ Seletor nativo isolado | Substituído no teste; solução explicada na documentação | [Estratégia](TESTES.md#1-estratégia) |
| ✅ Sem depender de API pública | Servidor simulado, e outro teste contra a própria API local | [API local](../integration_test/api_local_test.dart) · [Como rodar](TESTES.md#3-como-executar) |

### Documentação

| Pedido | Onde |
|---|---|
| ✅ README: tema, objetivo e o que o arquivo representa | [Tema e objetivo](../README.md#tema-e-objetivo) |
| ✅ Funcionalidades, instalação, execução e configuração do endereço da API | [Instalação](../README.md#instalação-e-execução) · [Configurações](../README.md#configurações) |
| ✅ Tecnologias e versões | [Tecnologias](../README.md#tecnologias-dependências-e-versões) · [pubspec.yaml](../pubspec.yaml) |
| ✅ Como executar os testes | [Como executar os testes](../README.md#como-executar-os-testes) |
| ✅ Organização das pastas, módulos e autores | [Organização](../README.md#organização-do-projeto) · [Autores](../README.md#alunos-e-autores) |
| ✅ Documentação da API | [docs/API.md](API.md) |
| ✅ Documentação de testes (estratégia, ambiente, casos, evidências, resultados e limitações) | [docs/TESTES.md](TESTES.md) |
| ✅ Comentários `///` | [Exemplo](../lib/staff/staff_rules.dart#L50-L69) · `dart doc` |
| ✅ Código da API no repositório e histórico de commits | [cloudflare-api](../cloudflare-api) · [commits](https://github.com/mateusartur27/Lanche_Facil_Entrega_Final/commits/main) |
