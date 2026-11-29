import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'staff_api.dart';
import 'staff_catalog.dart';
import 'staff_file.dart';
import 'staff_notifications.dart';

/// Raiz da gestão: decide entre o formulário de login e a área protegida.
class StaffApp extends StatefulWidget {
  /// Os parâmetros opcionais substituem a rede, as notificações e o seletor
  /// nos testes; em produção ficam `null` e usam as implementações reais.
  const StaffApp({super.key, this.api, this.notifications, this.pickFile});

  /// Cliente da API.
  final StaffApi? api;

  /// Serviço de notificação local.
  final StaffNotifications? notifications;

  /// Seletor de arquivos.
  final DocumentPicker? pickFile;

  @override
  State<StaffApp> createState() => _StaffAppState();
}

// Guarda a sessão (token e perfil) e decide qual tela mostrar.
class _StaffAppState extends State<StaffApp> {
  // Nome sob o qual o token fica no armazenamento seguro do Android.
  static const _sessionKey = 'staff.session';
  final _storage = const FlutterSecureStorage();
  late final StaffApi _api = widget.api ?? StaffApi();
  late final StaffNotifications _notifications =
      widget.notifications ?? StaffNotifications();
  StaffProfile? _profile;
  String? _token;
  String? _message;
  bool _loading = true;
  bool _restoreFailed = false;

  // A sessão sobrevive à reabertura no Android. No navegador, o token fica em memória.
  bool get _persistSession =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  // No Android, lê o token armazenado e consulta o perfil para validar a sessão no servidor.
  Future<void> _restore() async {
    setState(() {
      _loading = true;
      _restoreFailed = false;
      _message = null;
    });
    try {
      final token = _persistSession
          ? await _storage.read(key: _sessionKey)
          : null;
      if (token == null || !mounted) return;
      try {
        final profile = await _api.profile(token);
        if (!mounted) return;
        _token = token;
        _profile = profile;
      } on StaffApiError catch (error) {
        if (error.status != 401) rethrow;
        await _storage.delete(key: _sessionKey);
        _message = error.toString();
      }
    } catch (error) {
      _restoreFailed = true;
      _message = error is StaffApiError
          ? error.toString()
          : 'Não foi possível ler a sessão armazenada.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Só abre a gestão depois que a API aceita as credenciais e emite o token.
  Future<void> _login(
    String email,
    String password,
    bool signup,
    bool viewer,
  ) async {
    final result = await _api.signIn(
      email,
      password,
      signup: signup,
      viewer: viewer,
    );
    if (_persistSession) {
      try {
        // A gravação segura acontece antes de liberar a tela protegida.
        await _storage.write(key: _sessionKey, value: result.token);
      } catch (_) {
        throw const StaffApiError(
          null,
          'Não foi possível guardar a sessão no dispositivo.',
        );
      }
    }
    if (!mounted) return;
    setState(() {
      _token = result.token;
      _profile = result.profile;
      _message = null;
    });
  }

  // Limpa a sessão local e, no logout, pede à API que revogue o token.
  Future<void> _endSession({bool expired = false}) async {
    if (_loading) return;
    final token = _token;
    setState(() => _loading = true);
    String? message = expired ? 'Sua sessão expirou. Entre novamente.' : null;
    var storageCleared = true;
    try {
      if (_persistSession) await _storage.delete(key: _sessionKey);
    } catch (_) {
      storageCleared = false;
    }
    if (!expired && token != null) {
      try {
        await _api.logout(token);
      } on StaffApiError catch (error) {
        if (error.status != 401) {
          message =
              'Você saiu do aplicativo. O servidor não confirmou o encerramento da sessão.';
        } else {
          storageCleared = true;
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _token = null;
      // Sem perfil em memória, a tela inicial volta a renderizar o formulário de login.
      _profile = null;
      _loading = false;
      _restoreFailed = !storageCleared;
      _message = storageCleared
          ? message
          : 'Não foi possível remover a sessão do dispositivo. Tente limpar a sessão novamente.';
    });
  }

  @override
  Widget build(BuildContext context) {
    // Enquanto confere a sessão, mostra apenas o carregamento.
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // Falha ao validar a sessão (sem internet, por exemplo): permite tentar de novo.
    if (_restoreFailed) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_message ?? 'Falha ao abrir a sessão.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _restore,
                  child: const Text('Tentar novamente'),
                ),
                TextButton(
                  onPressed: () => _endSession(expired: true),
                  child: const Text('Limpar sessão'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Controle de acesso: sem sessão válida só existe a tela de login.
    final profile = _profile;
    if (profile == null) {
      return _LoginForm(submit: _login, sessionMessage: _message);
    }
    return StaffCatalog(
      api: _api,
      token: _token!,
      profile: profile,
      notifications: _notifications,
      pickFile: widget.pickFile ?? pickDocument,
      onLogout: _endSession,
      onExpired: () => _endSession(expired: true),
    );
  }
}

// O formulário usa os mesmos campos de e-mail e senha para entrar e criar conta.
class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.submit, required this.sessionMessage});

  final Future<void> Function(String, String, bool, bool) submit;
  final String? sessionMessage;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signup = false;
  bool _viewer = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Valida os campos antes da requisição e bloqueia envios repetidos enquanto aguarda.
  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.submit(_email.text.trim(), _password.text, _signup, _viewer);
    } on StaffApiError catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = _error ?? widget.sessionMessage;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AutofillGroup(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Image.asset(
                              'assets/icons/app_icon.png',
                              width: 56,
                              height: 56,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Lanche Fácil',
                            style: theme.textTheme.headlineMedium,
                          ),
                          const Text('Gestão do cardápio'),
                          const SizedBox(height: 24),
                          Text(
                            _signup ? 'Criar conta' : 'Entrar',
                            style: theme.textTheme.titleLarge,
                          ),
                          if (_signup)
                            const Text(
                              'Use um e-mail válido. A conta fica pronta na hora.',
                            ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const Key('email'),
                            controller: _email,
                            enabled: !_busy,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                            ),
                            validator: validateEmail,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const Key('password'),
                            controller: _password,
                            enabled: !_busy,
                            obscureText: _obscure,
                            onFieldSubmitted: (_) => _submit(),
                            autofillHints: [
                              _signup
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              suffixIcon: IconButton(
                                onPressed: _busy
                                    ? null
                                    : () =>
                                          setState(() => _obscure = !_obscure),
                                tooltip: _obscure
                                    ? 'Mostrar senha'
                                    : 'Ocultar senha',
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: validatePassword,
                          ),
                          // Só no cadastro: cria uma conta sem permissão de envio.
                          if (_signup)
                            CheckboxListTile(
                              key: const Key('viewer-account'),
                              value: _viewer,
                              onChanged: _busy
                                  ? null
                                  : (value) => setState(() => _viewer = value!),
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: const Text('Conta de consulta'),
                              subtitle: const Text(
                                'Só visualiza, não envia arquivos.',
                              ),
                            ),
                          if (message != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              message,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton(
                            key: const Key('submit-login'),
                            onPressed: _busy ? null : _submit,
                            child: Text(
                              _busy
                                  ? 'Aguarde…'
                                  : _signup
                                  ? 'Cadastrar e entrar'
                                  : 'Entrar',
                            ),
                          ),
                          TextButton(
                            key: const Key('toggle-signup'),
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _signup = !_signup;
                                    _viewer = false;
                                    _error = null;
                                  }),
                            child: Text(
                              _signup ? 'Já tenho conta' : 'Criar conta',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
