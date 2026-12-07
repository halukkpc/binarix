// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'ホーム';

  @override
  String get navTutorial => 'チュートリアル';

  @override
  String get tutorialChooseKind => 'どのチュートリアルを見ますか？';

  @override
  String get play => 'プレイ';

  @override
  String get settings => '設定';

  @override
  String get statistics => '統計';

  @override
  String get statisticsTab => '統計';

  @override
  String get sound => 'サウンド';

  @override
  String get soundDescription => 'ゲームの効果音をオン / オフ';

  @override
  String get haptic => '触覚フィードバック';

  @override
  String get hapticDescription => '振動効果をオン / オフ';

  @override
  String get theme => 'テーマ';

  @override
  String get language => '言語';

  @override
  String get turkish => 'トルコ語';

  @override
  String get english => '英語';

  @override
  String get german => 'ドイツ語';

  @override
  String get spanish => 'スペイン語';

  @override
  String get japanese => '日本語';

  @override
  String get portuguese => 'ポルトガル語';

  @override
  String get french => 'フランス語';

  @override
  String get russian => 'ロシア語';

  @override
  String get difficulty => '難易度';

  @override
  String get gridSize => 'グリッドサイズ';

  @override
  String get easy => 'かんたん';

  @override
  String get medium => 'ふつう';

  @override
  String get hard => 'むずかしい';

  @override
  String get expert => 'エキスパート';

  @override
  String get completed => 'クリア';

  @override
  String get score => 'スコア';

  @override
  String get points => 'ポイント';

  @override
  String get bestScore => 'ベストスコア';

  @override
  String get time => 'タイム';

  @override
  String get averageTime => '平均タイム';

  @override
  String get moves => '手数';

  @override
  String get undo => '元に戻す';

  @override
  String get hint => 'ヒント';

  @override
  String get reset => 'リセット';

  @override
  String get congratulations => 'おめでとう！';

  @override
  String get puzzleSolved => 'パズルクリア！';

  @override
  String get newRecord => '新記録！';

  @override
  String get backToMenu => 'メニューに戻る';

  @override
  String get playAgain => '新しいゲーム';

  @override
  String get colorBlindMode => '色覚サポートモード';

  @override
  String get colorBlindModeDescription => '青／オレンジの高コントラスト配色を使用';

  @override
  String get dailyStreak => '連続プレイ';

  @override
  String get profile => 'プロフィール';

  @override
  String get profileGuest => 'ゲスト';

  @override
  String get profileSignIn => 'Googleでサインイン';

  @override
  String get profileSignOut => 'サインアウト';

  @override
  String get profileSyncNow => 'クラウドに同期';

  @override
  String get profileSyncSuccess => '同期完了';

  @override
  String get profileSyncFailed => '同期に失敗しました';

  @override
  String get infoPanelTitle => 'パズル情報';

  @override
  String get infoPanelSize => 'サイズ';

  @override
  String get infoPanelDifficulty => '難易度';

  @override
  String get infoPanelMode => 'モード';

  @override
  String get infoPanelModeStandard => 'スタンダード';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% 完了';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count 手';
  }

  @override
  String get infoPanelRulesTitle => 'ルール';

  @override
  String get infoPanelRule1 => '同じ記号を行や列に3つ以上連続させてはいけません。';

  @override
  String get infoPanelRule2 => '各行と各列には0と1が同じ数だけ入る必要があります。';

  @override
  String get infoPanelRule3 => '同じ行や同じ列が2つあってはいけません。';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' は隣り合う2つのマスが同じ値であること、\'×\' は異なる値であることを意味します。';

  @override
  String get infoPanelGuideTitle => 'ガイド';

  @override
  String get infoPanelGuideDefault => 'すべてのルールに従って盤面を0と1で埋めましょう。';

  @override
  String get infoPanelGuideSunMoon => '輝く太陽は1、曇った月は0です。';

  @override
  String get infoPanelGuideBlackWhite => '塗りつぶした円は1、空の輪は0です。';

  @override
  String get infoPanelGuideOX => '\'O\' は1を、\'X\' は0を表します。';

  @override
  String get infoPanelHintConsecutive => '重要なヒント：同じ記号3つは隣接できません。ルールを思い出して！';

  @override
  String get infoPanelHintEquality => 'バランスチェック：各行は各記号を同じ数だけ持つ必要があります。';

  @override
  String get infoPanelHintBinaryPlus => '\'=\' の記号に注目 — これらのマスは互いに一致する必要があります。';

  @override
  String get infoPanelOk => 'OK';

  @override
  String get win_title_lightning => '電光石火の天才！ ⚡';

  @override
  String get win_title_perfect => '完璧な論理！ 🧠';

  @override
  String get win_title_stubborn => '粘り勝ち！ 💪';

  @override
  String get win_title_symbol_master => '記号の達人！ 👑';

  @override
  String get win_title_night_owl => '夜勤の勝利！ 🦉';

  @override
  String get win_title_default => 'お見事！ ✨';

  @override
  String get shareButton => 'シェア';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title！ 🏆 この手ごわい $gridSize $mode パズルをBinarixで $time で解きました。これが証拠です！ #Binarix';
  }

  @override
  String get shareSuccess => 'シェアしました！';

  @override
  String get cancel => 'キャンセル';

  @override
  String get infoPanelPuzzleId => 'パズルID';

  @override
  String get puzzleIdCopied => 'パズルIDをコピーしました！';

  @override
  String get enterPuzzleId => 'IDを入力';

  @override
  String get enterPuzzleIdHint => '例：BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => '移動';

  @override
  String get puzzleIdInvalid => '無効なIDです。例：BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'エラーを表示';

  @override
  String get showTimer => 'タイマーを表示';

  @override
  String get resetConfirmMessage => '本当に盤面をリセットしますか？';

  @override
  String get settingsSectionGeneral => '一般とゲーム';

  @override
  String get settingsSectionTheme => 'テーマ';

  @override
  String get settingsSectionNotifications => '通知';

  @override
  String get settingsSectionPreferences => '設定とヘルプ';

  @override
  String get settingsSectionAbout => 'アプリについて';

  @override
  String get dailyReminderToggleLabel => 'デイリーパズルのリマインダー';

  @override
  String get dailyReminderPermissionDenied => '通知の許可が拒否されました。システム設定で有効にできます。';

  @override
  String get dailyReminderTimeLabel => 'リマインダーの時刻';

  @override
  String get dailyReminderTimePickerTitle => '何時にリマインダーを受け取りますか？';

  @override
  String get dailyReminderBatteryWarning =>
      'リマインダーを時間どおりに受け取るため、このアプリのバッテリー最適化をオフにすることをおすすめします。';

  @override
  String get dailyReminderBatteryButton => 'バッテリー設定を開く';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeSystem => 'システム';

  @override
  String get settingsShareApp => '友達にシェア';

  @override
  String get settingsRateApp => 'アプリを評価';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsVersion => 'バージョン';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsGameplay => 'ゲームプレイ';

  @override
  String get settingsApp => 'アプリ';

  @override
  String get about => 'アプリについて';

  @override
  String get violationConsecutive => '違反：同じ値を3つ連続させることはできません！';

  @override
  String get violationImbalance => '違反：各行・各列には0と1が同じ数だけ必要です！';

  @override
  String get violationDuplicate => '違反：同じ行や列が2つあってはいけません！';

  @override
  String get lineTypeRow => '行';

  @override
  String get lineTypeCol => '列';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType$index：$value が3つ連続することはできません。';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType$index：0と1の数が同じではありません。';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType$index は $lineType$otherIndex と同じです。';
  }

  @override
  String violationMoreCount(int count) {
    return '（他 +$count）';
  }

  @override
  String get showErrorsNoneFound => 'ルール違反は見つかりませんでした。';

  @override
  String errorsFoundCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のエラーが見つかりました',
    );
    return '$_temp0';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return '経過時間：$minutes 分 $seconds 秒';
  }

  @override
  String streakDays(int streak) {
    return '$streak日連続';
  }

  @override
  String get continueGame => '続ける';

  @override
  String get newGame => '新しいゲーム';

  @override
  String get discardSavedGameTitle => '現在のゲームは削除されます';

  @override
  String get discardSavedGameMessage =>
      '未完了のパズルがあります。新しいゲームを始めると現在の進行状況は失われます。';

  @override
  String get constrainedBinaryPuzzle => '制約付きバイナリパズル';

  @override
  String get notPlayed => '未プレイ';

  @override
  String get consistency => '継続率';

  @override
  String get puzzlesUnit => 'パズル';

  @override
  String get shareError => 'エラー：シェアに失敗しました。';

  @override
  String get strategyHint => '戦略のヒント...';

  @override
  String get infoTooltip => '情報';

  @override
  String get zenModeTooltip => '禅モード';

  @override
  String get cellEmpty => '空のマス';

  @override
  String cellFixedLabel(String v) {
    return '固定マス：$v';
  }

  @override
  String cellValueLabel(String v) {
    return 'マス：$v';
  }

  @override
  String get rewardedAdFailed => '広告を読み込めませんでした。もう一度お試しください。';

  @override
  String get removeAdsTitle => '広告を削除';

  @override
  String get removeAdsPurchased => '広告を削除しました ✓';

  @override
  String get removeAdsHintNote => 'ヒントも無制限で無料になります ✓ — ヒントのために広告を見る必要はもうありません。';

  @override
  String get removeAdsPrice => '¥300';

  @override
  String get removeAdsRestore => '購入を復元';

  @override
  String get removeAdsFailedTitle => '購入に失敗しました';

  @override
  String get removeAdsFailedBody => 'インターネット接続を確認して、もう一度お試しください。';

  @override
  String get removeAdsConfirmTitle => '広告を削除';

  @override
  String get removeAdsConfirmBody =>
      'この購入でアプリ内のすべての広告が削除されます。ヒントも無制限で無料になります。続けますか？';

  @override
  String get removeAdsConfirmCta => '購入';

  @override
  String get settingsSectionPremium => 'プレミアム';

  @override
  String get rewardedAdDialogTitle => 'ヒントを入手';

  @override
  String get rewardedAdDialogBody => '短い広告を見ると、このマスの値が表示されます。';

  @override
  String get rewardedAdDialogWatch => '見て入手';

  @override
  String get rewardedAdLoading => '広告を読み込み中...';

  @override
  String get rewardedAdDialogCancel => 'キャンセル';

  @override
  String get allRightsReserved => '全著作権所有。';

  @override
  String get dailyPuzzle => 'デイリーパズル';

  @override
  String get dailyPuzzlesTitle => 'デイリーパズル';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total 完了';
  }

  @override
  String get dailyPuzzleMedalsSection => 'メダル';

  @override
  String get dailyPuzzleFutureLocked => 'このパズルはまだ利用できません';

  @override
  String get dailyPuzzleDayUnit => '日連続';

  @override
  String get dailyPuzzleOpenWithId => 'IDで開く';

  @override
  String get dailyReminderDialogTitle => 'リマインダーを送りますか？';

  @override
  String get dailyReminderDialogMessage => '明日のパズルのリマインダーを受け取りますか？';

  @override
  String get dailyReminderYes => 'はい';

  @override
  String get dailyReminderNotNow => '今はしない';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      '今日のパズルはもう解きましたか？ 🔥 連続記録を切らさないで！';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return '$days日連続中です — 今日プレイしないと途切れてしまいます！ 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      '連続記録は途切れましたが、心配いりません！今すぐ始めて、今日から新しい記録をスタート。 🔥';

  @override
  String get streakMilestoneTitle => 'おめでとう！ 🎉';

  @override
  String streakMilestone7Body(int days) {
    return 'デイリーパズルを $days 日連続で解きました！報酬：ヒント +3。';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days日連続！すばらしい継続力です。';
  }

  @override
  String get streakMilestoneButton => 'すごい！';

  @override
  String socialComparisonFasterThan(int percent) {
    return '今日のプレイヤーの $percent% より速くクリアしました！';
  }

  @override
  String get weeklyGoal => '週間目標';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal パズル';
  }

  @override
  String get weeklyGoalDone => '達成！';

  @override
  String get breakdownSection => 'サイズと難易度の内訳';

  @override
  String get easyAbbr => 'かんたん';

  @override
  String get mediumAbbr => 'ふつう';

  @override
  String get hardAbbr => 'むずかしい';

  @override
  String get expertAbbr => 'エキ';

  @override
  String get menuSetupTitle => 'パズル設定';

  @override
  String get binarixPlusInfoTitle => 'Binarix+とは？';

  @override
  String get binarixPlusInfoBody =>
      'Binarix+モードでは、隣り合うマスの一部に \'=\' または \'×\' の印が表示されます。\'=\' でつながったマスは同じ値、\'×\' のペアは異なる値でなければなりません。これらの追加ルールが新たな挑戦の層を加えます。';

  @override
  String get gotIt => 'わかった';

  @override
  String get howToPlay => '遊び方は？';

  @override
  String get settingsBackgroundTheme => '背景テーマ';

  @override
  String get bgPaletteVanillaCloud => 'バニラクラウド';

  @override
  String get bgPaletteMintCream => 'ミントクリーム';

  @override
  String get bgPaletteBlushPink => 'ブラッシュピンク';

  @override
  String get bgPaletteLavenderMist => 'ラベンダーミスト';

  @override
  String get bgPaletteSkyBlue => 'スカイブルー';

  @override
  String get bgPalettePeachSorbet => 'ピーチソルベ';

  @override
  String get bgPaletteSageWhisper => 'セージウィスパー';

  @override
  String get bgPaletteSandDune => 'サンドデューン';

  @override
  String get tutorialWelcomeTitle => 'Binarixへようこそ';

  @override
  String get tutorialWelcomeBody =>
      'このゲームが初めてなら、ぜひチュートリアルをプレイしてください。すでに知っているなら、この画面をスキップできます。';

  @override
  String get tutorialPlayButton => 'チュートリアルをプレイ';

  @override
  String get tutorialSkipButton => 'もう知っている';

  @override
  String get tutorialCellTapTitle => 'マスをタップ';

  @override
  String get tutorialCellTapBody => 'タップするたびにマスは 0 → 1 → 空 と切り替わります。';

  @override
  String get tutorialRule1Title => 'ルール1 — 0と1を同じ数だけ';

  @override
  String get tutorialRule1Body =>
      '各行と各列には0と1が同じ数だけ必要です。この4マスの行には0が2つと1が2つ必要です。';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return '現在 $zeros×0 と $ones×1 です — 各値がちょうど2つ必要です。';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      '同じ数字が3つ連続するとルール違反です — 別の組み合わせを試してください。';

  @override
  String get tutorialRule2Title => 'ルール2 — 3つ連続は禁止';

  @override
  String get tutorialRule2Body =>
      '同じ数字を3つ隣接させることはできません。すでに1が2つあります — 次は何を置くべき？';

  @override
  String get tutorialRule2ErrorOnes => 'それでは 1, 1, 1 — 3つ連続は許されません。0を置くべきです。';

  @override
  String get tutorialRule3Title => 'ルール3 — 同じ行の重複は禁止';

  @override
  String get tutorialRule3Body => '同じ行（や列）が2つあってはいけません。2行目を1行目と違うように完成させましょう。';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return '2行目は $zeros×0 と $ones×1 です — 各値が2つ必要です。';
  }

  @override
  String get tutorialRule3ErrorConsecutive => '2行目に同じ数字が3つ連続しています — それは許されません。';

  @override
  String get tutorialRule3ErrorDuplicate => '2つの行が同じです — どの行も異なる必要があります。';

  @override
  String get tutorialFinishTitle => '準備完了！';

  @override
  String get tutorialFinishRule1 => '各行と各列には0と1が同じ数だけ必要です。';

  @override
  String get tutorialFinishRule2 => '同じ数字を3つ隣接させることはできません。';

  @override
  String get tutorialFinishRule3 => '同じ行や列が2つあってはいけません。';

  @override
  String get tutorialStartPlayingButton => 'プレイを始める';

  @override
  String get tutorialContinueButton => '続ける';

  @override
  String get tutorialPlusEqualTitle => 'ルール — \'=\' の記号';

  @override
  String get tutorialPlusEqualBody =>
      '2つのマスの間の \'=\' は、それらが同じ値でなければならないことを意味します。与えられたマスを見て合わせましょう！';

  @override
  String get tutorialPlusEqualError =>
      '不正解 — \'=\' は同じ値を要求します。与えられたマスと一致していません。';

  @override
  String get tutorialPlusDifferentTitle => 'ルール — \'×\' の記号';

  @override
  String get tutorialPlusDifferentBody =>
      '2つのマスの間の \'×\' は、それらが異なる値でなければならないことを意味します。与えられたマスの反対を選びましょう！';

  @override
  String get tutorialPlusDifferentError =>
      '不正解 — \'×\' は異なる値を要求します。与えられたマスと同じにはできません。';

  @override
  String get tutorialPlusCombinedTitle => '複合制約';

  @override
  String get tutorialPlusCombinedBody =>
      '1つのマスは同時に複数の制約とつながることがあります。真ん中のマスは \'=\' と \'×\' の両方につながっています — 順番に適用しましょう。';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      '真ん中のマスは左のマスと \'=\' でつながっています — その値と一致する必要があります。';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      '右のマスは真ん中のマスと \'×\' でつながっています — それと異なる必要があります。';

  @override
  String get tutorialPlusPracticeTitle => '練習ラウンド';

  @override
  String get tutorialPlusPracticeBody =>
      '\'=\' と \'×\' の制約を古典的なルールと組み合わせて、空のマスを埋めましょう。';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'マスBはマスAと \'=\' でつながっています — Aの値を取る必要があります。';

  @override
  String get tutorialPlusFinishTitle => 'Binarix+の準備完了！';

  @override
  String get tutorialPlusFinishRule1 => '\'=\' でつながったマスは同じ値でなければなりません。';

  @override
  String get tutorialPlusFinishRule2 => '\'×\' でつながったマスは異なる値でなければなりません。';

  @override
  String get tutorialPlusFinishRule3 => '古典的なTakuzuのルールも引き続き適用されます。';

  @override
  String get navPlay => 'プレイ';

  @override
  String get navArchive => 'アーカイブ';

  @override
  String get todaysPuzzle => '今日のパズル';

  @override
  String get startPuzzle => 'スタート';

  @override
  String get solvedToday => '解決済み';

  @override
  String get modeLabel => 'モード';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total日 解決';
  }

  @override
  String get legendSolved => '解決';

  @override
  String get legendMissed => '未プレイ';

  @override
  String get legendToday => '今日';

  @override
  String get todayShort => '今日';

  @override
  String get archiveMissedBody => 'この日は見逃しました。アーカイブのパズルはいつでも解けます。';

  @override
  String get archiveSolvedBody => 'このパズルは解決済みです。いつでももう一度遊べます。';

  @override
  String get archiveTodayBody => '今日のパズルがあなたを待っています。';

  @override
  String get archiveFutureBody => 'このパズルはまだ公開されていません。';

  @override
  String get solveNow => '今すぐ解く';

  @override
  String get statsSolved => '解決';

  @override
  String get statsDayStreak => '日連続';

  @override
  String get statsErrorFree => 'ノーミス';

  @override
  String statsLongestStreak(int n) {
    return '最長連続記録は$n日です。';
  }

  @override
  String get statsKeepGoing => 'デイリーパズルを解いて記録を伸ばしましょう。';

  @override
  String get statsLast7Days => '直近7日間 · 解答時間';

  @override
  String minutesShort(int n) {
    return '$n分';
  }

  @override
  String get statsLevelCol => '難易度';

  @override
  String get statsSolvedCol => '解決数';

  @override
  String get statsBestCol => 'ベスト';

  @override
  String get statsAverageCol => '平均';

  @override
  String get sectionGame => 'ゲーム';

  @override
  String get sectionAppearance => '外観';

  @override
  String get sectionReminder => 'リマインダー';

  @override
  String get sectionMore => 'その他';

  @override
  String get digitSize => '数字のサイズ';

  @override
  String get digitNormal => '標準';

  @override
  String get digitLarge => '大';

  @override
  String get showTimerSubtitle => 'オフでも時間は記録されます';

  @override
  String get soundSubtitle => 'タップ音と完成音';

  @override
  String get hapticSubtitle => '操作ごとに軽く振動';

  @override
  String get colorBlindSubtitle => '形と太さで0と1を区別';

  @override
  String get dailyReminderTitle => '毎日のリマインダー';

  @override
  String dailyReminderSubtitle(String time) {
    return '毎日 $time · 新しいパズルの公開時';
  }

  @override
  String get profileSubtitle => 'アカウントと同期';

  @override
  String get howToPlaySubtitle => 'BinarixとBinarix+のルール';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total 入力済み';
  }

  @override
  String stepOf(int n, int total) {
    return 'ステップ $n/$total';
  }

  @override
  String get nextStep => '次へ';

  @override
  String get prevStep => '戻る';

  @override
  String get unfinishedGame => '途中のゲーム';
}
