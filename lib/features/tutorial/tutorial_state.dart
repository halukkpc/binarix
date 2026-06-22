import 'package:equatable/equatable.dart';

import 'package:binarix/features/tutorial/tutorial_kind.dart';

class TutorialState extends Equatable {
  final TutorialKind kind;
  final int        currentPage;
  final Set<int>   completedSteps;
  final bool       isVisible;
  final bool       hasSeenTutorial;

  const TutorialState({
    this.kind             = TutorialKind.classic,
    this.currentPage      = 0,
    this.completedSteps   = const {},
    this.isVisible        = false,
    this.hasSeenTutorial  = false,
  });

  TutorialState copyWith({
    TutorialKind? kind,
    int?      currentPage,
    Set<int>? completedSteps,
    bool?     isVisible,
    bool?     hasSeenTutorial,
  }) {
    return TutorialState(
      kind:            kind            ?? this.kind,
      currentPage:     currentPage     ?? this.currentPage,
      completedSteps:  completedSteps  ?? this.completedSteps,
      isVisible:       isVisible       ?? this.isVisible,
      hasSeenTutorial: hasSeenTutorial ?? this.hasSeenTutorial,
    );
  }

  @override
  List<Object?> get props => [kind, currentPage, completedSteps, isVisible, hasSeenTutorial];
}
