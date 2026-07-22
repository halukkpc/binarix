import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binarix/features/tutorial/tutorial_event.dart';
import 'package:binarix/features/tutorial/tutorial_kind.dart';
import 'package:binarix/features/tutorial/tutorial_state.dart';

/// Tutorial BLoC — ilk açılış tespiti `kind`'a göre ayrı bir "seen"
/// tercihiyle yapılır; klasik ve Binarix+ akışları birbirinden bağımsız
/// olarak yalnızca bir kez otomatik açılır.
class TutorialBloc extends Bloc<TutorialEvent, TutorialState> {
  static const _keyTutorialSeen     = 'tutorial_seen';
  static const _keyTutorialPlusSeen = 'tutorial_plus_seen';

  final SharedPreferences _prefs;

  TutorialBloc(this._prefs) : super(const TutorialState()) {
    on<TutorialStarted>(_onStarted);
    on<TutorialPageChanged>(_onPageChanged);
    on<TutorialStepCompleted>(_onStepCompleted);
    on<TutorialSkipped>(_onSkipped);
    on<TutorialFinished>(_onFinished);
    on<TutorialDismissed>(_onDismissed);
  }

  String _keyFor(TutorialKind kind) => switch (kind) {
        TutorialKind.classic => _keyTutorialSeen,
        TutorialKind.plus    => _keyTutorialPlusSeen,
      };

  void _onStarted(TutorialStarted event, Emitter<TutorialState> emit) {
    final seen = _prefs.getBool(_keyFor(event.kind)) ?? false;

    if (event.force || !seen) {
      emit(state.copyWith(
        kind:            event.kind,
        isVisible:       true,
        currentPage:     event.startPage,
        completedSteps:  const {},
        hasSeenTutorial: seen,
      ));
      return;
    }

    emit(state.copyWith(kind: event.kind, hasSeenTutorial: seen));
  }

  void _onPageChanged(TutorialPageChanged event, Emitter<TutorialState> emit) {
    emit(state.copyWith(currentPage: event.page));
  }

  void _onStepCompleted(TutorialStepCompleted event, Emitter<TutorialState> emit) {
    if (state.completedSteps.contains(event.step)) return;
    emit(state.copyWith(completedSteps: {...state.completedSteps, event.step}));
  }

  Future<void> _onSkipped(TutorialSkipped event, Emitter<TutorialState> emit) async {
    await _prefs.setBool(_keyFor(state.kind), true);
    _logTutorialComplete(skipped: true);
    emit(state.copyWith(isVisible: false, hasSeenTutorial: true));
  }

  Future<void> _onFinished(TutorialFinished event, Emitter<TutorialState> emit) async {
    await _prefs.setBool(_keyFor(state.kind), true);
    _logTutorialComplete(skipped: false);
    emit(state.copyWith(isVisible: false, hasSeenTutorial: true));
  }

  /// Onboarding hunisinin (`first_open → tutorial_complete → first_win`)
  /// ölçülebilmesi için — bitirme ve atlama ayrımı `skipped` parametresiyle.
  void _logTutorialComplete({required bool skipped}) {
    unawaited(FirebaseAnalytics.instance.logEvent(
      name: 'tutorial_complete',
      parameters: {'kind': state.kind.name, 'skipped': skipped ? 1 : 0},
    ));
  }

  void _onDismissed(TutorialDismissed event, Emitter<TutorialState> emit) {
    emit(state.copyWith(isVisible: false));
  }
}
