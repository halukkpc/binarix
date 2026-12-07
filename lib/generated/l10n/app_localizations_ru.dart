// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Главная';

  @override
  String get navTutorial => 'Обучение';

  @override
  String get tutorialChooseKind => 'Какое обучение вы хотите посмотреть?';

  @override
  String get play => 'Играть';

  @override
  String get settings => 'Настройки';

  @override
  String get statistics => 'Статистика';

  @override
  String get statisticsTab => 'Статистика';

  @override
  String get sound => 'Звук';

  @override
  String get soundDescription => 'Включить / выключить звуки игры';

  @override
  String get haptic => 'Виброотклик';

  @override
  String get hapticDescription => 'Включить / выключить эффекты вибрации';

  @override
  String get theme => 'Тема';

  @override
  String get language => 'Язык';

  @override
  String get turkish => 'Турецкий';

  @override
  String get english => 'Английский';

  @override
  String get german => 'Немецкий';

  @override
  String get spanish => 'Испанский';

  @override
  String get japanese => 'Японский';

  @override
  String get portuguese => 'Португальский';

  @override
  String get french => 'Французский';

  @override
  String get russian => 'Русский';

  @override
  String get difficulty => 'Сложность';

  @override
  String get gridSize => 'Размер сетки';

  @override
  String get easy => 'Легко';

  @override
  String get medium => 'Средне';

  @override
  String get hard => 'Сложно';

  @override
  String get expert => 'Эксперт';

  @override
  String get completed => 'Завершено';

  @override
  String get score => 'Очки';

  @override
  String get points => 'очков';

  @override
  String get bestScore => 'Лучший результат';

  @override
  String get time => 'Время';

  @override
  String get averageTime => 'Среднее время';

  @override
  String get moves => 'Ходы';

  @override
  String get undo => 'Отменить';

  @override
  String get hint => 'Подсказка';

  @override
  String get reset => 'Сбросить';

  @override
  String get congratulations => 'Поздравляем!';

  @override
  String get puzzleSolved => 'Головоломка решена!';

  @override
  String get newRecord => 'Новый рекорд!';

  @override
  String get backToMenu => 'В меню';

  @override
  String get playAgain => 'Новая игра';

  @override
  String get colorBlindMode => 'Режим для дальтоников';

  @override
  String get colorBlindModeDescription =>
      'Использовать сине-оранжевую контрастную палитру';

  @override
  String get dailyStreak => 'Серия игр';

  @override
  String get profile => 'Профиль';

  @override
  String get profileGuest => 'Гость';

  @override
  String get profileSignIn => 'Войти через Google';

  @override
  String get profileSignOut => 'Выйти';

  @override
  String get profileSyncNow => 'Синхронизировать с облаком';

  @override
  String get profileSyncSuccess => 'Синхронизация завершена';

  @override
  String get profileSyncFailed => 'Ошибка синхронизации';

  @override
  String get infoPanelTitle => 'О головоломке';

  @override
  String get infoPanelSize => 'Размер';

  @override
  String get infoPanelDifficulty => 'Сложность';

  @override
  String get infoPanelMode => 'Режим';

  @override
  String get infoPanelModeStandard => 'Стандарт';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% завершено';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count ходов';
  }

  @override
  String get infoPanelRulesTitle => 'Правила';

  @override
  String get infoPanelRule1 =>
      'Не более 2 одинаковых символов подряд в строке или столбце.';

  @override
  String get infoPanelRule2 =>
      'В каждой строке и столбце должно быть поровну 0 и 1.';

  @override
  String get infoPanelRule3 =>
      'Никакие две строки или два столбца не могут быть одинаковыми.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' означает, что две соседние клетки должны быть равны; \'×\' — что они должны различаться.';

  @override
  String get infoPanelGuideTitle => 'Руководство';

  @override
  String get infoPanelGuideDefault =>
      'Заполните поле нулями и единицами, соблюдая все правила.';

  @override
  String get infoPanelGuideSunMoon =>
      'Сияющее Солнце — это 1; облачная Луна — это 0.';

  @override
  String get infoPanelGuideBlackWhite =>
      'Закрашенный круг означает 1; пустое кольцо означает 0.';

  @override
  String get infoPanelGuideOX => '\'O\' означает 1, а \'X\' означает 0.';

  @override
  String get infoPanelHintConsecutive =>
      'Важный совет: 3 одинаковых символа не могут стоять рядом — помните правило!';

  @override
  String get infoPanelHintEquality =>
      'Проверка баланса: в каждой строке должно быть поровну каждого символа.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Обращайте внимание на знаки \'=\' — эти клетки должны совпадать.';

  @override
  String get infoPanelOk => 'ОК';

  @override
  String get win_title_lightning => 'Молниеносный гений! ⚡';

  @override
  String get win_title_perfect => 'Безупречная логика! 🧠';

  @override
  String get win_title_stubborn => 'Упорная победа! 💪';

  @override
  String get win_title_symbol_master => 'Мастер символов! 👑';

  @override
  String get win_title_night_owl => 'Ночная победа! 🦉';

  @override
  String get win_title_default => 'Отличная работа! ✨';

  @override
  String get shareButton => 'Поделиться';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title! 🏆 Я решил эту непростую головоломку $gridSize $mode за $time в Binarix. Вот моё доказательство! #Binarix';
  }

  @override
  String get shareSuccess => 'Успешно отправлено!';

  @override
  String get cancel => 'Отмена';

  @override
  String get infoPanelPuzzleId => 'ID головоломки';

  @override
  String get puzzleIdCopied => 'ID головоломки скопирован!';

  @override
  String get enterPuzzleId => 'Введите ID';

  @override
  String get enterPuzzleIdHint => 'напр. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Перейти';

  @override
  String get puzzleIdInvalid => 'Неверный ID. Пример: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Показать ошибки';

  @override
  String get showTimer => 'Показать таймер';

  @override
  String get resetConfirmMessage => 'Вы уверены, что хотите сбросить поле?';

  @override
  String get settingsSectionGeneral => 'ОБЩЕЕ И ИГРА';

  @override
  String get settingsSectionTheme => 'ТЕМА';

  @override
  String get settingsSectionNotifications => 'УВЕДОМЛЕНИЯ';

  @override
  String get settingsSectionPreferences => 'ПРЕДПОЧТЕНИЯ И ПОМОЩЬ';

  @override
  String get settingsSectionAbout => 'О ПРИЛОЖЕНИИ';

  @override
  String get dailyReminderToggleLabel => 'Напоминание о ежедневной головоломке';

  @override
  String get dailyReminderPermissionDenied =>
      'Разрешение на уведомления отклонено. Вы можете включить его в системных настройках.';

  @override
  String get dailyReminderTimeLabel => 'Время напоминания';

  @override
  String get dailyReminderTimePickerTitle =>
      'В какое время присылать напоминание?';

  @override
  String get dailyReminderBatteryWarning =>
      'Чтобы напоминание приходило вовремя, рекомендуется отключить оптимизацию батареи для этого приложения.';

  @override
  String get dailyReminderBatteryButton => 'Открыть настройки батареи';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get settingsShareApp => 'Поделиться с друзьями';

  @override
  String get settingsRateApp => 'Оценить приложение';

  @override
  String get settingsPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get settingsVersion => 'Версия';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsGameplay => 'Игровой процесс';

  @override
  String get settingsApp => 'Приложение';

  @override
  String get about => 'О приложении';

  @override
  String get violationConsecutive =>
      'Нарушение: три одинаковых значения подряд не допускаются!';

  @override
  String get violationImbalance =>
      'Нарушение: в каждой строке/столбце должно быть поровну 0 и 1!';

  @override
  String get violationDuplicate =>
      'Нарушение: две одинаковые строки или столбца не допускаются!';

  @override
  String get lineTypeRow => 'Строка';

  @override
  String get lineTypeCol => 'Столбец';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: три $value подряд не допускаются.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: количество 0 и 1 не совпадает.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index совпадает с $lineType $otherIndex.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+ещё $count)';
  }

  @override
  String get showErrorsNoneFound => 'Нарушений правил не найдено.';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count ошибок',
      many: 'Найдено $count ошибок',
      few: 'Найдено $count ошибки',
      one: 'Найдена $count ошибка',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Длительность: $minutes минут $seconds секунд';
  }

  @override
  String streakDays(int streak) {
    return 'серия $streak дней';
  }

  @override
  String get continueGame => 'Продолжить';

  @override
  String get newGame => 'Новая игра';

  @override
  String get discardSavedGameTitle => 'Текущая игра будет удалена';

  @override
  String get discardSavedGameMessage =>
      'У вас есть незавершённая головоломка. Начав новую игру, вы потеряете текущий прогресс.';

  @override
  String get constrainedBinaryPuzzle => 'Двоичная головоломка с ограничениями';

  @override
  String get notPlayed => 'Не играли';

  @override
  String get consistency => 'Постоянство';

  @override
  String get puzzlesUnit => 'головоломок';

  @override
  String get shareError => 'Ошибка: не удалось поделиться.';

  @override
  String get strategyHint => 'Стратегическая подсказка...';

  @override
  String get infoTooltip => 'Инфо';

  @override
  String get zenModeTooltip => 'Дзен-режим';

  @override
  String get cellEmpty => 'Пустая клетка';

  @override
  String cellFixedLabel(String v) {
    return 'Фиксированная клетка: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Клетка: $v';
  }

  @override
  String get rewardedAdFailed =>
      'Не удалось загрузить рекламу. Пожалуйста, попробуйте ещё раз.';

  @override
  String get removeAdsTitle => 'Убрать рекламу';

  @override
  String get removeAdsPurchased => 'Реклама убрана ✓';

  @override
  String get removeAdsHintNote =>
      'Подсказки тоже становятся безлимитными и бесплатными ✓ — больше не нужно смотреть рекламу ради подсказки.';

  @override
  String get removeAdsPrice => '199 ₽';

  @override
  String get removeAdsRestore => 'Восстановить покупку';

  @override
  String get removeAdsFailedTitle => 'Покупка не удалась';

  @override
  String get removeAdsFailedBody =>
      'Пожалуйста, проверьте подключение к интернету и попробуйте ещё раз.';

  @override
  String get removeAdsConfirmTitle => 'Убрать рекламу';

  @override
  String get removeAdsConfirmBody =>
      'Эта покупка убирает всю рекламу в приложении. Она также делает подсказки безлимитными и бесплатными. Продолжить?';

  @override
  String get removeAdsConfirmCta => 'Купить';

  @override
  String get settingsSectionPremium => 'ПРЕМИУМ';

  @override
  String get rewardedAdDialogTitle => 'Получить подсказку';

  @override
  String get rewardedAdDialogBody =>
      'Посмотрите короткую рекламу, чтобы узнать значение этой клетки.';

  @override
  String get rewardedAdDialogWatch => 'Смотреть и получить';

  @override
  String get rewardedAdLoading => 'Загрузка рекламы...';

  @override
  String get rewardedAdDialogCancel => 'Отмена';

  @override
  String get allRightsReserved => 'Все права защищены.';

  @override
  String get dailyPuzzle => 'Ежедневная головоломка';

  @override
  String get dailyPuzzlesTitle => 'Ежедневные головоломки';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total завершено';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Медали';

  @override
  String get dailyPuzzleFutureLocked => 'Эта головоломка ещё недоступна';

  @override
  String get dailyPuzzleDayUnit => 'дней подряд';

  @override
  String get dailyPuzzleOpenWithId => 'Открыть по ID';

  @override
  String get dailyReminderDialogTitle => 'Отправить напоминание?';

  @override
  String get dailyReminderDialogMessage =>
      'Хотите получить напоминание о завтрашней головоломке?';

  @override
  String get dailyReminderYes => 'Да';

  @override
  String get dailyReminderNotNow => 'Не сейчас';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Вы уже решили сегодняшнюю головоломку? 🔥 Не теряйте свою серию!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return 'У вас серия из $days дней — сыграйте сегодня, иначе потеряете её! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Ваша серия прервалась, но не переживайте! Начните прямо сейчас и запустите новую сегодня. 🔥';

  @override
  String get streakMilestoneTitle => 'Поздравляем! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'Вы решали ежедневную головоломку $days дней подряд! Награда: +3 подсказки.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days дней подряд! Вот это упорство.';
  }

  @override
  String get streakMilestoneButton => 'Отлично!';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'Вы были быстрее, чем $percent% сегодняшних игроков!';
  }

  @override
  String get weeklyGoal => 'Цель недели';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal головоломок';
  }

  @override
  String get weeklyGoalDone => 'Выполнено!';

  @override
  String get breakdownSection => 'Разбивка по размеру и сложности';

  @override
  String get easyAbbr => 'Лёгк';

  @override
  String get mediumAbbr => 'Средн';

  @override
  String get hardAbbr => 'Сложн';

  @override
  String get expertAbbr => 'Эксп';

  @override
  String get menuSetupTitle => 'Настройки головоломки';

  @override
  String get binarixPlusInfoTitle => 'Что такое Binarix+?';

  @override
  String get binarixPlusInfoBody =>
      'В режиме Binarix+ некоторые пары соседних клеток отмечены знаками \'=\' или \'×\'. Клетки, соединённые \'=\', должны иметь одинаковое значение, а пары \'×\' — различаться. Эти дополнительные правила добавляют новый уровень сложности.';

  @override
  String get gotIt => 'Понятно';

  @override
  String get howToPlay => 'Как играть?';

  @override
  String get settingsBackgroundTheme => 'Тема фона';

  @override
  String get bgPaletteVanillaCloud => 'Ванильное облако';

  @override
  String get bgPaletteMintCream => 'Мятный крем';

  @override
  String get bgPaletteBlushPink => 'Нежно-розовый';

  @override
  String get bgPaletteLavenderMist => 'Лавандовая дымка';

  @override
  String get bgPaletteSkyBlue => 'Небесно-голубой';

  @override
  String get bgPalettePeachSorbet => 'Персиковый сорбет';

  @override
  String get bgPaletteSageWhisper => 'Шёпот шалфея';

  @override
  String get bgPaletteSandDune => 'Песчаная дюна';

  @override
  String get tutorialWelcomeTitle => 'Добро пожаловать в Binarix';

  @override
  String get tutorialWelcomeBody =>
      'Если вы впервые в этой игре, обязательно пройдите обучение. Если вы уже знакомы с ней, можете пропустить этот экран.';

  @override
  String get tutorialPlayButton => 'Пройти обучение';

  @override
  String get tutorialSkipButton => 'Я уже знаю';

  @override
  String get tutorialCellTapTitle => 'Нажмите на клетку';

  @override
  String get tutorialCellTapBody =>
      'Каждое нажатие переключает клетку: 0 → 1 → пусто.';

  @override
  String get tutorialRule1Title => 'Правило 1 — Поровну 0 и 1';

  @override
  String get tutorialRule1Body =>
      'В каждой строке и столбце должно быть поровну 0 и 1. Этой строке из 4 клеток нужны два 0 и две 1.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Сейчас $zeros×0 и $ones×1 — каждого значения нужно ровно 2.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Три одинаковые цифры подряд нарушают правила — попробуйте другую комбинацию.';

  @override
  String get tutorialRule2Title => 'Правило 2 — Не три подряд';

  @override
  String get tutorialRule2Body =>
      'Три одинаковые цифры не могут стоять рядом. Уже есть две 1 — что должно быть дальше?';

  @override
  String get tutorialRule2ErrorOnes =>
      'Получается 1, 1, 1 — три подряд не допускаются. Нужно поставить 0.';

  @override
  String get tutorialRule3Title => 'Правило 3 — Без повторяющихся строк';

  @override
  String get tutorialRule3Body =>
      'Никакие две строки (или столбца) не могут быть одинаковыми. Завершите вторую строку так, чтобы она отличалась от первой.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'Во второй строке $zeros×0 и $ones×1 — каждого значения нужно 2.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'Во второй строке три одинаковые цифры подряд — это не допускается.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'Две строки одинаковы — каждая строка должна отличаться.';

  @override
  String get tutorialFinishTitle => 'Вы готовы!';

  @override
  String get tutorialFinishRule1 =>
      'В каждой строке и столбце должно быть поровну 0 и 1.';

  @override
  String get tutorialFinishRule2 =>
      'Три одинаковые цифры не могут стоять рядом.';

  @override
  String get tutorialFinishRule3 =>
      'Никакие две строки или столбца не могут быть одинаковыми.';

  @override
  String get tutorialStartPlayingButton => 'Начать играть';

  @override
  String get tutorialContinueButton => 'Далее';

  @override
  String get tutorialPlusEqualTitle => 'Правило — Знак \'=\'';

  @override
  String get tutorialPlusEqualBody =>
      'Знак \'=\' между двумя клетками означает, что они должны иметь одинаковое значение. Посмотрите на заданную клетку и повторите его!';

  @override
  String get tutorialPlusEqualError =>
      'Неверно — знак \'=\' требует одинакового значения. Оно не совпадает с заданной клеткой.';

  @override
  String get tutorialPlusDifferentTitle => 'Правило — Знак \'×\'';

  @override
  String get tutorialPlusDifferentBody =>
      'Знак \'×\' между двумя клетками означает, что они должны иметь разные значения. Выберите противоположное значению заданной клетки!';

  @override
  String get tutorialPlusDifferentError =>
      'Неверно — знак \'×\' требует другого значения. Оно не может совпадать с заданной клеткой.';

  @override
  String get tutorialPlusCombinedTitle => 'Комбинированные ограничения';

  @override
  String get tutorialPlusCombinedBody =>
      'Одна клетка может быть связана сразу с несколькими ограничениями. Средняя клетка связана и с \'=\', и с \'×\' — применяйте каждое по очереди.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'Средняя клетка связана с левой знаком \'=\' — она должна совпадать с её значением.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'Правая клетка связана со средней знаком \'×\' — она должна отличаться от неё.';

  @override
  String get tutorialPlusPracticeTitle => 'Тренировочный раунд';

  @override
  String get tutorialPlusPracticeBody =>
      'Используйте ограничения \'=\' и \'×\' вместе с классическими правилами, чтобы заполнить пустые клетки.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'Клетка B связана с A знаком \'=\' — она должна принять значение A.';

  @override
  String get tutorialPlusFinishTitle => 'Вы готовы к Binarix+!';

  @override
  String get tutorialPlusFinishRule1 =>
      'Клетки, соединённые \'=\', должны иметь одинаковое значение.';

  @override
  String get tutorialPlusFinishRule2 =>
      'Клетки, соединённые \'×\', должны иметь разные значения.';

  @override
  String get tutorialPlusFinishRule3 =>
      'Классические правила Takuzu по-прежнему действуют.';

  @override
  String get navPlay => 'Играть';

  @override
  String get navArchive => 'Архив';

  @override
  String get todaysPuzzle => 'Головоломка дня';

  @override
  String get startPuzzle => 'Начать';

  @override
  String get solvedToday => 'Решено';

  @override
  String get modeLabel => 'Режим';

  @override
  String archiveSolvedCount(int solved, int total) {
    return 'Решено дней: $solved/$total';
  }

  @override
  String get legendSolved => 'Решено';

  @override
  String get legendMissed => 'Пропущено';

  @override
  String get legendToday => 'Сегодня';

  @override
  String get todayShort => 'сегодня';

  @override
  String get archiveMissedBody =>
      'Вы пропустили этот день — не страшно. Головоломки из архива можно решать в любое время.';

  @override
  String get archiveSolvedBody =>
      'Вы уже решили эту головоломку. Можно сыграть ещё раз в любое время.';

  @override
  String get archiveTodayBody => 'Сегодняшняя головоломка ждёт вас.';

  @override
  String get archiveFutureBody => 'Эта головоломка ещё не вышла.';

  @override
  String get solveNow => 'Решить';

  @override
  String get statsSolved => 'решено';

  @override
  String get statsDayStreak => 'дней подряд';

  @override
  String get statsErrorFree => 'без ошибок';

  @override
  String statsLongestStreak(int n) {
    return 'Ваша самая длинная серия: $n дн.';
  }

  @override
  String get statsKeepGoing =>
      'Решайте ежедневную головоломку, чтобы продолжить её.';

  @override
  String get statsLast7Days => 'Последние 7 дней · время решения';

  @override
  String minutesShort(int n) {
    return '$n мин';
  }

  @override
  String get statsLevelCol => 'Уровень';

  @override
  String get statsSolvedCol => 'Решено';

  @override
  String get statsBestCol => 'Лучшее';

  @override
  String get statsAverageCol => 'Среднее';

  @override
  String get sectionGame => 'Игра';

  @override
  String get sectionAppearance => 'Оформление';

  @override
  String get sectionReminder => 'Напоминание';

  @override
  String get sectionMore => 'Другое';

  @override
  String get digitSize => 'Размер цифр';

  @override
  String get digitNormal => 'Обычный';

  @override
  String get digitLarge => 'Крупный';

  @override
  String get showTimerSubtitle => 'Время учитывается, даже если скрыто';

  @override
  String get soundSubtitle => 'Звуки нажатий и завершения';

  @override
  String get hapticSubtitle => 'Лёгкая вибрация при каждом ходе';

  @override
  String get colorBlindSubtitle => 'Формы и толщина различают 0 и 1';

  @override
  String get dailyReminderTitle => 'Ежедневное напоминание';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Каждый день в $time · когда выходит новая головоломка';
  }

  @override
  String get profileSubtitle => 'Аккаунт и синхронизация';

  @override
  String get howToPlaySubtitle => 'Правила Binarix и Binarix+';

  @override
  String filledCount(int filled, int total) {
    return 'Заполнено: $filled/$total';
  }

  @override
  String stepOf(int n, int total) {
    return 'Шаг $n/$total';
  }

  @override
  String get nextStep => 'Далее';

  @override
  String get prevStep => 'Назад';

  @override
  String get unfinishedGame => 'Незаконченная игра';
}
