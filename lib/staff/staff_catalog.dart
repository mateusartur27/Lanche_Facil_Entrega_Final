import 'package:flutter/material.dart';

import 'staff_api.dart';
import 'staff_file.dart';
import 'staff_notifications.dart';
import 'staff_product.dart';

/// Área protegida: lista os produtos da conta autenticada.
class StaffCatalog extends StatefulWidget {
  /// Só é construída depois que a API aceita a sessão.
  const StaffCatalog({
    super.key,
    required this.api,
    required this.token,
    required this.profile,
    required this.notifications,
    required this.pickFile,
    required this.onLogout,
    required this.onExpired,
  });

  /// Cliente da API.
  final StaffApi api;

  /// Token enviado nas requisições protegidas.
  final String token;

  /// Conta conectada e sua permissão de envio.
  final StaffProfile profile;

  /// Serviço de notificação, repassado à tela do produto.
  final StaffNotifications notifications;

  /// Seletor de arquivos, repassado à tela do produto.
  final DocumentPicker pickFile;

  /// Chamado ao tocar em Sair.
  final Future<void> Function() onLogout;

  /// Chamado quando a API responde 401.
  final Future<void> Function() onExpired;

  @override
  State<StaffCatalog> createState() => _StaffCatalogState();
}

class _StaffCatalogState extends State<StaffCatalog> {
  List<CatalogEntry> _entries = const [];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Busca os produtos com o token; um 401 encerra a sessão e volta ao login.
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final entries = await widget.api.catalog(widget.token);
      if (mounted) setState(() => _entries = entries);
    } on StaffApiError catch (error) {
      if (!mounted) return;
      if (error.status == 401) {
        await widget.onExpired();
        return;
      }
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Abre o produto e, ao voltar, atualiza a lista ou encerra a sessão expirada.
  Future<void> _open(CatalogEntry item) async {
    final expired = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => StaffProduct(
          api: widget.api,
          token: widget.token,
          entry: item,
          canUpload: widget.profile.canUpload,
          notifications: widget.notifications,
          pickFile: widget.pickFile,
        ),
      ),
    );
    if (!mounted) return;
    if (expired == true) {
      await widget.onExpired();
    } else {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão do cardápio'),
        actions: [
          IconButton(
            tooltip: 'Atualizar cardápio',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            key: const Key('logout'),
            tooltip: 'Sair',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                // Mostra quem está conectado e o que o perfil permite.
                Text(widget.profile.email, style: theme.textTheme.titleMedium),
                Text(
                  widget.profile.canUpload
                      ? 'Perfil de funcionário'
                      : 'Perfil de consulta',
                ),
                const SizedBox(height: 16),
                Text('Produtos', style: theme.textTheme.headlineSmall),
                if (_loading) const LinearProgressIndicator(),
                if (_error != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _load,
                    child: const Text('Tentar novamente'),
                  ),
                ],
                if (!_loading && _error == null && _entries.isEmpty)
                  const Text('Nenhum produto disponível.'),
                // Um cartão por produto, indicando se já tem foto ou ficha técnica.
                for (final item in _entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Card(
                      child: ListTile(
                        key: Key('product-${item.product.id}'),
                        leading: Icon(
                          item.attachments.containsKey(AttachmentKind.photo)
                              ? Icons.image_outlined
                              : Icons.fastfood_outlined,
                        ),
                        title: Text(item.product.name),
                        subtitle: Text(
                          [
                            item.product.category,
                            if (item.attachments.containsKey(
                              AttachmentKind.photo,
                            ))
                              'Foto',
                            if (item.attachments.containsKey(
                              AttachmentKind.sheet,
                            ))
                              'Ficha técnica',
                          ].join(' · '),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(item),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
