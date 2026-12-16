import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../domain/models/subject_model.dart';
import '../../domain/models/survey_model.dart';

class StartCollectionState {
  const StartCollectionState({
    this.isLoading = true,
    this.survey,
    this.zones = const [],
    this.zoneId,
    this.query = '',
    this.subjects = const [],
  });

  final bool isLoading;

  /// `null` après chargement si l'enquête a été retirée entre-temps.
  final SurveyModel? survey;
  final List<ZoneModel> zones;
  final int? zoneId;
  final String query;
  final List<SubjectModel> subjects;

  bool get usesSubjects => survey?.type != SurveyType.adHoc;
  bool get requiresSubject => survey?.type == SurveyType.followup;

  /// Le serveur exige une zone pour chaque fiche.
  bool get isMissingZone => zoneId == null;

  StartCollectionState copyWith({
    int? Function()? zoneId,
    String? query,
    List<SubjectModel>? subjects,
  }) => StartCollectionState(
    isLoading: false,
    survey: survey,
    zones: zones,
    zoneId: zoneId == null ? this.zoneId : zoneId(),
    query: query ?? this.query,
    subjects: subjects ?? this.subjects,
  );
}

/// Préparation d'une fiche : zone, puis entité suivie.
class StartCollectionCubit extends Cubit<StartCollectionState> {
  StartCollectionCubit(this._services, this._surveyId)
    : super(const StartCollectionState()) {
    _load();
  }

  static const _zoneKey = 'last_zone';

  final AppServices _services;
  final int _surveyId;

  Future<void> _load() async {
    final survey = await _services.surveys.findSurvey(_surveyId);
    final zones = await _services.surveys.zones();
    final last = int.tryParse(await _services.db.readSetting(_zoneKey) ?? '');
    if (isClosed) return;
    emit(
      StartCollectionState(
        isLoading: false,
        survey: survey,
        zones: zones,
        zoneId: zones.length == 1
            ? zones.single.id
            : zones.any((z) => z.id == last)
            ? last
            : null,
      ),
    );
    await _search();
  }

  Future<void> setZone(int? zoneId) async {
    emit(state.copyWith(zoneId: () => zoneId));
    await _services.db.writeSetting(_zoneKey, zoneId?.toString());
    await _search();
  }

  Future<void> setQuery(String query) async {
    emit(state.copyWith(query: query));
    await _search();
  }

  Future<void> _search() async {
    if (isClosed || !state.usesSubjects) return;
    final (query, zoneId) = (state.query, state.zoneId);
    final subjects = await _services.subjects.search(query, zoneId: zoneId);
    // Une recherche plus récente a pu partir pendant celle-ci.
    if (isClosed || query != state.query || zoneId != state.zoneId) return;
    emit(state.copyWith(subjects: subjects));
  }

  Future<String> start([SubjectModel? subject]) =>
      _services.responses.createDraft(
        survey: state.survey!,
        subject: subject,
        zoneId: state.zoneId,
      );
}
