import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/app_services.dart';
import 'package:mobile/core/services/attachment_store.dart';
import 'package:mobile/core/services/device_status_service.dart';
import 'package:mobile/core/services/location_service.dart';
import 'package:mobile/core/services/secure_store.dart';
import 'package:mobile/data/local/app_database.dart';
import 'package:mobile/data/remote/lishe_api.dart';
import 'package:mobile/data/repositories/auth_repository.dart';
import 'package:mobile/data/repositories/response_repository.dart';
import 'package:mobile/data/repositories/subject_repository.dart';
import 'package:mobile/data/repositories/survey_repository.dart';
import 'package:mobile/data/sync/sync_service.dart';
import 'package:mobile/domain/models/gps_point.dart';

import 'fake_server.dart';

export 'demo_survey.dart';

/// Appareil simulé : réseau et batterie pilotés par le test.
class FakeDevice extends DeviceStatusService {
  bool online = true;
  bool lowBattery = false;
  final changes = StreamController<bool>.broadcast();

  @override
  Future<bool> get isOnline async => online;
  @override
  Stream<bool> get onlineChanges => changes.stream;
  @override
  Future<bool> get shouldSaveBattery async => lowBattery;
}

class FakeLocation extends LocationService {
  const FakeLocation();

  @override
  Stream<GpsPoint> positions() => Stream.value(
    const GpsPoint(latitude: -1.6792, longitude: 29.2228, accuracy: 6),
  );
}

/// L'application telle qu'assemblée en production : vraie base SQLite en
/// mémoire, vrai client HTTP, faux serveur et faux appareil.
class TestEnv {
  TestEnv() {
    FlutterSecureStorage.setMockInitialValues({});
    // Une base en mémoire par test, jamais partagée.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  final server = FakeServer();
  final device = FakeDevice();
  final documents = Directory.systemTemp.createTempSync('lishe_test');
  late final services = AppServices(
    db: AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    ),
    api: LisheApi(
      baseUrl: 'http://serveur.test/api/v1',
      readToken: const SecureStore().readToken,
      dio: Dio()..httpClientAdapter = server,
    ),
    secureStore: const SecureStore(),
    attachments: AttachmentStore(documents),
    device: device,
    location: const FakeLocation(),
  );

  AppDatabase get db => services.db;
  SecureStore get secureStore => services.secureStore;
  AttachmentStore get attachments => services.attachments;
  SurveyRepository get surveys => services.surveys;
  SubjectRepository get subjects => services.subjects;
  ResponseRepository get responses => services.responses;
  AuthRepository get auth => services.auth;
  SyncService get sync => services.sync;

  Future<void> dispose() async {
    await services.autoSync.dispose();
    await db.close();
    if (documents.existsSync()) documents.deleteSync(recursive: true);
  }
}
