import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = AppServices.create(await getApplicationDocumentsDirectory());
  await services.recover();
  final session = await services.auth.currentSession();
  services.autoSync.start();
  runApp(LisheApp(services: services, initialSession: session));
}
