/// Produto do cardápio, com os campos exibidos na gestão.
class Product {
  /// Lê o JSON devolvido por `GET /produtos`.
  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = json['nome'] as String,
      description = json['descricao'] as String,
      category = json['categoria'] as String;

  /// Identificador usado nas rotas de anexos.
  final String id;

  /// Nome exibido na lista.
  final String name;

  /// Descrição exibida no detalhe.
  final String description;

  /// Categoria do cardápio.
  final String category;
}
