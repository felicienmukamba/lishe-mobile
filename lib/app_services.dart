import 'dart:io';

import 'package:flutter/foundation.dart';

import 'core/config/app_config.dart';
import 'core/services/attachment_store.dart';
import 'core/services/device_status_service.dart';
import 'core/services/location_service.dart';
import 'core/services/secure_store.dart';
import 'data/local/app_database.dart';
import 'data/remote/lishe_api.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/photo_repository.dart';
import 'data/repositories/response_repository.dart';
import 'data/repositories/subject_repository.dart';
import 'data/repositories/survey_repository.dart';
import 'data/sync/auto_sync_coordinator.dart';
import 'data/sync/sync_service.dart';
import 'domain/services/form_engine_service.dart';

/// Assemblage des dépendances, partagé par l'application et les tests.
class AppServices {
  AppServices({
    required this.db,
    required this.api,
    required this.secureStore,
    required this.attachments,
    required this.device,
    this.location = const LocationService(),
  });

  factory AppServices.create(Directory documents) {
    const secureStore = SecureStore();
    return AppServices(
      db: AppDatabase.open(documents),
      api: LisheApi(
        baseUrl: AppConfig.apiBaseUrl,
        readToken: secureStore.readToken,
      ),
      secureStore: secureStore,
      attachments: AttachmentStore(documents),
      device: DeviceStatusService(),
    );
  }

  final AppDatabase db;
  final LisheApi api;
  final SecureStore secureStore;
  final AttachmentStore attachments;
  final DeviceStatusService device;
  final LocationService location;

  final engine = FormEngineService();
  late final surveys = SurveyRepository(db);
  late final subjects = SubjectRepository(db);
  late final responses = ResponseRepository(db, attachments);
  late final photos = PhotoRepository(db, attachments, responses, surveys);
  late final auth = AuthRepository(
    db,
    api,
    secureStore,
    attachments,
    responses,
  );
  late final sync = SyncService(db, api, attachments, engine);
  late final autoSync = AutoSyncCoordinator(db, device, auth, responses, sync);

  /// Remet en ordre ce qu'une coupure a pu laisser en suspens.
  Future<void> recover() async {
    await sync.recoverInterrupted();
    try {
      await photos.recoverLostPhoto();
    } on Exception catch (e) {
      // Une photo irrécupérable ne doit pas empêcher d'ouvrir l'application.
      debugPrint('Photo non récupérée : $e');
    }
  }
}
