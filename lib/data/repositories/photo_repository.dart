import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/attachment_store.dart';
import '../../domain/models/survey_response_model.dart';
import '../local/app_database.dart';
import 'response_repository.dart';
import 'survey_repository.dart';

/// Prise de photo, compression et rangement dans le dossier de la fiche.
class PhotoRepository {
  PhotoRepository(
    this._db,
    this._attachments,
    this._responses,
    this._surveys, {
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();

  static const _pendingKey = 'pending_photo';

  /// Lisible pour un carnet de santé, environ 200 à 400 Ko par photo.
  static const _maxSide = 1600.0;
  static const _quality = 70;

  final AppDatabase _db;
  final AttachmentStore _attachments;
  final ResponseRepository _responses;
  final SurveyRepository _surveys;
  final ImagePicker _picker;

  File resolve(String relativePath) => _attachments.resolve(relativePath);

  /// Renvoie le chemin relatif de la photo, ou `null` si l'utilisateur annule.
  Future<String?> capture({
    required String clientUuid,
    required String questionCode,
  }) async {
    // Android peut tuer l'application pendant que l'appareil photo est ouvert :
    // on note à quelle question la photo est destinée.
    await _db.writeSetting(
      _pendingKey,
      jsonEncode({'uuid': clientUuid, 'code': questionCode}),
    );
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        requestFullMetadata: false,
      );
      return photo == null
          ? null
          : await _store(photo, clientUuid, questionCode);
    } finally {
      await _db.writeSetting(_pendingKey, null);
    }
  }

  /// Rattache la photo prise juste avant que le système ne ferme l'application.
  Future<void> recoverLostPhoto() async {
    final pending = await _db.readSetting(_pendingKey);
    if (pending == null) return;
    await _db.writeSetting(_pendingKey, null);
    if (!Platform.isAndroid) return;
    final photo = (await _picker.retrieveLostData()).files?.firstOrNull;
    if (photo == null) return;

    final target = jsonDecode(pending) as Map;
    final uuid = target['uuid'] as String;
    final code = target['code'] as String;
    final response = await _responses.find(uuid);
    if (response == null || response.status != SyncStatus.draft) return;
    final schema = await _surveys.loadSchema(response.surveyVersionId);
    if (!schema.questionsByCode.containsKey(code)) return;
    await _responses.saveAnswers(
      uuid,
      schema: schema,
      changes: {code: await _store(photo, uuid, code)},
      sectionIndex: response.lastSectionIndex,
    );
  }

  Future<String> _store(XFile photo, String uuid, String code) async {
    final source = File(photo.path);
    try {
      final path = await _attachments.import(
        source,
        clientUuid: uuid,
        questionCode: code,
      );
      await source.delete();
      return path;
    } on FileSystemException {
      throw const LocalException(
        'La photo n\'a pas pu être enregistrée. Vérifiez l\'espace libre du '
        'téléphone.',
      );
    }
  }
}
