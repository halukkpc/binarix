// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Startseite';

  @override
  String get navTutorial => 'Tutor';

  @override
  String get tutorialChooseKind => 'Welches Tutorial möchtest du sehen?';

  @override
  String get play => 'Spielen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get statistics => 'Statistik';

  @override
  String get statisticsTab => 'Statistik';

  @override
  String get sound => 'Ton';

  @override
  String get soundDescription => 'Spielsounds ein-/ausschalten';

  @override
  String get haptic => 'Haptisches Feedback';

  @override
  String get hapticDescription => 'Vibrationseffekte ein-/ausschalten';

  @override
  String get theme => 'Design';

  @override
  String get language => 'Sprache';

  @override
  String get turkish => 'Türkisch';

  @override
  String get english => 'Englisch';

  @override
  String get german => 'Deutsch';

  @override
  String get spanish => 'Spanisch';

  @override
  String get japanese => 'Japanisch';

  @override
  String get portuguese => 'Portugiesisch';

  @override
  String get french => 'Französisch';

  @override
  String get russian => 'Russisch';

  @override
  String get difficulty => 'Schwierigkeit';

  @override
  String get gridSize => 'Rastergröße';

  @override
  String get easy => 'Leicht';

  @override
  String get medium => 'Mittel';

  @override
  String get hard => 'Schwer';

  @override
  String get expert => 'Experte';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get score => 'Punktzahl';

  @override
  String get points => 'Punkte';

  @override
  String get bestScore => 'Bestwert';

  @override
  String get time => 'Zeit';

  @override
  String get averageTime => 'Durchschnittszeit';

  @override
  String get moves => 'Züge';

  @override
  String get undo => 'Rückgängig';

  @override
  String get hint => 'Tipp';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get congratulations => 'Glückwunsch!';

  @override
  String get puzzleSolved => 'Rätsel gelöst!';

  @override
  String get newRecord => 'Neuer Rekord!';

  @override
  String get backToMenu => 'Zurück zum Menü';

  @override
  String get playAgain => 'Neues Spiel';

  @override
  String get colorBlindMode => 'Farbenblind-Modus';

  @override
  String get colorBlindModeDescription =>
      'Blau/Orange-Kontrastpalette verwenden';

  @override
  String get dailyStreak => 'Spielserie';

  @override
  String get profile => 'Profil';

  @override
  String get profileGuest => 'Gast';

  @override
  String get profileSignIn => 'Mit Google anmelden';

  @override
  String get profileSignOut => 'Abmelden';

  @override
  String get profileSyncNow => 'Mit Cloud synchronisieren';

  @override
  String get profileSyncSuccess => 'Synchronisierung abgeschlossen';

  @override
  String get profileSyncFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String get infoPanelTitle => 'Rätsel-Info';

  @override
  String get infoPanelSize => 'Größe';

  @override
  String get infoPanelDifficulty => 'Schwierigkeit';

  @override
  String get infoPanelMode => 'Modus';

  @override
  String get infoPanelModeStandard => 'Standard';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% abgeschlossen';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count Züge';
  }

  @override
  String get infoPanelRulesTitle => 'Regeln';

  @override
  String get infoPanelRule1 =>
      'Keine 3 oder mehr gleichen Symbole in einer Reihe oder Spalte.';

  @override
  String get infoPanelRule2 =>
      'Jede Reihe und Spalte muss gleich viele 0 und 1 enthalten.';

  @override
  String get infoPanelRule3 =>
      'Keine zwei Reihen oder Spalten dürfen identisch sein.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' bedeutet, zwei benachbarte Zellen müssen gleich sein; \'×\' bedeutet, sie müssen sich unterscheiden.';

  @override
  String get infoPanelGuideTitle => 'Anleitung';

  @override
  String get infoPanelGuideDefault =>
      'Fülle das Feld mit 0 und 1 nach allen Regeln.';

  @override
  String get infoPanelGuideSunMoon =>
      'Die leuchtende Sonne ist 1; der bewölkte Mond ist 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Ausgefüllter Kreis bedeutet 1; leerer Ring bedeutet 0.';

  @override
  String get infoPanelGuideOX => '\'O\' steht für 1 und \'X\' steht für 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Wichtiger Tipp: 3 gleiche Symbole dürfen nicht nebeneinander stehen — denk an die Regel!';

  @override
  String get infoPanelHintEquality =>
      'Gleichgewichts-Check: Jede Reihe muss gleich viele von jedem Symbol haben.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Achte auf die \'=\'-Zeichen — diese Zellen müssen sich spiegeln.';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => 'Blitzgenie! ⚡';

  @override
  String get win_title_perfect => 'Makellose Logik! 🧠';

  @override
  String get win_title_stubborn => 'Hartnäckiger Sieg! 💪';

  @override
  String get win_title_symbol_master => 'Meister der Symbole! 👑';

  @override
  String get win_title_night_owl => 'Nachtschicht-Sieg! 🦉';

  @override
  String get win_title_default => 'Gut gemacht! ✨';

  @override
  String get shareButton => 'Teilen';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title! 🏆 Ich habe dieses knifflige $gridSize $mode-Rätsel in $time auf Binarix gelöst. Hier ist mein Beweis! #Binarix';
  }

  @override
  String get shareSuccess => 'Erfolgreich geteilt!';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get infoPanelPuzzleId => 'Rätsel-ID';

  @override
  String get puzzleIdCopied => 'Rätsel-ID kopiert!';

  @override
  String get enterPuzzleId => 'ID eingeben';

  @override
  String get enterPuzzleIdHint => 'z. B. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Los';

  @override
  String get puzzleIdInvalid => 'Ungültige ID. Beispiel: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Fehler anzeigen';

  @override
  String get showTimer => 'Timer anzeigen';

  @override
  String get resetConfirmMessage =>
      'Möchtest du das Feld wirklich zurücksetzen?';

  @override
  String get settingsSectionGeneral => 'ALLGEMEIN & SPIEL';

  @override
  String get settingsSectionTheme => 'DESIGN';

  @override
  String get settingsSectionNotifications => 'BENACHRICHTIGUNGEN';

  @override
  String get settingsSectionPreferences => 'EINSTELLUNGEN & HILFE';

  @override
  String get settingsSectionAbout => 'ÜBER';

  @override
  String get dailyReminderToggleLabel => 'Tägliche Rätsel-Erinnerung';

  @override
  String get dailyReminderPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert. Du kannst sie in den Systemeinstellungen aktivieren.';

  @override
  String get dailyReminderTimeLabel => 'Erinnerungszeit';

  @override
  String get dailyReminderTimePickerTitle =>
      'Um welche Uhrzeit möchtest du erinnert werden?';

  @override
  String get dailyReminderBatteryWarning =>
      'Damit die Erinnerung pünktlich ankommt, wird empfohlen, die Akku-Optimierung für diese App zu deaktivieren.';

  @override
  String get dailyReminderBatteryButton => 'Akku-Einstellungen öffnen';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsShareApp => 'Mit Freunden teilen';

  @override
  String get settingsRateApp => 'App bewerten';

  @override
  String get settingsPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsGameplay => 'Spielverlauf';

  @override
  String get settingsApp => 'App';

  @override
  String get about => 'Über';

  @override
  String get violationConsecutive =>
      'Verstoß: Drei aufeinanderfolgende gleiche Werte sind nicht erlaubt!';

  @override
  String get violationImbalance =>
      'Verstoß: Jede Reihe/Spalte muss gleich viele 0 und 1 haben!';

  @override
  String get violationDuplicate =>
      'Verstoß: Keine zwei identischen Reihen oder Spalten erlaubt!';

  @override
  String get lineTypeRow => 'Reihe';

  @override
  String get lineTypeCol => 'Spalte';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: drei $value in Folge sind nicht erlaubt.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: die Anzahl von 0 und 1 ist nicht gleich.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index ist identisch mit $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count weitere)';
  }

  @override
  String get showErrorsNoneFound => 'Keine Regelverstöße gefunden.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler gefunden',
      one: '1 Fehler gefunden',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Dauer: $minutes Minuten $seconds Sekunden';
  }

  @override
  String streakDays(int streak) {
    return '$streak-Tage-Serie';
  }

  @override
  String get continueGame => 'Fortsetzen';

  @override
  String get newGame => 'Neues Spiel';

  @override
  String get discardSavedGameTitle => 'Dein aktuelles Spiel wird gelöscht';

  @override
  String get discardSavedGameMessage =>
      'Du hast ein unvollendetes Rätsel. Ein neues Spiel löscht deinen aktuellen Fortschritt.';

  @override
  String get constrainedBinaryPuzzle => 'Eingeschränktes Binary-Rätsel';

  @override
  String get notPlayed => 'Nicht gespielt';

  @override
  String get consistency => 'Beständigkeit';

  @override
  String get puzzlesUnit => 'Rätsel';

  @override
  String get shareError => 'Fehler: Teilen fehlgeschlagen.';

  @override
  String get strategyHint => 'Strategietipp...';

  @override
  String get infoTooltip => 'Info';

  @override
  String get zenModeTooltip => 'Zen-Modus';

  @override
  String get cellEmpty => 'Leere Zelle';

  @override
  String cellFixedLabel(String v) {
    return 'Feste Zelle: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Zelle: $v';
  }

  @override
  String get rewardedAdFailed =>
      'Werbung konnte nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get removeAdsTitle => 'Werbung entfernen';

  @override
  String get removeAdsPurchased => 'Werbung entfernt ✓';

  @override
  String get removeAdsHintNote =>
      'Tipps sind ebenfalls unbegrenzt und kostenlos ✓ — du musst keine Werbung mehr für einen Tipp ansehen.';

  @override
  String get removeAdsPrice => '1,99 €';

  @override
  String get removeAdsRestore => 'Kauf wiederherstellen';

  @override
  String get removeAdsFailedTitle => 'Kauf fehlgeschlagen';

  @override
  String get removeAdsFailedBody =>
      'Bitte überprüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get removeAdsConfirmTitle => 'Werbung entfernen';

  @override
  String get removeAdsConfirmBody =>
      'Dieser Kauf entfernt alle Werbung in der App. Außerdem werden Tipps unbegrenzt und kostenlos. Möchtest du fortfahren?';

  @override
  String get removeAdsConfirmCta => 'Kaufen';

  @override
  String get settingsSectionPremium => 'PREMIUM';

  @override
  String get rewardedAdDialogTitle => 'Tipp erhalten';

  @override
  String get rewardedAdDialogBody =>
      'Sieh dir eine kurze Werbung an, um den Wert dieser Zelle aufzudecken.';

  @override
  String get rewardedAdDialogWatch => 'Ansehen & Erhalten';

  @override
  String get rewardedAdLoading => 'Werbung wird geladen...';

  @override
  String get rewardedAdDialogCancel => 'Abbrechen';

  @override
  String get allRightsReserved => 'Alle Rechte vorbehalten.';

  @override
  String get dailyPuzzle => 'Tagesrätsel';

  @override
  String get dailyPuzzlesTitle => 'Tagesrätsel';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total abgeschlossen';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Medaillen';

  @override
  String get dailyPuzzleFutureLocked =>
      'Dieses Rätsel ist noch nicht verfügbar';

  @override
  String get dailyPuzzleDayUnit => 'Tage-Serie';

  @override
  String get dailyPuzzleOpenWithId => 'Mit ID öffnen';

  @override
  String get dailyReminderDialogTitle => 'Erinnerung senden?';

  @override
  String get dailyReminderDialogMessage =>
      'Möchtest du eine Erinnerung für das morgige Rätsel?';

  @override
  String get dailyReminderYes => 'Ja';

  @override
  String get dailyReminderNotNow => 'Nicht jetzt';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Hast du das heutige Rätsel schon gelöst? 🔥 Verliere deine Serie nicht!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'Du hast eine $days-Tage-Serie — spiele heute oder du verlierst sie! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Deine Serie ist gerissen, aber keine Sorge! Leg jetzt los und starte heute eine neue. 🔥';

  @override
  String get streakMilestoneTitle => 'Glückwunsch! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'Du hast das Tagesrätsel $days Tage in Folge gelöst! Belohnung: +3 Tipps.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days Tage in Folge! Das ist echte Ausdauer.';
  }

  @override
  String get streakMilestoneButton => 'Fantastisch!';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'Du warst schneller als $percent% der heutigen Spieler!';
  }

  @override
  String get weeklyGoal => 'Wochenziel';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal Rätsel';
  }

  @override
  String get weeklyGoalDone => 'Abgeschlossen!';

  @override
  String get breakdownSection => 'Aufteilung nach Größe & Schwierigkeit';

  @override
  String get easyAbbr => 'Leicht';

  @override
  String get mediumAbbr => 'Mit';

  @override
  String get hardAbbr => 'Schwer';

  @override
  String get expertAbbr => 'Exp';

  @override
  String get menuSetupTitle => 'Rätsel-Einstellungen';

  @override
  String get binarixPlusInfoTitle => 'Was ist Binarix+?';

  @override
  String get binarixPlusInfoBody =>
      'Im Binarix+-Modus zeigen einige benachbarte Zellenpaare \'=\' oder \'×\'-Markierungen. Mit \'=\' verbundene Zellen müssen denselben Wert haben, \'×\'-Paare müssen sich unterscheiden. Diese zusätzlichen Regeln bringen eine völlig neue Herausforderung.';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get howToPlay => 'Wie spielt man?';

  @override
  String get settingsBackgroundTheme => 'Hintergrund-Design';

  @override
  String get bgPaletteVanillaCloud => 'Vanillewolke';

  @override
  String get bgPaletteMintCream => 'Minzcreme';

  @override
  String get bgPaletteBlushPink => 'Zartrosa';

  @override
  String get bgPaletteLavenderMist => 'Lavendelnebel';

  @override
  String get bgPaletteSkyBlue => 'Himmelblau';

  @override
  String get bgPalettePeachSorbet => 'Pfirsichsorbet';

  @override
  String get bgPaletteSageWhisper => 'Salbeiflüstern';

  @override
  String get bgPaletteSandDune => 'Sanddüne';

  @override
  String get tutorialWelcomeTitle => 'Willkommen bei Binarix';

  @override
  String get tutorialWelcomeBody =>
      'Wenn du neu in diesem Spiel bist, spiele unbedingt das Tutorial. Wenn du es schon kennst, kannst du diesen Bildschirm überspringen.';

  @override
  String get tutorialPlayButton => 'Tutorial spielen';

  @override
  String get tutorialSkipButton => 'Kenne ich schon';

  @override
  String get tutorialCellTapTitle => 'Tippe auf die Zelle';

  @override
  String get tutorialCellTapBody =>
      'Jedes Tippen wechselt die Zelle durch 0 → 1 → leer.';

  @override
  String get tutorialRule1Title => 'Regel 1 — Gleiche Anzahl von 0 und 1';

  @override
  String get tutorialRule1Body =>
      'Jede Reihe und Spalte muss gleich viele 0 und 1 haben. Diese Reihe aus 4 braucht zwei 0 und zwei 1.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Aktuell gibt es $zeros×0 und $ones×1 — von jedem Wert werden genau 2 benötigt.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Drei gleiche Ziffern in Folge verstoßen gegen die Regeln — probiere eine andere Kombination.';

  @override
  String get tutorialRule2Title => 'Regel 2 — Keine drei in Folge';

  @override
  String get tutorialRule2Body =>
      'Drei gleiche Ziffern dürfen nicht nebeneinander stehen. Es gibt schon zwei 1 — was sollte als Nächstes kommen?';

  @override
  String get tutorialRule2ErrorOnes =>
      'Das ergibt 1, 1, 1 — drei in Folge sind nicht erlaubt. Du solltest eine 0 setzen.';

  @override
  String get tutorialRule3Title => 'Regel 3 — Keine doppelten Reihen';

  @override
  String get tutorialRule3Body =>
      'Keine zwei Reihen (oder Spalten) dürfen identisch sein. Vervollständige die zweite Reihe so, dass sie sich von der ersten unterscheidet.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'Die zweite Reihe hat $zeros×0 und $ones×1 — von jedem Wert werden 2 benötigt.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'Die zweite Reihe hat drei gleiche Ziffern in Folge — das ist nicht erlaubt.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'Die beiden Reihen sind identisch — jede Reihe muss anders sein.';

  @override
  String get tutorialFinishTitle => 'Du bist bereit!';

  @override
  String get tutorialFinishRule1 =>
      'Jede Reihe und Spalte muss gleich viele 0 und 1 haben.';

  @override
  String get tutorialFinishRule2 =>
      'Drei gleiche Ziffern dürfen nicht nebeneinander stehen.';

  @override
  String get tutorialFinishRule3 =>
      'Keine zwei Reihen oder Spalten dürfen identisch sein.';

  @override
  String get tutorialStartPlayingButton => 'Spielen starten';

  @override
  String get tutorialContinueButton => 'Weiter';

  @override
  String get tutorialPlusEqualTitle => 'Regel — Das \'=\'-Zeichen';

  @override
  String get tutorialPlusEqualBody =>
      'Das \'=\'-Zeichen zwischen zwei Zellen bedeutet, sie müssen denselben Wert haben. Sieh dir die vorgegebene Zelle an und passe sie an!';

  @override
  String get tutorialPlusEqualError =>
      'Falsch — das \'=\'-Zeichen erfordert denselben Wert. Es passt nicht zur vorgegebenen Zelle.';

  @override
  String get tutorialPlusDifferentTitle => 'Regel — Das \'×\'-Zeichen';

  @override
  String get tutorialPlusDifferentBody =>
      'Das \'×\'-Zeichen zwischen zwei Zellen bedeutet, sie müssen unterschiedliche Werte haben. Wähle das Gegenteil der vorgegebenen Zelle!';

  @override
  String get tutorialPlusDifferentError =>
      'Falsch — das \'×\'-Zeichen erfordert einen anderen Wert. Es darf nicht der vorgegebenen Zelle entsprechen.';

  @override
  String get tutorialPlusCombinedTitle => 'Kombinierte Einschränkungen';

  @override
  String get tutorialPlusCombinedBody =>
      'Eine Zelle kann gleichzeitig mit mehreren Einschränkungen verbunden sein. Die mittlere Zelle ist sowohl mit einem \'=\' als auch einem \'×\' verbunden — wende jede der Reihe nach an.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'Die mittlere Zelle ist mit der linken durch \'=\' verbunden — sie muss deren Wert entsprechen.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'Die rechte Zelle ist mit der mittleren durch \'×\' verbunden — sie muss sich davon unterscheiden.';

  @override
  String get tutorialPlusPracticeTitle => 'Übungsrunde';

  @override
  String get tutorialPlusPracticeBody =>
      'Nutze die \'=\' und \'×\'-Einschränkungen zusammen mit den klassischen Regeln, um die leeren Zellen zu füllen.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'Zelle B ist mit A durch \'=\' verbunden — sie muss den Wert von A annehmen.';

  @override
  String get tutorialPlusFinishTitle => 'Du bist bereit für Binarix+!';

  @override
  String get tutorialPlusFinishRule1 =>
      'Mit \'=\' verbundene Zellen müssen denselben Wert haben.';

  @override
  String get tutorialPlusFinishRule2 =>
      'Mit \'×\' verbundene Zellen müssen unterschiedliche Werte haben.';

  @override
  String get tutorialPlusFinishRule3 =>
      'Die klassischen Takuzu-Regeln gelten weiterhin.';

  @override
  String get navPlay => 'Spielen';

  @override
  String get navArchive => 'Archiv';

  @override
  String get todaysPuzzle => 'Rätsel des Tages';

  @override
  String get startPuzzle => 'Starten';

  @override
  String get solvedToday => 'Gelöst';

  @override
  String get modeLabel => 'Modus';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total Tage gelöst';
  }

  @override
  String get legendSolved => 'Gelöst';

  @override
  String get legendMissed => 'Verpasst';

  @override
  String get legendToday => 'Heute';

  @override
  String get todayShort => 'heute';

  @override
  String get archiveMissedBody =>
      'Diesen Tag hast du verpasst – kein Problem. Archivrätsel kannst du jederzeit lösen.';

  @override
  String get archiveSolvedBody =>
      'Dieses Rätsel hast du gelöst. Du kannst es jederzeit erneut spielen.';

  @override
  String get archiveTodayBody => 'Das heutige Rätsel wartet auf dich.';

  @override
  String get archiveFutureBody => 'Dieses Rätsel ist noch nicht erschienen.';

  @override
  String get solveNow => 'Jetzt lösen';

  @override
  String get statsSolved => 'gelöst';

  @override
  String get statsDayStreak => 'Tage in Folge';

  @override
  String get statsErrorFree => 'fehlerfrei';

  @override
  String statsLongestStreak(int n) {
    return 'Deine längste Serie: $n Tage.';
  }

  @override
  String get statsKeepGoing => 'Löse das Tagesrätsel, um sie fortzusetzen.';

  @override
  String get statsLast7Days => 'Letzte 7 Tage · Lösungszeit';

  @override
  String minutesShort(int n) {
    return '$n Min.';
  }

  @override
  String get statsLevelCol => 'Stufe';

  @override
  String get statsSolvedCol => 'Gelöst';

  @override
  String get statsBestCol => 'Bestzeit';

  @override
  String get statsAverageCol => 'Schnitt';

  @override
  String get sectionGame => 'Spiel';

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get sectionReminder => 'Erinnerung';

  @override
  String get sectionMore => 'Mehr';

  @override
  String get digitSize => 'Ziffergröße';

  @override
  String get digitNormal => 'Normal';

  @override
  String get digitLarge => 'Groß';

  @override
  String get showTimerSubtitle => 'Die Zeit wird auch ausgeschaltet erfasst';

  @override
  String get soundSubtitle => 'Tipp- und Abschlussgeräusche';

  @override
  String get hapticSubtitle => 'Leichte Vibration bei jedem Zug';

  @override
  String get colorBlindSubtitle =>
      'Formen und Strichstärken unterscheiden 0 und 1';

  @override
  String get dailyReminderTitle => 'Tägliche Erinnerung';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Täglich $time · wenn ein neues Rätsel erscheint';
  }

  @override
  String get profileSubtitle => 'Konto und Synchronisierung';

  @override
  String get howToPlaySubtitle => 'Regeln für Binarix und Binarix+';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total ausgefüllt';
  }

  @override
  String stepOf(int n, int total) {
    return 'Schritt $n/$total';
  }

  @override
  String get nextStep => 'Weiter';

  @override
  String get prevStep => 'Zurück';

  @override
  String get unfinishedGame => 'Angefangenes Spiel';
}
