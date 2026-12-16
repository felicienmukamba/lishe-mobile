import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/models/form_question_model.dart';
import '../../domain/models/form_section_model.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/models/subject_model.dart';
import '../../domain/models/survey_response_model.dart';
import '../../domain/models/survey_schema.dart';
import '../../domain/services/form_engine_service.dart';

enum SaveState { saved, saving, failed }

class FormFillerState {
  const FormFillerState({
    required this.response,
    required this.schema,
    required this.answers,
    required this.evaluation,
    required this.issues,
    required this.sectionIndex,
    required this.isEditable,
    this.subject,
    this.previous,
    this.settled = const {},
    this.checkedSections = const {},
    this.saveState = SaveState.saved,
    this.focusRequest,
  });

  final SurveyResponseModel response;
  final SurveySchema schema;
  final SubjectModel? subject;

  /// Collecte précédente de [subject].
  final PreviousCollection? previous;

  /// Réponses saisies, y compris celles de questions actuellement masquées :
  /// elles reviennent si l'enquêteur corrige la réponse qui les masquait.
  final Map<String, Object?> answers;
  final FormEvaluation evaluation;
  final List<ValidationIssue> issues;
  final int sectionIndex;
  final bool isEditable;

  /// Questions dont la saisie s'est arrêtée : on ne signale pas « 1 » comme
  /// trop petit pendant que l'enquêteur tape « 125 ».
  final Set<String> settled;

  /// Sections quittées au moins une fois : les oublis y sont signalés.
  final Set<int> checkedSections;
  final SaveState saveState;

  /// Question à faire défiler à l'écran. Chaque demande est un objet distinct.
  final FocusRequest? focusRequest;

  FormSectionModel get section => schema.sections[sectionIndex];
  List<int> get visibleSections => evaluation.visibleSections;
  int get position => visibleSections.indexOf(sectionIndex);
  bool get isFirst => position <= 0;
  bool get isLast => position >= visibleSections.length - 1;

  String? errorOf(String code) {
    for (final issue in issues) {
      if (issue.questionCode == code && _isShown(issue)) return issue.message;
    }
    return null;
  }

  int errorCount(int section) =>
      issues.where((i) => i.sectionIndex == section && _isShown(i)).length;

  bool _isShown(ValidationIssue issue) =>
      checkedSections.contains(issue.sectionIndex) ||
      (!issue.isMissing && settled.contains(issue.questionCode));

  FormFillerState copyWith({
    SurveyResponseModel? response,
    SubjectModel? subject,
    Map<String, Object?>? answers,
    FormEvaluation? evaluation,
    List<ValidationIssue>? issues,
    int? sectionIndex,
    bool? isEditable,
    Set<String>? settled,
    Set<int>? checkedSections,
    SaveState? saveState,
    FocusRequest? focusRequest,
  }) => FormFillerState(
    response: response ?? this.response,
    schema: schema,
    subject: subject ?? this.subject,
    previous: previous,
    answers: answers ?? this.answers,
    evaluation: evaluation ?? this.evaluation,
    issues: issues ?? this.issues,
    sectionIndex: sectionIndex ?? this.sectionIndex,
    isEditable: isEditable ?? this.isEditable,
    settled: settled ?? this.settled,
    checkedSections: checkedSections ?? this.checkedSections,
    saveState: saveState ?? this.saveState,
    focusRequest: focusRequest ?? this.focusRequest,
  );
}

class FocusRequest {
  FocusRequest(this.questionCode);
  final String questionCode;
}

/// Saisie d'une fiche. L'état vaut `null` pendant le chargement.
class FormFillerCubit extends Cubit<FormFillerState?> {
  FormFillerCubit(this._services, this.clientUuid) : super(null) {
    _load();
  }

  static const _saveDelay = Duration(milliseconds: 600);

  final AppServices _services;
  final String clientUuid;

  final _dirty = <String>{};
  Timer? _saveTimer;
  Future<void> _writes = Future.value();

  /// Section enregistrée en base, pour n'écrire que les changements.
  int _savedSection = 0;

  Future<void> _load() async {
    final response = (await _services.responses.find(clientUuid))!;
    final schema = await _services.surveys.loadSchema(response.surveyVersionId);
    final subjectKey = response.subjectLocalUuid;
    final subject = subjectKey == null
        ? null
        : await _services.subjects.find(subjectKey);
    final previous = subject == null
        ? null
        : await _services.responses.previousOf(
            subject,
            before: response.collectedAt,
            excluding: clientUuid,
          );
    final answers = await _services.responses.loadAnswers(clientUuid, schema);
    // Une fiche prête s'ouvre en lecture : la modifier la retire de la file.
    final isEditable =
        (response.status == SyncStatus.draft ||
            response.status == SyncStatus.error) &&
        await _services.responses.beginEdit(clientUuid);
    if (isClosed) return;

    final evaluation = _services.engine.evaluate(schema, answers);
    final visible = evaluation.visibleSections;
    _savedSection = response.lastSectionIndex;
    final resumeAt = isEditable && visible.contains(_savedSection)
        ? _savedSection
        : visible.firstOrNull ?? 0;
    emit(
      FormFillerState(
        response: response,
        schema: schema,
        subject: subject,
        previous: previous,
        answers: answers,
        evaluation: evaluation,
        issues: _validate(schema, evaluation, response),
        sectionIndex: resumeAt,
        isEditable: isEditable,
        settled: answers.keys.toSet(),
      ),
    );
  }

  List<ValidationIssue> _validate(
    SurveySchema schema,
    FormEvaluation evaluation,
    SurveyResponseModel response,
  ) => _services.engine.validate(
    schema,
    evaluation,
    referenceDate: response.collectedAt,
  );

  void setAnswer(FormQuestionModel question, Object? value) {
    final current = state;
    if (current == null || !current.isEditable) return;
    final answers = {...current.answers, question.code: value};
    final evaluation = _services.engine.evaluate(current.schema, answers);
    final isTyped = question.type.isText || question.type.isNumeric;
    _dirty.add(question.code);
    emit(
      current.copyWith(
        answers: answers,
        evaluation: evaluation,
        issues: _validate(current.schema, evaluation, current.response),
        settled: isTyped ? null : {...current.settled, question.code},
        saveState: SaveState.saving,
      ),
    );
    _saveTimer?.cancel();
    if (isTyped) {
      _saveTimer = Timer(_saveDelay, save);
    } else {
      unawaited(save());
    }
  }

  /// Écrit ce qui ne l'est pas encore. Les écritures se suivent sans se croiser.
  Future<void> save() {
    _saveTimer?.cancel();
    return _writes = _writes.then((_) => _write());
  }

  Future<void> _write() async {
    final current = state;
    if (current == null || !current.isEditable) return;
    final codes = _dirty.toSet();
    final section = current.sectionIndex;
    if (codes.isEmpty && section == _savedSection) return;
    _dirty.clear();
    var result = SaveState.saved;
    try {
      await _services.responses.saveAnswers(
        clientUuid,
        schema: current.schema,
        changes: {for (final code in codes) code: current.answers[code]},
        sectionIndex: section,
      );
      _savedSection = section;
    } on Exception catch (e) {
      // Stockage plein, par exemple : on garde tout en mémoire pour réessayer.
      debugPrint('Sauvegarde impossible : $e');
      _dirty.addAll(codes);
      result = SaveState.failed;
    }
    final latest = state;
    if (isClosed || latest == null) return;
    emit(
      latest.copyWith(
        settled: {...latest.settled, ...codes},
        saveState: result == SaveState.saved && _dirty.isNotEmpty
            ? SaveState.saving
            : result,
      ),
    );
  }

  void goTo(int sectionIndex) {
    final current = state;
    if (current == null) return;
    emit(
      current.copyWith(
        sectionIndex: sectionIndex,
        checkedSections: current.isEditable
            ? {...current.checkedSections, current.sectionIndex}
            : null,
      ),
    );
    unawaited(save());
  }

  void next() => _move(1);
  void previous() => _move(-1);

  void _move(int step) {
    final current = state;
    if (current == null) return;
    final sections = current.visibleSections;
    final target = current.position + step;
    if (target >= 0 && target < sections.length) goTo(sections[target]);
  }

  /// Valide toute la fiche et la place dans la file d'envoi. En cas d'oubli,
  /// affiche la première question concernée et renvoie `false`.
  Future<bool> finalize() async {
    await save();
    final current = state;
    if (current == null || !current.isEditable) return false;
    final first = current.issues.firstOrNull;
    if (first != null) {
      emit(
        current.copyWith(
          sectionIndex: first.sectionIndex,
          checkedSections: {...current.visibleSections},
          focusRequest: FocusRequest(first.questionCode),
        ),
      );
      return false;
    }
    if (_dirty.isNotEmpty) return false;
    await _services.responses.finalize(
      clientUuid,
      schema: current.schema,
      answers: current.evaluation.answers,
    );
    unawaited(_services.autoSync.trigger());
    return true;
  }

  /// Rouvre une fiche prête, si elle n'est pas partie entre-temps.
  Future<void> reopen() async {
    if (!await _services.responses.beginEdit(clientUuid)) {
      throw const LocalException('Cette fiche est déjà envoyée.');
    }
    await _load();
  }

  Future<void> refreshSubject() async {
    final key = state?.subject?.localUuid;
    if (key == null) return;
    final subject = await _services.subjects.find(key);
    if (!isClosed) emit(state?.copyWith(subject: subject));
  }

  Future<void> takePhoto(FormQuestionModel question) async {
    await save();
    final path = await _services.photos.capture(
      clientUuid: clientUuid,
      questionCode: question.code,
    );
    if (path != null && !isClosed) setAnswer(question, path);
  }

  Stream<GpsPoint> positions() => _services.location.positions();

  @override
  Future<void> close() async {
    await save();
    return super.close();
  }
}
