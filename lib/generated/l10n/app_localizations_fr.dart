// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Accueil';

  @override
  String get navTutorial => 'Tuto';

  @override
  String get tutorialChooseKind => 'Quel tutoriel souhaitez-vous voir ?';

  @override
  String get play => 'Jouer';

  @override
  String get settings => 'Paramètres';

  @override
  String get statistics => 'Statistiques';

  @override
  String get statisticsTab => 'Statistiques';

  @override
  String get sound => 'Son';

  @override
  String get soundDescription => 'Activer / désactiver les sons du jeu';

  @override
  String get haptic => 'Retour haptique';

  @override
  String get hapticDescription =>
      'Activer / désactiver les effets de vibration';

  @override
  String get theme => 'Thème';

  @override
  String get language => 'Langue';

  @override
  String get turkish => 'Turc';

  @override
  String get english => 'Anglais';

  @override
  String get german => 'Allemand';

  @override
  String get spanish => 'Espagnol';

  @override
  String get japanese => 'Japonais';

  @override
  String get portuguese => 'Portugais';

  @override
  String get french => 'Français';

  @override
  String get russian => 'Russe';

  @override
  String get difficulty => 'Difficulté';

  @override
  String get gridSize => 'Taille de la grille';

  @override
  String get easy => 'Facile';

  @override
  String get medium => 'Moyen';

  @override
  String get hard => 'Difficile';

  @override
  String get expert => 'Expert';

  @override
  String get completed => 'Terminé';

  @override
  String get score => 'Score';

  @override
  String get points => 'points';

  @override
  String get bestScore => 'Meilleur score';

  @override
  String get time => 'Temps';

  @override
  String get averageTime => 'Temps moyen';

  @override
  String get moves => 'Coups';

  @override
  String get undo => 'Annuler';

  @override
  String get hint => 'Indice';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get congratulations => 'Félicitations !';

  @override
  String get puzzleSolved => 'Grille résolue !';

  @override
  String get newRecord => 'Nouveau record !';

  @override
  String get backToMenu => 'Retour au menu';

  @override
  String get playAgain => 'Nouvelle partie';

  @override
  String get colorBlindMode => 'Mode daltonien';

  @override
  String get colorBlindModeDescription =>
      'Utiliser une palette contrastée bleu/orange';

  @override
  String get dailyStreak => 'Série de jeu';

  @override
  String get profile => 'Profil';

  @override
  String get profileGuest => 'Invité';

  @override
  String get profileSignIn => 'Se connecter avec Google';

  @override
  String get profileSignOut => 'Se déconnecter';

  @override
  String get profileSyncNow => 'Synchroniser avec le cloud';

  @override
  String get profileSyncSuccess => 'Synchronisation terminée';

  @override
  String get profileSyncFailed => 'Échec de la synchronisation';

  @override
  String get infoPanelTitle => 'Infos sur la grille';

  @override
  String get infoPanelSize => 'Taille';

  @override
  String get infoPanelDifficulty => 'Difficulté';

  @override
  String get infoPanelMode => 'Mode';

  @override
  String get infoPanelModeStandard => 'Standard';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% terminé';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count coups';
  }

  @override
  String get infoPanelRulesTitle => 'Règles';

  @override
  String get infoPanelRule1 =>
      'Pas plus de 2 symboles identiques d\'affilée dans une ligne ou une colonne.';

  @override
  String get infoPanelRule2 =>
      'Chaque ligne et colonne doit contenir autant de 0 que de 1.';

  @override
  String get infoPanelRule3 =>
      'Deux lignes ou deux colonnes ne peuvent pas être identiques.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' signifie que deux cases adjacentes doivent être égales ; \'×\' signifie qu\'elles doivent différer.';

  @override
  String get infoPanelGuideTitle => 'Guide';

  @override
  String get infoPanelGuideDefault =>
      'Remplissez la grille de 0 et de 1 en respectant toutes les règles.';

  @override
  String get infoPanelGuideSunMoon =>
      'Le Soleil brillant est 1 ; la Lune nuageuse est 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Un cercle plein vaut 1 ; un anneau vide vaut 0.';

  @override
  String get infoPanelGuideOX => '\'O\' représente 1 et \'X\' représente 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Astuce clé : 3 symboles identiques ne peuvent pas se suivre — rappelez-vous la règle !';

  @override
  String get infoPanelHintEquality =>
      'Contrôle d\'équilibre : chaque ligne doit avoir autant de chaque symbole.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Attention aux signes \'=\' — ces cases doivent se refléter.';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => 'Génie de l\'éclair ! ⚡';

  @override
  String get win_title_perfect => 'Logique impeccable ! 🧠';

  @override
  String get win_title_stubborn => 'Victoire tenace ! 💪';

  @override
  String get win_title_symbol_master => 'Maître des symboles ! 👑';

  @override
  String get win_title_night_owl => 'Victoire de nuit ! 🦉';

  @override
  String get win_title_default => 'Bien joué ! ✨';

  @override
  String get shareButton => 'Partager';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title ! 🏆 J\'ai résolu cette grille $gridSize $mode difficile en $time sur Binarix. Voici ma preuve ! #Binarix';
  }

  @override
  String get shareSuccess => 'Partagé avec succès !';

  @override
  String get cancel => 'Annuler';

  @override
  String get infoPanelPuzzleId => 'ID de la grille';

  @override
  String get puzzleIdCopied => 'ID de la grille copié !';

  @override
  String get enterPuzzleId => 'Saisir l\'ID';

  @override
  String get enterPuzzleIdHint => 'ex. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Aller';

  @override
  String get puzzleIdInvalid => 'ID invalide. Exemple : BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Afficher les erreurs';

  @override
  String get showTimer => 'Afficher le chrono';

  @override
  String get resetConfirmMessage =>
      'Voulez-vous vraiment réinitialiser la grille ?';

  @override
  String get settingsSectionGeneral => 'GÉNÉRAL ET JEU';

  @override
  String get settingsSectionTheme => 'THÈME';

  @override
  String get settingsSectionNotifications => 'NOTIFICATIONS';

  @override
  String get settingsSectionPreferences => 'PRÉFÉRENCES ET AIDE';

  @override
  String get settingsSectionAbout => 'À PROPOS';

  @override
  String get dailyReminderToggleLabel => 'Rappel de la grille du jour';

  @override
  String get dailyReminderPermissionDenied =>
      'Autorisation de notification refusée. Vous pouvez l\'activer dans les paramètres du système.';

  @override
  String get dailyReminderTimeLabel => 'Heure du rappel';

  @override
  String get dailyReminderTimePickerTitle =>
      'À quelle heure voulez-vous le rappel ?';

  @override
  String get dailyReminderBatteryWarning =>
      'Pour que le rappel arrive à l\'heure, il est recommandé de désactiver l\'optimisation de la batterie pour cette application.';

  @override
  String get dailyReminderBatteryButton => 'Ouvrir les paramètres de batterie';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get settingsShareApp => 'Partager avec des amis';

  @override
  String get settingsRateApp => 'Noter l\'application';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsGameplay => 'Jouabilité';

  @override
  String get settingsApp => 'Application';

  @override
  String get about => 'À propos';

  @override
  String get violationConsecutive =>
      'Infraction : trois valeurs identiques consécutives ne sont pas autorisées !';

  @override
  String get violationImbalance =>
      'Infraction : chaque ligne/colonne doit avoir autant de 0 que de 1 !';

  @override
  String get violationDuplicate =>
      'Infraction : deux lignes ou colonnes identiques ne sont pas autorisées !';

  @override
  String get lineTypeRow => 'Ligne';

  @override
  String get lineTypeCol => 'Colonne';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index : trois $value d\'affilée ne sont pas autorisés.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index : le nombre de 0 et de 1 n\'est pas égal.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index est identique à $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count de plus)';
  }

  @override
  String get showErrorsNoneFound => 'Aucune infraction aux règles trouvée.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs trouvées',
      one: '1 erreur trouvée',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Durée : $minutes minutes $seconds secondes';
  }

  @override
  String streakDays(int streak) {
    return 'série de $streak jours';
  }

  @override
  String get continueGame => 'Continuer';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get discardSavedGameTitle => 'Votre partie en cours sera supprimée';

  @override
  String get discardSavedGameMessage =>
      'Vous avez une grille inachevée. Commencer une nouvelle partie effacera votre progression actuelle.';

  @override
  String get constrainedBinaryPuzzle => 'Grille binaire à contraintes';

  @override
  String get notPlayed => 'Non jouée';

  @override
  String get consistency => 'Régularité';

  @override
  String get puzzlesUnit => 'grilles';

  @override
  String get shareError => 'Erreur : échec du partage.';

  @override
  String get strategyHint => 'Astuce stratégique...';

  @override
  String get infoTooltip => 'Infos';

  @override
  String get zenModeTooltip => 'Mode zen';

  @override
  String get cellEmpty => 'Case vide';

  @override
  String cellFixedLabel(String v) {
    return 'Case fixe : $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Case : $v';
  }

  @override
  String get rewardedAdFailed =>
      'Impossible de charger la publicité. Veuillez réessayer.';

  @override
  String get removeAdsTitle => 'Supprimer les publicités';

  @override
  String get removeAdsPurchased => 'Publicités supprimées ✓';

  @override
  String get removeAdsHintNote =>
      'Les indices sont aussi illimités et gratuits ✓ — vous n\'avez plus besoin de regarder une publicité pour un indice.';

  @override
  String get removeAdsPrice => '1,99 €';

  @override
  String get removeAdsRestore => 'Restaurer l\'achat';

  @override
  String get removeAdsFailedTitle => 'Échec de l\'achat';

  @override
  String get removeAdsFailedBody =>
      'Veuillez vérifier votre connexion internet et réessayer.';

  @override
  String get removeAdsConfirmTitle => 'Supprimer les publicités';

  @override
  String get removeAdsConfirmBody =>
      'Cet achat supprime toutes les publicités de l\'application. Il rend aussi les indices illimités et gratuits. Voulez-vous continuer ?';

  @override
  String get removeAdsConfirmCta => 'Acheter';

  @override
  String get settingsSectionPremium => 'PREMIUM';

  @override
  String get rewardedAdDialogTitle => 'Obtenir un indice';

  @override
  String get rewardedAdDialogBody =>
      'Regardez une courte publicité pour révéler la valeur de cette case.';

  @override
  String get rewardedAdDialogWatch => 'Regarder et obtenir';

  @override
  String get rewardedAdLoading => 'Chargement de la publicité...';

  @override
  String get rewardedAdDialogCancel => 'Annuler';

  @override
  String get allRightsReserved => 'Tous droits réservés.';

  @override
  String get dailyPuzzle => 'Grille du jour';

  @override
  String get dailyPuzzlesTitle => 'Grilles du jour';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total terminées';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Médailles';

  @override
  String get dailyPuzzleFutureLocked =>
      'Cette grille n\'est pas encore disponible';

  @override
  String get dailyPuzzleDayUnit => 'jours de série';

  @override
  String get dailyPuzzleOpenWithId => 'Ouvrir avec un ID';

  @override
  String get dailyReminderDialogTitle => 'Envoyer un rappel ?';

  @override
  String get dailyReminderDialogMessage =>
      'Voulez-vous un rappel pour la grille de demain ?';

  @override
  String get dailyReminderYes => 'Oui';

  @override
  String get dailyReminderNotNow => 'Pas maintenant';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Avez-vous déjà résolu la grille du jour ? 🔥 Ne perdez pas votre série !';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'Vous avez une série de $days jours — jouez aujourd\'hui ou vous la perdrez ! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Votre série est rompue, mais pas d\'inquiétude ! Lancez-vous maintenant et commencez-en une nouvelle aujourd\'hui. 🔥';

  @override
  String get streakMilestoneTitle => 'Félicitations ! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'Vous avez résolu la grille du jour $days jours d\'affilée ! Récompense : +3 indices.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days jours d\'affilée ! Quelle persévérance.';
  }

  @override
  String get streakMilestoneButton => 'Génial !';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'Vous avez été plus rapide que $percent% des joueurs d\'aujourd\'hui !';
  }

  @override
  String get weeklyGoal => 'Objectif hebdomadaire';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal grilles';
  }

  @override
  String get weeklyGoalDone => 'Terminé !';

  @override
  String get breakdownSection => 'Répartition par taille et difficulté';

  @override
  String get easyAbbr => 'Facile';

  @override
  String get mediumAbbr => 'Moy';

  @override
  String get hardAbbr => 'Diff';

  @override
  String get expertAbbr => 'Exp';

  @override
  String get menuSetupTitle => 'Paramètres de la grille';

  @override
  String get binarixPlusInfoTitle => 'Qu\'est-ce que Binarix+ ?';

  @override
  String get binarixPlusInfoBody =>
      'En mode Binarix+, certaines paires de cases adjacentes affichent des marques \'=\' ou \'×\'. Les cases reliées par \'=\' doivent avoir la même valeur, tandis que les paires \'×\' doivent différer. Ces règles supplémentaires ajoutent une nouvelle couche de défi.';

  @override
  String get gotIt => 'Compris';

  @override
  String get howToPlay => 'Comment jouer ?';

  @override
  String get settingsBackgroundTheme => 'Thème de fond';

  @override
  String get bgPaletteVanillaCloud => 'Nuage vanille';

  @override
  String get bgPaletteMintCream => 'Crème de menthe';

  @override
  String get bgPaletteBlushPink => 'Rose poudré';

  @override
  String get bgPaletteLavenderMist => 'Brume de lavande';

  @override
  String get bgPaletteSkyBlue => 'Bleu ciel';

  @override
  String get bgPalettePeachSorbet => 'Sorbet pêche';

  @override
  String get bgPaletteSageWhisper => 'Murmure de sauge';

  @override
  String get bgPaletteSandDune => 'Dune de sable';

  @override
  String get tutorialWelcomeTitle => 'Bienvenue sur Binarix';

  @override
  String get tutorialWelcomeBody =>
      'Si vous découvrez ce jeu, jouez le tutoriel. Si vous le connaissez déjà, vous pouvez ignorer cet écran.';

  @override
  String get tutorialPlayButton => 'Jouer le tutoriel';

  @override
  String get tutorialSkipButton => 'Je connais déjà';

  @override
  String get tutorialCellTapTitle => 'Touchez la case';

  @override
  String get tutorialCellTapBody =>
      'Chaque appui fait passer la case par 0 → 1 → vide.';

  @override
  String get tutorialRule1Title => 'Règle 1 — Autant de 0 que de 1';

  @override
  String get tutorialRule1Body =>
      'Chaque ligne et colonne doit avoir autant de 0 que de 1. Cette ligne de 4 a besoin de deux 0 et deux 1.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Actuellement, il y a $zeros×0 et $ones×1 — chaque valeur a besoin d\'exactement 2.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Trois chiffres identiques d\'affilée enfreignent les règles — essayez une autre combinaison.';

  @override
  String get tutorialRule2Title => 'Règle 2 — Pas trois d\'affilée';

  @override
  String get tutorialRule2Body =>
      'Trois chiffres identiques ne peuvent pas se suivre. Il y a déjà deux 1 — que faut-il mettre ensuite ?';

  @override
  String get tutorialRule2ErrorOnes =>
      'Cela fait 1, 1, 1 — trois d\'affilée, ce n\'est pas autorisé. Vous devriez placer un 0.';

  @override
  String get tutorialRule3Title => 'Règle 3 — Pas de lignes dupliquées';

  @override
  String get tutorialRule3Body =>
      'Deux lignes (ou colonnes) ne peuvent pas être identiques. Complétez la deuxième ligne pour qu\'elle diffère de la première.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'La deuxième ligne a $zeros×0 et $ones×1 — chaque valeur a besoin de 2.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'La deuxième ligne a trois chiffres identiques d\'affilée — ce n\'est pas autorisé.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'Les deux lignes sont identiques — chaque ligne doit être différente.';

  @override
  String get tutorialFinishTitle => 'Vous êtes prêt !';

  @override
  String get tutorialFinishRule1 =>
      'Chaque ligne et colonne doit avoir autant de 0 que de 1.';

  @override
  String get tutorialFinishRule2 =>
      'Trois chiffres identiques ne peuvent pas se suivre.';

  @override
  String get tutorialFinishRule3 =>
      'Deux lignes ou colonnes ne peuvent pas être identiques.';

  @override
  String get tutorialStartPlayingButton => 'Commencer à jouer';

  @override
  String get tutorialContinueButton => 'Continuer';

  @override
  String get tutorialPlusEqualTitle => 'Règle — Le signe \'=\'';

  @override
  String get tutorialPlusEqualBody =>
      'Le signe \'=\' entre deux cases signifie qu\'elles doivent avoir la même valeur. Regardez la case donnée et faites-la correspondre !';

  @override
  String get tutorialPlusEqualError =>
      'Faux — le signe \'=\' exige la même valeur. Cela ne correspond pas à la case donnée.';

  @override
  String get tutorialPlusDifferentTitle => 'Règle — Le signe \'×\'';

  @override
  String get tutorialPlusDifferentBody =>
      'Le signe \'×\' entre deux cases signifie qu\'elles doivent avoir des valeurs différentes. Choisissez l\'opposé de la case donnée !';

  @override
  String get tutorialPlusDifferentError =>
      'Faux — le signe \'×\' exige une valeur différente. Cela ne peut pas correspondre à la case donnée.';

  @override
  String get tutorialPlusCombinedTitle => 'Contraintes combinées';

  @override
  String get tutorialPlusCombinedBody =>
      'Une case peut être reliée à plusieurs contraintes à la fois. La case du milieu est reliée à la fois à un \'=\' et à un \'×\' — appliquez chacune à son tour.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'La case du milieu est reliée à celle de gauche par \'=\' — elle doit correspondre à sa valeur.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'La case de droite est reliée à celle du milieu par \'×\' — elle doit en différer.';

  @override
  String get tutorialPlusPracticeTitle => 'Tour d\'entraînement';

  @override
  String get tutorialPlusPracticeBody =>
      'Utilisez les contraintes \'=\' et \'×\' avec les règles classiques pour remplir les cases vides.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'La case B est reliée à A par \'=\' — elle doit prendre la valeur de A.';

  @override
  String get tutorialPlusFinishTitle => 'Vous êtes prêt pour Binarix+ !';

  @override
  String get tutorialPlusFinishRule1 =>
      'Les cases reliées par \'=\' doivent avoir la même valeur.';

  @override
  String get tutorialPlusFinishRule2 =>
      'Les cases reliées par \'×\' doivent avoir des valeurs différentes.';

  @override
  String get tutorialPlusFinishRule3 =>
      'Les règles classiques du Takuzu s\'appliquent toujours.';

  @override
  String get navPlay => 'Jouer';

  @override
  String get navArchive => 'Archives';

  @override
  String get todaysPuzzle => 'Grille du jour';

  @override
  String get startPuzzle => 'Commencer';

  @override
  String get solvedToday => 'Résolu';

  @override
  String get modeLabel => 'Mode';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total jours résolus';
  }

  @override
  String get legendSolved => 'Résolu';

  @override
  String get legendMissed => 'Manqué';

  @override
  String get legendToday => 'Aujourd\'hui';

  @override
  String get todayShort => 'auj.';

  @override
  String get archiveMissedBody =>
      'Vous avez manqué ce jour, pas de souci. Les grilles des archives se résolvent à tout moment.';

  @override
  String get archiveSolvedBody =>
      'Vous avez résolu cette grille. Vous pouvez la rejouer à tout moment.';

  @override
  String get archiveTodayBody => 'La grille du jour vous attend.';

  @override
  String get archiveFutureBody => 'Cette grille n\'est pas encore parue.';

  @override
  String get solveNow => 'Résoudre';

  @override
  String get statsSolved => 'résolues';

  @override
  String get statsDayStreak => 'jours de suite';

  @override
  String get statsErrorFree => 'sans erreur';

  @override
  String statsLongestStreak(int n) {
    return 'Votre plus longue série : $n jours.';
  }

  @override
  String get statsKeepGoing => 'Résolvez la grille du jour pour la prolonger.';

  @override
  String get statsLast7Days => '7 derniers jours · temps de résolution';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get statsLevelCol => 'Niveau';

  @override
  String get statsSolvedCol => 'Résolues';

  @override
  String get statsBestCol => 'Record';

  @override
  String get statsAverageCol => 'Moyenne';

  @override
  String get sectionGame => 'Jeu';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get sectionReminder => 'Rappel';

  @override
  String get sectionMore => 'Plus';

  @override
  String get digitSize => 'Taille des chiffres';

  @override
  String get digitNormal => 'Normale';

  @override
  String get digitLarge => 'Grande';

  @override
  String get showTimerSubtitle => 'Le temps reste enregistré même masqué';

  @override
  String get soundSubtitle => 'Sons au toucher et à la fin';

  @override
  String get hapticSubtitle => 'Légère vibration à chaque coup';

  @override
  String get colorBlindSubtitle => 'Formes et graisses distinguent 0 et 1';

  @override
  String get dailyReminderTitle => 'Rappel quotidien';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Chaque jour à $time · quand une nouvelle grille sort';
  }

  @override
  String get profileSubtitle => 'Compte et synchronisation';

  @override
  String get howToPlaySubtitle => 'Règles de Binarix et Binarix+';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total remplies';
  }

  @override
  String stepOf(int n, int total) {
    return 'Étape $n/$total';
  }

  @override
  String get nextStep => 'Suivant';

  @override
  String get prevStep => 'Retour';

  @override
  String get unfinishedGame => 'Partie en cours';
}
