import 'package:equatable/equatable.dart';

import 'package:binarix/features/tutorial/tutorial_kind.dart';

/// Tutorial BLoC olayları — sealed class ile exhaustive switch garantisi.
sealed class TutorialEvent extends Equatable {
  const TutorialEvent();

  @override
  List<Object?> get props => [];
}

/// Tutorial başlatılır. [force] true ise ilgili "seen" tercihi yok
/// sayılır ve ekran her zaman açılır (örn. Yardım butonundan tetiklenince).
/// [kind] hangi akışın gösterileceğini belirler (klasik/Binarix+).
/// [startPage] hangi sayfadan başlanacağını belirler — örn. karşılama
/// sayfasını ("Oyna" / "Zaten Biliyorum") atlayıp doğrudan 1'den başlamak için.
final class TutorialStarted extends TutorialEvent {
  final bool force;
  final TutorialKind kind;
  final int startPage;

  const TutorialStarted({
    this.force     = false,
    this.kind      = TutorialKind.classic,
    this.startPage = 0,
  });

  @override
  List<Object?> get props => [force, kind, startPage];
}

/// Kullanıcı sayfa değiştirdi (0=karşılama … 5=bitiş).
final class TutorialPageChanged extends TutorialEvent {
  final int page;

  const TutorialPageChanged(this.page);

  @override
  List<Object?> get props => [page];
}

/// İnteraktif bir adım tamamlandı — devam butonu açılır.
final class TutorialStepCompleted extends TutorialEvent {
  final int step;

  const TutorialStepCompleted(this.step);

  @override
  List<Object?> get props => [step];
}

/// Kullanıcı "Zaten Biliyorum" seçti.
final class TutorialSkipped extends TutorialEvent {
  const TutorialSkipped();
}

/// Tutorial tamamlandı (son sayfadaki "Oynamaya Başla").
final class TutorialFinished extends TutorialEvent {
  const TutorialFinished();
}

/// Tutorial kapatıldı (örn. karşılama ekranında geri tuşu).
final class TutorialDismissed extends TutorialEvent {
  const TutorialDismissed();
}
