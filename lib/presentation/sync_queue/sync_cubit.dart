import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/sync/auto_sync_coordinator.dart';
import '../../data/sync/sync_service.dart';

class SyncState {
  const SyncState({
    this.activity,
    this.report,
    this.needsLogin = false,
    this.autoSync = true,
  });

  /// Opération en cours, y compris automatique.
  final SyncDirection? activity;

  /// Résultat de la dernière opération demandée par l'utilisateur.
  final SyncReport? report;
  final bool needsLogin;
  final bool autoSync;

  bool get isBusy => activity != null;

  SyncState copyWith({
    SyncDirection? Function()? activity,
    SyncReport? report,
    bool? needsLogin,
    bool? autoSync,
  }) => SyncState(
    activity: activity == null ? this.activity : activity(),
    report: report ?? this.report,
    needsLogin: needsLogin ?? this.needsLogin,
    autoSync: autoSync ?? this.autoSync,
  );
}

class SyncCubit extends Cubit<SyncState> {
  SyncCubit(this._sync, this._autoSync) : super(const SyncState()) {
    _sync.activity.addListener(_onActivity);
    _sync.lastReport.addListener(_onReport);
    _loadPreference();
  }

  final SyncService _sync;
  final AutoSyncCoordinator _autoSync;

  Future<void> pull() => _run(_sync.pull);
  Future<void> push() => _run(_sync.push);

  Future<void> _run(Future<SyncReport> Function() operation) async {
    final report = await operation();
    if (!isClosed) emit(state.copyWith(report: report));
  }

  Future<void> setAutoSync(bool enabled) async {
    emit(state.copyWith(autoSync: enabled));
    await _autoSync.setEnabled(enabled);
  }

  Future<void> _loadPreference() async {
    final enabled = await _autoSync.isEnabled;
    if (!isClosed) emit(state.copyWith(autoSync: enabled));
  }

  void _onActivity() =>
      emit(state.copyWith(activity: () => _sync.activity.value));

  void _onReport() {
    final report = _sync.lastReport.value;
    if (report == null) return;
    // Un échec réseau ne dit rien de la session : on garde l'avertissement.
    if (report.needsLogin || report.outcome == SyncOutcome.success) {
      emit(state.copyWith(needsLogin: report.needsLogin));
    }
  }

  @override
  Future<void> close() {
    _sync.activity.removeListener(_onActivity);
    _sync.lastReport.removeListener(_onReport);
    return super.close();
  }
}
