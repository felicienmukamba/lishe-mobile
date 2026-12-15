import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../data/repositories/response_repository.dart';
import '../../domain/models/survey_model.dart';

class DashboardState {
  const DashboardState({this.surveys, this.stats = const CollectionStats()});

  /// `null` tant que la base n'a pas répondu.
  final List<SurveyModel>? surveys;
  final CollectionStats stats;
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._services) : super(const DashboardState()) {
    _subscriptions = [
      _services.surveys.watchOpenSurveys().listen(
        (surveys) => emit(DashboardState(surveys: surveys, stats: state.stats)),
      ),
      _services.responses.watchStats().listen(
        (stats) => emit(DashboardState(surveys: state.surveys, stats: stats)),
      ),
    ];
  }

  final AppServices _services;
  late final List<StreamSubscription<Object?>> _subscriptions;

  Future<int> countUnsynced() => _services.responses.countUnsynced();

  /// Ouvre directement une fiche quand il n'y a ni entité ni zone à choisir ;
  /// renvoie `null` si l'écran de préparation est nécessaire.
  Future<String?> startDirectly(SurveyModel survey) async {
    if (survey.type != SurveyType.adHoc) return null;
    final zones = await _services.surveys.zones();
    if (zones.length > 1) return null;
    return _services.responses.createDraft(
      survey: survey,
      zoneId: zones.firstOrNull?.id,
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
