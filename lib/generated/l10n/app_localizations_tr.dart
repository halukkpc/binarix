// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Binarix';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navTutorial => 'Eğitmen';

  @override
  String get tutorialChooseKind => 'Hangi eğitimi görmek istersin?';

  @override
  String get play => 'Oyna';

  @override
  String get settings => 'Ayarlar';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get statisticsTab => 'İstatistikler';

  @override
  String get sound => 'Ses';

  @override
  String get soundDescription => 'Oyun seslerini aç / kapat';

  @override
  String get haptic => 'Dokunsal geri bildirim';

  @override
  String get hapticDescription => 'Titreşim efektlerini aç / kapat';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Dil';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'İngilizce';

  @override
  String get german => 'Almanca';

  @override
  String get spanish => 'İspanyolca';

  @override
  String get japanese => 'Japonca';

  @override
  String get portuguese => 'Portekizce';

  @override
  String get french => 'Fransızca';

  @override
  String get russian => 'Rusça';

  @override
  String get difficulty => 'Zorluk';

  @override
  String get gridSize => 'Izgara Boyutu';

  @override
  String get easy => 'Kolay';

  @override
  String get medium => 'Orta';

  @override
  String get hard => 'Zor';

  @override
  String get expert => 'Uzman';

  @override
  String get completed => 'Tamamlandı';

  @override
  String get score => 'Skor';

  @override
  String get points => 'puan';

  @override
  String get bestScore => 'En İyi Skor';

  @override
  String get time => 'Süre';

  @override
  String get averageTime => 'Ortalama Süre';

  @override
  String get moves => 'Hamle';

  @override
  String get undo => 'Geri Al';

  @override
  String get hint => 'İpucu';

  @override
  String get reset => 'Sıfırla';

  @override
  String get congratulations => 'Tebrikler!';

  @override
  String get puzzleSolved => 'Bulmaca çözüldü!';

  @override
  String get newRecord => 'Yeni Rekor!';

  @override
  String get backToMenu => 'Menüye Dön';

  @override
  String get playAgain => 'Yeni Oyun';

  @override
  String get colorBlindMode => 'Renk Körü Modu';

  @override
  String get colorBlindModeDescription => 'Mavi/turuncu kontrast paleti kullan';

  @override
  String get dailyStreak => 'Oynama Serisi';

  @override
  String get profile => 'Profil';

  @override
  String get profileGuest => 'Misafir';

  @override
  String get profileSignIn => 'Google ile Giriş Yap';

  @override
  String get profileSignOut => 'Çıkış Yap';

  @override
  String get profileSyncNow => 'Buluta Senkronize Et';

  @override
  String get profileSyncSuccess => 'Senkronizasyon tamamlandı';

  @override
  String get profileSyncFailed => 'Senkronizasyon başarısız';

  @override
  String get infoPanelTitle => 'Bulmaca Bilgisi';

  @override
  String get infoPanelSize => 'Boyut';

  @override
  String get infoPanelDifficulty => 'Zorluk';

  @override
  String get infoPanelMode => 'Mod';

  @override
  String get infoPanelModeStandard => 'Standart';

  @override
  String infoPanelProgress(int percent) {
    return '$percent% Tamamlandı';
  }

  @override
  String infoPanelMoves(int count) {
    return '$count Hamle';
  }

  @override
  String get infoPanelRulesTitle => 'Kurallar';

  @override
  String get infoPanelRule1 => 'Yan yana 3 veya daha fazla aynı sembol olamaz.';

  @override
  String get infoPanelRule2 =>
      'Her satır ve sütun eşit sayıda 0 ve 1 içermeli.';

  @override
  String get infoPanelRule3 =>
      'İki satır ya da iki sütun birbirinin aynısı olamaz.';

  @override
  String get infoPanelRule4Plus =>
      '\'=\' işareti komşu iki hücrenin aynı, \'×\' işareti farklı değerde olması gerektiğini gösterir.';

  @override
  String get infoPanelGuideTitle => 'Rehber';

  @override
  String get infoPanelGuideDefault =>
      '0 ve 1 sembollerini kullanarak tahtayı kurallara göre doldur.';

  @override
  String get infoPanelGuideSunMoon =>
      'Parlayan Güneş (1), bulutlu olan Ay\'dır (0).';

  @override
  String get infoPanelGuideBlackWhite =>
      'Dolu daire (1), boş halka (0) demektir.';

  @override
  String get infoPanelGuideOX =>
      '\'O\' değeri 1\'i, \'X\' değeri 0\'ı temsil eder.';

  @override
  String get infoPanelHintConsecutive =>
      'Kritik Gözlem: 3 aynı sembol yan yana gelemez, kuralı hatırla!';

  @override
  String get infoPanelHintEquality =>
      'Eşitlik Kontrolü: Satırlardaki sembol sayıları eşit olmalı.';

  @override
  String get infoPanelHintBinaryPlus =>
      'Gözün \'=\' işaretinde olsun, o hücreler birbirinin aynasıdır.';

  @override
  String get infoPanelOk => 'Tamam';

  @override
  String get win_title_lightning => 'Işık Hızında Deha! ⚡';

  @override
  String get win_title_perfect => 'Kusursuz Mantık! 🧠';

  @override
  String get win_title_stubborn => 'İnatçı Galiyet! 💪';

  @override
  String get win_title_symbol_master => 'Sembollerin Efendisi! 👑';

  @override
  String get win_title_night_owl => 'Gece Mesaisi Zaferi! 🦉';

  @override
  String get win_title_default => 'Harika İş Çıkardın! ✨';

  @override
  String get shareButton => 'Paylaş';

  @override
  String shareMessageWithImage(
    String title,
    String gridSize,
    String mode,
    String time,
  ) {
    return '$title! 🏆 Binarix\'te $gridSize $mode bulmacasını $time sürede çözdüm. İşte kanıtım! #Binarix';
  }

  @override
  String get shareSuccess => 'Başarıyla paylaşıldı!';

  @override
  String get cancel => 'İptal';

  @override
  String get infoPanelPuzzleId => 'Bulmaca ID';

  @override
  String get puzzleIdCopied => 'Bulmaca ID kopyalandı!';

  @override
  String get enterPuzzleId => 'ID Gir';

  @override
  String get enterPuzzleIdHint => 'örn. BX-6-M-C-1A3Z';

  @override
  String get goToPuzzle => 'Git';

  @override
  String get puzzleIdInvalid => 'Geçersiz ID. Örnek: BX-6-H-C-2CRPQ7KS';

  @override
  String get showErrors => 'Hataları Göster';

  @override
  String get showTimer => 'Zamanı Göster';

  @override
  String get resetConfirmMessage => 'Tahtayı sıfırlamak istediğine emin misin?';

  @override
  String get settingsSectionGeneral => 'GENEL & OYUN';

  @override
  String get settingsSectionTheme => 'TEMA';

  @override
  String get settingsSectionNotifications => 'BİLDİRİMLER';

  @override
  String get settingsSectionPreferences => 'TERCİHLER & YARDIM';

  @override
  String get settingsSectionAbout => 'HAKKINDA';

  @override
  String get dailyReminderToggleLabel => 'Günlük Bulmaca Hatırlatması';

  @override
  String get dailyReminderPermissionDenied =>
      'Bildirim izni verilmedi. Sistem ayarlarından etkinleştirebilirsin.';

  @override
  String get dailyReminderTimeLabel => 'Hatırlatma Saati';

  @override
  String get dailyReminderTimePickerTitle =>
      'Saat kaçta hatırlatmayı istersiniz?';

  @override
  String get dailyReminderBatteryWarning =>
      'Bildirimlerin zamanında gelmesi için pil optimizasyonunu kapatmanız önerilir.';

  @override
  String get dailyReminderBatteryButton => 'Pil Ayarlarını Aç';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get settingsShareApp => 'Arkadaşlarınla Paylaş';

  @override
  String get settingsRateApp => 'Uygulamayı Değerlendir';

  @override
  String get settingsPrivacyPolicy => 'Gizlilik Politikası';

  @override
  String get settingsVersion => 'Sürüm';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsGameplay => 'Oynanış';

  @override
  String get settingsApp => 'Uygulama';

  @override
  String get about => 'Hakkında';

  @override
  String get violationConsecutive =>
      'İhlal: Üç ardışık aynı değer kullanılamaz!';

  @override
  String get violationImbalance =>
      'İhlal: Satır/sütunda eşit sayıda 0 ve 1 bulunmalı!';

  @override
  String get violationDuplicate =>
      'İhlal: Aynı satır veya sütun tekrar edemez!';

  @override
  String get lineTypeRow => 'Satır';

  @override
  String get lineTypeCol => 'Sütun';

  @override
  String violationConsecutiveAt(String lineType, int index, int value) {
    return '$lineType $index: yan yana 3 tane $value olamaz.';
  }

  @override
  String violationImbalanceAt(String lineType, int index) {
    return '$lineType $index: 0 ve 1 sayısı eşit değil.';
  }

  @override
  String violationDuplicateAt(String lineType, int index, int otherIndex) {
    return '$lineType $index, $lineType $otherIndex ile birebir aynı.';
  }

  @override
  String violationMoreCount(int count) {
    return '(+$count ihlal daha)';
  }

  @override
  String get showErrorsNoneFound => 'Kural ihlali bulunamadı.';

  @override
  String errorsFoundCount(int count) {
    return '$count hata bulundu';
  }

  @override
  String timerSemanticLabel(String minutes, String seconds) {
    return 'Süre: $minutes dakika $seconds saniye';
  }

  @override
  String streakDays(int streak) {
    return '$streak günlük seri';
  }

  @override
  String get continueGame => 'Devam Et';

  @override
  String get newGame => 'Yeni Oyun';

  @override
  String get discardSavedGameTitle => 'UYARI!';

  @override
  String get discardSavedGameMessage =>
      'Devam eden bir bulmacanız var. Yeni bir oyun başlatırsanız mevcut ilerlemeniz kaybolacak.';

  @override
  String get constrainedBinaryPuzzle => 'Kısıtlı Binary Puzzle';

  @override
  String get notPlayed => 'Oynamadı';

  @override
  String get consistency => 'Devamlılık';

  @override
  String get puzzlesUnit => 'bulmaca';

  @override
  String get shareError => 'Hata: Paylaşım yapılamadı.';

  @override
  String get strategyHint => 'Strateji önerisi...';

  @override
  String get infoTooltip => 'Bilgi';

  @override
  String get zenModeTooltip => 'Zen modu';

  @override
  String get cellEmpty => 'Boş hücre';

  @override
  String cellFixedLabel(String v) {
    return 'Sabit hücre: $v';
  }

  @override
  String cellValueLabel(String v) {
    return 'Hücre: $v';
  }

  @override
  String get rewardedAdFailed => 'Reklam yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get removeAdsTitle => 'Reklamları Kaldır';

  @override
  String get removeAdsPurchased => 'Reklamlar Kaldırıldı ✓';

  @override
  String get removeAdsHintNote =>
      'İpuçların da sınırsız ve ücretsiz ✓ — ipucu için artık reklam izlemene gerek yok.';

  @override
  String get removeAdsPrice => '\$1.99';

  @override
  String get removeAdsRestore => 'Satın Almayı Geri Yükle';

  @override
  String get removeAdsFailedTitle => 'Satın alma başarısız';

  @override
  String get removeAdsFailedBody =>
      'Lütfen internet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get removeAdsConfirmTitle => 'Reklamları Kaldır';

  @override
  String get removeAdsConfirmBody =>
      'Bu satın alma uygulamadaki tüm reklamları kaldırır. Ayrıca ipuçların sınırsız ve ücretsiz olur. Devam etmek istiyor musun?';

  @override
  String get removeAdsConfirmCta => 'Satın Al';

  @override
  String get settingsSectionPremium => 'PREMİUM';

  @override
  String get rewardedAdDialogTitle => 'İpucu Al';

  @override
  String get rewardedAdDialogBody =>
      'Kısa bir reklam izleyerek bu hücrenin değerini öğrenebilirsin.';

  @override
  String get rewardedAdDialogWatch => 'İzle ve Al';

  @override
  String get rewardedAdLoading => 'Reklam yükleniyor...';

  @override
  String get rewardedAdDialogCancel => 'Vazgeç';

  @override
  String get allRightsReserved => 'Tüm hakları saklıdır.';

  @override
  String get dailyPuzzle => 'Günlük Bulmaca';

  @override
  String get dailyPuzzlesTitle => 'Günlük Bulmacalar';

  @override
  String dailyPuzzleMonthProgress(int completed, int total) {
    return '$completed/$total tamamlandı';
  }

  @override
  String get dailyPuzzleMedalsSection => 'Madalyalar';

  @override
  String get dailyPuzzleFutureLocked => 'Bu bulmaca henüz hazır değil';

  @override
  String get dailyPuzzleDayUnit => 'günlük seri';

  @override
  String get dailyPuzzleOpenWithId => 'ID ile Aç';

  @override
  String get dailyReminderDialogTitle => 'Hatırlatalım mı?';

  @override
  String get dailyReminderDialogMessage =>
      'Yarınki bulmacayı hatırlatmamı ister misin?';

  @override
  String get dailyReminderYes => 'Evet';

  @override
  String get dailyReminderNotNow => 'Şimdi değil';

  @override
  String get dailyReminderNotificationTitle => 'Binarix';

  @override
  String get dailyReminderNotificationBody =>
      'Bugünkü bulmacayı çözdün mü? 🔥 Serini kaybetme!';

  @override
  String dailyReminderNotificationBodyStreak(int days) {
    return '$days günlük serin var — bugün oynamazsan kaybedersin! 🔥';
  }

  @override
  String get dailyReminderNotificationBodyBroken =>
      'Serin bozuldu ama merak etme! Hemen oyna, yeni bir seriye bugün başla. 🔥';

  @override
  String get streakMilestoneTitle => 'Tebrikler! 🎉';

  @override
  String streakMilestone7Body(int days) {
    return '$days gün üst üste günlük bulmacayı çözdün! Ödül: +3 ipucu kazandın.';
  }

  @override
  String streakMilestone30Body(int days) {
    return '$days gün üst üste! İşte gerçek bir azim.';
  }

  @override
  String get streakMilestoneButton => 'Harika!';

  @override
  String socialComparisonFasterThan(int percent) {
    return 'Bugün oyuncuların %$percent\'inden hızlıydın!';
  }

  @override
  String get weeklyGoal => 'Haftalık Hedef';

  @override
  String weeklyGoalProgress(int count, int goal) {
    return '$count / $goal bulmaca';
  }

  @override
  String get weeklyGoalDone => 'Tamamlandı!';

  @override
  String get breakdownSection => 'Boyut & Zorluk Dağılımı';

  @override
  String get easyAbbr => 'Kolay';

  @override
  String get mediumAbbr => 'Orta';

  @override
  String get hardAbbr => 'Zor';

  @override
  String get expertAbbr => 'Uzman';

  @override
  String get menuSetupTitle => 'Bulmaca Ayarları';

  @override
  String get binarixPlusInfoTitle => 'Binarix+ Nedir?';

  @override
  String get binarixPlusInfoBody =>
      'Binarix+ modunda bazı bitişik hücre çiftleri arasında \'=\' veya \'×\' işaretleri görünür. \'=\' işaretli çiftler aynı değeri, \'×\' işaretli çiftler farklı değerleri içermelidir. Bu ekstra kurallar bulmacaya yeni bir boyut katar.';

  @override
  String get gotIt => 'Anladım';

  @override
  String get howToPlay => 'Nasıl Oynanır?';

  @override
  String get settingsBackgroundTheme => 'Arka Plan Teması';

  @override
  String get bgPaletteVanillaCloud => 'Vanilya Bulutu';

  @override
  String get bgPaletteMintCream => 'Nane Kremi';

  @override
  String get bgPaletteBlushPink => 'Pudra Pembe';

  @override
  String get bgPaletteLavenderMist => 'Lavanta Pus';

  @override
  String get bgPaletteSkyBlue => 'Gök Mavisi';

  @override
  String get bgPalettePeachSorbet => 'Şeftali Sorbe';

  @override
  String get bgPaletteSageWhisper => 'Adaçayı Fısıltısı';

  @override
  String get bgPaletteSandDune => 'Kum Tepesi';

  @override
  String get tutorialWelcomeTitle => 'Binarix\'e Hoş Geldin';

  @override
  String get tutorialWelcomeBody =>
      'Eğer bu oyunda yeniysen mutlaka eğitici ekranı oyna. Zaten biliyorsan bu ekranı geçebilirsin.';

  @override
  String get tutorialPlayButton => 'Eğiticiyi Oyna';

  @override
  String get tutorialSkipButton => 'Zaten Biliyorum';

  @override
  String get tutorialCellTapTitle => 'Hücreye tıkla';

  @override
  String get tutorialCellTapBody =>
      'Her hücre tıklandıkça 0 → 1 → boş sırasıyla döner.';

  @override
  String get tutorialRule1Title => 'Kural 1 — Eşit sayıda 0 ve 1';

  @override
  String get tutorialRule1Body =>
      'Her satır ve sütunda eşit sayıda 0 ve 1 olmalı. Bu 4\'lük satırda 2 adet 0, 2 adet 1 gerekiyor.';

  @override
  String tutorialRule1ErrorCount(int zeros, int ones) {
    return 'Şu an $zeros×0 ve $ones×1 var — her değerden tam 2 tane olmalı.';
  }

  @override
  String get tutorialRule1ErrorConsecutive =>
      'Ardışık 3 aynı rakam var — bu kurallara aykırı. Farklı bir kombinasyon dene.';

  @override
  String get tutorialRule2Title => 'Kural 2 — Ardışık 3 aynı rakam yasak';

  @override
  String get tutorialRule2Body =>
      'Yan yana ya da alt alta 3 aynı rakam olamaz. İki tane 1 var — devamına ne koymalısın?';

  @override
  String get tutorialRule2ErrorOnes =>
      '1, 1, 1 oldu — yan yana 3 aynı rakam yasak. 0 koymalısın.';

  @override
  String get tutorialRule3Title =>
      'Kural 3 — Satırlar birbirinin aynısı olamaz';

  @override
  String get tutorialRule3Body =>
      'İki satır (ya da sütun) aynı olamaz. İkinci satırı birinciden farklı olacak şekilde tamamla.';

  @override
  String tutorialRule3ErrorCount(int zeros, int ones) {
    return 'İkinci satırda $zeros×0 ve $ones×1 var — her değerden 2 tane olmalı.';
  }

  @override
  String get tutorialRule3ErrorConsecutive =>
      'İkinci satırda ardışık 3 aynı rakam var — bu yasak.';

  @override
  String get tutorialRule3ErrorDuplicate =>
      'İki satır birbirinin aynısı — her satır farklı olmalı.';

  @override
  String get tutorialFinishTitle => 'Artık hazırsın!';

  @override
  String get tutorialFinishRule1 =>
      'Her satır ve sütunda eşit sayıda 0 ve 1 olmalı.';

  @override
  String get tutorialFinishRule2 =>
      'Yan yana ya da alt alta 3 aynı rakam olamaz.';

  @override
  String get tutorialFinishRule3 =>
      'Hiçbir iki satır veya sütun birbirinin aynısı olamaz.';

  @override
  String get tutorialStartPlayingButton => 'Oynamaya Başla';

  @override
  String get tutorialContinueButton => 'Devam';

  @override
  String get tutorialPlusEqualTitle => 'Kural — \'=\' İşareti';

  @override
  String get tutorialPlusEqualBody =>
      'İki hücre arasındaki \'=\' işareti, ikisinin aynı değere sahip olması gerektiğini gösterir. Verili hücreye bak ve eşleştir!';

  @override
  String get tutorialPlusEqualError =>
      'Yanlış — \'=\' işareti aynı değeri gerektirir. Verili hücreyle eşleşmiyor.';

  @override
  String get tutorialPlusDifferentTitle => 'Kural — \'×\' İşareti';

  @override
  String get tutorialPlusDifferentBody =>
      'İki hücre arasındaki \'×\' işareti, ikisinin farklı değerlere sahip olması gerektiğini gösterir. Verili hücrenin tersini seç!';

  @override
  String get tutorialPlusDifferentError =>
      'Yanlış — \'×\' işareti farklı değer gerektirir. Verili hücreyle aynı olamaz.';

  @override
  String get tutorialPlusCombinedTitle => 'Kombine Kısıtlar';

  @override
  String get tutorialPlusCombinedBody =>
      'Bir hücre aynı anda birden fazla kısıta bağlı olabilir. Ortadaki hücre hem \'=\' hem \'×\' işaretine bağlı — her birini sırayla uygula.';

  @override
  String get tutorialPlusCombinedErrorEqual =>
      'Ortadaki hücre soldakiyle \'=\' bağlı — aynı değeri almalı.';

  @override
  String get tutorialPlusCombinedErrorDifferent =>
      'Sağdaki hücre ortadakiyle \'×\' bağlı — farklı değer almalı.';

  @override
  String get tutorialPlusPracticeTitle => 'Uygulama Turu';

  @override
  String get tutorialPlusPracticeBody =>
      '= ve × kısıtlarını klasik kurallarla birlikte kullanarak boş hücreleri doldur.';

  @override
  String get tutorialPlusPracticeErrorEqual =>
      'B hücresi A ile \'=\' bağlı — A\'nın değerini almalı.';

  @override
  String get tutorialPlusFinishTitle => 'Binarix+\'a Hazırsın!';

  @override
  String get tutorialPlusFinishRule1 =>
      '\'=\' işaretli hücreler aynı değeri almalı.';

  @override
  String get tutorialPlusFinishRule2 =>
      '\'×\' işaretli hücreler farklı değer almalı.';

  @override
  String get tutorialPlusFinishRule3 => 'Klasik Takuzu kuralları hâlâ geçerli.';

  @override
  String get navPlay => 'Oyna';

  @override
  String get navArchive => 'Arşiv';

  @override
  String get todaysPuzzle => 'Günün bulmacası';

  @override
  String get startPuzzle => 'Başla';

  @override
  String get solvedToday => 'Çözüldü';

  @override
  String get modeLabel => 'Mod';

  @override
  String archiveSolvedCount(int solved, int total) {
    return '$solved/$total gün çözüldü';
  }

  @override
  String get legendSolved => 'Çözüldü';

  @override
  String get legendMissed => 'Kaçırıldı';

  @override
  String get legendToday => 'Bugün';

  @override
  String get todayShort => 'bugün';

  @override
  String get archiveMissedBody =>
      'Bu günü kaçırdın, sorun değil. Arşivdeki bulmacaları istediğin zaman çözebilirsin.';

  @override
  String get archiveSolvedBody =>
      'Bunu çözdün. İstersen yeniden oynayabilirsin.';

  @override
  String get archiveTodayBody => 'Bugünün bulmacası seni bekliyor.';

  @override
  String get archiveFutureBody => 'Bu bulmaca henüz çıkmadı.';

  @override
  String get solveNow => 'Şimdi çöz';

  @override
  String get statsSolved => 'çözülen';

  @override
  String get statsDayStreak => 'günlük seri';

  @override
  String get statsErrorFree => 'hatasız';

  @override
  String statsLongestStreak(int n) {
    return 'En uzun serin $n gün.';
  }

  @override
  String get statsKeepGoing => 'Seriyi sürdürmek için günün bulmacasını çöz.';

  @override
  String get statsLast7Days => 'Son 7 gün · çözüm süresi';

  @override
  String minutesShort(int n) {
    return '$n dk';
  }

  @override
  String get statsLevelCol => 'Seviye';

  @override
  String get statsSolvedCol => 'Çözülen';

  @override
  String get statsBestCol => 'En iyi';

  @override
  String get statsAverageCol => 'Ortalama';

  @override
  String get sectionGame => 'Oyun';

  @override
  String get sectionAppearance => 'Görünüm';

  @override
  String get sectionReminder => 'Hatırlatma';

  @override
  String get sectionMore => 'Diğer';

  @override
  String get digitSize => 'Rakam boyutu';

  @override
  String get digitNormal => 'Normal';

  @override
  String get digitLarge => 'Büyük';

  @override
  String get showTimerSubtitle => 'Kapalıyken süre yine kaydedilir';

  @override
  String get soundSubtitle => 'Dokunma ve tamamlama sesleri';

  @override
  String get hapticSubtitle => 'Her hamlede hafif titreşim';

  @override
  String get colorBlindSubtitle => '0 ve 1 şekil ve kalınlıkla ayrılır';

  @override
  String get dailyReminderTitle => 'Günlük hatırlatma';

  @override
  String dailyReminderSubtitle(String time) {
    return 'Her gün $time · yeni bulmaca çıkınca';
  }

  @override
  String get profileSubtitle => 'Hesap ve senkronizasyon';

  @override
  String get howToPlaySubtitle => 'Binarix ve Binarix+ kuralları';

  @override
  String filledCount(int filled, int total) {
    return '$filled/$total dolu';
  }

  @override
  String stepOf(int n, int total) {
    return 'Adım $n/$total';
  }

  @override
  String get nextStep => 'İleri';

  @override
  String get prevStep => 'Geri';

  @override
  String get unfinishedGame => 'Yarım oyun';
}
