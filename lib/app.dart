import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'app_services.dart';
import 'core/theme/app_theme.dart';
import 'data/sync/sync_service.dart';
import 'domain/models/survey_response_model.dart';
import 'domain/models/user_session.dart';
import 'presentation/auth/auth_cubit.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/collection/start_collection_screen.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/form/form_filler_screen.dart';
import 'presentation/sync_queue/sync_cubit.dart';
import 'presentation/sync_queue/sync_queue_screen.dart';

class LisheApp extends StatefulWidget {
  const LisheApp({required this.services, this.initialSession, super.key});

  final AppServices services;
  final UserSession? initialSession;

  @override
  State<LisheApp> createState() => _LisheAppState();
}

class _LisheAppState extends State<LisheApp> {
  late final _auth = AuthCubit(widget.services.auth, widget.initialSession);
  late final _sync = SyncCubit(widget.services.sync, widget.services.autoSync);
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _authChanges = _StreamListenable(_auth.stream);
  late final _router = GoRouter(
    refreshListenable: _authChanges,
    redirect: (_, state) {
      final atLogin = state.matchedLocation == '/login';
      if (!_auth.state.isUnlocked) return atLogin ? null : '/login';
      final renewing = state.uri.queryParameters.containsKey('renew');
      return atLogin && !renewing ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, state) => LoginScreen(
          isRenewal: state.uri.queryParameters.containsKey('renew'),
        ),
      ),
      GoRoute(
        path: '/',
        builder: (_, _) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'start/:surveyId',
            builder: (_, state) => StartCollectionScreen(
              surveyId: int.parse(state.pathParameters['surveyId']!),
            ),
          ),
          GoRoute(
            path: 'form/:uuid',
            builder: (_, state) =>
                FormFillerScreen(clientUuid: state.pathParameters['uuid']!),
          ),
          GoRoute(
            path: 'queue',
            builder: (_, state) => SyncQueueScreen(
              initialFilter: SyncStatus.values
                  .where((s) => s.wire == state.uri.queryParameters['status'])
                  .firstOrNull,
            ),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    _authChanges.dispose();
    _auth.close();
    _sync.close();
    super.dispose();
  }

  void _showReport(SyncReport report) {
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(report.message),
          duration: const Duration(seconds: 6),
          persist: false,
          action: report.needsLogin
              ? SnackBarAction(
                  label: 'Se reconnecter',
                  onPressed: () => _router.go('/login?renew'),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
    value: widget.services,
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _auth),
        BlocProvider.value(value: _sync),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SyncCubit, SyncState>(
            listenWhen: (before, after) => before.report != after.report,
            listener: (_, state) => _showReport(state.report!),
          ),
          // Dès l'ouverture de session, on profite du réseau s'il y en a.
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (before, after) =>
                !before.isUnlocked && after.isUnlocked,
            listener: (_, _) => unawaited(_sync.pull()),
          ),
        ],
        child: MaterialApp.router(
          title: 'LISHE Collecte',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          scaffoldMessengerKey: _messenger,
          routerConfig: _router,
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        ),
      ),
    ),
  );
}

/// Relance les redirections du routeur à chaque changement de session.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
