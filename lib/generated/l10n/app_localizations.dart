import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Binarix'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTutorial.
  ///
  /// In en, this message translates to:
  /// **'Tutor'**
  String get navTutorial;

  /// No description provided for @navStatsAchievements.
  ///
  /// In en, this message translates to:
  /// **'Stats & Achievements'**
  String get navStatsAchievements;

  /// No description provided for @tutorialChooseKind.
  ///
  /// In en, this message translates to:
  /// **'Which tutorial would you like to see?'**
  String get tutorialChooseKind;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @statisticsTab.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTab;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @soundDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn game sounds on / off'**
  String get soundDescription;

  /// No description provided for @haptic.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get haptic;

  /// No description provided for @hapticDescription.
  ///
  /// In en, this message translates to:
  /// **'Turn vibration effects on / off'**
  String get hapticDescription;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @turkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkish;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get german;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @gridSize.
  ///
  /// In en, this message translates to:
  /// **'Grid Size'**
  String get gridSize;

  /// No description provided for @easy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easy;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @hard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hard;

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'points'**
  String get points;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best Score'**
  String get bestScore;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @averageTime.
  ///
  /// In en, this message translates to:
  /// **'Average Time'**
  String get averageTime;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @congratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// No description provided for @puzzleSolved.
  ///
  /// In en, this message translates to:
  /// **'Puzzle solved!'**
  String get puzzleSolved;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New Record!'**
  String get newRecord;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to Menu'**
  String get backToMenu;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get playAgain;

  /// No description provided for @colorBlindMode.
  ///
  /// In en, this message translates to:
  /// **'Color Blind Mode'**
  String get colorBlindMode;

  /// No description provided for @colorBlindModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Use blue/orange high-contrast palette'**
  String get colorBlindModeDescription;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'Play Streak'**
  String get dailyStreak;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuest;

  /// No description provided for @profileSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get profileSignIn;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOut;

  /// No description provided for @profileSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync to Cloud'**
  String get profileSyncNow;

  /// No description provided for @profileSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get profileSyncSuccess;

  /// No description provided for @profileSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get profileSyncFailed;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement Unlocked!'**
  String get achievementUnlocked;

  /// No description provided for @achievementCategoryBasic.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get achievementCategoryBasic;

  /// No description provided for @achievementCategoryPerfection.
  ///
  /// In en, this message translates to:
  /// **'Perfection'**
  String get achievementCategoryPerfection;

  /// No description provided for @achievementCategorySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get achievementCategorySpeed;

  /// No description provided for @achievementCategoryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get achievementCategoryQuantity;

  /// No description provided for @achievementCategoryBinaryPlus.
  ///
  /// In en, this message translates to:
  /// **'Binary+'**
  String get achievementCategoryBinaryPlus;

  /// No description provided for @achievementCategorySecret.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get achievementCategorySecret;

  /// No description provided for @achievement_1_title.
  ///
  /// In en, this message translates to:
  /// **'First Bit'**
  String get achievement_1_title;

  /// No description provided for @achievement_1_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve your first puzzle'**
  String get achievement_1_desc;

  /// No description provided for @achievement_2_title.
  ///
  /// In en, this message translates to:
  /// **'Grid Master'**
  String get achievement_2_title;

  /// No description provided for @achievement_2_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a 6×6 puzzle'**
  String get achievement_2_desc;

  /// No description provided for @achievement_3_title.
  ///
  /// In en, this message translates to:
  /// **'Eightfold Symmetry'**
  String get achievement_3_title;

  /// No description provided for @achievement_3_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete an 8×8 puzzle'**
  String get achievement_3_desc;

  /// No description provided for @achievement_4_title.
  ///
  /// In en, this message translates to:
  /// **'Ten by Ten'**
  String get achievement_4_title;

  /// No description provided for @achievement_4_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a 10×10 puzzle'**
  String get achievement_4_desc;

  /// No description provided for @achievement_5_title.
  ///
  /// In en, this message translates to:
  /// **'Dozen Master'**
  String get achievement_5_title;

  /// No description provided for @achievement_5_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a 12×12 puzzle'**
  String get achievement_5_desc;

  /// No description provided for @achievement_8_title.
  ///
  /// In en, this message translates to:
  /// **'All Sizes'**
  String get achievement_8_title;

  /// No description provided for @achievement_8_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete at least one puzzle of every grid size'**
  String get achievement_8_desc;

  /// No description provided for @achievement_9_title.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Hunter'**
  String get achievement_9_title;

  /// No description provided for @achievement_9_desc.
  ///
  /// In en, this message translates to:
  /// **'Try every difficulty level at least once'**
  String get achievement_9_desc;

  /// No description provided for @achievement_10_title.
  ///
  /// In en, this message translates to:
  /// **'Binary Journey'**
  String get achievement_10_title;

  /// No description provided for @achievement_10_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve your first 3 puzzles in a row'**
  String get achievement_10_desc;

  /// No description provided for @achievement_11_title.
  ///
  /// In en, this message translates to:
  /// **'Spotless'**
  String get achievement_11_title;

  /// No description provided for @achievement_11_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle without making any mistakes'**
  String get achievement_11_desc;

  /// No description provided for @achievement_12_title.
  ///
  /// In en, this message translates to:
  /// **'No Hints'**
  String get achievement_12_title;

  /// No description provided for @achievement_12_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle without using any hints'**
  String get achievement_12_desc;

  /// No description provided for @achievement_13_title.
  ///
  /// In en, this message translates to:
  /// **'Pure Logic'**
  String get achievement_13_title;

  /// No description provided for @achievement_13_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 12×12 without mistakes or hints'**
  String get achievement_13_desc;

  /// No description provided for @achievement_14_title.
  ///
  /// In en, this message translates to:
  /// **'Perfect Streak'**
  String get achievement_14_title;

  /// No description provided for @achievement_14_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 5 puzzles in a row without any mistakes'**
  String get achievement_14_desc;

  /// No description provided for @achievement_15_title.
  ///
  /// In en, this message translates to:
  /// **'No Take-Backs'**
  String get achievement_15_title;

  /// No description provided for @achievement_15_desc.
  ///
  /// In en, this message translates to:
  /// **'Finish a puzzle without using the undo button'**
  String get achievement_15_desc;

  /// No description provided for @achievement_16_title.
  ///
  /// In en, this message translates to:
  /// **'Steel Mind'**
  String get achievement_16_title;

  /// No description provided for @achievement_16_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve an Expert puzzle without mistakes or hints'**
  String get achievement_16_desc;

  /// No description provided for @achievement_17_title.
  ///
  /// In en, this message translates to:
  /// **'Crystal Grid'**
  String get achievement_17_title;

  /// No description provided for @achievement_17_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 10 puzzles in a row without any mistakes'**
  String get achievement_17_desc;

  /// No description provided for @achievement_18_title.
  ///
  /// In en, this message translates to:
  /// **'Shadowless'**
  String get achievement_18_title;

  /// No description provided for @achievement_18_desc.
  ///
  /// In en, this message translates to:
  /// **'Play for an entire week without making a mistake'**
  String get achievement_18_desc;

  /// No description provided for @achievement_19_title.
  ///
  /// In en, this message translates to:
  /// **'Pure Streak'**
  String get achievement_19_title;

  /// No description provided for @achievement_19_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 25 puzzles without using any hints'**
  String get achievement_19_desc;

  /// No description provided for @achievement_20_title.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get achievement_20_title;

  /// No description provided for @achievement_20_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 12×12 Expert puzzle without mistakes or hints'**
  String get achievement_20_desc;

  /// No description provided for @achievement_21_title.
  ///
  /// In en, this message translates to:
  /// **'Storm Speed'**
  String get achievement_21_title;

  /// No description provided for @achievement_21_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 6×6 in under 2 minutes'**
  String get achievement_21_desc;

  /// No description provided for @achievement_22_title.
  ///
  /// In en, this message translates to:
  /// **'Wind Rush'**
  String get achievement_22_title;

  /// No description provided for @achievement_22_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve an 8×8 in under 5 minutes'**
  String get achievement_22_desc;

  /// No description provided for @achievement_23_title.
  ///
  /// In en, this message translates to:
  /// **'Kronos'**
  String get achievement_23_title;

  /// No description provided for @achievement_23_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 10×10 in under 10 minutes'**
  String get achievement_23_desc;

  /// No description provided for @achievement_24_title.
  ///
  /// In en, this message translates to:
  /// **'Lightning Fingers'**
  String get achievement_24_title;

  /// No description provided for @achievement_24_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 12×12 in under 15 minutes'**
  String get achievement_24_desc;

  /// No description provided for @achievement_25_title.
  ///
  /// In en, this message translates to:
  /// **'Time Thief'**
  String get achievement_25_title;

  /// No description provided for @achievement_25_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 10 puzzles in a single day'**
  String get achievement_25_desc;

  /// No description provided for @achievement_26_title.
  ///
  /// In en, this message translates to:
  /// **'Relentless'**
  String get achievement_26_title;

  /// No description provided for @achievement_26_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 5 puzzles within 1 hour'**
  String get achievement_26_desc;

  /// No description provided for @achievement_27_title.
  ///
  /// In en, this message translates to:
  /// **'Quick Clear'**
  String get achievement_27_title;

  /// No description provided for @achievement_27_desc.
  ///
  /// In en, this message translates to:
  /// **'Finish any puzzle in under 5 minutes'**
  String get achievement_27_desc;

  /// No description provided for @achievement_28_title.
  ///
  /// In en, this message translates to:
  /// **'Second Hunter'**
  String get achievement_28_title;

  /// No description provided for @achievement_28_desc.
  ///
  /// In en, this message translates to:
  /// **'Break your personal record for a grid size 3 times'**
  String get achievement_28_desc;

  /// No description provided for @achievement_29_title.
  ///
  /// In en, this message translates to:
  /// **'Turbo Bit'**
  String get achievement_29_title;

  /// No description provided for @achievement_29_desc.
  ///
  /// In en, this message translates to:
  /// **'Finish an Easy puzzle in under 20 seconds'**
  String get achievement_29_desc;

  /// No description provided for @achievement_30_title.
  ///
  /// In en, this message translates to:
  /// **'Light Speed'**
  String get achievement_30_title;

  /// No description provided for @achievement_30_desc.
  ///
  /// In en, this message translates to:
  /// **'Set a personal record on every grid size'**
  String get achievement_30_desc;

  /// No description provided for @achievement_31_title.
  ///
  /// In en, this message translates to:
  /// **'First Ten'**
  String get achievement_31_title;

  /// No description provided for @achievement_31_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 10 puzzles'**
  String get achievement_31_desc;

  /// No description provided for @achievement_32_title.
  ///
  /// In en, this message translates to:
  /// **'Fifty Times'**
  String get achievement_32_title;

  /// No description provided for @achievement_32_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 50 puzzles'**
  String get achievement_32_desc;

  /// No description provided for @achievement_33_title.
  ///
  /// In en, this message translates to:
  /// **'Century'**
  String get achievement_33_title;

  /// No description provided for @achievement_33_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 100 puzzles'**
  String get achievement_33_desc;

  /// No description provided for @achievement_34_title.
  ///
  /// In en, this message translates to:
  /// **'Five Hundred Bits'**
  String get achievement_34_title;

  /// No description provided for @achievement_34_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 500 puzzles'**
  String get achievement_34_desc;

  /// No description provided for @achievement_35_title.
  ///
  /// In en, this message translates to:
  /// **'Binarix Master'**
  String get achievement_35_title;

  /// No description provided for @achievement_35_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 1000 puzzles'**
  String get achievement_35_desc;

  /// No description provided for @achievement_36_title.
  ///
  /// In en, this message translates to:
  /// **'Difficulty Collector'**
  String get achievement_36_title;

  /// No description provided for @achievement_36_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete each difficulty level 10 times'**
  String get achievement_36_desc;

  /// No description provided for @achievement_37_title.
  ///
  /// In en, this message translates to:
  /// **'Player of the Week'**
  String get achievement_37_title;

  /// No description provided for @achievement_37_desc.
  ///
  /// In en, this message translates to:
  /// **'Play 7 days in a row'**
  String get achievement_37_desc;

  /// No description provided for @achievement_38_title.
  ///
  /// In en, this message translates to:
  /// **'Month-Long'**
  String get achievement_38_title;

  /// No description provided for @achievement_38_desc.
  ///
  /// In en, this message translates to:
  /// **'Play 30 days in a row'**
  String get achievement_38_desc;

  /// No description provided for @achievement_39_title.
  ///
  /// In en, this message translates to:
  /// **'Seasonal'**
  String get achievement_39_title;

  /// No description provided for @achievement_39_desc.
  ///
  /// In en, this message translates to:
  /// **'Play 90 days in a row'**
  String get achievement_39_desc;

  /// No description provided for @achievement_40_title.
  ///
  /// In en, this message translates to:
  /// **'Daily Rhythm'**
  String get achievement_40_title;

  /// No description provided for @achievement_40_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle 14 days in a row'**
  String get achievement_40_desc;

  /// No description provided for @achievement_41_title.
  ///
  /// In en, this message translates to:
  /// **'Plus Explorer'**
  String get achievement_41_title;

  /// No description provided for @achievement_41_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve your first Binary+ puzzle'**
  String get achievement_41_desc;

  /// No description provided for @achievement_42_title.
  ///
  /// In en, this message translates to:
  /// **'Equal or Different'**
  String get achievement_42_title;

  /// No description provided for @achievement_42_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 5 Binary+ puzzles'**
  String get achievement_42_desc;

  /// No description provided for @achievement_43_title.
  ///
  /// In en, this message translates to:
  /// **'Symbol Master'**
  String get achievement_43_title;

  /// No description provided for @achievement_43_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a Binary+ puzzle without mistakes'**
  String get achievement_43_desc;

  /// No description provided for @achievement_44_title.
  ///
  /// In en, this message translates to:
  /// **'Chain Breaker'**
  String get achievement_44_title;

  /// No description provided for @achievement_44_desc.
  ///
  /// In en, this message translates to:
  /// **'Finish a Binary+ puzzle without using hints'**
  String get achievement_44_desc;

  /// No description provided for @achievement_45_title.
  ///
  /// In en, this message translates to:
  /// **'Above Constraints'**
  String get achievement_45_title;

  /// No description provided for @achievement_45_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a Binary+ Expert puzzle'**
  String get achievement_45_desc;

  /// No description provided for @achievement_46_title.
  ///
  /// In en, this message translates to:
  /// **'× and ='**
  String get achievement_46_title;

  /// No description provided for @achievement_46_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 25 Binary+ puzzles'**
  String get achievement_46_desc;

  /// No description provided for @achievement_47_title.
  ///
  /// In en, this message translates to:
  /// **'Symbolic Thinker'**
  String get achievement_47_title;

  /// No description provided for @achievement_47_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete all difficulty levels in Binary+'**
  String get achievement_47_desc;

  /// No description provided for @achievement_48_title.
  ///
  /// In en, this message translates to:
  /// **'Plus Champion'**
  String get achievement_48_title;

  /// No description provided for @achievement_48_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve 50 Binary+ puzzles'**
  String get achievement_48_desc;

  /// No description provided for @achievement_49_title.
  ///
  /// In en, this message translates to:
  /// **'Rule Breaker'**
  String get achievement_49_title;

  /// No description provided for @achievement_49_desc.
  ///
  /// In en, this message translates to:
  /// **'Finish a Binary+ Expert puzzle in under 5 minutes'**
  String get achievement_49_desc;

  /// No description provided for @achievement_50_title.
  ///
  /// In en, this message translates to:
  /// **'Full Package'**
  String get achievement_50_title;

  /// No description provided for @achievement_50_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a 12×12 Binary+ puzzle with no mistakes, hints, or undos'**
  String get achievement_50_desc;

  /// No description provided for @achievement_51_title.
  ///
  /// In en, this message translates to:
  /// **'Night Owl'**
  String get achievement_51_title;

  /// No description provided for @achievement_51_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle after midnight'**
  String get achievement_51_desc;

  /// No description provided for @achievement_52_title.
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get achievement_52_title;

  /// No description provided for @achievement_52_desc.
  ///
  /// In en, this message translates to:
  /// **'Play before 6 AM'**
  String get achievement_52_desc;

  /// No description provided for @achievement_53_title.
  ///
  /// In en, this message translates to:
  /// **'Never Give Up'**
  String get achievement_53_title;

  /// No description provided for @achievement_53_desc.
  ///
  /// In en, this message translates to:
  /// **'Reset the same puzzle 5 times'**
  String get achievement_53_desc;

  /// No description provided for @achievement_54_title.
  ///
  /// In en, this message translates to:
  /// **'Persistent'**
  String get achievement_54_title;

  /// No description provided for @achievement_54_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete a puzzle after 30 minutes'**
  String get achievement_54_desc;

  /// No description provided for @achievement_55_title.
  ///
  /// In en, this message translates to:
  /// **'New Year Puzzle'**
  String get achievement_55_title;

  /// No description provided for @achievement_55_desc.
  ///
  /// In en, this message translates to:
  /// **'Play on January 1st'**
  String get achievement_55_desc;

  /// No description provided for @achievement_56_title.
  ///
  /// In en, this message translates to:
  /// **'Birthday Bit'**
  String get achievement_56_title;

  /// No description provided for @achievement_56_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle on your birthday'**
  String get achievement_56_desc;

  /// No description provided for @achievement_57_title.
  ///
  /// In en, this message translates to:
  /// **'Quick Exit'**
  String get achievement_57_title;

  /// No description provided for @achievement_57_desc.
  ///
  /// In en, this message translates to:
  /// **'Exit a puzzle within 10 seconds'**
  String get achievement_57_desc;

  /// No description provided for @achievement_58_title.
  ///
  /// In en, this message translates to:
  /// **'Perfect Week'**
  String get achievement_58_title;

  /// No description provided for @achievement_58_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle every day for 7 days in one week'**
  String get achievement_58_desc;

  /// No description provided for @achievement_59_title.
  ///
  /// In en, this message translates to:
  /// **'Infinite Loop'**
  String get achievement_59_title;

  /// No description provided for @achievement_59_desc.
  ///
  /// In en, this message translates to:
  /// **'Play the same grid size 50 times'**
  String get achievement_59_desc;

  /// No description provided for @achievement_60_title.
  ///
  /// In en, this message translates to:
  /// **'Logiko Spirit'**
  String get achievement_60_title;

  /// No description provided for @achievement_60_desc.
  ///
  /// In en, this message translates to:
  /// **'Unlock all other achievements'**
  String get achievement_60_desc;

  /// No description provided for @achievement_61_title.
  ///
  /// In en, this message translates to:
  /// **'Dedicated Solver'**
  String get achievement_61_title;

  /// No description provided for @achievement_61_desc.
  ///
  /// In en, this message translates to:
  /// **'Solve the daily puzzle 30 days in a row'**
  String get achievement_61_desc;

  /// No description provided for @infoPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Info'**
  String get infoPanelTitle;

  /// No description provided for @infoPanelSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get infoPanelSize;

  /// No description provided for @infoPanelDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get infoPanelDifficulty;

  /// No description provided for @infoPanelMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get infoPanelMode;

  /// No description provided for @infoPanelModeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get infoPanelModeStandard;

  /// No description provided for @infoPanelProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% Completed'**
  String infoPanelProgress(int percent);

  /// No description provided for @infoPanelMoves.
  ///
  /// In en, this message translates to:
  /// **'{count} Moves'**
  String infoPanelMoves(int count);

  /// No description provided for @infoPanelRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get infoPanelRulesTitle;

  /// No description provided for @infoPanelRule1.
  ///
  /// In en, this message translates to:
  /// **'No 3 or more identical symbols in a row or column.'**
  String get infoPanelRule1;

  /// No description provided for @infoPanelRule2.
  ///
  /// In en, this message translates to:
  /// **'Each row and column must contain equal numbers of 0 and 1.'**
  String get infoPanelRule2;

  /// No description provided for @infoPanelRule3.
  ///
  /// In en, this message translates to:
  /// **'No two rows or two columns can be identical.'**
  String get infoPanelRule3;

  /// No description provided for @infoPanelRule4Plus.
  ///
  /// In en, this message translates to:
  /// **'\'=\' means two adjacent cells must be equal; \'×\' means they must differ.'**
  String get infoPanelRule4Plus;

  /// No description provided for @infoPanelGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get infoPanelGuideTitle;

  /// No description provided for @infoPanelGuideDefault.
  ///
  /// In en, this message translates to:
  /// **'Fill the board with 0s and 1s following all the rules.'**
  String get infoPanelGuideDefault;

  /// No description provided for @infoPanelGuideSunMoon.
  ///
  /// In en, this message translates to:
  /// **'The shining Sun is 1; the cloudy Moon is 0.'**
  String get infoPanelGuideSunMoon;

  /// No description provided for @infoPanelGuideBlackWhite.
  ///
  /// In en, this message translates to:
  /// **'Filled circle means 1; empty ring means 0.'**
  String get infoPanelGuideBlackWhite;

  /// No description provided for @infoPanelGuideOX.
  ///
  /// In en, this message translates to:
  /// **'\'O\' represents 1 and \'X\' represents 0.'**
  String get infoPanelGuideOX;

  /// No description provided for @infoPanelHintConsecutive.
  ///
  /// In en, this message translates to:
  /// **'Critical Tip: 3 identical symbols can\'t be adjacent — remember the rule!'**
  String get infoPanelHintConsecutive;

  /// No description provided for @infoPanelHintEquality.
  ///
  /// In en, this message translates to:
  /// **'Balance Check: Each row must have equal counts of each symbol.'**
  String get infoPanelHintEquality;

  /// No description provided for @infoPanelHintBinaryPlus.
  ///
  /// In en, this message translates to:
  /// **'Watch the \'=\' signs — those cells must mirror each other.'**
  String get infoPanelHintBinaryPlus;

  /// No description provided for @infoPanelAchievementEncouragement.
  ///
  /// In en, this message translates to:
  /// **'No mistakes yet — you\'re close to the \'Spotless\' achievement!'**
  String get infoPanelAchievementEncouragement;

  /// No description provided for @infoPanelOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get infoPanelOk;

  /// No description provided for @win_title_lightning.
  ///
  /// In en, this message translates to:
  /// **'Lightning Genius! ⚡'**
  String get win_title_lightning;

  /// No description provided for @win_title_perfect.
  ///
  /// In en, this message translates to:
  /// **'Flawless Logic! 🧠'**
  String get win_title_perfect;

  /// No description provided for @win_title_stubborn.
  ///
  /// In en, this message translates to:
  /// **'Stubborn Victory! 💪'**
  String get win_title_stubborn;

  /// No description provided for @win_title_symbol_master.
  ///
  /// In en, this message translates to:
  /// **'Master of Symbols! 👑'**
  String get win_title_symbol_master;

  /// No description provided for @win_title_night_owl.
  ///
  /// In en, this message translates to:
  /// **'Night Shift Victory! 🦉'**
  String get win_title_night_owl;

  /// No description provided for @win_title_default.
  ///
  /// In en, this message translates to:
  /// **'Great Job! ✨'**
  String get win_title_default;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @shareMessageWithImage.
  ///
  /// In en, this message translates to:
  /// **'{title}! 🏆 I solved this challenging {gridSize} {mode} puzzle in {time} on Binarix. Here is my proof! #Binarix'**
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  );

  /// No description provided for @shareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shared successfully!'**
  String get shareSuccess;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @infoPanelPuzzleId.
  ///
  /// In en, this message translates to:
  /// **'Puzzle ID'**
  String get infoPanelPuzzleId;

  /// No description provided for @puzzleIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Puzzle ID copied!'**
  String get puzzleIdCopied;

  /// No description provided for @enterPuzzleId.
  ///
  /// In en, this message translates to:
  /// **'Enter ID'**
  String get enterPuzzleId;

  /// No description provided for @enterPuzzleIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. BX-6-M-C-1A3Z'**
  String get enterPuzzleIdHint;

  /// No description provided for @goToPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get goToPuzzle;

  /// No description provided for @puzzleIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid ID. Example: BX-6-H-C-2CRPQ7KS'**
  String get puzzleIdInvalid;

  /// No description provided for @showErrors.
  ///
  /// In en, this message translates to:
  /// **'Show Errors'**
  String get showErrors;

  /// No description provided for @showTimer.
  ///
  /// In en, this message translates to:
  /// **'Show Timer'**
  String get showTimer;

  /// No description provided for @resetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the board?'**
  String get resetConfirmMessage;

  /// No description provided for @settingsSectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'GENERAL & GAME'**
  String get settingsSectionGeneral;

  /// No description provided for @settingsSectionTheme.
  ///
  /// In en, this message translates to:
  /// **'THEME'**
  String get settingsSectionTheme;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES & HELP'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get settingsSectionAbout;

  /// No description provided for @dailyReminderToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Puzzle Reminder'**
  String get dailyReminderToggleLabel;

  /// No description provided for @dailyReminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. You can enable it in system settings.'**
  String get dailyReminderPermissionDenied;

  /// No description provided for @dailyReminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get dailyReminderTimeLabel;

  /// No description provided for @dailyReminderTimePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'What time would you like the reminder?'**
  String get dailyReminderTimePickerTitle;

  /// No description provided for @dailyReminderBatteryWarning.
  ///
  /// In en, this message translates to:
  /// **'For the reminder to arrive on time, it\'s recommended to turn off battery optimization for this app.'**
  String get dailyReminderBatteryWarning;

  /// No description provided for @dailyReminderBatteryButton.
  ///
  /// In en, this message translates to:
  /// **'Open Battery Settings'**
  String get dailyReminderBatteryButton;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @settingsShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share with Friends'**
  String get settingsShareApp;

  /// No description provided for @settingsRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the App'**
  String get settingsRateApp;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsGameplay.
  ///
  /// In en, this message translates to:
  /// **'Gameplay'**
  String get settingsGameplay;

  /// No description provided for @settingsApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @violationConsecutive.
  ///
  /// In en, this message translates to:
  /// **'Violation: Three consecutive identical values are not allowed!'**
  String get violationConsecutive;

  /// No description provided for @violationImbalance.
  ///
  /// In en, this message translates to:
  /// **'Violation: Each row/column must have equal numbers of 0 and 1!'**
  String get violationImbalance;

  /// No description provided for @violationDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Violation: No two identical rows or columns allowed!'**
  String get violationDuplicate;

  /// No description provided for @lineTypeRow.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get lineTypeRow;

  /// No description provided for @lineTypeCol.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get lineTypeCol;

  /// No description provided for @violationConsecutiveAt.
  ///
  /// In en, this message translates to:
  /// **'{lineType} {index}: three {value}s in a row are not allowed.'**
  String violationConsecutiveAt(String lineType, int index, int value);

  /// No description provided for @violationImbalanceAt.
  ///
  /// In en, this message translates to:
  /// **'{lineType} {index}: the number of 0s and 1s is not equal.'**
  String violationImbalanceAt(String lineType, int index);

  /// No description provided for @violationDuplicateAt.
  ///
  /// In en, this message translates to:
  /// **'{lineType} {index} is identical to {lineType} {otherIndex}.'**
  String violationDuplicateAt(String lineType, int index, int otherIndex);

  /// No description provided for @violationMoreCount.
  ///
  /// In en, this message translates to:
  /// **'(+{count} more)'**
  String violationMoreCount(int count);

  /// No description provided for @showErrorsNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No rule violations found.'**
  String get showErrorsNoneFound;

  /// No description provided for @errorsFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error found} other{{count} errors found}}'**
  String errorsFoundCount(int count);

  /// No description provided for @timerSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {minutes} minutes {seconds} seconds'**
  String timerSemanticLabel(String minutes, String seconds);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{streak}-day streak'**
  String streakDays(int streak);

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @discardSavedGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Your current game will be deleted'**
  String get discardSavedGameTitle;

  /// No description provided for @discardSavedGameMessage.
  ///
  /// In en, this message translates to:
  /// **'You have an unfinished puzzle. Starting a new game will lose your current progress.'**
  String get discardSavedGameMessage;

  /// No description provided for @constrainedBinaryPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Constrained Binary Puzzle'**
  String get constrainedBinaryPuzzle;

  /// No description provided for @notPlayed.
  ///
  /// In en, this message translates to:
  /// **'Not played'**
  String get notPlayed;

  /// No description provided for @consistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get consistency;

  /// No description provided for @puzzlesUnit.
  ///
  /// In en, this message translates to:
  /// **'puzzles'**
  String get puzzlesUnit;

  /// No description provided for @profileLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get profileLevel;

  /// No description provided for @levelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level Up!'**
  String get levelUpTitle;

  /// No description provided for @nextLevelIn.
  ///
  /// In en, this message translates to:
  /// **'{count} puzzles to next level'**
  String nextLevelIn(int count);

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Error: Sharing failed.'**
  String get shareError;

  /// No description provided for @strategyHint.
  ///
  /// In en, this message translates to:
  /// **'Strategy hint...'**
  String get strategyHint;

  /// No description provided for @infoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get infoTooltip;

  /// No description provided for @zenModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Zen mode'**
  String get zenModeTooltip;

  /// No description provided for @cellEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty cell'**
  String get cellEmpty;

  /// No description provided for @cellFixedLabel.
  ///
  /// In en, this message translates to:
  /// **'Fixed cell: {v}'**
  String cellFixedLabel(String v);

  /// No description provided for @cellValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Cell: {v}'**
  String cellValueLabel(String v);

  /// No description provided for @rewardedAdFailed.
  ///
  /// In en, this message translates to:
  /// **'Ad could not be loaded. Please try again.'**
  String get rewardedAdFailed;

  /// No description provided for @removeAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get removeAdsTitle;

  /// No description provided for @removeAdsPurchased.
  ///
  /// In en, this message translates to:
  /// **'Ads Removed ✓'**
  String get removeAdsPurchased;

  /// No description provided for @removeAdsHintNote.
  ///
  /// In en, this message translates to:
  /// **'Hints are unlimited and free too ✓ — you no longer need to watch ads for a hint.'**
  String get removeAdsHintNote;

  /// No description provided for @removeAdsPrice.
  ///
  /// In en, this message translates to:
  /// **'\$1.99'**
  String get removeAdsPrice;

  /// No description provided for @removeAdsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchase'**
  String get removeAdsRestore;

  /// No description provided for @removeAdsFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed'**
  String get removeAdsFailedTitle;

  /// No description provided for @removeAdsFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get removeAdsFailedBody;

  /// No description provided for @removeAdsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get removeAdsConfirmTitle;

  /// No description provided for @removeAdsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This purchase removes all ads in the app. It also makes hints unlimited and free. Do you want to continue?'**
  String get removeAdsConfirmBody;

  /// No description provided for @removeAdsConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get removeAdsConfirmCta;

  /// No description provided for @settingsSectionPremium.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get settingsSectionPremium;

  /// No description provided for @rewardedAdDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a Hint'**
  String get rewardedAdDialogTitle;

  /// No description provided for @rewardedAdDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to reveal the value of this cell.'**
  String get rewardedAdDialogBody;

  /// No description provided for @rewardedAdDialogWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch & Get'**
  String get rewardedAdDialogWatch;

  /// No description provided for @rewardedAdLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading ad...'**
  String get rewardedAdLoading;

  /// No description provided for @rewardedAdDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get rewardedAdDialogCancel;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'All rights reserved.'**
  String get allRightsReserved;

  /// No description provided for @dailyPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Daily Puzzle'**
  String get dailyPuzzle;

  /// No description provided for @dailyPuzzlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Puzzles'**
  String get dailyPuzzlesTitle;

  /// No description provided for @dailyPuzzleMonthProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} completed'**
  String dailyPuzzleMonthProgress(int completed, int total);

  /// No description provided for @dailyPuzzleMedalsSection.
  ///
  /// In en, this message translates to:
  /// **'Medals'**
  String get dailyPuzzleMedalsSection;

  /// No description provided for @dailyPuzzleFutureLocked.
  ///
  /// In en, this message translates to:
  /// **'This puzzle isn\'t available yet'**
  String get dailyPuzzleFutureLocked;

  /// No description provided for @dailyPuzzleStartStreak.
  ///
  /// In en, this message translates to:
  /// **'Start your streak!'**
  String get dailyPuzzleStartStreak;

  /// No description provided for @dailyPuzzleKeepStreak.
  ///
  /// In en, this message translates to:
  /// **'Solve today\'s puzzle!'**
  String get dailyPuzzleKeepStreak;

  /// No description provided for @dailyPuzzleComeBackTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow'**
  String get dailyPuzzleComeBackTomorrow;

  /// No description provided for @dailyPuzzleDayUnit.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get dailyPuzzleDayUnit;

  /// No description provided for @dailyPuzzleOpenWithId.
  ///
  /// In en, this message translates to:
  /// **'Open with ID'**
  String get dailyPuzzleOpenWithId;

  /// No description provided for @dailyPuzzleOpenWithIdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play any puzzle by entering an ID'**
  String get dailyPuzzleOpenWithIdSubtitle;

  /// No description provided for @dailyPuzzleIdResumeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Return to your unfinished puzzle'**
  String get dailyPuzzleIdResumeSubtitle;

  /// No description provided for @dailyReminderDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a reminder?'**
  String get dailyReminderDialogTitle;

  /// No description provided for @dailyReminderDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Would you like a reminder for tomorrow\'s puzzle?'**
  String get dailyReminderDialogMessage;

  /// No description provided for @dailyReminderYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get dailyReminderYes;

  /// No description provided for @dailyReminderNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dailyReminderNotNow;

  /// No description provided for @dailyReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Binarix'**
  String get dailyReminderNotificationTitle;

  /// No description provided for @dailyReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Did you solve today\'s puzzle yet? 🔥 Don\'t lose your streak!'**
  String get dailyReminderNotificationBody;

  /// No description provided for @dailyReminderNotificationBodyStreak.
  ///
  /// In en, this message translates to:
  /// **'You have a {days}-day streak — play today or you\'ll lose it! 🔥'**
  String dailyReminderNotificationBodyStreak(int days);

  /// No description provided for @dailyReminderNotificationBodyBroken.
  ///
  /// In en, this message translates to:
  /// **'Your streak broke, but don\'t worry! Jump in now and start a new one today. 🔥'**
  String get dailyReminderNotificationBodyBroken;

  /// No description provided for @streakMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! 🎉'**
  String get streakMilestoneTitle;

  /// No description provided for @streakMilestone7Body.
  ///
  /// In en, this message translates to:
  /// **'You solved the daily puzzle {days} days in a row! Reward: +3 hints.'**
  String streakMilestone7Body(int days);

  /// No description provided for @streakMilestone30Body.
  ///
  /// In en, this message translates to:
  /// **'{days} days! You earned the \"Dedicated Solver\" badge.'**
  String streakMilestone30Body(int days);

  /// No description provided for @streakMilestoneButton.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get streakMilestoneButton;

  /// No description provided for @socialComparisonFasterThan.
  ///
  /// In en, this message translates to:
  /// **'You were faster than {percent}% of today\'s players!'**
  String socialComparisonFasterThan(int percent);

  /// No description provided for @weeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'Weekly Goal'**
  String get weeklyGoal;

  /// No description provided for @weeklyGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} / {goal} puzzles'**
  String weeklyGoalProgress(int count, int goal);

  /// No description provided for @weeklyGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Completed!'**
  String get weeklyGoalDone;

  /// No description provided for @breakdownSection.
  ///
  /// In en, this message translates to:
  /// **'Size & Difficulty Breakdown'**
  String get breakdownSection;

  /// No description provided for @easyAbbr.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get easyAbbr;

  /// No description provided for @mediumAbbr.
  ///
  /// In en, this message translates to:
  /// **'Med'**
  String get mediumAbbr;

  /// No description provided for @hardAbbr.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get hardAbbr;

  /// No description provided for @expertAbbr.
  ///
  /// In en, this message translates to:
  /// **'Exp'**
  String get expertAbbr;

  /// No description provided for @menuSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Settings'**
  String get menuSetupTitle;

  /// No description provided for @binarixPlusInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'What is Binarix+?'**
  String get binarixPlusInfoTitle;

  /// No description provided for @binarixPlusInfoBody.
  ///
  /// In en, this message translates to:
  /// **'In Binarix+ mode, some adjacent cell pairs show \'=\' or \'×\' marks. Cells linked by \'=\' must share the same value, while \'×\' pairs must differ. These extra rules add a fresh layer of challenge.'**
  String get binarixPlusInfoBody;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play?'**
  String get howToPlay;

  /// No description provided for @settingsBackgroundTheme.
  ///
  /// In en, this message translates to:
  /// **'Background Theme'**
  String get settingsBackgroundTheme;

  /// No description provided for @bgPaletteVanillaCloud.
  ///
  /// In en, this message translates to:
  /// **'Vanilla Cloud'**
  String get bgPaletteVanillaCloud;

  /// No description provided for @bgPaletteMintCream.
  ///
  /// In en, this message translates to:
  /// **'Mint Cream'**
  String get bgPaletteMintCream;

  /// No description provided for @bgPaletteBlushPink.
  ///
  /// In en, this message translates to:
  /// **'Blush Pink'**
  String get bgPaletteBlushPink;

  /// No description provided for @bgPaletteLavenderMist.
  ///
  /// In en, this message translates to:
  /// **'Lavender Mist'**
  String get bgPaletteLavenderMist;

  /// No description provided for @bgPaletteSkyBlue.
  ///
  /// In en, this message translates to:
  /// **'Sky Blue'**
  String get bgPaletteSkyBlue;

  /// No description provided for @bgPalettePeachSorbet.
  ///
  /// In en, this message translates to:
  /// **'Peach Sorbet'**
  String get bgPalettePeachSorbet;

  /// No description provided for @bgPaletteSageWhisper.
  ///
  /// In en, this message translates to:
  /// **'Sage Whisper'**
  String get bgPaletteSageWhisper;

  /// No description provided for @bgPaletteSandDune.
  ///
  /// In en, this message translates to:
  /// **'Sand Dune'**
  String get bgPaletteSandDune;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Binarix'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'If you\'re new to this game, make sure to play the tutorial. If you already know it, you can skip this screen.'**
  String get tutorialWelcomeBody;

  /// No description provided for @tutorialPlayButton.
  ///
  /// In en, this message translates to:
  /// **'Play Tutorial'**
  String get tutorialPlayButton;

  /// No description provided for @tutorialSkipButton.
  ///
  /// In en, this message translates to:
  /// **'I Already Know'**
  String get tutorialSkipButton;

  /// No description provided for @tutorialCellTapTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the Cell'**
  String get tutorialCellTapTitle;

  /// No description provided for @tutorialCellTapBody.
  ///
  /// In en, this message translates to:
  /// **'Each tap cycles the cell through 0 → 1 → empty.'**
  String get tutorialCellTapBody;

  /// No description provided for @tutorialRule1Title.
  ///
  /// In en, this message translates to:
  /// **'Rule 1 — Equal Number of 0s and 1s'**
  String get tutorialRule1Title;

  /// No description provided for @tutorialRule1Body.
  ///
  /// In en, this message translates to:
  /// **'Every row and column must have an equal number of 0s and 1s. This row of 4 needs two 0s and two 1s.'**
  String get tutorialRule1Body;

  /// No description provided for @tutorialRule1ErrorCount.
  ///
  /// In en, this message translates to:
  /// **'Right now there are {zeros}×0 and {ones}×1 — each value needs exactly 2.'**
  String tutorialRule1ErrorCount(int zeros, int ones);

  /// No description provided for @tutorialRule1ErrorConsecutive.
  ///
  /// In en, this message translates to:
  /// **'Three identical digits in a row break the rules — try a different combination.'**
  String get tutorialRule1ErrorConsecutive;

  /// No description provided for @tutorialRule2Title.
  ///
  /// In en, this message translates to:
  /// **'Rule 2 — No Three in a Row'**
  String get tutorialRule2Title;

  /// No description provided for @tutorialRule2Body.
  ///
  /// In en, this message translates to:
  /// **'Three identical digits can\'t be next to each other. There are already two 1s — what should come next?'**
  String get tutorialRule2Body;

  /// No description provided for @tutorialRule2ErrorOnes.
  ///
  /// In en, this message translates to:
  /// **'That makes 1, 1, 1 — three in a row is not allowed. You should place a 0.'**
  String get tutorialRule2ErrorOnes;

  /// No description provided for @tutorialRule3Title.
  ///
  /// In en, this message translates to:
  /// **'Rule 3 — No Duplicate Rows'**
  String get tutorialRule3Title;

  /// No description provided for @tutorialRule3Body.
  ///
  /// In en, this message translates to:
  /// **'No two rows (or columns) can be identical. Complete the second row so it\'s different from the first.'**
  String get tutorialRule3Body;

  /// No description provided for @tutorialRule3ErrorCount.
  ///
  /// In en, this message translates to:
  /// **'The second row has {zeros}×0 and {ones}×1 — each value needs 2.'**
  String tutorialRule3ErrorCount(int zeros, int ones);

  /// No description provided for @tutorialRule3ErrorConsecutive.
  ///
  /// In en, this message translates to:
  /// **'The second row has three identical digits in a row — that\'s not allowed.'**
  String get tutorialRule3ErrorConsecutive;

  /// No description provided for @tutorialRule3ErrorDuplicate.
  ///
  /// In en, this message translates to:
  /// **'The two rows are identical — every row must be different.'**
  String get tutorialRule3ErrorDuplicate;

  /// No description provided for @tutorialFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re Ready!'**
  String get tutorialFinishTitle;

  /// No description provided for @tutorialFinishRule1.
  ///
  /// In en, this message translates to:
  /// **'Every row and column must have an equal number of 0s and 1s.'**
  String get tutorialFinishRule1;

  /// No description provided for @tutorialFinishRule2.
  ///
  /// In en, this message translates to:
  /// **'Three identical digits can\'t be next to each other.'**
  String get tutorialFinishRule2;

  /// No description provided for @tutorialFinishRule3.
  ///
  /// In en, this message translates to:
  /// **'No two rows or columns can be identical.'**
  String get tutorialFinishRule3;

  /// No description provided for @tutorialStartPlayingButton.
  ///
  /// In en, this message translates to:
  /// **'Start Playing'**
  String get tutorialStartPlayingButton;

  /// No description provided for @tutorialContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get tutorialContinueButton;

  /// No description provided for @tutorialPlusEqualTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule — The \'=\' Sign'**
  String get tutorialPlusEqualTitle;

  /// No description provided for @tutorialPlusEqualBody.
  ///
  /// In en, this message translates to:
  /// **'The \'=\' sign between two cells means they must share the same value. Look at the given cell and match it!'**
  String get tutorialPlusEqualBody;

  /// No description provided for @tutorialPlusEqualError.
  ///
  /// In en, this message translates to:
  /// **'Wrong — the \'=\' sign requires the same value. It doesn\'t match the given cell.'**
  String get tutorialPlusEqualError;

  /// No description provided for @tutorialPlusDifferentTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule — The \'×\' Sign'**
  String get tutorialPlusDifferentTitle;

  /// No description provided for @tutorialPlusDifferentBody.
  ///
  /// In en, this message translates to:
  /// **'The \'×\' sign between two cells means they must have different values. Pick the opposite of the given cell!'**
  String get tutorialPlusDifferentBody;

  /// No description provided for @tutorialPlusDifferentError.
  ///
  /// In en, this message translates to:
  /// **'Wrong — the \'×\' sign requires a different value. It can\'t match the given cell.'**
  String get tutorialPlusDifferentError;

  /// No description provided for @tutorialPlusCombinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Combined Constraints'**
  String get tutorialPlusCombinedTitle;

  /// No description provided for @tutorialPlusCombinedBody.
  ///
  /// In en, this message translates to:
  /// **'One cell can be linked to multiple constraints at once. The middle cell is connected to both an \'=\' and a \'×\' — apply each one in turn.'**
  String get tutorialPlusCombinedBody;

  /// No description provided for @tutorialPlusCombinedErrorEqual.
  ///
  /// In en, this message translates to:
  /// **'The middle cell is linked to the left one with \'=\' — it must match its value.'**
  String get tutorialPlusCombinedErrorEqual;

  /// No description provided for @tutorialPlusCombinedErrorDifferent.
  ///
  /// In en, this message translates to:
  /// **'The right cell is linked to the middle one with \'×\' — it must differ from it.'**
  String get tutorialPlusCombinedErrorDifferent;

  /// No description provided for @tutorialPlusPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice Round'**
  String get tutorialPlusPracticeTitle;

  /// No description provided for @tutorialPlusPracticeBody.
  ///
  /// In en, this message translates to:
  /// **'Use the \'=\' and \'×\' constraints together with the classic rules to fill the empty cells.'**
  String get tutorialPlusPracticeBody;

  /// No description provided for @tutorialPlusPracticeErrorEqual.
  ///
  /// In en, this message translates to:
  /// **'Cell B is linked to A with \'=\' — it must take A\'s value.'**
  String get tutorialPlusPracticeErrorEqual;

  /// No description provided for @tutorialPlusFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re Ready for Binarix+!'**
  String get tutorialPlusFinishTitle;

  /// No description provided for @tutorialPlusFinishRule1.
  ///
  /// In en, this message translates to:
  /// **'Cells linked by \'=\' must share the same value.'**
  String get tutorialPlusFinishRule1;

  /// No description provided for @tutorialPlusFinishRule2.
  ///
  /// In en, this message translates to:
  /// **'Cells linked by \'×\' must have different values.'**
  String get tutorialPlusFinishRule2;

  /// No description provided for @tutorialPlusFinishRule3.
  ///
  /// In en, this message translates to:
  /// **'The classic Takuzu rules still apply.'**
  String get tutorialPlusFinishRule3;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'pt',
    'ru',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
