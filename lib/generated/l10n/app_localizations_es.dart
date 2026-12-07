// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTutorial => 'Tutor';

  @override
  String get tutorialChooseKind => '¿Qué tutorial te gustaría ver?';

  @override
  String get play => 'Jugar';

  @override
  String get settings => 'Ajustes';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get statisticsTab => 'Estadísticas';

  @override
  String get sound => 'Sonido';

  @override
  String get soundDescription => 'Activar / desactivar los sonidos del juego';

  @override
  String get haptic => 'Vibración';

  @override
  String get hapticDescription =>
      'Activar / desactivar los efectos de vibración';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get turkish => 'Turco';

  @override
  String get english => 'Inglés';

  @override
  String get german => 'Alemán';

  @override
  String get spanish => 'Español';

  @override
  String get japanese => 'Japonés';

  @override
  String get portuguese => 'Portugués';

  @override
  String get french => 'Francés';

  @override
  String get russian => 'Ruso';

  @override
  String get difficulty => 'Dificultad';

  @override
  String get gridSize => 'Tamaño de cuadrícula';

  @override
  String get easy => 'Fácil';

  @override
  String get medium => 'Medio';

  @override
  String get hard => 'Difícil';

  @override
  String get expert => 'Experto';

  @override
  String get completed => 'Completado';

  @override
  String get score => 'Puntuación';

  @override
  String get points => 'puntos';

  @override
  String get bestScore => 'Mejor puntuación';

  @override
  String get time => 'Tiempo';

  @override
  String get averageTime => 'Tiempo promedio';

  @override
  String get moves => 'Movimientos';

  @override
  String get undo => 'Deshacer';

  @override
  String get hint => 'Pista';

  @override
  String get reset => 'Reiniciar';

  @override
  String get congratulations => '¡Felicidades!';

  @override
  String get puzzleSolved => '¡Puzle resuelto!';

  @override
  String get newRecord => '¡Nuevo récord!';

  @override
  String get backToMenu => 'Volver al menú';

  @override
  String get playAgain => 'Nuevo juego';

  @override
  String get colorBlindMode => 'Modo daltónico';

  @override
  String get colorBlindModeDescription =>
      'Usar paleta de alto contraste azul/naranja';

  @override
  String get dailyStreak => 'Racha de juego';

  @override
  String get profile => 'Perfil';

  @override
  String get profileGuest => 'Invitado';

  @override
  String get profileSignIn => 'Iniciar sesión con Google';

  @override
  String get profileSignOut => 'Cerrar sesión';

  @override
  String get profileSyncNow => 'Sincronizar con la nube';

  @override
  String get profileSyncSuccess => 'Sincronización completa';

  @override
  String get profileSyncFailed => 'Error de sincronización';

  @override
  String get infoPanelTitle => 'Información del puzle';

  @override
  String get infoPanelSize => 'Tamaño';

  @override
  String get infoPanelDifficulty => 'Dificultad';

  @override
  String get infoPanelMode => 'Modo';

  @override
  String get infoPanelModeStandard => 'Estándar';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% completado';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count movimientos';
  }

  @override
  String get infoPanelRulesTitle => 'Reglas';

  @override
  String get infoPanelRule1 =>
      'No puede haber 3 o más símbolos idénticos seguidos en una fila o columna.';

  @override
  String get infoPanelRule2 =>
      'Cada fila y columna debe contener el mismo número de 0 y 1.';

  @override
  String get infoPanelRule3 =>
      'No puede haber dos filas ni dos columnas idénticas.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' significa que dos celdas adyacentes deben ser iguales; \'×\' significa que deben diferir.';

  @override
  String get infoPanelGuideTitle => 'Guía';

  @override
  String get infoPanelGuideDefault =>
      'Rellena el tablero con 0 y 1 siguiendo todas las reglas.';

  @override
  String get infoPanelGuideSunMoon =>
      'El Sol brillante es 1; la Luna nublada es 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Círculo relleno significa 1; anillo vacío significa 0.';

  @override
  String get infoPanelGuideOX => '\'O\' representa 1 y \'X\' representa 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Consejo clave: 3 símbolos idénticos no pueden estar juntos, ¡recuerda la regla!';

  @override
  String get infoPanelHintEquality =>
      'Comprobación de equilibrio: cada fila debe tener la misma cantidad de cada símbolo.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Fíjate en los signos \'=\', esas celdas deben reflejarse entre sí.';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => '¡Genio relámpago! ⚡';

  @override
  String get win_title_perfect => '¡Lógica impecable! 🧠';

  @override
  String get win_title_stubborn => '¡Victoria tenaz! 💪';

  @override
  String get win_title_symbol_master => '¡Maestro de los símbolos! 👑';

  @override
  String get win_title_night_owl => '¡Victoria del turno de noche! 🦉';

  @override
  String get win_title_default => '¡Buen trabajo! ✨';

  @override
  String get shareButton => 'Compartir';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '¡$title! 🏆 Resolví este desafiante puzle $gridSize $mode en $time en Binarix. ¡Aquí está mi prueba! #Binarix';
  }

  @override
  String get shareSuccess => '¡Compartido con éxito!';

  @override
  String get cancel => 'Cancelar';

  @override
  String get infoPanelPuzzleId => 'ID del puzle';

  @override
  String get puzzleIdCopied => '¡ID del puzle copiado!';

  @override
  String get enterPuzzleId => 'Introducir ID';

  @override
  String get enterPuzzleIdHint => 'p. ej. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Ir';

  @override
  String get puzzleIdInvalid => 'ID no válido. Ejemplo: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Mostrar errores';

  @override
  String get showTimer => 'Mostrar cronómetro';

  @override
  String get resetConfirmMessage => '¿Seguro que quieres reiniciar el tablero?';

  @override
  String get settingsSectionGeneral => 'GENERAL Y JUEGO';

  @override
  String get settingsSectionTheme => 'TEMA';

  @override
  String get settingsSectionNotifications => 'NOTIFICACIONES';

  @override
  String get settingsSectionPreferences => 'PREFERENCIAS Y AYUDA';

  @override
  String get settingsSectionAbout => 'ACERCA DE';

  @override
  String get dailyReminderToggleLabel => 'Recordatorio del puzle diario';

  @override
  String get dailyReminderPermissionDenied =>
      'Permiso de notificación denegado. Puedes activarlo en los ajustes del sistema.';

  @override
  String get dailyReminderTimeLabel => 'Hora del recordatorio';

  @override
  String get dailyReminderTimePickerTitle =>
      '¿A qué hora quieres el recordatorio?';

  @override
  String get dailyReminderBatteryWarning =>
      'Para que el recordatorio llegue a tiempo, se recomienda desactivar la optimización de batería para esta app.';

  @override
  String get dailyReminderBatteryButton => 'Abrir ajustes de batería';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get settingsShareApp => 'Compartir con amigos';

  @override
  String get settingsRateApp => 'Valorar la app';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidad';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsGameplay => 'Jugabilidad';

  @override
  String get settingsApp => 'App';

  @override
  String get about => 'Acerca de';

  @override
  String get violationConsecutive =>
      'Infracción: ¡No se permiten tres valores idénticos consecutivos!';

  @override
  String get violationImbalance =>
      'Infracción: ¡Cada fila/columna debe tener el mismo número de 0 y 1!';

  @override
  String get violationDuplicate =>
      'Infracción: ¡No se permiten dos filas o columnas idénticas!';

  @override
  String get lineTypeRow => 'Fila';

  @override
  String get lineTypeCol => 'Columna';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: no se permiten tres $value seguidos.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: la cantidad de 0 y 1 no es igual.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index es idéntica a $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count más)';
  }

  @override
  String get showErrorsNoneFound => 'No se encontraron infracciones de reglas.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores encontrados',
      one: '1 error encontrado',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Duración: $minutes minutos $seconds segundos';
  }

  @override
  String streakDays(int streak) {
    return 'racha de $streak días';
  }

  @override
  String get continueGame => 'Continuar';

  @override
  String get newGame => 'Nuevo juego';

  @override
  String get discardSavedGameTitle => 'Tu juego actual se eliminará';

  @override
  String get discardSavedGameMessage =>
      'Tienes un puzle sin terminar. Empezar un juego nuevo perderá tu progreso actual.';

  @override
  String get constrainedBinaryPuzzle => 'Puzle binario con restricciones';

  @override
  String get notPlayed => 'No jugado';

  @override
  String get consistency => 'Constancia';

  @override
  String get puzzlesUnit => 'puzles';

  @override
  String get shareError => 'Error: No se pudo compartir.';

  @override
  String get strategyHint => 'Consejo de estrategia...';

  @override
  String get infoTooltip => 'Información';

  @override
  String get zenModeTooltip => 'Modo zen';

  @override
  String get cellEmpty => 'Celda vacía';

  @override
  String cellFixedLabel(String v) {
    return 'Celda fija: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Celda: $v';
  }

  @override
  String get rewardedAdFailed =>
      'No se pudo cargar el anuncio. Inténtalo de nuevo.';

  @override
  String get removeAdsTitle => 'Quitar anuncios';

  @override
  String get removeAdsPurchased => 'Anuncios eliminados ✓';

  @override
  String get removeAdsHintNote =>
      'Las pistas también son ilimitadas y gratuitas ✓ — ya no necesitas ver anuncios para una pista.';

  @override
  String get removeAdsPrice => '1,99 €';

  @override
  String get removeAdsRestore => 'Restaurar compra';

  @override
  String get removeAdsFailedTitle => 'Compra fallida';

  @override
  String get removeAdsFailedBody =>
      'Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get removeAdsConfirmTitle => 'Quitar anuncios';

  @override
  String get removeAdsConfirmBody =>
      'Esta compra elimina todos los anuncios de la app. También hace que las pistas sean ilimitadas y gratuitas. ¿Quieres continuar?';

  @override
  String get removeAdsConfirmCta => 'Comprar';

  @override
  String get settingsSectionPremium => 'PREMIUM';

  @override
  String get rewardedAdDialogTitle => 'Obtener una pista';

  @override
  String get rewardedAdDialogBody =>
      'Mira un breve anuncio para revelar el valor de esta celda.';

  @override
  String get rewardedAdDialogWatch => 'Ver y obtener';

  @override
  String get rewardedAdLoading => 'Cargando anuncio...';

  @override
  String get rewardedAdDialogCancel => 'Cancelar';

  @override
  String get allRightsReserved => 'Todos los derechos reservados.';

  @override
  String get dailyPuzzle => 'Puzle diario';

  @override
  String get dailyPuzzlesTitle => 'Puzles diarios';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total completados';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Medallas';

  @override
  String get dailyPuzzleFutureLocked => 'Este puzle aún no está disponible';

  @override
  String get dailyPuzzleDayUnit => 'días de racha';

  @override
  String get dailyPuzzleOpenWithId => 'Abrir con ID';

  @override
  String get dailyReminderDialogTitle => '¿Enviar un recordatorio?';

  @override
  String get dailyReminderDialogMessage =>
      '¿Quieres un recordatorio para el puzle de mañana?';

  @override
  String get dailyReminderYes => 'Sí';

  @override
  String get dailyReminderNotNow => 'Ahora no';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      '¿Ya resolviste el puzle de hoy? 🔥 ¡No pierdas tu racha!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'Tienes una racha de $days días — ¡juega hoy o la perderás! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Tu racha se rompió, ¡pero no te preocupes! Empieza ahora y comienza una nueva hoy. 🔥';

  @override
  String get streakMilestoneTitle => '¡Felicidades! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return '¡Resolviste el puzle diario $days días seguidos! Recompensa: +3 pistas.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '¡$days días seguidos! Eso es auténtica constancia.';
  }

  @override
  String get streakMilestoneButton => '¡Genial!';

  @override
  String socialComparisonFasterThan(int percent) {
    return '¡Fuiste más rápido que el $percent% de los jugadores de hoy!';
  }

  @override
  String get weeklyGoal => 'Meta semanal';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal puzles';
  }

  @override
  String get weeklyGoalDone => '¡Completada!';

  @override
  String get breakdownSection => 'Desglose por tamaño y dificultad';

  @override
  String get easyAbbr => 'Fácil';

  @override
  String get mediumAbbr => 'Med';

  @override
  String get hardAbbr => 'Dif';

  @override
  String get expertAbbr => 'Exp';

  @override
  String get menuSetupTitle => 'Ajustes del puzle';

  @override
  String get binarixPlusInfoTitle => '¿Qué es Binarix+?';

  @override
  String get binarixPlusInfoBody =>
      'En el modo Binarix+, algunos pares de celdas adyacentes muestran marcas \'=\' o \'×\'. Las celdas unidas por \'=\' deben tener el mismo valor, mientras que los pares \'×\' deben diferir. Estas reglas adicionales añaden una nueva capa de desafío.';

  @override
  String get gotIt => 'Entendido';

  @override
  String get howToPlay => '¿Cómo se juega?';

  @override
  String get settingsBackgroundTheme => 'Tema de fondo';

  @override
  String get bgPaletteVanillaCloud => 'Nube de vainilla';

  @override
  String get bgPaletteMintCream => 'Crema de menta';

  @override
  String get bgPaletteBlushPink => 'Rosa rubor';

  @override
  String get bgPaletteLavenderMist => 'Bruma de lavanda';

  @override
  String get bgPaletteSkyBlue => 'Azul cielo';

  @override
  String get bgPalettePeachSorbet => 'Sorbete de melocotón';

  @override
  String get bgPaletteSageWhisper => 'Susurro de salvia';

  @override
  String get bgPaletteSandDune => 'Duna de arena';

  @override
  String get tutorialWelcomeTitle => 'Bienvenido a Binarix';

  @override
  String get tutorialWelcomeBody =>
      'Si eres nuevo en este juego, asegúrate de jugar el tutorial. Si ya lo conoces, puedes saltarte esta pantalla.';

  @override
  String get tutorialPlayButton => 'Jugar tutorial';

  @override
  String get tutorialSkipButton => 'Ya lo sé';

  @override
  String get tutorialCellTapTitle => 'Toca la celda';

  @override
  String get tutorialCellTapBody =>
      'Cada toque cambia la celda entre 0 → 1 → vacío.';

  @override
  String get tutorialRule1Title => 'Regla 1 — Igual número de 0 y 1';

  @override
  String get tutorialRule1Body =>
      'Cada fila y columna debe tener el mismo número de 0 y 1. Esta fila de 4 necesita dos 0 y dos 1.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Ahora mismo hay $zeros×0 y $ones×1 — cada valor necesita exactamente 2.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Tres dígitos idénticos seguidos rompen las reglas — prueba otra combinación.';

  @override
  String get tutorialRule2Title => 'Regla 2 — No tres seguidos';

  @override
  String get tutorialRule2Body =>
      'Tres dígitos idénticos no pueden estar juntos. Ya hay dos 1 — ¿qué debería venir después?';

  @override
  String get tutorialRule2ErrorOnes =>
      'Eso hace 1, 1, 1 — tres seguidos no está permitido. Deberías poner un 0.';

  @override
  String get tutorialRule3Title => 'Regla 3 — Sin filas duplicadas';

  @override
  String get tutorialRule3Body =>
      'No puede haber dos filas (o columnas) idénticas. Completa la segunda fila para que sea diferente de la primera.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'La segunda fila tiene $zeros×0 y $ones×1 — cada valor necesita 2.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'La segunda fila tiene tres dígitos idénticos seguidos — eso no está permitido.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'Las dos filas son idénticas — cada fila debe ser diferente.';

  @override
  String get tutorialFinishTitle => '¡Estás listo!';

  @override
  String get tutorialFinishRule1 =>
      'Cada fila y columna debe tener el mismo número de 0 y 1.';

  @override
  String get tutorialFinishRule2 =>
      'Tres dígitos idénticos no pueden estar juntos.';

  @override
  String get tutorialFinishRule3 =>
      'No puede haber dos filas ni columnas idénticas.';

  @override
  String get tutorialStartPlayingButton => 'Empezar a jugar';

  @override
  String get tutorialContinueButton => 'Continuar';

  @override
  String get tutorialPlusEqualTitle => 'Regla — El signo \'=\'';

  @override
  String get tutorialPlusEqualBody =>
      'El signo \'=\' entre dos celdas significa que deben tener el mismo valor. ¡Mira la celda dada e iguálala!';

  @override
  String get tutorialPlusEqualError =>
      'Incorrecto — el signo \'=\' requiere el mismo valor. No coincide con la celda dada.';

  @override
  String get tutorialPlusDifferentTitle => 'Regla — El signo \'×\'';

  @override
  String get tutorialPlusDifferentBody =>
      'El signo \'×\' entre dos celdas significa que deben tener valores diferentes. ¡Elige el opuesto de la celda dada!';

  @override
  String get tutorialPlusDifferentError =>
      'Incorrecto — el signo \'×\' requiere un valor diferente. No puede coincidir con la celda dada.';

  @override
  String get tutorialPlusCombinedTitle => 'Restricciones combinadas';

  @override
  String get tutorialPlusCombinedBody =>
      'Una celda puede estar unida a varias restricciones a la vez. La celda central está conectada tanto a un \'=\' como a un \'×\' — aplica cada una por turno.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'La celda central está unida a la izquierda con \'=\' — debe coincidir con su valor.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'La celda derecha está unida a la central con \'×\' — debe diferir de ella.';

  @override
  String get tutorialPlusPracticeTitle => 'Ronda de práctica';

  @override
  String get tutorialPlusPracticeBody =>
      'Usa las restricciones \'=\' y \'×\' junto con las reglas clásicas para rellenar las celdas vacías.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'La celda B está unida a A con \'=\' — debe tomar el valor de A.';

  @override
  String get tutorialPlusFinishTitle => '¡Estás listo para Binarix+!';

  @override
  String get tutorialPlusFinishRule1 =>
      'Las celdas unidas por \'=\' deben tener el mismo valor.';

  @override
  String get tutorialPlusFinishRule2 =>
      'Las celdas unidas por \'×\' deben tener valores diferentes.';

  @override
  String get tutorialPlusFinishRule3 =>
      'Las reglas clásicas de Takuzu siguen aplicándose.';

  @override
  String get navPlay => 'Jugar';

  @override
  String get navArchive => 'Archivo';

  @override
  String get todaysPuzzle => 'Puzzle del día';

  @override
  String get startPuzzle => 'Empezar';

  @override
  String get solvedToday => 'Resuelto';

  @override
  String get modeLabel => 'Modo';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total días resueltos';
  }

  @override
  String get legendSolved => 'Resuelto';

  @override
  String get legendMissed => 'Perdido';

  @override
  String get legendToday => 'Hoy';

  @override
  String get todayShort => 'hoy';

  @override
  String get archiveMissedBody =>
      'Te perdiste este día, no pasa nada. Los puzzles del archivo se pueden resolver cuando quieras.';

  @override
  String get archiveSolvedBody =>
      'Ya resolviste este puzzle. Puedes volver a jugarlo cuando quieras.';

  @override
  String get archiveTodayBody => 'El puzzle de hoy te está esperando.';

  @override
  String get archiveFutureBody => 'Este puzzle aún no se ha publicado.';

  @override
  String get solveNow => 'Resolver ahora';

  @override
  String get statsSolved => 'resueltos';

  @override
  String get statsDayStreak => 'días seguidos';

  @override
  String get statsErrorFree => 'sin errores';

  @override
  String statsLongestStreak(int n) {
    return 'Tu racha más larga es de $n días.';
  }

  @override
  String get statsKeepGoing => 'Resuelve el puzzle diario para mantenerla.';

  @override
  String get statsLast7Days => 'Últimos 7 días · tiempo de resolución';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get statsLevelCol => 'Nivel';

  @override
  String get statsSolvedCol => 'Resueltos';

  @override
  String get statsBestCol => 'Mejor';

  @override
  String get statsAverageCol => 'Media';

  @override
  String get sectionGame => 'Juego';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get sectionReminder => 'Recordatorio';

  @override
  String get sectionMore => 'Más';

  @override
  String get digitSize => 'Tamaño de los dígitos';

  @override
  String get digitNormal => 'Normal';

  @override
  String get digitLarge => 'Grande';

  @override
  String get showTimerSubtitle =>
      'El tiempo se sigue registrando aunque esté oculto';

  @override
  String get soundSubtitle => 'Sonidos al tocar y al completar';

  @override
  String get hapticSubtitle => 'Vibración suave en cada jugada';

  @override
  String get colorBlindSubtitle => 'Formas y grosores distinguen el 0 del 1';

  @override
  String get dailyReminderTitle => 'Recordatorio diario';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Cada día a las $time · cuando sale un puzzle nuevo';
  }

  @override
  String get profileSubtitle => 'Cuenta y sincronización';

  @override
  String get howToPlaySubtitle => 'Reglas de Binarix y Binarix+';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total rellenas';
  }

  @override
  String stepOf(int n, int total) {
    return 'Paso $n/$total';
  }

  @override
  String get nextStep => 'Siguiente';

  @override
  String get prevStep => 'Atrás';

  @override
  String get unfinishedGame => 'Partida a medias';
}
