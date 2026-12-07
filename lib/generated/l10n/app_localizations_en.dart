// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Home';

  @override
  String get navTutorial => 'Tutor';

  @override
  String get tutorialChooseKind => 'Which tutorial would you like to see?';

  @override
  String get play => 'Play';

  @override
  String get settings => 'Settings';

  @override
  String get statistics => 'Statistics';

  @override
  String get statisticsTab => 'Statistics';

  @override
  String get sound => 'Sound';

  @override
  String get soundDescription => 'Turn game sounds on / off';

  @override
  String get haptic => 'Haptic feedback';

  @override
  String get hapticDescription => 'Turn vibration effects on / off';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get turkish => 'Turkish';

  @override
  String get english => 'English';

  @override
  String get german => 'German';

  @override
  String get spanish => 'Spanish';

  @override
  String get japanese => 'Japanese';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get french => 'French';

  @override
  String get russian => 'Russian';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get gridSize => 'Grid Size';

  @override
  String get easy => 'Easy';

  @override
  String get medium => 'Medium';

  @override
  String get hard => 'Hard';

  @override
  String get expert => 'Expert';

  @override
  String get completed => 'Completed';

  @override
  String get score => 'Score';

  @override
  String get points => 'points';

  @override
  String get bestScore => 'Best Score';

  @override
  String get time => 'Time';

  @override
  String get averageTime => 'Average Time';

  @override
  String get moves => 'Moves';

  @override
  String get undo => 'Undo';

  @override
  String get hint => 'Hint';

  @override
  String get reset => 'Reset';

  @override
  String get congratulations => 'Congratulations!';

  @override
  String get puzzleSolved => 'Puzzle solved!';

  @override
  String get newRecord => 'New Record!';

  @override
  String get backToMenu => 'Back to Menu';

  @override
  String get playAgain => 'New Game';

  @override
  String get colorBlindMode => 'Color Blind Mode';

  @override
  String get colorBlindModeDescription =>
      'Use blue/orange high-contrast palette';

  @override
  String get dailyStreak => 'Play Streak';

  @override
  String get profile => 'Profile';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileSignIn => 'Sign in with Google';

  @override
  String get profileSignOut => 'Sign Out';

  @override
  String get profileSyncNow => 'Sync to Cloud';

  @override
  String get profileSyncSuccess => 'Sync complete';

  @override
  String get profileSyncFailed => 'Sync failed';

  @override
  String get infoPanelTitle => 'Puzzle Info';

  @override
  String get infoPanelSize => 'Size';

  @override
  String get infoPanelDifficulty => 'Difficulty';

  @override
  String get infoPanelMode => 'Mode';

  @override
  String get infoPanelModeStandard => 'Standard';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% Completed';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count Moves';
  }

  @override
  String get infoPanelRulesTitle => 'Rules';

  @override
  String get infoPanelRule1 =>
      'No 3 or more identical symbols in a row or column.';

  @override
  String get infoPanelRule2 =>
      'Each row and column must contain equal numbers of 0 and 1.';

  @override
  String get infoPanelRule3 => 'No two rows or two columns can be identical.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' means two adjacent cells must be equal; \'×\' means they must differ.';

  @override
  String get infoPanelGuideTitle => 'Guide';

  @override
  String get infoPanelGuideDefault =>
      'Fill the board with 0s and 1s following all the rules.';

  @override
  String get infoPanelGuideSunMoon =>
      'The shining Sun is 1; the cloudy Moon is 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Filled circle means 1; empty ring means 0.';

  @override
  String get infoPanelGuideOX => '\'O\' represents 1 and \'X\' represents 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Critical Tip: 3 identical symbols can\'t be adjacent — remember the rule!';

  @override
  String get infoPanelHintEquality =>
      'Balance Check: Each row must have equal counts of each symbol.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Watch the \'=\' signs — those cells must mirror each other.';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => 'Lightning Genius! ⚡';

  @override
  String get win_title_perfect => 'Flawless Logic! 🧠';

  @override
  String get win_title_stubborn => 'Stubborn Victory! 💪';

  @override
  String get win_title_symbol_master => 'Master of Symbols! 👑';

  @override
  String get win_title_night_owl => 'Night Shift Victory! 🦉';

  @override
  String get win_title_default => 'Great Job! ✨';

  @override
  String get shareButton => 'Share';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title! 🏆 I solved this challenging $gridSize $mode puzzle in $time on Binarix. Here is my proof! #Binarix';
  }

  @override
  String get shareSuccess => 'Shared successfully!';

  @override
  String get cancel => 'Cancel';

  @override
  String get infoPanelPuzzleId => 'Puzzle ID';

  @override
  String get puzzleIdCopied => 'Puzzle ID copied!';

  @override
  String get enterPuzzleId => 'Enter ID';

  @override
  String get enterPuzzleIdHint => 'e.g. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Go';

  @override
  String get puzzleIdInvalid => 'Invalid ID. Example: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Show Errors';

  @override
  String get showTimer => 'Show Timer';

  @override
  String get resetConfirmMessage => 'Are you sure you want to reset the board?';

  @override
  String get settingsSectionGeneral => 'GENERAL & GAME';

  @override
  String get settingsSectionTheme => 'THEME';

  @override
  String get settingsSectionNotifications => 'NOTIFICATIONS';

  @override
  String get settingsSectionPreferences => 'PREFERENCES & HELP';

  @override
  String get settingsSectionAbout => 'ABOUT';

  @override
  String get dailyReminderToggleLabel => 'Daily Puzzle Reminder';

  @override
  String get dailyReminderPermissionDenied =>
      'Notification permission denied. You can enable it in system settings.';

  @override
  String get dailyReminderTimeLabel => 'Reminder Time';

  @override
  String get dailyReminderTimePickerTitle =>
      'What time would you like the reminder?';

  @override
  String get dailyReminderBatteryWarning =>
      'For the reminder to arrive on time, it\'s recommended to turn off battery optimization for this app.';

  @override
  String get dailyReminderBatteryButton => 'Open Battery Settings';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get settingsShareApp => 'Share with Friends';

  @override
  String get settingsRateApp => 'Rate the App';

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsGameplay => 'Gameplay';

  @override
  String get settingsApp => 'App';

  @override
  String get about => 'About';

  @override
  String get violationConsecutive =>
      'Violation: Three consecutive identical values are not allowed!';

  @override
  String get violationImbalance =>
      'Violation: Each row/column must have equal numbers of 0 and 1!';

  @override
  String get violationDuplicate =>
      'Violation: No two identical rows or columns allowed!';

  @override
  String get lineTypeRow => 'Row';

  @override
  String get lineTypeCol => 'Column';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: three ${value}s in a row are not allowed.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: the number of 0s and 1s is not equal.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index is identical to $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count more)';
  }

  @override
  String get showErrorsNoneFound => 'No rule violations found.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors found',
      one: '1 error found',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Duration: $minutes minutes $seconds seconds';
  }

  @override
  String streakDays(int streak) {
    return '$streak-day streak';
  }

  @override
  String get continueGame => 'Continue';

  @override
  String get newGame => 'New Game';

  @override
  String get discardSavedGameTitle => 'Your current game will be deleted';

  @override
  String get discardSavedGameMessage =>
      'You have an unfinished puzzle. Starting a new game will lose your current progress.';

  @override
  String get constrainedBinaryPuzzle => 'Constrained Binary Puzzle';

  @override
  String get notPlayed => 'Not played';

  @override
  String get consistency => 'Consistency';

  @override
  String get puzzlesUnit => 'puzzles';

  @override
  String get shareError => 'Error: Sharing failed.';

  @override
  String get strategyHint => 'Strategy hint...';

  @override
  String get infoTooltip => 'Info';

  @override
  String get zenModeTooltip => 'Zen mode';

  @override
  String get cellEmpty => 'Empty cell';

  @override
  String cellFixedLabel(String v) {
    return 'Fixed cell: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Cell: $v';
  }

  @override
  String get rewardedAdFailed => 'Ad could not be loaded. Please try again.';

  @override
  String get removeAdsTitle => 'Remove Ads';

  @override
  String get removeAdsPurchased => 'Ads Removed ✓';

  @override
  String get removeAdsHintNote =>
      'Hints are unlimited and free too ✓ — you no longer need to watch ads for a hint.';

  @override
  String get removeAdsPrice => '\$1.99';

  @override
  String get removeAdsRestore => 'Restore Purchase';

  @override
  String get removeAdsFailedTitle => 'Purchase failed';

  @override
  String get removeAdsFailedBody =>
      'Please check your internet connection and try again.';

  @override
  String get removeAdsConfirmTitle => 'Remove Ads';

  @override
  String get removeAdsConfirmBody =>
      'This purchase removes all ads in the app. It also makes hints unlimited and free. Do you want to continue?';

  @override
  String get removeAdsConfirmCta => 'Buy';

  @override
  String get settingsSectionPremium => 'PREMIUM';

  @override
  String get rewardedAdDialogTitle => 'Get a Hint';

  @override
  String get rewardedAdDialogBody =>
      'Watch a short ad to reveal the value of this cell.';

  @override
  String get rewardedAdDialogWatch => 'Watch & Get';

  @override
  String get rewardedAdLoading => 'Loading ad...';

  @override
  String get rewardedAdDialogCancel => 'Cancel';

  @override
  String get allRightsReserved => 'All rights reserved.';

  @override
  String get dailyPuzzle => 'Daily Puzzle';

  @override
  String get dailyPuzzlesTitle => 'Daily Puzzles';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total completed';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Medals';

  @override
  String get dailyPuzzleFutureLocked => 'This puzzle isn\'t available yet';

  @override
  String get dailyPuzzleDayUnit => 'day streak';

  @override
  String get dailyPuzzleOpenWithId => 'Open with ID';

  @override
  String get dailyReminderDialogTitle => 'Send a reminder?';

  @override
  String get dailyReminderDialogMessage =>
      'Would you like a reminder for tomorrow\'s puzzle?';

  @override
  String get dailyReminderYes => 'Yes';

  @override
  String get dailyReminderNotNow => 'Not now';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Did you solve today\'s puzzle yet? 🔥 Don\'t lose your streak!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'You have a $days-day streak — play today or you\'ll lose it! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Your streak broke, but don\'t worry! Jump in now and start a new one today. 🔥';

  @override
  String get streakMilestoneTitle => 'Congratulations! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'You solved the daily puzzle $days days in a row! Reward: +3 hints.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days days in a row! That is real dedication.';
  }

  @override
  String get streakMilestoneButton => 'Awesome!';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'You were faster than $percent% of today\'s players!';
  }

  @override
  String get weeklyGoal => 'Weekly Goal';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal puzzles';
  }

  @override
  String get weeklyGoalDone => 'Completed!';

  @override
  String get breakdownSection => 'Size & Difficulty Breakdown';

  @override
  String get easyAbbr => 'Easy';

  @override
  String get mediumAbbr => 'Med';

  @override
  String get hardAbbr => 'Hard';

  @override
  String get expertAbbr => 'Exp';

  @override
  String get menuSetupTitle => 'Puzzle Settings';

  @override
  String get binarixPlusInfoTitle => 'What is Binarix+?';

  @override
  String get binarixPlusInfoBody =>
      'In Binarix+ mode, some adjacent cell pairs show \'=\' or \'×\' marks. Cells linked by \'=\' must share the same value, while \'×\' pairs must differ. These extra rules add a fresh layer of challenge.';

  @override
  String get gotIt => 'Got it';

  @override
  String get howToPlay => 'How to Play?';

  @override
  String get settingsBackgroundTheme => 'Background Theme';

  @override
  String get bgPaletteVanillaCloud => 'Vanilla Cloud';

  @override
  String get bgPaletteMintCream => 'Mint Cream';

  @override
  String get bgPaletteBlushPink => 'Blush Pink';

  @override
  String get bgPaletteLavenderMist => 'Lavender Mist';

  @override
  String get bgPaletteSkyBlue => 'Sky Blue';

  @override
  String get bgPalettePeachSorbet => 'Peach Sorbet';

  @override
  String get bgPaletteSageWhisper => 'Sage Whisper';

  @override
  String get bgPaletteSandDune => 'Sand Dune';

  @override
  String get tutorialWelcomeTitle => 'Welcome to Binarix';

  @override
  String get tutorialWelcomeBody =>
      'If you\'re new to this game, make sure to play the tutorial. If you already know it, you can skip this screen.';

  @override
  String get tutorialPlayButton => 'Play Tutorial';

  @override
  String get tutorialSkipButton => 'I Already Know';

  @override
  String get tutorialCellTapTitle => 'Tap the Cell';

  @override
  String get tutorialCellTapBody =>
      'Each tap cycles the cell through 0 → 1 → empty.';

  @override
  String get tutorialRule1Title => 'Rule 1 — Equal Number of 0s and 1s';

  @override
  String get tutorialRule1Body =>
      'Every row and column must have an equal number of 0s and 1s. This row of 4 needs two 0s and two 1s.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Right now there are $zeros×0 and $ones×1 — each value needs exactly 2.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Three identical digits in a row break the rules — try a different combination.';

  @override
  String get tutorialRule2Title => 'Rule 2 — No Three in a Row';

  @override
  String get tutorialRule2Body =>
      'Three identical digits can\'t be next to each other. There are already two 1s — what should come next?';

  @override
  String get tutorialRule2ErrorOnes =>
      'That makes 1, 1, 1 — three in a row is not allowed. You should place a 0.';

  @override
  String get tutorialRule3Title => 'Rule 3 — No Duplicate Rows';

  @override
  String get tutorialRule3Body =>
      'No two rows (or columns) can be identical. Complete the second row so it\'s different from the first.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'The second row has $zeros×0 and $ones×1 — each value needs 2.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'The second row has three identical digits in a row — that\'s not allowed.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'The two rows are identical — every row must be different.';

  @override
  String get tutorialFinishTitle => 'You\'re Ready!';

  @override
  String get tutorialFinishRule1 =>
      'Every row and column must have an equal number of 0s and 1s.';

  @override
  String get tutorialFinishRule2 =>
      'Three identical digits can\'t be next to each other.';

  @override
  String get tutorialFinishRule3 => 'No two rows or columns can be identical.';

  @override
  String get tutorialStartPlayingButton => 'Start Playing';

  @override
  String get tutorialContinueButton => 'Continue';

  @override
  String get tutorialPlusEqualTitle => 'Rule — The \'=\' Sign';

  @override
  String get tutorialPlusEqualBody =>
      'The \'=\' sign between two cells means they must share the same value. Look at the given cell and match it!';

  @override
  String get tutorialPlusEqualError =>
      'Wrong — the \'=\' sign requires the same value. It doesn\'t match the given cell.';

  @override
  String get tutorialPlusDifferentTitle => 'Rule — The \'×\' Sign';

  @override
  String get tutorialPlusDifferentBody =>
      'The \'×\' sign between two cells means they must have different values. Pick the opposite of the given cell!';

  @override
  String get tutorialPlusDifferentError =>
      'Wrong — the \'×\' sign requires a different value. It can\'t match the given cell.';

  @override
  String get tutorialPlusCombinedTitle => 'Combined Constraints';

  @override
  String get tutorialPlusCombinedBody =>
      'One cell can be linked to multiple constraints at once. The middle cell is connected to both an \'=\' and a \'×\' — apply each one in turn.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'The middle cell is linked to the left one with \'=\' — it must match its value.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'The right cell is linked to the middle one with \'×\' — it must differ from it.';

  @override
  String get tutorialPlusPracticeTitle => 'Practice Round';

  @override
  String get tutorialPlusPracticeBody =>
      'Use the \'=\' and \'×\' constraints together with the classic rules to fill the empty cells.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'Cell B is linked to A with \'=\' — it must take A\'s value.';

  @override
  String get tutorialPlusFinishTitle => 'You\'re Ready for Binarix+!';

  @override
  String get tutorialPlusFinishRule1 =>
      'Cells linked by \'=\' must share the same value.';

  @override
  String get tutorialPlusFinishRule2 =>
      'Cells linked by \'×\' must have different values.';

  @override
  String get tutorialPlusFinishRule3 => 'The classic Takuzu rules still apply.';

  @override
  String get navPlay => 'Play';

  @override
  String get navArchive => 'Archive';

  @override
  String get todaysPuzzle => 'Today\'s puzzle';

  @override
  String get startPuzzle => 'Start';

  @override
  String get solvedToday => 'Solved';

  @override
  String get modeLabel => 'Mode';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total days solved';
  }

  @override
  String get legendSolved => 'Solved';

  @override
  String get legendMissed => 'Missed';

  @override
  String get legendToday => 'Today';

  @override
  String get todayShort => 'today';

  @override
  String get archiveMissedBody =>
      'You missed this day — no problem. Archive puzzles can be solved any time.';

  @override
  String get archiveSolvedBody =>
      'You solved this one. You can play it again any time.';

  @override
  String get archiveTodayBody => 'Today\'s puzzle is waiting for you.';

  @override
  String get archiveFutureBody => 'This puzzle is not out yet.';

  @override
  String get solveNow => 'Solve now';

  @override
  String get statsSolved => 'solved';

  @override
  String get statsDayStreak => 'day streak';

  @override
  String get statsErrorFree => 'error-free';

  @override
  String statsLongestStreak(int n) {
    return 'Your longest streak is $n days.';
  }

  @override
  String get statsKeepGoing => 'Solve the daily puzzle to keep it going.';

  @override
  String get statsLast7Days => 'Last 7 days · solve time';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get statsLevelCol => 'Level';

  @override
  String get statsSolvedCol => 'Solved';

  @override
  String get statsBestCol => 'Best';

  @override
  String get statsAverageCol => 'Average';

  @override
  String get sectionGame => 'Game';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionReminder => 'Reminder';

  @override
  String get sectionMore => 'More';

  @override
  String get digitSize => 'Digit size';

  @override
  String get digitNormal => 'Normal';

  @override
  String get digitLarge => 'Large';

  @override
  String get showTimerSubtitle => 'Time is still recorded when off';

  @override
  String get soundSubtitle => 'Taps and completion sounds';

  @override
  String get hapticSubtitle => 'Light vibration on each move';

  @override
  String get colorBlindSubtitle => 'Shapes and weights tell 0 and 1 apart';

  @override
  String get dailyReminderTitle => 'Daily reminder';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Every day $time · when a new puzzle is out';
  }

  @override
  String get profileSubtitle => 'Account and sync';

  @override
  String get howToPlaySubtitle => 'Binarix and Binarix+ rules';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total filled';
  }

  @override
  String stepOf(int n, int total) {
    return 'Step $n/$total';
  }

  @override
  String get nextStep => 'Next';

  @override
  String get prevStep => 'Back';

  @override
  String get unfinishedGame => 'Unfinished game';
}
