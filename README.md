# Lanche Fácil — Gestão do Cardápio

Aplicativo Flutter da disciplina de Desenvolvimento de Aplicações Móveis e Distribuídas (Faculdade FANS). O funcionário entra com e-mail e senha, consulta os produtos, envia fotos (PNG ou JPG) e fichas técnicas (PDF) para uma API real e recebe uma notificação no Android quando o envio termina.

**Autores:** Rafael Araújo Nascimento e Mateus Artur Santos.

## O que foi entregue

As três etapas da atividade de testes e documentação:

- ✅ **Etapa 1 — Testes unitários** das regras do app, com casos válidos, de limite e inválidos ([test/unit](test/unit)). Passo 2 do roteiro.
- ✅ **Etapa 2 — Teste de integração** do fluxo login → upload → notificação → logout ([integration_test/app_test.dart](integration_test/app_test.dart)). Passo 3.
- ✅ **Etapa 3 — Documentação técnica**: este README, [documentação da API](docs/API.md) e comentários `///` no código. Passo 4.

Os 13 requisitos do trabalho (o número do passo indica onde conferir):

- ✅ 01 Tela de login — passos 7 e 8
- ✅ 02 Autenticação por token — passo 8
- ✅ 03 Armazenamento seguro do token — passo 9
- ✅ 04 Requisições com `Authorization: Bearer` — passos 9 e 12
- ✅ 05 Controle de acesso — passo 14
- ✅ 06 Seleção de PDF, PNG e JPG — passos 12 e 13
- ✅ 07 Nome e tamanho do arquivo — passo 12
- ✅ 08 Validação (sem arquivo ou acima de 1 MiB) — passo 11
- ✅ 09 Upload `POST multipart/form-data` — passos 12, 13 e 16
- ✅ 10 Progresso do upload — passo 12
- ✅ 11 Tratamento de HTTP 200, 401 e 403 — passos 8, 12 e 14
- ✅ 12 Notificação local — passos 10, 12 e 13
- ✅ 13 Logout — passo 15

## Roteiro de testes

Siga os passos na ordem. Eles testam tudo o que está na lista acima.

### Antes de começar

- Instale o Flutter 3.41.9, o JDK 17 e o Android SDK (confira com `flutter doctor`).
- Abra um emulador Android ou conecte um celular com depuração USB.
- Tenha internet. O passo 5 também usa o Node.js 22.
- Separe uma foto e um PDF de até 1 MiB, e uma foto **acima** de 1 MiB. No emulador, arraste os arquivos para a janela dele.
- Baixe o projeto:

```bash
git clone https://github.com/mateusartur27/Lanche_Facil_Entrega_Final.git
cd Lanche_Facil_Entrega_Final
```

### Parte 1 — No terminal

**1. Preparar o projeto**

```bash
flutter pub get
flutter analyze
```

Esperado: `No issues found!`

**2. Testes unitários e de tela (Etapa 1)**

```bash
flutter test
```

Esperado: `All tests passed!`

**3. Teste de integração (Etapa 2)** — com o emulador ou celular ligado

```bash
flutter test integration_test/app_test.dart
```

Esperado: `All tests passed!`

**4. Documentação do código (Etapa 3)**

```bash
dart doc
```

Esperado: `Success!` e as páginas geradas em `doc/api/index.html`.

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

Esperado: o arquivo `build/app/outputs/flutter-apk/app-release.apk` é criado e o app **Lanche Fácil** aparece no aparelho. Para instalar sem cabo, copie o APK para o celular, abra-o e autorize a instalação.

### Parte 2 — No aplicativo

**7. Campos vazios** (requisito 01)
Toque em **Entrar** sem preencher nada.
Esperado: aparecem os avisos de e-mail e senha.

**8. Cadastro e login** (01, 02, 11)
Digite um e-mail inventado (ex.: `avaliacao.seunome@exemplo.test`) e uma senha de 8 caracteres ou mais, e toque em **Criar conta**. Toque em **Sair**, tente entrar com a senha errada e depois com a certa.
Esperado: senha errada mostra **HTTP 401**; a certa abre o cardápio com **Perfil de funcionário**.

**9. Sessão guardada** (03, 04)
Feche o app pela tela de apps recentes e abra de novo.
Esperado: entra direto, sem pedir senha.

**10. Permissão de notificação** (12)
Abra **Cachorro-quente**, toque em **Ativar notificações** e permita.
Esperado: **Notificações ativadas.**

**11. Validação** (08)
Veja o botão **Enviar** antes de escolher um arquivo. Depois escolha a foto acima de 1 MiB.
Esperado: o botão fica desabilitado; o app avisa do limite e continua bloqueando o envio.

**12. Enviar uma foto** (04, 06, 07, 09, 10, 11, 12)
Em **Foto do produto**, escolha a foto menor, confira o nome e o tamanho e toque em **Enviar**.
Esperado: barra de progresso (rápida em redes boas), mensagem **Arquivo salvo no servidor.**, foto no produto e notificação **Arquivo enviado com sucesso**.

**13. Enviar a ficha técnica** (06, 09, 12)
Selecione **Ficha técnica**, envie o PDF e toque no ícone de baixar.
Esperado: a ficha aparece pelo nome, o PDF baixado é o mesmo e chega outra notificação.

**14. Usuário sem permissão** (05, 11)
Toque em **Sair** e entre com `consulta@lanchefacil.test`, senha `ConsultaFANS2026!` (conta de demonstração). Abra um produto, escolha um arquivo e toque em **Enviar**.
Esperado: **Perfil de consulta** e erro **HTTP 403**; nada é salvo.

**15. Logout** (13)
Toque em **Sair**, use o botão Voltar e reabra o app.
Esperado: continua na tela de login.

**16. Arquivos continuam no servidor** (09)
Entre com a conta do passo 8 e abra **Cachorro-quente**.
Esperado: a foto e a ficha continuam lá.

## Como o projeto está organizado

- `lib/main.dart` — entrada do app
- `lib/staff/staff_app.dart` — login, sessão e logout
- `lib/staff/staff_catalog.dart` e `staff_product.dart` — cardápio e envio de arquivos
- `lib/staff/staff_api.dart` — comunicação com a API (Dio)
- `lib/staff/staff_notifications.dart` — notificação local
- `lib/staff/staff_file.dart` — seleção de arquivos
- `lib/staff/staff_rules.dart` — regras de validação, testadas sem tela
- `test/` e `integration_test/` — testes
- `cloudflare-api/` — servidor (Cloudflare Workers e banco D1)

**Tecnologias:** Flutter 3.41.9, Dart 3.11, JDK 17, Android SDK 36, `dio`, `file_picker`, `flutter_local_notifications` e `flutter_secure_storage`.

**Configuração:** não é preciso configurar nada; o app já usa a API publicada. Endereços, rotas e como rodar o servidor no computador estão em [docs/API.md](docs/API.md).
