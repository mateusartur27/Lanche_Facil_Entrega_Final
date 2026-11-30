# Documentação de testes — Lanche Fácil

Os requisitos citados (01 a 13) são os do [enunciado](REQUISITOS.md#1-requisitos-funcionais).

1. [Estratégia](#1-estratégia)
2. [Ambiente](#2-ambiente)
3. [Como executar](#3-como-executar)
4. [Casos de teste](#4-casos-de-teste)
5. [Evidências](#5-evidências)
6. [Resultados e limitações](#6-resultados-e-limitações)

## 1. Estratégia

| Nível | O que testa | Por quê |
|---|---|---|
| **Unitário** (regras) | Validação do arquivo, validação do login, mensagens HTTP, progresso e tamanho | São decisões do app que não precisam de tela nem rede; falham rápido e apontam o ponto exato |
| **Unitário** (API) | O cliente HTTP real contra um servidor simulado em memória | Confere método, cabeçalhos, multipart e erros sem depender de internet |
| **Tela** | Formulário, botões e mensagens | Confere o que a pessoa vê, sem precisar de aparelho |
| **Integração** | O fluxo principal no emulador: login, envio, notificação, sessão e logout, além de senha errada e falta de permissão | É o caminho que o trabalho exige e o que mais depende das partes funcionando juntas |
| **Integração com a API local** | O mesmo caminho contra a própria API e o banco rodando no computador | Confirma que app e servidor se entendem, com dados controlados |
| **Manual e API publicada** | Seletor, notificação e a API na internet | São partes que o teste automatizado do Flutter não controla |

Cada teste prepara os próprios dados e não depende de outro (preparação, execução e verificação). Nenhum usa conta ou senha real.

**Seletor de arquivos e notificação.** O teste não consegue controlar essas janelas do Android. O app recebe o seletor e o serviço de notificação como parâmetros de `StaffApp`; nos testes, eles são trocados por versões simuladas ([fake_staff_server.dart](../test/support/fake_staff_server.dart)) que entregam um arquivo conhecido e registram as notificações pedidas. Os componentes são localizados por `Key`.

## 2. Ambiente

| Item | Versão |
|---|---|
| Flutter / Dart | 3.41.9 / 3.11.5 |
| JDK | 17 |
| Emulador | Android 15 (API 35), imagem `sdk_gphone64_x86_64` |
| Computador | Windows 11 |
| API local | Wrangler 4.54.0 (Cloudflare Workers e D1 locais), porta 8787 |
| API publicada | `https://lanche-facil-etapa3.mateus2002ns.workers.dev` |

## 3. Como executar

Testes unitários e de tela (sem aparelho):

```bash
flutter test
```

Integração, com emulador aberto ou celular conectado:

```bash
flutter test integration_test/app_test.dart
```

Integração com a API local (precisa do Node.js 22). Em um terminal, dentro de `cloudflare-api`:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev --port 8787
```

Em outro terminal, na raiz do projeto, com o emulador aberto:

```bash
flutter test integration_test/api_local_test.dart --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

`10.0.2.2` é o endereço do computador visto pelo emulador. Em um celular no cabo, rode `adb reverse tcp:8787 tcp:8787` e use `http://127.0.0.1:8787`. Sem o `--dart-define`, esse teste é pulado.

API publicada:

```bash
node test/staff_api_smoke.mjs
```

## 4. Casos de teste

### Testes unitários das regras de negócio

Onde: `test/unit/staff_rules_test.dart`

| ID | Req. | Tipo | Descrição | Resultado esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| CT01 | 08 | Unitário | Validar arquivo PDF de 1 MB (1.000.000 bytes) | Arquivo aceito | Aceito | ✅ Passou |
| CT02 | 08 | Unitário | Validar arquivo exatamente no limite (1.048.576 bytes) | Arquivo aceito | Aceito | ✅ Passou |
| CT03 | 08 | Unitário | Validar arquivo acima do limite (1.048.577 bytes) | Envio bloqueado com mensagem | Mensagem de limite | ✅ Passou |
| CT04 | 06 | Unitário | PNG, JPG, JPEG e PDF no tipo correto | Aceitos | Aceitos | ✅ Passou |
| CT05 | 08 | Unitário | Nome com 160 e com 161 caracteres | 160 aceito; 161 recusado | Conforme esperado | ✅ Passou |
| CT06 | 08 | Unitário | Arquivo vazio | Recusado com mensagem | "O arquivo está vazio." | ✅ Passou |
| CT07 | 06 | Unitário | Formato não aceito, sem extensão ou no tipo errado | Recusado | Recusado | ✅ Passou |
| CT08 | 01 | Unitário | Login: e-mail completo e senha válida | Sem mensagem de erro | Sem erro | ✅ Passou |
| CT09 | 01 | Unitário | Login: senha com 7, 8, 128 e 129 caracteres | Só 8 e 128 aceitas | Conforme esperado | ✅ Passou |
| CT10 | 01 | Unitário | Login: e-mail incompleto, vazio ou ausente | Mensagem de erro | Mensagem de erro | ✅ Passou |
| CT11 | 11 | Unitário | Mensagens dos códigos 401 e 403 | Mensagem própria para cada um | Conforme esperado | ✅ Passou |
| CT12 | 11 | Unitário | Limite entre os códigos 499 e 500 | Só 500 é erro do servidor | Conforme esperado | ✅ Passou |
| CT13 | 11 | Unitário | Sem resposta ou código desconhecido | Mensagem de falha de comunicação | Conforme esperado | ✅ Passou |
| CT14 | 10 | Unitário | Progresso com valores no limite e inválidos | Sempre entre 0 e 1 | Entre 0 e 1 | ✅ Passou |
| CT15 | 07 | Unitário | Formatar tamanho em bytes e KiB | "512 B" e "1.5 KiB" | Conforme esperado | ✅ Passou |

### Testes unitários do cliente da API (servidor simulado)

Onde: `test/unit/staff_api_test.dart`

| ID | Req. | Tipo | Descrição | Resultado esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| CT16 | 02 | Unitário | Login envia as credenciais e recebe o token | POST /auth/login e token | Token recebido | ✅ Passou |
| CT17 | 11 | Unitário | Senha incorreta | Erro HTTP 401 | HTTP 401 | ✅ Passou |
| CT18 | 05 | Unitário | Cadastro de conta de consulta | Conta sem permissão de envio | Sem permissão | ✅ Passou |
| CT19 | 04 | Unitário | Rota protegida | Cabeçalho Authorization: Bearer | Cabeçalho presente | ✅ Passou |
| CT20 | 09 | Unitário | Upload | POST multipart/form-data com Bearer | Conforme esperado | ✅ Passou |
| CT21 | 10 | Unitário | Progresso de um arquivo de 200 KiB | Valores intermediários crescentes até 100% | Conforme esperado | ✅ Passou |
| CT22 | 05, 11 | Unitário | Conta de consulta tenta enviar | Erro HTTP 403 | HTTP 403 | ✅ Passou |
| CT23 | 13 | Unitário | Uso do token depois do logout | Erro HTTP 401 | HTTP 401 | ✅ Passou |

### Testes de tela (sem aparelho)

Onde: `test/widget/staff_app_test.dart`

| ID | Req. | Tipo | Descrição | Resultado esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| CT24 | 01 | Tela | Entrar com os campos vazios | Avisos e nenhuma requisição | Conforme esperado | ✅ Passou |
| CT25 | 08 | Tela | Escolher arquivo acima do limite | Botão Enviar desabilitado | Desabilitado | ✅ Passou |
| CT26 | 05, 11 | Tela | Conta de consulta envia arquivo | HTTP 403 e nenhuma notificação | Conforme esperado | ✅ Passou |
| CT27 | 05 | Tela | Marcar "Conta de consulta" no cadastro | Abre com "Perfil de consulta" | Conforme esperado | ✅ Passou |
| CT28 | 11 | Tela | Sessão expira durante o envio (401) | Volta ao login com aviso | Conforme esperado | ✅ Passou |

### Testes de integração (emulador)

Onde: `integration_test/`

| ID | Req. | Tipo | Descrição | Resultado esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| CT29 | 01, 02, 03, 09, 12, 13 | Integração | Login, envio, notificação, sessão guardada e logout | Área restrita, envio confirmado e token removido ao sair | Conforme esperado | ✅ Passou |
| CT30 | 01, 11 | Integração | Senha incorreta | HTTP 401, sem área restrita e sem token | Conforme esperado | ✅ Passou |
| CT31 | 05, 11 | Integração | Usuário sem permissão | HTTP 403 e arquivo não salvo | Conforme esperado | ✅ Passou |
| CT32 | 01 a 05, 09, 11, 13 | Integração (API local) | Cadastro, envio, logout, 401 e 403 contra a própria API | Respostas reais do servidor local | Conforme esperado | ✅ Passou |

### Verificações no app e na API publicada

Onde: `feitas no emulador e com test/staff_api_smoke.mjs`

| ID | Req. | Tipo | Descrição | Resultado esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| CT33 | 06 | Manual | Abrir o seletor de arquivos do Android | Arquivo escolhido volta ao app | Conforme esperado | ✅ Passou |
| CT34 | 07 | Manual | Selecionar um arquivo | Nome e tamanho antes do envio | Exibidos | ✅ Passou |
| CT35 | 08, 09 | Manual | Enviar foto com exatamente 1 MiB | "Arquivo salvo no servidor." | Aceita | ✅ Passou |
| CT36 | 08 | Manual | Escolher foto com 1 MiB + 1 byte | Envio bloqueado com mensagem | Bloqueado | ✅ Passou |
| CT37 | 12 | Manual | Enviar com notificações permitidas | "Arquivo enviado com sucesso" | Notificação exibida | ✅ Passou |
| CT38 | 05, 11 | Manual | Conta de consulta envia arquivo | HTTP 403 | HTTP 403 | ✅ Passou |
| CT39 | 03 | Manual | Fechar o app e abrir de novo | Entra sem pedir senha | Conforme esperado | ✅ Passou |
| CT40 | 09 | Manual | Baixar o PDF enviado | Arquivo idêntico ao enviado | Idêntico | ✅ Passou |
| CT41 | 05 | Manual | Conta de consulta abre um produto com foto enviada por outra conta | A foto aparece | Apareceu | ✅ Passou |
| CT42 | 05 | API real | Conta nova pede um envio antigo, anterior ao compartilhamento | Não aparece (HTTP 404) | HTTP 404 | ✅ Passou |
| CT43 | 02 a 05, 08, 09, 11, 13 | API real | Roteiro automático contra a API publicada, com 1 MiB exato | Todos os status esperados e bytes iguais | Conforme esperado | ✅ Passou |

## 5. Evidências

Saída do terminal em 30/11/2026.

### `flutter analyze`

```text
Analyzing Lanche_Facil_Entrega_Final...
No issues found! (ran in 10.2s)
```

### `flutter test`

```text
00:00 +0: test/unit/staff_api_test.dart: login envia as credenciais e recebe o token
00:00 +1: test/unit/staff_api_test.dart: senha incorreta vira erro HTTP 401
00:00 +2: test/unit/staff_api_test.dart: cadastro de consulta cria uma conta sem permissão de envio
00:00 +3: test/unit/staff_api_test.dart: rotas protegidas levam Authorization: Bearer
00:00 +4: test/unit/staff_api_test.dart: upload usa POST multipart/form-data, Bearer e informa o progresso
00:00 +5: test/unit/staff_api_test.dart: o progresso avança por etapas em um arquivo grande
00:00 +6: test/unit/staff_api_test.dart: perfil de consulta recebe HTTP 403 no upload
00:00 +7: test/unit/staff_api_test.dart: logout revoga o token: o uso seguinte recebe 401
00:00 +8: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário válido: PNG, JPG, JPEG e PDF no tipo correto
00:00 +9: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário válido: PDF de 1 MB (1.000.000 bytes)
00:00 +10: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário de limite: exatamente 1 MiB passa e 1 byte a mais não
00:00 +11: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário de limite: nome com 160 e 161 caracteres
00:00 +12: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário inválido: arquivo vazio
00:00 +13: test/unit/staff_rules_test.dart: Validação do arquivo antes do envio cenário inválido: formato não aceito ou no tipo errado
00:00 +14: test/unit/staff_rules_test.dart: Validação do login cenário válido: e-mail completo e senha com 8 caracteres ou mais
00:00 +15: test/unit/staff_rules_test.dart: Validação do login cenário de limite: senha com 7, 8, 128 e 129 caracteres
00:00 +16: test/unit/staff_rules_test.dart: Validação do login cenário inválido: e-mail incompleto, vazio ou ausente
00:00 +17: test/unit/staff_rules_test.dart: Mensagens para os códigos HTTP cenário válido: 401 e 403 têm mensagens próprias
00:00 +18: test/unit/staff_rules_test.dart: Mensagens para os códigos HTTP cenário de limite: 500 é erro do servidor e 499 não
00:00 +19: test/unit/staff_rules_test.dart: Mensagens para os códigos HTTP cenário inválido: sem resposta ou código desconhecido
00:00 +20: test/unit/staff_rules_test.dart: Progresso e tamanho exibidos o progresso fica entre 0 e 1
00:00 +21: test/unit/staff_rules_test.dart: Progresso e tamanho exibidos formata bytes e KiB
00:01 +22: test/widget/staff_app_test.dart: campos inválidos não geram requisição
00:02 +23: test/widget/staff_app_test.dart: arquivo acima do limite mantém o envio bloqueado
00:02 +24: test/widget/staff_app_test.dart: perfil de consulta vê o HTTP 403 e não gera notificação
00:03 +25: test/widget/staff_app_test.dart: marcar "Conta de consulta" cadastra sem permissão de envio
00:03 +26: test/widget/staff_app_test.dart: HTTP 401 durante o upload volta para o login
00:03 +27: All tests passed!
```

### `flutter test integration_test/app_test.dart`

```text
00:00 +0: login, upload com notificação, sessão guardada e logout
00:09 +1: senha incorreta mostra HTTP 401 e não abre a área restrita
00:11 +2: usuário sem permissão recebe HTTP 403 no envio
00:15 +3: All tests passed!
```

### `flutter test integration_test/api_local_test.dart` (API local)

```text
00:00 +0: API local: cadastro, envio, logout, 401 e 403
00:18 +1: All tests passed!
```

### Telas do app

<figure><img src="evidencias/nome-tamanho.png" width="250" alt="Nome e tamanho antes do envio"><figcaption>Nome e tamanho antes do envio</figcaption></figure>
<figure><img src="evidencias/exato.png" width="250" alt="Arquivo de exatamente 1 MiB aceito"><figcaption>Arquivo de exatamente 1 MiB aceito</figcaption></figure>
<figure><img src="evidencias/acima.png" width="250" alt="1 byte acima do limite: bloqueado"><figcaption>1 byte acima do limite: bloqueado</figcaption></figure>
<figure><img src="evidencias/notificacao.png" width="250" alt="Notificação de envio concluído"><figcaption>Notificação de envio concluído</figcaption></figure>
<figure><img src="evidencias/consulta-403.png" width="250" alt="Consulta vê a foto de outra conta e recebe HTTP 403 ao enviar"><figcaption>Consulta vê a foto de outra conta e recebe HTTP 403 ao enviar</figcaption></figure>

## 6. Resultados e limitações

**Resultado:** 27 testes unitários e de tela e 4 testes de integração passaram; `flutter analyze` sem apontamentos.

**Falhas encontradas e corrigidas**

| Falha | Correção |
|---|---|
| A barra de progresso saltava de 0% para 100%, porque o arquivo era entregue de uma vez | Envio em blocos de 16 KiB, com teste (CT21) |
| Em rede muito lenta, um arquivo perto de 1 MiB mostrava falha, embora o servidor o salvasse | Tempo de espera do envio aumentado de 25 para 90 segundos |
| Testes do erro 403 aceitavam o aviso fixo da conta de consulta, que também cita "HTTP 403" | Passaram a exigir a mensagem de erro devolvida pela API |

**O que não é automático e como foi verificado:** o seletor nativo, a exibição da notificação e o download da ficha foram conferidos manualmente no emulador (casos "Manual").

**Limitações**

- Nenhum teste foi feito em celular físico nem em iOS.
- No emulador, o envio é rápido demais para a barra mostrar percentuais intermediários; eles são conferidos no teste CT21.
- A correção do tempo de espera em rede lenta não foi reproduzida de novo depois do ajuste.
- Os testes automatizados do fluxo principal usam um servidor simulado; o servidor de verdade é coberto pelo teste com a API local e pelo roteiro da API publicada.
