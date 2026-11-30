# Roteiro de testes

Siga os passos na ordem. Eles testam o que o enunciado pede. Voltar ao [README](../README.md).

**Antes de começar**

- Baixe o projeto e rode `flutter pub get`, como em [Instalação](../README.md#instalação-e-execução).
- Abra um emulador Android ou conecte um celular com depuração USB.
- Tenha internet. O passo 5 também usa o Node.js 22.
- Coloque no aparelho os arquivos de [docs/arquivos-teste](arquivos-teste), mais uma foto e um PDF seus, menores que 1 MiB. No emulador, arraste os arquivos para a janela dele.

| Arquivo | Tamanho | O app deve |
|---|---|---|
| [`foto-exatamente-1mib.png`](arquivos-teste/foto-exatamente-1mib.png) | 1.048.576 bytes | aceitar |
| [`ficha-exatamente-1mib.pdf`](arquivos-teste/ficha-exatamente-1mib.pdf) | 1.048.576 bytes | aceitar |
| [`foto-1mib-mais-1-byte.png`](arquivos-teste/foto-1mib-mais-1-byte.png) | 1.048.577 bytes | recusar |

## Parte 1 — No terminal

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

Para o teste contra a API local, siga [estes comandos](TESTES.md#3-como-executar). Esperado: `All tests passed!`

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

## Parte 2 — No aplicativo

Os passos seguem a ordem do [fluxo esperado](REQUISITOS.md#3-fluxo-esperado-da-aplicação) e testam também o restante dos requisitos:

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
Veja o botão **Enviar** antes de escolher um arquivo. Depois escolha [`foto-1mib-mais-1-byte.png`](arquivos-teste/foto-1mib-mais-1-byte.png).\
Esperado: o botão fica desabilitado; o app avisa do limite e continua bloqueando o envio.

**12. Arquivo com exatamente 1 MiB**\
Em **Foto do produto**, escolha [`foto-exatamente-1mib.png`](arquivos-teste/foto-exatamente-1mib.png) e toque em **Enviar**. Em **Ficha técnica**, faça o mesmo com [`ficha-exatamente-1mib.pdf`](arquivos-teste/ficha-exatamente-1mib.pdf).\
Esperado: os dois são aceitos, com **Arquivo salvo no servidor.** e a notificação.

**13. Enviar uma foto**\
Em **Foto do produto**, escolha a sua foto, confira o nome e o tamanho e toque em **Enviar**.\
Esperado: barra de progresso (rápida em redes boas), mensagem **Arquivo salvo no servidor.**, foto no produto e notificação **Arquivo enviado com sucesso**.

**14. Enviar a ficha técnica**\
Selecione **Ficha técnica**, envie o seu PDF e toque no ícone de baixar.\
Esperado: a ficha aparece pelo nome, o PDF baixado é o mesmo e chega outra notificação.

**15. Conta de consulta (sem permissão)**\
Toque em **Sair** e em **Criar conta**. Use outro e-mail inventado, **marque a caixa Conta de consulta** e toque em **Cadastrar e entrar**. Abra **Cachorro-quente**: a foto e a ficha enviadas pela outra conta aparecem. Escolha um arquivo e toque em **Enviar**.\
Esperado: **Perfil de consulta** e erro **HTTP 403**; nada é salvo.

**16. Logout**\
Toque em **Sair**, use o botão Voltar e reabra o app.\
Esperado: continua na tela de login.

**17. Arquivos continuam no servidor**\
Entre com a conta do passo 8 e abra **Cachorro-quente**.\
Esperado: a foto e a ficha dos passos 13 e 14 continuam lá.
