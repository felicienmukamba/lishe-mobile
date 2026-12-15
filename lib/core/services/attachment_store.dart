import 'dart:io';

import 'package:path/path.dart' as p;

/// Photos des fiches : `<documents>/attachments/<client_uuid>/<fichier>`.
/// Seuls les chemins relatifs à [documents] sont mis en base.
class AttachmentStore {
  const AttachmentStore(this.documents);

  final Directory documents;

  File resolve(String relativePath) =>
      File(p.join(documents.path, relativePath));

  /// Copie [source] dans le dossier de la fiche et renvoie le chemin relatif.
  Future<String> import(
    File source, {
    required String clientUuid,
    required String questionCode,
  }) async {
    final safeCode = questionCode.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final relative = p.posix.join(
      'attachments',
      clientUuid,
      '${safeCode}_$stamp.jpg',
    );
    final target = resolve(relative);
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    return relative;
  }

  Future<void> delete(String relativePath) async {
    final file = resolve(relativePath);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteAllOf(String clientUuid) =>
      _deleteFolder(p.join('attachments', clientUuid));

  Future<void> deleteAll() => _deleteFolder('attachments');

  Future<void> _deleteFolder(String relativePath) async {
    final folder = Directory(p.join(documents.path, relativePath));
    if (await folder.exists()) await folder.delete(recursive: true);
  }
}
