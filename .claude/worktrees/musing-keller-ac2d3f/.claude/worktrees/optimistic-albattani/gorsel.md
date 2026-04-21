# Binarix Görsel Sistem Entegrasyonu — Komut Dizisi

## Kullanım Kılavuzu

Bu komutları Google Antigravity'deki Claude'a **sırasıyla** ver.  
Her adım tamamlandıktan sonra bir sonrakine geç.  
**Her komutun başında "Mevcut kodu silme, sadece ekle/güncelle" uyarısı var.**

---

## ADIM 1 — Renk Token Sistemi

Aşağıdaki komutu kopyala ve Claude'a ver:

```
Binarix projesinde lib/core/theme/ klasörü altında renk token sistemi oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosyalar ekle
- Hiçbir yerde hardcoded renk değeri (magic number) kullanma
- Her renk bu token dosyasından referans alınacak

DOSYA: lib/core/theme/color_tokens.dart

Üç katmanlı token mimarisi kur:

1. GLOBAL TOKENLAR (ham renk değerleri):
   - steelBlue: #6C9BC2 (Binarix primary)
   - steelBlueLight: #A8C8E0
   - steelBlueDark: #4A7BA0
   - white: #FFFFFF
   - softGray: #F2F3F5 (açık mod arka plan)
   - emptyCell: #E8EAED
   - amber: #F5A623 (hata göstergesi)
   - amberLight: #FFF3E0
   - success: #4CAF50
   - textPrimary: #2D3436
   - textSecondary: #636E72
   - textOnPrimary: #FFFFFF

2. SEMANTİK TOKENLAR (anlam bazlı):
   - primary → steelBlue
   - primaryLight → steelBlueLight
   - primaryDark → steelBlueDark
   - background → softGray
   - surface → white
   - error → amber
   - errorContainer → amberLight
   - onPrimary → textOnPrimary
   - onSurface → textPrimary
   - onSurfaceVariant → textSecondary
   - outline → #DFE6E9

3. BİLEŞEN TOKENLARI (bileşen bazlı):
   - cellFilled1 → primary (1 değeri için)
   - cellFilled0 → surface (0 değeri için)
   - cellEmpty → emptyCell
   - cellTextOn1 → onPrimary
   - cellTextOn0 → textPrimary
   - cellFixed → primaryLight (sabit/ipucu hücreleri - oyuncu değiştiremez)
   - cellPlayer → primary (oyuncunun girdiği hücreler)
   - cellError → amber
   - buttonActive → primary
   - buttonInactive → #D5DAE0
   - buttonTextActive → onPrimary
   - buttonTextInactive → textSecondary
   - gridBackground → background

Static const değerler olarak tanımla. Hem light hem dark tema için ayrı set oluştur.
Dark tema için:
   - background: #121212
   - surface: #1E1E1E
   - emptyCell: #2A2A2A
   - textPrimary: #E0E0E0
   - outline: #3A3A3A
   - Diğer renkler aynı kalabilir
```

---

## ADIM 2 — Tipografi Sistemi

```
Binarix projesinde lib/core/theme/text_styles.dart dosyası oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- Google Fonts paketini kullan (google_fonts)
- Maksimum 3 font ağırlığı: Regular (400), SemiBold (600), Bold (700)

DOSYA: lib/core/theme/text_styles.dart

Font ailesi: Nunito (yuvarlak, oyunsu ama okunabilir)
Hücre değerleri için: Roboto Mono (rakamlar hizalı durur)

Material Design 3 tipografi ölçeğini uygula:

- displayLarge: Nunito 57sp — splash ekran
- displayMedium: Nunito 45sp — tamamlama başlığı "Mükemmel!"
- headlineLarge: Nunito Bold 32sp — bölüm başlıkları, bulmaca numarası
- headlineMedium: Nunito Bold 28sp — ekran başlıkları "Binarix"
- headlineSmall: Nunito SemiBold 24sp — kart başlıkları
- titleLarge: Nunito SemiBold 22sp — AppBar başlıkları
- titleMedium: Nunito SemiBold 16sp — alt bölüm başlıkları
- bodyLarge: Nunito Regular 16sp — ana metin
- bodyMedium: Nunito Regular 14sp — açıklamalar
- labelLarge: Nunito Bold 14sp — buton metni
- labelSmall: Nunito SemiBold 11sp — chip, badge

Özel stiller:
- cellValue: Roboto Mono Bold — hücre boyutunun %60'ını kaplayacak
- timerDisplay: Roboto Mono SemiBold 24sp — süre göstergesi
- completionStat: Nunito Bold 20sp — istatistik rakamları

Static const olarak tanımla. ColorTokens'tan renk referansı al.
```

---

## ADIM 3 — Spacing Sistemi

```
Binarix projesinde lib/core/theme/spacing.dart dosyası oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- 8dp grid sistemi kullan (tüm değerler 8'in katları, 4dp istisna)

DOSYA: lib/core/theme/spacing.dart

Token tanımları:
- xs: 4dp — ikon-metin aralığı, iç padding küçük
- sm: 8dp — bileşen içi padding, bitişik elementler arası
- md: 16dp — kart padding, section içi gruplar arası
- lg: 24dp — bölümler arası, modal padding
- xl: 32dp — ekranın kenar boşlukları
- xxl: 48dp — büyük başlık altı boşlukları

Izgara hesaplama helper fonksiyonu ekle:
- gridPadding: 16dp (ızgara kenar boşluğu)
- cellGap: 2dp (hücreler arası boşluk)
- cellSize hesaplama: (screenWidth - 2*gridPadding - (columns-1)*cellGap) / columns

Border radius tokenları:
- radiusSm: 8dp — hücre köşeleri
- radiusMd: 12dp — buton köşeleri
- radiusLg: 16dp — kart köşeleri
- radiusXl: 20dp — modal köşeleri

Static const olarak tanımla.
```

---

## ADIM 4 — Ana Tema Birleştirme

```
Binarix projesinde lib/core/theme/app_theme.dart dosyası oluştur.
Bu dosya ColorTokens, TextStyles ve Spacing'i birleştirerek ThemeData üretecek.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- useMaterial3: true kullan
- ColorTokens, TextStyles, Spacing dosyalarını import et

DOSYA: lib/core/theme/app_theme.dart

İçerik:
- lightTheme() → ThemeData: ColorTokens.light + TextStyles + M3
- darkTheme() → ThemeData: ColorTokens.dark + TextStyles + M3

ThemeData yapılandırması:
- colorScheme: ColorScheme ile tüm semantic tokenları map et
- textTheme: TextStyles'dan M3 ölçeğini uygula
- scaffoldBackgroundColor: softGray (light) / #121212 (dark)
- appBarTheme: transparent, elevation 0
- navigationBarTheme: custom bottom bar stili
- elevatedButtonTheme: Steel Blue, border radius 12dp
- cardTheme: surface rengi, radius 16dp

Ayrıca bir barrel export dosyası oluştur:
DOSYA: lib/core/theme/theme.dart
→ export color_tokens.dart, text_styles.dart, spacing.dart, app_theme.dart
```

---

## ADIM 5 — PuzzleCell Widget

```
Binarix projesinde lib/core/widgets/molecules/puzzle_cell.dart oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- Tüm renkler ColorTokens'tan, boşluklar Spacing'den gelsin
- Hardcoded değer YASAK

DOSYA: lib/core/widgets/molecules/puzzle_cell.dart

PuzzleCell StatefulWidget parametreleri:
- value: int? (null=boş, 0, 1)
- isFixed: bool (sistem tarafından verilen sabit hücre mi?)
- isError: bool (kural ihlali var mı?)
- isSelected: bool (aktif seçili hücre mi?)
- onTap: VoidCallback?
- cellSize: double

Görsel durumlar:
1. BOŞ HÜCRE:
   - Renk: cellEmpty
   - Hafif inset shadow (içe batık his — "doldurmayı bekliyor" sinyali)
   - Değer gösterme

2. DEĞER 1 (oyuncu girdi):
   - Renk: cellPlayer (Steel Blue)
   - Metin: beyaz, Roboto Mono Bold
   - Hafif dış gölge
   - Keçe dokusu (soft fabric texture — CustomPainter ile)

3. DEĞER 0 (oyuncu girdi):
   - Renk: cellFilled0 (beyaz)
   - Metin: textPrimary, Roboto Mono Bold
   - Çok hafif dış gölge
   - Keçe dokusu

4. DEĞER 1 veya 0 (sabit/ipucu):
   - isFixed=true olduğunda renk daha açık (cellFixed)
   - Oyuncu hücresinden görsel olarak ayırt edilebilmeli
   - Font ağırlığı biraz daha ince (SemiBold vs Bold)

5. HATA DURUMU:
   - isError=true → kenarlık amber rengi, 2dp kalınlık
   - İç renk değişmez, sadece kenarlık amber
   - Aktif seçim kenarlığından farklı görünmeli

6. SEÇİLİ DURUMU:
   - isSelected=true → kenarlık primaryDark, 2dp kalınlık
   - Hafif scale animasyonu (1.0 → 0.95 → 1.0, 100ms)

Animasyonlar:
- Dokunuş: ScaleTransition 0.9 → 1.0, 100ms, Curves.easeOutBack
- Değer değişimi: küçük fade geçişi, 80ms
- Hata: hafif shake animasyonu (2px sağa-sola, 200ms)

Keçe dokusu:
- CustomPainter ile canvas üzerinde rastgele ince lifler çiz
- Lif sayısı yüksek (~8000-13000), opaklık düşük (0.03-0.14)
- Renk varyansı: base renkten ±11 RGB sapma
- İkincil kısa lifler (~5000) ek yoğunluk için
```

---

## ADIM 6 — PuzzleGrid Widget

```
Binarix projesinde lib/core/widgets/organisms/puzzle_grid.dart oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- Spacing.gridPadding ve Spacing.cellGap kullan
- Hücre boyutunu dinamik hesapla

DOSYA: lib/core/widgets/organisms/puzzle_grid.dart

PuzzleGrid StatelessWidget parametreleri:
- gridSize: int (4, 6, 8, 10, 12, 14)
- cells: List<List<CellData>> (her hücrenin value, isFixed, isError bilgisi)
- selectedCell: (row, col)? koordinat
- onCellTap: Function(int row, int col)
- errorCells: Set<(int, int)> — hata içeren hücre koordinatları

Özellikler:
- Responsive hücre boyutu hesaplama (Spacing formülü)
- LayoutBuilder ile ekran genişliğine göre otomatik ayarlama
- Minimum hücre boyutu kontrolleri:
  - 4x4: 72dp önerilen
  - 6x6-8x8: 56dp önerilen
  - 10x10: 40dp minimum
  - 12x12-14x14: 32dp minimum

- Hücre arası boşluk: Spacing.cellGap (2dp)
- Grid padding: Spacing.gridPadding (16dp)
- Izgara kenarlığı: outline rengi, 1dp — oyun alanı ile arayüz ayrımı

Satır/sütun tamamlama animasyonu:
- Bir satır veya sütun tamamen ve doğru dolduğunda
- Soldan sağa (satır) veya yukarıdan aşağı (sütun) renk sweep animasyonu
- AnimatedContainer, 250ms
- Hafif yeşile bürünme efekti (success rengi, düşük opaklık overlay)
```

---

## ADIM 7 — Butonlar (Keçe Dokulu)

```
Binarix projesinde lib/core/widgets/atoms/app_button.dart oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- ColorTokens ve Spacing kullan
- Keçe dokusu CustomPainter ile

DOSYA: lib/core/widgets/atoms/app_button.dart

AppButton StatefulWidget parametreleri:
- label: String
- onTap: VoidCallback
- isActive: bool (seçili mi?)
- size: ButtonSize enum (normal, large)
- color: Color? (override için, yoksa tema rengi)

Normal boyut: genişlik esnek, yükseklik 48dp, radius 14dp
Large boyut: tam genişlik, yükseklik 56dp, radius 14dp

Görsel:
- Aktif: Steel Blue keçe dokusu, beyaz metin, hafif gölge
- Pasif: #D5DAE0 keçe dokusu, koyu gri metin
- Basılı: scale 0.96, inset shadow efekti
- Gölge: aktif → 0 3px 10px primary44, pasif → 0 3px 8px rgba(0,0,0,0.1)

Keçe dokusu:
- PuzzleCell ile aynı FeltPainter sınıfını kullan
- Ortak CustomPainter'ı lib/core/painters/felt_painter.dart'a taşı
- Her iki widget da bu painter'ı referans alsın

Animasyon:
- Basma: 150ms scale geçişi
- Durum değişimi: 200ms renk geçişi
```

---

## ADIM 8 — Keçe Dokusu Ortak Painter

```
Binarix projesinde lib/core/painters/felt_painter.dart oluştur.

KURALLAR:
- Mevcut kodu silme, sadece yeni dosya ekle
- PuzzleCell ve AppButton bu painter'ı ortak kullanacak

DOSYA: lib/core/painters/felt_painter.dart

FeltPainter extends CustomPainter parametreleri:
- color: Color (base renk)
- intensity: double (0.0 - 1.0, varsayılan 0.7)
- seed: int (her widget instance için farklı rastgele desen)

Çizim mantığı:
1. Base rengi doldur
2. Ana lifler (~8000 * intensity):
   - Rastgele pozisyon, uzunluk 1-5px, rastgele açı
   - Base renkten ±11 RGB sapma
   - Opaklık: 0.05 - 0.14 arası rastgele
   - Kalınlık: 0.2 - 0.6px
3. Dolgu lifleri (~5000 * intensity):
   - Daha kısa (0.5-2px), daha ince (0.1-0.4px)
   - Opaklık: 0.03 - 0.10
4. Grain noise (~1500):
   - Beyaz veya siyah 1px noktalar
   - Çok düşük opaklık (0.025-0.035)

shouldRepaint: false (statik doku, her frame'de yeniden çizme)

Performans notu:
- RepaintBoundary ile sarmalama öner
- Büyük ızgaralarda (12x12+) intensity'yi otomatik düşür
```

---

## ADIM 9 — Dosya Yapısı Doğrulama

```
Binarix projesindeki dosya yapısının aşağıdaki gibi olduğunu doğrula.
Eksik dosya varsa oluştur, fazla dosya varsa dokunma.

lib/
├── core/
│   ├── theme/
│   │   ├── theme.dart (barrel export)
│   │   ├── color_tokens.dart
│   │   ├── text_styles.dart
│   │   ├── spacing.dart
│   │   └── app_theme.dart
│   ├── painters/
│   │   └── felt_painter.dart
│   └── widgets/
│       ├── atoms/
│       │   └── app_button.dart
│       ├── molecules/
│       │   └── puzzle_cell.dart
│       └── organisms/
│           └── puzzle_grid.dart

Her dosyanın doğru import'lara sahip olduğunu kontrol et.
Barrel export dosyası (theme.dart) tüm theme dosyalarını export etsin.

Tüm dosyalarda:
- Hardcoded renk değeri olmamalı → ColorTokens kullan
- Hardcoded spacing değeri olmamalı → Spacing kullan
- Hardcoded font boyutu olmamalı → TextStyles kullan

Son olarak, main.dart'ta MaterialApp'i güncelle:
- theme: AppTheme.lightTheme()
- darkTheme: AppTheme.darkTheme()
- themeMode: ThemeMode.system
```

---

## NOTLAR

- Her adımdan sonra `flutter analyze` çalıştır, hata varsa düzelt
- Adım 5 ve 6 en karmaşık adımlar — hata çıkarsa parçala
- Riverpod KULLANMA, setState ile başla
- Paket versiyonlarına ^ ekleme, sabit versiyon kullan
- Mevcut kodda versiyon/paket değişikliği yapma
