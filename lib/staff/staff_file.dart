import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Arquivo escolhido pela pessoa, antes de ser carregado na memória.
class PickedDocument {
  /// Cria a descrição de um arquivo; [read] entrega os bytes sob demanda.
  const PickedDocument({
    required this.name,
    required this.size,
    required this.read,
  });

  /// Nome com extensão.
  final String name;

  /// Tamanho em bytes.
  final int size;

  /// Lê o conteúdo completo.
  final Future<Uint8List> Function() read;
}

/// Abre um seletor limitado às [extensions]. Retorna `null` se for cancelado.
typedef DocumentPicker =
    Future<PickedDocument?> Function(List<String> extensions);

/// Implementação real, com o seletor do dispositivo (pacote `file_picker`).
Future<PickedDocument?> pickDocument(List<String> extensions) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: extensions,
  );
  if (file == null) return null;
  return PickedDocument(
    name: file.name,
    size: await file.length(),
    read: file.readAsBytes,
  );
}
