# Documentação da API

A API REST do Lanche Fácil fica em [`cloudflare-api`](../cloudflare-api) (Cloudflare Workers com banco D1).

**Endereço base:** `https://lanche-facil-etapa3.mateus2002ns.workers.dev`

## Autenticação e autorização

- O cadastro e o login devolvem um token. As demais rotas exigem o cabeçalho `Authorization: Bearer <token>`.
- O token expira em 24 horas ou quando a pessoa sai.
- Há dois perfis: `funcionario` envia e consulta; `consulta` só consulta. A permissão é conferida pelo servidor em cada envio.
- Fotos e fichas são do cardápio: todas as contas veem o envio mais recente de cada produto, e um envio novo substitui o que aparece para todos. Arquivos enviados antes de 30/11/2026, quando cada conta via apenas os seus, continuam visíveis só para quem os enviou.
- As senhas são derivadas com PBKDF2 e sal aleatório. O servidor guarda apenas o hash do token.

## Endpoints

| Método e rota | Protegida | Para quê |
|---|---|---|
| `POST /auth/cadastro` | não | Criar conta |
| `POST /auth/login` | não | Entrar |
| `GET /auth/perfil` | sim | Validar o token guardado |
| `POST /auth/logout` | sim | Encerrar a sessão |
| `GET /produtos` | sim | Listar o cardápio |
| `POST /produtos/{id}/anexos/{tipo}` | sim | Enviar arquivo (só `funcionario`) |
| `GET /produtos/{id}/anexos/{tipo}` | sim | Baixar arquivo |

**Parâmetros da URL:** `{id}` é o identificador do produto (ex.: `cachorro-quente`) e `{tipo}` é `foto` ou `ficha`.

### Cadastro e login

Cabeçalho: `Content-Type: application/json`. Corpo:

```json
{ "email": "pessoa@exemplo.test", "senha": "uma senha de 8 a 128 caracteres" }
```

No cadastro, `"perfil": "consulta"` é opcional e cria uma conta que só visualiza. Sem ele, a conta é de funcionário.

Resposta 200:

```json
{ "token": "<64 caracteres>", "email": "pessoa@exemplo.test", "perfil": "funcionario" }
```

Erros: 400, 401 (só no login), 409 (só no cadastro), 429.

### Perfil e logout

Cabeçalho: `Authorization: Bearer <token>`. Sem corpo.

```json
{ "email": "pessoa@exemplo.test", "perfil": "funcionario" }
```

```json
{ "encerrada": true }
```

Erro: 401.

### Cardápio

Cabeçalho: `Authorization: Bearer <token>`. Resposta 200 (campos principais):

```json
[
  {
    "id": "cachorro-quente",
    "nome": "Cachorro-quente",
    "descricao": "Pão, salsicha, molho, milho, batata palha e complementos.",
    "categoria": "Lanches",
    "preco": 1400,
    "anexos": { "foto": { "nome": "foto.png", "tamanho": 20480 } }
  }
]
```

`preco` está em centavos. `anexos` vem vazio quando a conta ainda não enviou nada. Erro: 401.

### Enviar arquivo

Cabeçalhos: `Authorization: Bearer <token>` e `Content-Type: multipart/form-data`. Corpo: um único arquivo no campo `arquivo`.

- `foto`: PNG ou JPG. `ficha`: PDF.
- Até 1.048.576 bytes (1 MiB), inclusive. O nome pode ter até 160 caracteres.
- A API confere a extensão e os primeiros bytes do conteúdo.
- O novo envio passa a ser o exibido, para todas as contas, no lugar do anterior do mesmo tipo.

Resposta 200:

```json
{ "nome": "foto.png", "tamanho": 20480 }
```

Erros: 400, 401, 403, 404, 413, 415.

### Baixar arquivo

Cabeçalho: `Authorization: Bearer <token>`. Resposta 200: os bytes do arquivo, com `Content-Type` `image/png`, `image/jpeg` ou `application/pdf`. Erros: 401, 404.

## Códigos de status e tratamento no app

Todo erro vem como `{ "erro": "mensagem" }`. O app mostra essa mensagem precedida do código; se ela não vier, usa uma mensagem própria ([staff_rules.dart](../lib/staff/staff_rules.dart)).

| Código | Significado | O que o app faz |
|---|---|---|
| 200 | Sucesso | Segue o fluxo; no envio, confirma na tela e notifica |
| 400 | Dados inválidos ou arquivo ausente | Mostra a mensagem |
| 401 | Credenciais erradas, token inválido ou expirado | No login, mostra o erro; com sessão aberta, apaga o token e volta ao login |
| 403 | Perfil sem permissão | Mostra a mensagem na tela do produto, sem sair |
| 404 | Produto, arquivo ou rota inexistente | Mostra a mensagem |
| 409 | E-mail já cadastrado | Mostra a mensagem no cadastro |
| 413 | Arquivo acima do limite | Mostra a mensagem (o app já bloqueia antes) |
| 415 | Formato não aceito | Mostra a mensagem |
| 429 | Mais de 12 tentativas de cadastro ou login por minuto | Mostra a mensagem |
| 500 | Falha do servidor | Mostra a mensagem |
| Sem resposta | Sem internet ou tempo esgotado | "Falha de comunicação. Verifique a conexão e tente novamente." |

## Configuração do endereço no app

O app usa o endereço base acima. Para apontar para outro servidor:

```bash
flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

## Rodar a API no computador

Em `cloudflare-api`, com Node.js 22 ou superior:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev --port 8787
```

O primeiro comando cria o banco local com os produtos de exemplo. `10.0.2.2` é o endereço do computador visto pelo emulador. HTTP sem criptografia só é aceito no APK de depuração.
