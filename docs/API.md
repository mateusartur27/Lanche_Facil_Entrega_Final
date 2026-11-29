# API do Lanche Fácil

Endereço base: `https://lanche-facil-etapa3.mateus2002ns.workers.dev`

As rotas protegidas exigem o cabeçalho `Authorization: Bearer <token>`. O token expira em 24 horas; depois disso a resposta é 401 e o app volta ao login. Os erros vêm como `{"erro": "mensagem"}`.

## Rotas

### `POST /auth/cadastro`
Envio: JSON `{email, senha}`. Resposta: `{token, email, perfil}`. Erros: 400, 409, 429.

### `POST /auth/login`
Envio: JSON `{email, senha}`. Resposta: `{token, email, perfil}`. Erros: 400, 401, 429.

### `GET /auth/perfil`
Protegida. Resposta: `{email, perfil}`. Erro: 401.

### `POST /auth/logout`
Protegida. Resposta: `{encerrada: true}`. Erro: 401.

### `GET /produtos`
Protegida. Resposta: lista de produtos com `anexos`. Erro: 401.

### `POST /produtos/{id}/anexos/{foto|ficha}`
Protegida, `multipart/form-data`, campo `arquivo`. Resposta: `{nome, tamanho}`. Erros: 400, 401, 403, 404, 413, 415.

### `GET /produtos/{id}/anexos/{foto|ficha}`
Protegida. Resposta: o conteúdo do arquivo. Erros: 401, 404.

## Segurança

As senhas são derivadas com PBKDF2 e sal aleatório. O servidor guarda apenas o hash do token e confere o perfil em cada envio.

## Rodar o servidor no computador (opcional)

Em `cloudflare-api`, com Node.js 22 ou superior:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --file schema.sql
npx --yes wrangler@4.54.0 dev
```

Na raiz do projeto, para usar esse servidor no emulador:

```bash
flutter run --dart-define=STAFF_API_URL=http://10.0.2.2:8787
```

Para criar o perfil de consulta local, cadastre a conta no app e rode em `cloudflare-api`:

```bash
npx --yes wrangler@4.54.0 d1 execute DB --local --command "UPDATE usuarios SET perfil = 'consulta' WHERE email = 'consulta@lanchefacil.test'"
```
