# BINARIX — AI Kod Asistanı Referans Belgesi

> **Bu dosya, Binarix projesinin her kod yazım oturumunda AI asistanın bağlamını koruması için tasarlanmıştır.**
> Tasarım kararlarını, teknik mimariyi, oyun motorunu, UI sistemini ve kritik kuralları tek noktada toplar.
> **Kök dizine yerleştir. Her oturumda ilk okunacak dosyadır.**
>
> Versiyon: 2.0 • Mart 2026 • Logiko © 2026

---

## İÇİNDEKİLER

0. [Geliştirme Ortamı Sürümleri](#0-geliştirme-ortamı-sürümleri) 
1. [Proje Kimliği](#1-proje-kimliği)
2. [Takuzu Oyun Kuralları](#2-takuzu-oyun-kuralları)
3. [Teknik Mimari: Oyun Motoru](#3-teknik-mimari-oyun-motoru)
4. [Clean Architecture Katmanları](#4-clean-architecture-katmanları)
5. [Proje Yapısı ve Klasör Organizasyonu](#5-proje-yapısı-ve-klasör-organizasyonu)
6. [BLoC State Management](#6-bloc-state-management)
7. [Dart/Flutter Kodlama Standartları](#7-dartflutter-kodlama-standartları)
8. [Game Logic Modülü](#8-game-logic-modülü)
9. [UI/Presentation Katmanı](#9-uipresentation-katmanı)
10. [UI Tasarım Sistemi](#10-ui-tasarım-sistemi)
11. [Animasyon ve Ses Sistemi](#11-animasyon-ve-ses-sistemi)
12. [Game Design Temelleri](#12-game-design-temelleri)
13. [Etkileşim Modeli](#13-etkileşim-modeli)
14. [İpucu Sistemi](#14-ipucu-sistemi)
15. [Kural İhlali Yönetimi](#15-kural-ihlali-yönetimi)
16. [Erişilebilirlik (a11y)](#16-erişilebilirlik-a11y)
17. [Veri Katmanı (Data Layer)](#17-veri-katmanı-data-layer)
18. [Hata Yönetimi](#18-hata-yönetimi)
19. [Test Stratejisi](#19-test-stratejisi)
20. [Performans Standartları](#20-performans-standartları)
21. [Paket ve Araç Referansı](#21-paket-ve-araç-referansı)
22. [Kritik Yasaklar](#22-kritik-yasaklar)
23. [Kontrol Listeleri (Checklists)](#23-kontrol-listeleri-checklists)
24. [Reklam Entegrasyonu](#24-reklam-entegrasyonu)
25. [Seed Sistemi ve Kampanya (Campaign) Modu](#25-seed-sistemi-ve-kampanya-campaign-modu)

---
## 0. Geliştirme Ortamı Sürümleri

| Bileşen | Değer |
|---|---|
| **Flutter** | 3.41.5 (stable) |
| **Dart** | 3.11.3 |
| **DevTools** | 2.54.2 |
| **Java (JDK)** | 21.0.9 (Android Studio JBR) |
| **Java Uyumluluğu** | VERSION_17 |
| **Kotlin** | 1.9.24 |
| **Gradle** | 8.10.2 |
| **AGP** | 8.7.3 |
| **NDK** | 28.2.13676358 |
| **compileSdkVersion** | 35 |
| **minSdkVersion** | 24 |
| **targetSdkVersion** | 35 |
| **Android SDK** | 36.1.0 |
| **Build Tools** | 36.1.0 |
| **Emülatör** | 36.4.10.0 |
| **İşletim Sistemi** | Windows 11 25H2 |

---

## 1. Proje Kimliği

**Binarix**, Flutter/Dart ile geliştirilen, Android öncelikli bir **Takuzu (Binary Puzzle)** mobil oyunudur. Şirket adı **Logiko**'dur.

**Tasarım felsefesi:** Minimalist, tatmin edici, akıcı.

**Hedef oyuncu:** Bulmaca seven yetişkin. Günde 5–15 dakika, sessiz bir ortamda, derin düşünce gerektiren ama stres yaratmayan bir deneyim arayan kullanıcı.

**Hedef oyuncu tipleri:** Ağırlıklı olarak **Achiever** (başarı odaklı) ve **Explorer** (keşif odaklı) tiplerini hedefler.

- **Achiever için:** Tamamlanan bulmaca sayısı, kategori rozetleri, "ipuçsuz çözüm" ödülü
- **Explorer için:** Aynı bulmacayı farklı sırayla çözme özgürlüğü, çözüm yolu analizi

**Geliştirme ortamı:** Java 21 yüklü, Flutter/Dart ekosistemi.

---

## 2. Takuzu Oyun Kuralları

> **Bu kurallar asla değişmez. Motor, UI ve tüm testler bu kurallara dayanır.**

Her bulmaca N×N boyutunda bir ızgaradan oluşur (N çift sayı: 4, 6, 8, 10, 12, 14).

| Kural No | Kural | Açıklama |
|----------|-------|----------|
| K1 | **Yan Yana Yasağı** | Aynı satır veya sütunda yan yana 3 veya daha fazla aynı değer (000 veya 111) olamaz |
| K2 | **Denge** | Her satır ve her sütun eşit sayıda 0 ve 1 içermelidir. N=6 ise her satırda tam 3×0, 3×1 |
| K3 | **Benzersizlik** | Tamamen dolu iki satır birbirinin aynısı olamaz. Aynı kural sütunlar için de geçerlidir |

**Çözüm garantisi:** Her üretilen bulmacada **yalnızca bir doğru çözüm** bulunmalıdır. Bu kural ihlal edilirse oyuncu haksız yere cezalandırılır — en ciddi UX hatasıdır.

---

## 3. Teknik Mimari: Oyun Motoru

### 3.1 Neden Bitmasking?

Takuzu NP-tamamlanmış bir bulmaca türüdür. N×N grid için brüte-force O(2^(N²)) karmaşıklığı yaratır. 12×12 grid için bu 2^144 ≈ 10^43 ihtimal demektir. Bitmasking + Constraint Propagation + Backtracking hibrit motoru bunu **ortalama 50–150 ms**'ye indirir.

### 3.2 Veri Temsili: Bitmasking

Her satır iki `int` ile temsil edilir:
- `_rows[i]` → satır-i'deki **1 değerlerinin** bit konumları
- `_filled[i]` → satır-i'deki **dolu hücrelerin** bit konumları

```dart
// 14x14 grid için bir satırın bitmasking ile temsili:
int row = 0b00000000000000;   // 14-bit, tüm 0
int filled = 0b00000000000000; // hiçbir hücre dolu değil

// 3. hücreye '1' yaz:
row |= (1 << 3);
filled |= (1 << 3);

// 5. hücreye '0' yaz (row'da bit-5 = 0 zaten):
filled |= (1 << 5);

// Yan yana 3 aynı bit kontrolü — döngü yok, O(1):
bool hasTriple = (row & (row >> 1) & (row >> 2)) != 0
    || (~row & (~row >> 1) & (~row >> 2) & mask) != 0;
```

**Avantajlar:**
- **Bellek:** 196 hücre yerine 28 tam sayı tüm grid durumunu tutar
- **Hız:** Her kural kontrolü O(1) — döngü yok
- **Satır eşitliği:** `rows[i] == rows[j] && masks[i] == masks[j]` — karakter karakter karşılaştırma gerekmez

### 3.3 Sınıf Hiyerarşisi

```
TakuzuDifficulty (Enum)
        │
        ▼
TakuzuBoard ◄──── TakuzuSolver ◄──── TakuzuGenerator
  (Veri)           (Algoritma)          (Üretim)
```

**Bağımlılık yönü:** Generator → Solver → Board. `TakuzuBoard` hiçbir şeye bağımlı değildir — saf veri yapısı.

### 3.4 TakuzuDifficulty Enum

| Seviye | Ekran Etiketi | Doluluk | maxLookAhead | Benzersizlik | Hipotez |
|--------|--------------|---------|--------------|-------------|---------|
| `easy` | Başlangıç | %65 | 0 | Hayır | Hayır |
| `medium` | Orta | %50 | 2 | Hayır | Hayır |
| `hard` | Zor | %35 | 4 | Evet | Evet |
| `expert` | Uzman | ~%23 | 8 | Evet | Evet |

```dart
enum TakuzuDifficulty {
  easy(label: 'Başlangıç', fillRatio: 0.65, maxLookAhead: 0,
       requiresUniqueness: false, requiresHypothesis: false),
  medium(label: 'Orta', fillRatio: 0.50, maxLookAhead: 2,
         requiresUniqueness: false, requiresHypothesis: false),
  hard(label: 'Zor', fillRatio: 0.35, maxLookAhead: 4,
       requiresUniqueness: true, requiresHypothesis: true),
  expert(label: 'Uzman', fillRatio: 0.235, maxLookAhead: 8,
         requiresUniqueness: true, requiresHypothesis: true);

  final String label;
  final double fillRatio;
  final int maxLookAhead;
  final bool requiresUniqueness;
  final bool requiresHypothesis;

  const TakuzuDifficulty({...});

  int visibleCount(int size) =>
      (size * size * fillRatio).round().clamp(4, size * size - 1);

  int get colorValue => switch (this) {
    easy   => 0xFF4CAF50,
    medium => 0xFF2196F3,
    hard   => 0xFFF44336,
    expert => 0xFF9C27B0,
  };

  /// Zorluk doğrulama — bantlar grid alanıyla (size²/16) orantılı ölçeklenir.
  /// Desteklenen maksimum grid: 14×14 (scale=12).
  /// 4×4→scale=1, 6×6→scale=2, 8×8→scale=4, 10×10→scale=6, 12×12→scale=9, 14×14→scale=12
  /// Alt sınır (minimum) kontrolü yoktur; yalnızca üst sınır uygulanır.
  bool matchesIterations(int iterations, int size) {
    final scale = (size * size) ~/ 16; // 4×4 (16 hücre) baseline
    return switch (this) {
      easy   => iterations <= 100  * scale, // 12×12: ≤ 900
      medium => iterations <= 800  * scale, // 12×12: ≤ 7.200
      hard   => iterations <= 8000 * scale, // 14×14: ≤ 96.000
      expert => true,                       // üst sınır yok
    };
  }
}
```

### 3.5 TakuzuBoard — Bitwise Grid Sınıfı

```dart
class TakuzuBoard {
  final int size;
  late final List<int> _rows;
  late final List<int> _filled;
  late final int _fullMask;

  TakuzuBoard(this.size)
    : assert(size >= 4 && size <= 14 && size.isEven) {
    _rows = List.filled(size, 0);
    _filled = List.filled(size, 0);
    _fullMask = (1 << size) - 1;
  }

  TakuzuBoard.from(TakuzuBoard src) : size = src.size, _fullMask = src._fullMask {
    _rows = List.of(src._rows);
    _filled = List.of(src._filled);
  }

  int get(int row, int col) {
    if (_filled[row] & (1 << col) == 0) return -1;
    return (_rows[row] >> col) & 1;
  }

  void set(int row, int col, int val) {
    assert(val == 0 || val == 1);
    _filled[row] |= (1 << col);
    if (val == 1) { _rows[row] |= (1 << col); }
    else { _rows[row] &= ~(1 << col); }
  }

  void clear(int row, int col) {
    _filled[row] &= ~(1 << col);
    _rows[row] &= ~(1 << col);
  }

  // Kural 1: Yan yana üç aynı bit
  bool _hasTriple(int bits, int filledMask) {
    if (bits & (bits >> 1) & (bits >> 2) & filledMask != 0) return true;
    final inv = (~bits) & filledMask;
    if (inv & (inv >> 1) & (inv >> 2) & filledMask != 0) return true;
    return false;
  }

  // Kural 2: Satır/sütun dengesi
  bool rowBalanced(int row) {
    if (_filled[row] != _fullMask) return true;
    return _rows[row].bitCount == size ~/ 2;
  }

  // Kural 3: Satır/sütun benzersizliği
  bool hasRowDuplicates() { /* dolu satırlar arasında tekrar kontrolü */ }

  bool isValid() { /* tüm kurallar */ }
  bool get isFull => _filled.every((f) => f == _fullMask);
  bool get isSolved => isFull && isValid();
}
```

### 3.6 TakuzuSolver — Tek Çözüm Garantili Motor

Çözücü katmanları sırayla uygular:

1. **Constraint Propagation:** Zorunlu hücreleri önceden doldurur (iteratif, max 200 pass)
2. **MRV Heuristik:** En az seçenek kalan hücreyi önce seçer — arama ağacını dramatik biçimde küçültür
3. **Backtracking:** Geçerli değerleri dener, başarısız dallarda geri döner
4. **Tek Çözüm Doğrulama:** İlk çözüm bulunduktan sonra arama devam eder; ikinci çözüm bulunmazsa benzersizlik onaylanır

**Sonsuz döngü koruması:** `_maxIterations = 2_000_000`
(Hard/Expert benzersizlik doğrulaması büyük gridlerde 500K'yı aşıyordu; 2M'a yükseltildi.)

`_isLegalAt` K1+K2'ye ek olarak **K3'ü de** (duplicate satır/sütun) kontrol eder.
Bu sayede backtracking daha erken budama yapar; büyük gridlerde iterasyon sayısını düşürür.

```dart
class TakuzuSolver {
  static const int _maxIterations = 2000000; // Hard/Expert uniqueness için
  static const int _maxPasses     = 200;
  int _solutionCount = 0;
  int _iterations    = 0;
  TakuzuBoard? _solution;
  bool _uniqueOnly   = true; // solve() çağrısıyla belirlenir

  TakuzuSolveResult solve(TakuzuBoard board, {bool uniqueOnly = true}) {
    _solutionCount = 0; _iterations = 0; _solution = null;
    _uniqueOnly = uniqueOnly;
    final copy = TakuzuBoard.from(board);
    _backtrack(copy);
    return TakuzuSolveResult(
      solution:          _solution,
      solvable:          _solutionCount >= 1,
      isUnique:          _solutionCount == 1,
      iterations:        _iterations,
      hitIterationLimit: _iterations >= _maxIterations,
    );
  }

  void _backtrack(TakuzuBoard board) {
    // uniqueOnly=true → ikinci çözümü ara (benzersizlik garantisi)
    // uniqueOnly=false → ilk çözümde dur (hız odaklı, zorluk ölçümü için)
    final limit = _uniqueOnly ? 2 : 1;
    if (_solutionCount >= limit || _iterations >= _maxIterations) return;
    _iterations++;
    if (!_propagate(board)) return;
    if (board.isFull) {
      if (board.isValid()) {
        _solutionCount++;
        if (_solutionCount == 1) _solution = TakuzuBoard.from(board);
      }
      return;
    }
    final cell = _selectCell(board); // MRV heuristik
    if (cell == null) return;
    final (row, col) = cell;
    for (final val in [0, 1]) {
      if (_isLegalAt(board, row, col, val)) {
        final next = TakuzuBoard.from(board);
        next.set(row, col, val);
        _backtrack(next);
        if (_solutionCount >= limit) return;
      }
    }
  }

  bool _propagate(TakuzuBoard board) { /* K1+K2 zorunlu atamaları yay */ }
  int? _forceValue(TakuzuBoard board, int row, int col) { /* tek geçerli değer */ }

  // K1 (triple) + K2 (denge) + K3 (satır/sütun duplicate) kontrolü
  bool _isLegalAt(TakuzuBoard board, int row, int col, int val) { /* kural kontrolü */ }

  (int, int)? _selectCell(TakuzuBoard board) { /* MRV: en kısıtlı hücre */ }
}

/// solve() dönüş değeri.
class TakuzuSolveResult {
  final TakuzuBoard? solution;
  final bool solvable;
  final bool isUnique;
  final int  iterations;
  /// true → _maxIterations doldu, arama tamamlanamadı.
  /// hitIterationLimit && solvable → "muhtemelen benzersiz" kabul edilir.
  final bool hitIterationLimit;
}
```

### 3.7 TakuzuGenerator — Üretim Akışı

Bulmaca üretimi 3 zorunlu aşamadan geçer:

```
Adım 1: Tam çözüm üret (_buildSolution)
         → Tüm kurallara uygun, tamamen dolu ızgara
         → _fillRandom: K1 (triple) + K2 (denge) erken budaması ile recursive backtrack
Adım 2: Hücre gizle (_maskCells)
         → Hedef doluluk oranına göre rastgele hücreleri boşalt
Adım 3a: Zorluk ölçümü (uniqueOnly:false)
         → Solver ilk çözümü bulur; iterasyon sayısı matchesIterations(size) ile test edilir
         → Her zaman uniqueOnly:false — tutarlı, benzersizlik aramasından bağımsız ölçüm
Adım 3b: Benzersizlik doğrulaması (yalnızca Hard/Expert, uniqueOnly:true)
         → Solver ikinci çözümü arar; bulamazsa benzersizlik onaylanır
         → hitIterationLimit && solvable → "muhtemelen benzersiz" kabul edilir
```

Easy/Medium için `_maxAttempts = 500`, Hard/Expert için `_maxAttemptsHard = 500` deneme yapılır.
Hard/Expert'te 500 denemede benzersiz bulunamazsa en iyi çözülebilir aday (`bestCandidate`) döndürülür.

**Zorluk doğrulama — iterasyon üst sınırları (grid alanıyla ölçeklenir, alt sınır yok):**

| Seviye | 4×4 (scale=1) | 6×6 (scale=2) | 8×8 (scale=4) | 10×10 (scale=6) | 12×12 (scale=9) |
|--------|--------------|--------------|--------------|----------------|----------------|
| easy   | ≤ 100 | ≤ 200 | ≤ 400 | ≤ 600 | ≤ 900 |
| medium | ≤ 800 | ≤ 1.600 | ≤ 3.200 | ≤ 4.800 | ≤ 7.200 |
| hard   | ≤ 8.000 | ≤ 16.000 | ≤ 32.000 | ≤ 48.000 | ≤ 72.000 |
| expert | sınırsız | sınırsız | sınırsız | sınırsız | sınırsız |

`scale = (size × size) ~/ 16` — 4×4 (16 hücre) baseline. 14×14 desteği kaldırılmıştır.

```dart
class TakuzuGenerator {
  static const int _maxAttempts     = 500; // Easy/Medium
  static const int _maxAttemptsHard = 500; // Hard/Expert (akıllı fallback ile)
  static const int _maxFillTries    = 2000;
  final Random _rng;
  final TakuzuSolver _solver;

  /// [seed] verilmezse `DateTime.now().millisecondsSinceEpoch` kullanılır (RNG).
  TakuzuGenerator({int? seed})
    : _rng = Random(seed ?? DateTime.now().millisecondsSinceEpoch), _solver = TakuzuSolver();

  ({TakuzuBoard puzzle, TakuzuBoard solution})? generate({
    required int size,
    required TakuzuDifficulty difficulty,
  }) {
    final needsUnique = difficulty.requiresUniqueness;
    final maxAttempts = needsUnique ? _maxAttemptsHard : _maxAttempts;
    ({TakuzuBoard puzzle, TakuzuBoard solution})? bestCandidate;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      final solution = _buildSolution(size);
      if (solution == null) continue;
      final puzzle = _maskCells(solution, difficulty, size);
      if (puzzle == null) continue;

      // Tek solver çağrısı: Easy/Medium→uniqueOnly:false, Hard/Expert→uniqueOnly:true
      final result = _solver.solve(puzzle, uniqueOnly: needsUnique);
      if (!result.solvable) continue;
      if (!difficulty.matchesIterations(result.iterations, size)) continue;

      if (needsUnique) {
        bestCandidate ??= (puzzle: puzzle, solution: solution);
        final acceptable = result.isUnique ||
            (result.hitIterationLimit && result.solvable);
        if (!acceptable) { bestCandidate = (puzzle: puzzle, solution: solution); continue; }
      }

      return (puzzle: puzzle, solution: solution);
    }
    return bestCandidate; // Hard/Expert fallback: benzersiz bulunamadıysa en iyi çözülebilir aday
  }

  // Statik Isolate giriş noktası — compute() ile doğrudan kullanılır.
  static ({TakuzuBoard puzzle, TakuzuBoard solution})? generateForIsolate(
    ({int size, TakuzuDifficulty difficulty, int? seed}) params,
  ) => TakuzuGenerator(seed: params.seed).generate(size: params.size, difficulty: params.difficulty);

  // _fillRandom: K1 (triple) ve K2 (denge) ihlallerini erken budalar.
  bool _fillRandom(TakuzuBoard board, int row, int col) { ... }
}
```

### 3.8 Flutter Entegrasyonu — Kritik Kural

> **Bulmaca üretimi HER ZAMAN Isolate üzerinde çalıştırılmalıdır. UI thread asla bloklanmamalı.**

```dart
// Önerilen kullanım — TakuzuGenerator.generateForIsolate static metodu ile:
final result = await compute(
  TakuzuGenerator.generateForIsolate,
  (size: size, difficulty: difficulty, seed: seed), // seed null olabilir
);
```

### 3.9 Performans Hedefleri

| Grid × Zorluk | Üretim Süresi |
|--------------|--------------|
| 4×4 | < 5 ms |
| 6×6 Başlangıç/Orta | < 10 ms |
| 8×8 tüm seviyeler | 10–40 ms |
| 10×10 tüm seviyeler | 20–80 ms |
| 14×14 Zor/Uzman | 80–200 ms (maksimum desteklenen grid) |

---

## 4. Clean Architecture Katmanları

Binarix üç temel katmandan oluşur. Katmanlar arası bağımlılık yalnızca içeriye doğru akar:

```
Presentation → Domain ← Data
```

| Katman | Sorumluluk | Bağımlılıklar |
|--------|-----------|---------------|
| **Presentation** | UI, BLoC, Widget'lar | Domain katmanına bağımlı |
| **Domain** | Entities, UseCases, Repository Interfaces | HİÇBİR katmana bağımlı değil |
| **Data** | Repository Impl., DataSources, DTO'lar | Domain katmanına bağımlı |

### 4.1 Domain Katmanı (Çekirdek)

Domain katmanı projenin kalbidir. Hiçbir Flutter/Dart paketi import etmez (`dart:core` hariç). Saf Dart kodu içerir.

```dart
// ✓ DOĞRU: Saf Dart entity — Flutter'a bağımlı değil
class Cell {
  final int row;
  final int col;
  final int? value;
  final bool isFixed;

  const Cell({required this.row, required this.col, this.value, this.isFixed = false});

  Cell copyWith({int? value, bool? isFixed}) => Cell(
    row: row, col: col,
    value: value ?? this.value,
    isFixed: isFixed ?? this.isFixed,
  );

  bool get isEmpty => value == null;
}

// ✗ YANLIŞ: Entity içinde Flutter importu
import 'package:flutter/material.dart'; // YASAK!
class Cell {
  final Color displayColor; // UI bilgisi domain'de OLMAZ
}
```

### 4.2 Repository Pattern

```dart
// ✓ DOĞRU: Domain'de abstract sınıf, Data'da implementasyon
// domain/repositories/game_repository.dart
abstract class GameRepository {
  Future<Board> generatePuzzle(int size, Difficulty difficulty);
  Future<void> saveProgress(Board board);
  Future<Board?> loadProgress();
}

// data/repositories/game_repository_impl.dart
class GameRepositoryImpl implements GameRepository {
  final LocalDataSource _localDataSource;
  GameRepositoryImpl(this._localDataSource);
  // ...
}

// ✗ YANLIŞ: Domain'de concrete sınıf
class GameRepository {
  final SharedPreferences _prefs; // YASAK! 3rd party bağımlılık
}
```

---

## 5. Proje Yapısı ve Klasör Organizasyonu

Binarix projesi **feature-first** yaklaşım ile Clean Architecture katmanlarını birleştirir.

### 5.1 Ana Klasör Yapısı

```
lib/
├── app/                         # Uygulama konfigürasyonu
│   ├── app.dart                 # MaterialApp widget
│   ├── routes.dart              # Route tanımları
│   └── theme/                   # Tema dosyaları
│       ├── app_theme.dart
│       ├── app_colors.dart
│       └── app_typography.dart
├── core/                        # Paylaşılabilen kodlar
│   ├── constants/
│   ├── errors/
│   ├── extensions/
│   ├── utils/
│   └── widgets/
├── engine/                      # Oyun motoru
│   ├── takuzu_board.dart
│   ├── takuzu_solver.dart
│   ├── takuzu_generator.dart
│   └── takuzu_difficulty.dart
├── features/                    # Feature modülleri
│   ├── game/
│   ├── menu/
│   ├── settings/
│   └── statistics/
└── main.dart
```

### 5.2 Feature Modülü İç Yapısı (game/ örneği)

```
features/game/
├── domain/                      # İş mantığı katmanı
│   ├── entities/
│   │   ├── cell.dart
│   │   ├── board.dart
│   │   └── game_state.dart
│   ├── repositories/
│   │   └── game_repository.dart
│   └── usecases/
│       ├── generate_puzzle.dart
│       ├── validate_move.dart
│       └── check_completion.dart
├── data/                        # Veri katmanı
│   ├── models/
│   ├── repositories/
│   └── datasources/
└── presentation/                # UI katmanı
    ├── bloc/
    │   ├── game_bloc.dart
    │   ├── game_event.dart
    │   └── game_state.dart
    ├── pages/
    │   └── game_page.dart
    └── widgets/
        ├── board_widget.dart
        ├── cell_widget.dart
        └── timer_widget.dart
```

### 5.3 Bileşen Mimarisi (Atomic Design)

```
lib/core/theme/              → AppTheme, ColorTokens, TextStyles, Spacing
lib/core/widgets/atoms/      → AppButton, AppIcon, StatusBadge
lib/core/widgets/molecules/  → PuzzleCell, TimerDisplay, HintButton
lib/core/widgets/organisms/  → PuzzleGrid, PuzzleToolbar, CompletionDialog
lib/features/puzzle/         → PuzzleScreen, PuzzleController
lib/engine/                  → TakuzuBoard, TakuzuSolver, TakuzuGenerator, TakuzuDifficulty
```

### 5.4 Klasör Kuralları

```dart
// ✗ YANLIŞ: Katman bazlı dosya organizasyonu
lib/blocs/game_bloc.dart
lib/screens/game_screen.dart
lib/models/cell.dart

// ✓ DOĞRU: Feature-first organizasyon
lib/features/game/domain/entities/cell.dart
lib/features/game/presentation/bloc/game_bloc.dart
lib/features/game/presentation/pages/game_page.dart
```

> **İPUCU:** Her yeni feature eklediğinde, `features/` altında ayrı bir klasör oluştur ve `domain/data/presentation` alt yapısını kopyala.

---

## 6. BLoC State Management

Binarix tüm state yönetimi için **BLoC (Business Logic Component)** pattern'ini kullanır.

### 6.1 BLoC Dosya Yapısı

Her BLoC üç dosyadan oluşur:

| Dosya | İçerik | Sorumluluk |
|-------|--------|------------|
| `game_bloc.dart` | GameBloc sınıfı | Event'leri işler, State üretir |
| `game_event.dart` | Sealed event sınıfları | Kullanıcı eylemlerini tanımlar |
| `game_state.dart` | Sealed state sınıfları | UI'ın ihtiyaç duyduğu veri |

### 6.2 Event Tanımlama

```dart
// ✓ DOĞRU: Sealed class ile event hiyerarşisi
sealed class GameEvent { const GameEvent(); }

final class StartGame extends GameEvent {
  final int              gridSize;
  final TakuzuDifficulty difficulty;
  final int?             seed;
  final GameMode         gameMode;
  final bool             isCampaign;
  final int?             campaignLevel;

  const StartGame({
    required this.gridSize,
    required this.difficulty,
    this.seed,
    this.gameMode = GameMode.classic,
    this.isCampaign = false,
    this.campaignLevel,
  });
}

final class CellTapped extends GameEvent {
  final int row;
  final int col;
  const CellTapped({required this.row, required this.col});
}

final class UndoRequested extends GameEvent { const UndoRequested(); }
final class GamePauseToggled extends GameEvent { const GamePauseToggled(); }

// ✗ YANLIŞ: String tabanlı event
bloc.add('cell_tapped'); // Tip güvenliği yok
```

### 6.3 State Tanımlama

```dart
sealed class GameState { const GameState(); }

final class GameLoading extends GameState { const GameLoading(); }

final class GameActive extends GameState {
  final Board board;
  final Duration elapsed;
  final int moveCount;
  final List<CellPosition> errors;
  final bool isPaused;
  const GameActive({required this.board, required this.elapsed,
    required this.moveCount, this.errors = const [], this.isPaused = false});
  GameActive copyWith({...}) => GameActive(...);
}

final class GameCompleted extends GameState {
  final Duration totalTime;
  final int totalMoves;
  final bool isNewRecord;
  const GameCompleted({...});
}

final class GameError extends GameState {
  final String message;
  const GameError(this.message);
}
```

### 6.4 BLoC İmplementasyonu

```dart
// ✓ DOĞRU: UseCase kullanan BLoC
class GameBloc extends Bloc<GameEvent, GameState> {
  final GeneratePuzzle _generatePuzzle;
  final ValidateMove _validateMove;
  final CheckCompletion _checkCompletion;

  GameBloc({required GeneratePuzzle generatePuzzle, ...})
    : _generatePuzzle = generatePuzzle, ...
      super(const GameLoading()) {
    on<GameStarted>(_onGameStarted);
    on<CellTapped>(_onCellTapped);
    on<UndoRequested>(_onUndoRequested);
  }

  Future<void> _onGameStarted(GameStarted event, Emitter<GameState> emit) async {
    emit(const GameLoading());
    try {
      final board = await _generatePuzzle(size: event.boardSize, difficulty: event.difficulty);
      emit(GameActive(board: board, elapsed: Duration.zero, moveCount: 0));
    } catch (e) {
      emit(GameError('Puzzle oluşturulamadı: $e'));
    }
  }
}

// ✗ YANLIŞ: BLoC içinde direkt iş mantığı
Future<void> _onCellTapped(...) async {
  // Kural doğrulaması BLoC'ta değil, UseCase'de olmalı!
  if (board.getRow(row).where((c) => c.value == value).length > size / 2) { ... }
}
```

### 6.5 BLoC Kuralları

| Kural | Açıklama |
|-------|----------|
| Tek Sorumluluk | Her BLoC yalnızca bir feature'ı yönetir |
| UseCase Kullan | İş mantığı asla BLoC içinde değil, UseCase'de olur |
| Immutable State | Tüm state sınıfları const/final kullanır |
| Event-Driven | UI doğrudan state değiştirmez, event gönderir |
| Hata Yönetimi | Her async işlem try-catch ile sarmalanır |
| Dispose Edilmeli | Timer, StreamSubscription gibi kaynaklar close() edilir |

---

## 7. Dart/Flutter Kodlama Standartları

### 7.1 İsimlendirme Kuralları

| Tip | Format | Örnek |
|-----|--------|-------|
| Sınıflar | UpperCamelCase | `GameBloc`, `BoardWidget`, `Cell` |
| Dosyalar | snake_case | `game_bloc.dart`, `board_widget.dart` |
| Değişkenler | lowerCamelCase | `moveCount`, `boardSize`, `isValid` |
| Sabitler | lowerCamelCase | `maxBoardSize`, `defaultDifficulty` |
| Enum değerleri | lowerCamelCase | `Difficulty.easy`, `CellValue.zero` |
| Private | _ prefix | `_validateBoard()`, `_moveHistory` |
| BLoC Events | GeçmişTense/Passive | `GameStarted`, `CellTapped` |
| BLoC States | Sıfat/İsim | `GameLoading`, `GameActive` |

### 7.2 Dokümantasyon Kuralları

```dart
// ✓ DOĞRU: Her public API için dokümantasyon
/// Takuzu tahtasını temsil eder.
///
/// [size] kare tahtanın kenar uzunluğudur (4, 6, 8, 10, 12).
/// Tahta her zaman kare olmalıdır.
///
/// Kullanım:
/// ```dart
/// final board = Board.empty(size: 6);
/// final updated = board.setCell(row: 0, col: 0, value: 1);
/// ```
class Board { ... }

// ✗ YANLIŞ: Dokümantasyonsuz veya anlamsız
class Board {  // Dokümantasyon yok!
  final int size;  // size değişkeni — Bu bilgi zaten belli!
}
```

### 7.3 Immutability Kuralları

```dart
// ✓ DOĞRU: Immutable veri modeli
class Board {
  final int size;
  final List<List<Cell>> cells;
  const Board({required this.size, required this.cells});

  Board setCell({required int row, required int col, int? value}) {
    final newCells = cells.map((r) => List<Cell>.from(r)).toList();
    newCells[row][col] = newCells[row][col].copyWith(value: value);
    return Board(size: size, cells: newCells);
  }
}

// ✗ YANLIŞ: Mutable model
class Board {
  var size = 6;                    // var KULLANMA! final kullan
  List<List<Cell>> cells = [];     // Dışarıdan değiştirilebilir
  void setCell(int r, int c, int v) {
    cells[r][c].value = v;         // Doğrudan mutasyon YASAK
  }
}
```

### 7.4 Fonksiyon Tasarım Kuralları

Her fonksiyon tek bir iş yapar. Parametre sayısı 3'ü aşınca named parameter kullan.

```dart
// ✓ DOĞRU
ValidationResult validateMove({
  required Board board, required int row, required int col, required int value,
}) { ... }

// ✗ YANLIŞ
bool validate(Board b, int r, int c, int v, bool strict, int? hint) { ... }
```

### 7.5 Null Safety Kuralları

Null kullanımı açık ve amaçlı olmalıdır. "Her şey nullable olsun" yaklaşımı yasaktır.

```dart
// ✓ DOĞRU: Amaçlı null
class Cell {
  final int? value;  // null = boş hücre (amaçlı)
  final bool isFixed; // asla null olmaz
}

// ✗ YANLIŞ: Gereksiz nullable
class Cell {
  final bool? isFixed;  // Neden nullable? Her zaman true/false
  final String? id;     // Her hücrenin ID'si olur, nullable olma sebebi?
}
```

---

## 8. Game Logic Modülü

Binarix'in oyun mantığı tamamen UI'dan bağımsızdır. Bu modül saf Dart kodu içerir ve hiçbir Flutter paketine bağımlı değildir.

### 8.1 Sınıf Yapısı

```
features/game/domain/
├── entities/
│   ├── cell.dart              # Hücre modeli
│   ├── board.dart             # Tahta modeli + board işlemleri
│   ├── game_session.dart      # Oyun oturumu (süre, hamle, vb.)
│   └── difficulty.dart        # Zorluk seviyeleri enum
├── usecases/
│   ├── generate_puzzle.dart   # Puzzle üretme algoritması
│   ├── validate_move.dart     # Hamle doğrulama
│   ├── check_completion.dart  # Tamamlanma kontrolü
│   ├── get_hint.dart          # İpucu hesaplama
│   └── calculate_score.dart   # Skor hesaplama
└── value_objects/
    ├── board_size.dart        # Geçerli tahta boyutları
    └── cell_position.dart     # (row, col) çifti
```

### 8.2 UseCase Örneği

```dart
/// Oyuncunun bir hücreye değer yerleştirebileceğini doğrular.
class ValidateMove {
  ValidationResult call({
    required Board board,
    required int row,
    required int col,
    required int value,
  }) {
    final errors = <ValidationError>[];
    if (_hasThreeConsecutive(board, row, col, value)) {
      errors.add(ValidationError.threeConsecutive);
    }
    if (_exceedsHalfCount(board, row, col, value)) {
      errors.add(ValidationError.countExceeded);
    }
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}
```

### 8.3 Game Logic İzolasyon Kuralları

| Kural | Açıklama |
|-------|----------|
| Flutter import YASAK | `domain/` içinde hiçbir `flutter:` importu olmamalı |
| UI referansı YASAK | Color, Widget, BuildContext gibi UI tipleri kullanılmaz |
| Saf fonksiyonlar | Aynı girdi → aynı çıktı, yan etki yok |
| Bağımsız test | Flutter test runner olmadan `dart test` ile çalışır |
| Serialization ayrı | toJson/fromJson domain'de değil, `data/models`'de olur |

---

## 9. UI/Presentation Katmanı

### 9.1 Widget Hiyerarşisi

```
GamePage (BlocProvider)
└── BlocBuilder<GameBloc, GameState>
    ├── GameLoadingView
    ├── GameActiveView
    │   ├── GameHeader              # Timer + Hamle sayacı
    │   ├── BoardWidget             # Ana oyun tahtası
    │   │   └── CellWidget          # Tek hücre
    │   └── GameControls            # Geri al, ipucu, vb.
    ├── GameCompletedView
    └── GameErrorView
```

**En kritik 3 widget** (kullanıcı deneyiminin %80'i):
1. `PuzzleCell` — tüm hücre animasyonları ve durumları burada
2. `PuzzleGrid` — responsive ızgara hesabı ve düzen
3. `CompletionDialog` — tamamlama tatmini mühendisliği

### 9.2 Widget Tasarım Kuralları

```dart
// ✓ DOĞRU: Küçük, odaklı widget
class CellWidget extends StatelessWidget {
  final Cell cell;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const CellWidget({super.key, required this.cell, this.isHighlighted = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: cell.isFixed ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: _buildDecoration(context),
        child: Center(child: Text(cell.isEmpty ? '' : '${cell.value}', style: _textStyle(context))),
      ),
    );
  }
}

// ✗ YANLIŞ: Dev, monolitik widget
class GameScreen extends StatefulWidget {
  // Tahta çizimi, timer, skor, menü, dialog, animasyon,
  // ses efektleri, veritabanı işlemleri... HEP BİR ARADA → 500+ satır
}
```

### 9.3 BlocBuilder vs BlocListener vs BlocConsumer

| Widget | Kullanım | Örnek |
|--------|----------|-------|
| BlocBuilder | UI'ı state'e göre yeniden çiz | Tahtanın güncellenmesi |
| BlocListener | Tek seferlik yan etki | Snackbar, navigasyon, ses |
| BlocConsumer | Her ikisi birden gerekli | UI güncelle + dialog göster |

### 9.4 Tema Kullanımı

```dart
// ✓ DOĞRU
final color = Theme.of(context).colorScheme.primary;
final textStyle = Theme.of(context).textTheme.bodyLarge;

// ✗ YANLIŞ
Container(color: Color(0xFF1A73E8), ...) // Hardcoded renk YASAK
```

---

## 10. UI Tasarım Sistemi

### 10.1 Material Design 3

```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(0xFF4CAF50),
    brightness: Brightness.light, // ve ayrıca dark
  ),
)
```

### 10.2 Renk Tokenları — Üç Katmanlı Mimari

1. **Küresel Tokenlar:** Ham renk değerleri, referans paleti
2. **Semantik Tokenlar:** Renklerin anlamsal kullanımı (primary, error, surface...)
3. **Bileşen Tokenlar:** Belirli bileşenlerin renkleri (cellFilled, cellEmpty...)

```dart
// Asla hardcoded hex kullanma — her zaman token referansı
primary:   0xFF4CAF50  // Yeşil — başarı, tamamlama
secondary: 0xFF2196F3  // Mavi — nötr bilgi
error:     0xFFEF5350  // Kırmızı — YALNIZCA validasyon geri bildirimi
surface:   0xFFF8F9FA  // Açık tema
surface:   0xFF121212  // Koyu tema
amber:     0xFFFFB300  // Kural ihlali highlight (kırmızı DEĞİL)
```

Her hücrenin `boş`, `0`, `1`, `kalem-0`, `kalem-1` durumu için ayrı token tanımlanmalıdır. Hem light hem dark tema zorunludur.

### 10.3 Tipografi

| Kullanım | Stil |
|----------|------|
| Bulmaca numaraları | Headline Large (32sp, bold) |
| Süre göstergesi | Monospace font (değişken genişlik kaymasını önler) |
| Hücre içi 0/1 | Hücre alanının %60'ını kaplayan özel boyut |
| Font önerisi | Google Fonts: `Nunito` (oyunsu) veya `Rubik` (geometrik) |
| Hücre rakamları | `Roboto Mono` |

### 10.4 Izgara Boyutu Formülü

```dart
double cellSize = (screenWidth - 2 * gridPadding - (columns - 1) * cellGap) / columns;
// gridPadding = 16.0, cellGap = 2.0
```

### 10.5 Minimum Dokunma Hedefi

| Izgara | Minimum Hücre |
|--------|--------------|
| 4×4 | 72dp |
| 6×6 | 60dp |
| 10×10 | 32dp (görsel netlik korunursa) |

### 10.6 8dp Spacing Sistemi

| Token | Değer | Kullanım |
|-------|-------|----------|
| spacing-xs | 4dp | İkon-metin aralığı |
| spacing-sm | 8dp | Bileşen içi padding |
| spacing-md | 16dp | Kart padding |
| spacing-lg | 24dp | Bölümler arası |
| spacing-xl | 32dp | Ekran kenar boşlukları |
| spacing-xxl | 48dp | Büyük başlık altı |

### 10.7 Affordance Prensipleri

- **Boş hücreler:** Hafif içe batmış (inset shadow) görünüm — "doldurmayı bekliyor" sinyali
- **Dolu hücreler:** Dışarı çıkmış görünüm
- **Izgara kenarlıkları:** Daha kalın — "oyun alanı" ile "arayüz" arasındaki fark net
- **Etkileşimli elementler:** Canlı renk + yükseklik (elevation)
- **Pasif elementler:** Soluk renk

---

## 11. Animasyon ve Ses Sistemi

### 11.1 Animasyon Zamanlaması

| Olay | Süre | Detay |
|------|------|-------|
| Hücre dokunuş | 80–100ms | `ScaleTransition(0.9 → 1.0, Curves.easeOutBack)` |
| Satır tamamlama sweep | 200–250ms | Soldan sağa renk sweep |
| Ekran geçişi | 250–300ms | Fade + scale |
| Bulmaca tamamlama | 600–800ms | Lottie confetti |

### 11.2 Juice Öncelikleri (Sırayla)

| Öncelik | Olay | Juice Miktarı |
|---------|------|---------------|
| 1 | Satır/sütun tamamlama | Orta: renk sweep + ses + hafif haptik |
| 2 | Hücre dokunuş bounce | Hafif: küçük scale pop + kısa ses |
| 3 | Bulmaca tamamlama kutlaması | Yüksek: partikül + ses + uzun haptik |
| 4 | Hata yapma | Minimal: hafif shake + düşük frekans ses |

> **Over-juicing uyarısı:** Juice'u aşırmak oyuncu yorgunluğuna yol açar. Her aksiyon için doğru miktarı belirle.

### 11.3 Tamamlama Sekansı

```
Son hamle → 0.1sn freeze
→ Izgara soldan sağa yeşile boyanır (300ms)
→ Partikül patlaması (500ms)
→ "Mükemmel!" başlığı scale-in (600ms)
→ İstatistikler sayılarak gösterilir
→ Yıldız badge belirir
→ 2sn sonra "Devam Et" aktifleşir
```

### 11.4 Ses Tasarımı

| Olay | Ses |
|------|-----|
| Hücre dokunuşu | Hafif ahşap perküsyon "tık" (3–5 varyasyon) |
| Satır tamamlama | Artan ölçek "ping" serisi (do-mi-sol) |
| Bulmaca tamamlama | 4 nota kısa jingle |
| Arka plan | Lo-fi piyano veya ambient minimal |

**Ses varyasyonu kritik:** Aynı sesin 3–5 farklı versiyonunu rastgele çal — tekrar yorgunluğunu önle.

### 11.5 Haptik Mapping

```dart
HapticFeedback.selectionClick()  // Her hücre değişiminde
HapticFeedback.mediumImpact()    // Satır/sütun tamamlamada
HapticFeedback.heavyImpact()     // Bulmaca tamamlamada
```

Ayarlar ekranında haptics'i **tamamen kapatma seçeneği** sunulmalıdır — erişilebilirlik gereği.

---

## 12. Game Design Temelleri

### 12.1 Oyun Döngüsü (Game Loop)

| Döngü | Zaman Ufku | Ödül |
|-------|-----------|------|
| Mikro | 0–10 saniye | Anlık tatmin: hücre doldurma, animasyon |
| Meso | 2–10 dakika | Bulmaca tamamlama, puan, kilit açma |
| Makro | Günler/Haftalar | Uzun vadeli ilerleme, koleksiyon, rekabet |

**Binarix mikro döngüsü:** Dokunuş → hücre değişir → pop animasyonu → kural kontrolü → onay sesi. Bu döngü her dokunuşta kusursuz çalışmalıdır.

### 12.2 Zorluk Eğrisi — Dalga Modeli

Binarix'de zorluk artışı **Dalga Modeli** ile yönetilir: zor → nefes → zor döngüsü. Her yeni zorluk seviyesine geçişte oyuncuya **3 "tanışma" bulmacası** sunulur, ardından tam zorluğa geçilir.

| Seviye | Boyut | Doluluk | Aktif Kurallar |
|--------|-------|---------|----------------|
| Kolay | 4×4 | %50 | Yalnızca denge |
| Orta | 6×6 | %35 | Her iki kural |
| Zor | 8×8 | %25 | Her iki kural, asimetrik |
| Uzman | 10×10 | %20 | Minimal ipucu, tek çözüm garantisi |

### 12.3 Akış Teorisi (Flow State)

| Durum | Oyuncu Deneyimi |
|-------|----------------|
| Zorluk >> Beceri | Kaygı — oyuncu pes eder |
| Zorluk < Beceri | Can sıkıntısı — ilgi kaybolur |
| Zorluk ≈ Beceri | **Akış** — zaman uçup gider |

**Akış koşulları:** Net hedefler, anlık geri bildirim, beceri-zorluk dengesi, dikkat dağıtıcıların bertarafı, kontrol hissi.

### 12.4 İlerleme Sistemi — 3 Katman

| Katman | Uygulama |
|--------|----------|
| Kısa vade | Her bulmaca: anlık görsel ödül + zorluk rating güncellemesi |
| Orta vade | Kategori tamamlama yüzdesi, "10/30 Kolay Bulmaca Çözüldü" progress bar |
| Uzun vade | Toplam bulmaca, ipuçsuz çözüm serisi, çözüm hızı rekoru |

**Yakınlık Etkisi:** Kategori başlangıcında 2/30 dolmuş göster (sıfırdan değil).

### 12.5 Yeniden Oynama Değeri

- Her bulmacaya **yıldız sistemi** (ipuçsuz = 3 yıldız, 1 ipucu = 2 yıldız)
- Tamamlanmış bulmacaları daha yüksek yıldızla "mükemmelleştirme"
- **Günlük bulmaca sistemi** — UTC gün sayısını seed olarak kullan
- Prosedürel üretimle sonsuz içerik tabanı

### 12.6 Bilişsel Yük Yönetimi

Oyun ekranında tek seferde yalnızca **3 bilgi türü** göster:
1. Izgara
2. Kurallar paneli (geri çekilebilir)
3. Süre/ipucu sayacı

Skor, sosyal butonlar, ayarlar — bunlar bulmaca sırasında **görünür olmamalı**.

### 12.7 Onboarding — İlk 60 Saniye

```
Splash (2sn, Logiko logosu)
→ Ana Menü (net 'Oyna' CTA)
→ 4x4 Tutorial bulmacası (yalnızca denge kuralı)
→ Adım 1: overlay mesajı ile yönlendirme
→ Oyuncu ilk hücreyi doldurur → Yeşil onay + ses
→ İlk bulmaca 5–7 adımda tamamlanır
→ "Mükemmel! Şimdi gerçek bulmacalara geçelim"
→ Kategori seçimi
```

**Tüm akış 45–60 saniyede tamamlanmalı.**

### 12.8 Magic Circle

Oyun sırasında **magic circle'ı kıran** unsurlar:
- Beklenmedik reklamlar
- Çöken uygulama veya bug
- Aşırı bildirimler
- Belirsiz UI
- Yavaş performans (lag)

**Koruma:** Minimalist arka plan, gereksiz UI elemanlarını kaldır, sezgisel kontroller, ambient ses.

---

## 13. Etkileşim Modeli

### 13.1 Hücre Döngüsü

Tek dokunuş döngüsü: **Boş → 1 → 0 → Boş**

Bu tasarım "hangi değeri koyacağım?" kararını kullanıcıya bırakır, yanlış değeri düzeltmeyi de kolaylaştırır.

### 13.2 Kalem Modu (Pencil Mode) — **KALDIRILDI**

~~Emin olmadığı değerleri geçici olarak işaretleme özelliği.~~

> **Mart 2026:** Kalem modu tamamen kaldırılmıştır. `Cell.isPencil`, `GameSession.isPencilModeActive`, `PencilModeToggled` event'i, `BoardModel.pencils` alanı ve AppBar'daki kalem butonu — hepsi silinmiştir. Tek etkileşim modeli: **Boş → 1 → 0 → Boş** döngüsüdür.

### 13.3 Geri Alma (Undo)

Her hücre değişimi **Command Pattern** ile bir nesneye dönüştürülür. Maksimum 50 hamle geçmişi saklanır. "Geri Al" butonu her zaman görünür — bulmaca tamamlanmış olsa bile.

---

## 14. İpucu Sistemi

### 14.1 Üç Seviyeli İpucu

| Seviye | Verilen Bilgi |
|--------|--------------|
| Bölge İpucu | "Bu satıra odaklan" — hücre söylemez |
| Strateji İpucu | Hangi kural uygulanabilir |
| Hücre İpucu | Belirli bir hücrenin doğru değeri |

### 14.2 İpucu Akışı

Oyuncu ipucu butonuna basar → Modal: kaç ipucu kaldı + seviye seçimi → 2 saniyelik **altın rengi highlight** → İpucu sayacı azalır.

**İpuçsuz tamamlama = 3 yıldız** ve özel rozet.

### 14.3 İpucu Felsefesi (SDT Uyumlu)

Self-Determination Theory çerçevesinde: ipucu sistemi **özerkliği zedelemeden yetkinliği desteklemeli** — cevap değil, yön göstermeli.

---

## 15. Kural İhlali Yönetimi

> **KRİTİK TASARIM KARARI: Hata vurgulama değil, yönlendirme.**

Kırmızı renk, alarm sesi, modal ekran — bunların **hiçbiri** kullanılmaz.

Kural ihlali fark edildiğinde:
- İhlali içeren hücre(ler) **amber/turuncu renkte** gösterilir (kırmızı DEĞİL)
- Titreşim: yalnızca `HapticFeedback.selectionClick()` (çok hafif)
- Ses: yok
- Renk sabit kalır, oyuncu fark eder ve düzeltir

**Gerekçe:** Kırmızı vurgu ve alarm sesi "başarısız" hissiyatı yaratır, akış durur. Amber renk "bir şey dikkatini bekliyor" mesajı verir.

**Alternatif yönlendirme teknikleri:**
- Olumlu yönlendirme: Doğru değerleri highlight et, yanlışları değil
- Bağlam gösterimi: "Bu satırda 2 tane 0 var, başka 0 koyamazsın" — kural hatırlatma, suçlama değil

---

## 16. Erişilebilirlik (a11y)

### 16.1 Renk Körlüğü Desteği

0 ve 1 hücreleri **hem renkle hem şekille** ayrıştırılmalıdır:
- `0` → daire şekli
- `1` → kare şekli

```dart
// ✓ DOĞRU: Hem renk hem rakam hem şekil
Container(
  color: cell.value == 0 ? theme.zeroColor : theme.oneColor,
  child: Text('${cell.value}'),  // Rakam her zaman görünür
)

// ✗ YANLIŞ: Sadece renge bağlı anlam
Container(color: cell.value == 0 ? Colors.blue : Colors.red) // Rakam yok!
```

### 16.2 Ekran Okuyucu Desteği

```dart
Semantics(
  label: cell.isEmpty
      ? 'Satır ${cell.row + 1}, Sütun ${cell.col + 1}, boş hücre'
      : 'Satır ${cell.row + 1}, Sütun ${cell.col + 1}, değer ${cell.value}',
  hint: cell.isFixed ? 'Sabit hücre, değiştirilemez' : 'Değiştirmek için dokunun',
  button: !cell.isFixed,
  child: CellWidget(cell: cell, onTap: onTap),
)
```

### 16.3 Accessibility Standartları

| Alan | Standart | Detay |
|------|----------|-------|
| Minimum dokunma alanı | 48×48 dp | Material Design standardı |
| Renk kontrast oranı | 4.5:1 (metin) | WCAG AA seviyesi |
| Büyük metin kontrast | 3:1 | 24px üzeri metinler |
| Ekran okuyucu | Tüm etkileşilebilir öğeler | Semantics label zorunlu |
| Font ölçekleme | Desteklenmeli | textScaleFactor kontrolü |
| Azaltılmış hareket | `MediaQuery.disableAnimations` | Animasyonlara saygı gösterilmeli |
| Titreşimsiz mod | Haptik feedback | Tamamen kapatılabilmeli |

---

## 17. Veri Katmanı (Data Layer)

### 17.1 DTO Kuralları

```dart
// ✓ DOĞRU: Serialization yalnızca data katmanında
class BoardModel {
  final int size;
  final List<List<int?>> cells;

  factory BoardModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() => { 'size': size, 'cells': cells };
  Board toEntity() { ... }
  factory BoardModel.fromEntity(Board board) { ... }
}
```

### 17.2 Dependency Injection

```dart
final sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton(() => LocalDataSource(sl()));
  sl.registerLazySingleton<GameRepository>(() => GameRepositoryImpl(sl()));
  sl.registerFactory(() => GeneratePuzzle(sl()));
  sl.registerFactory(() => ValidateMove());
  sl.registerFactory(() => GameBloc(
    generatePuzzle: sl(), validateMove: sl(), checkCompletion: sl(),
  ));
}
```

---

## 18. Hata Yönetimi

### 18.1 Hata Sınıf Hiyerarşisi

```dart
sealed class BinarixException implements Exception {
  final String message;
  final String? code;
  const BinarixException(this.message, {this.code});
}

final class PuzzleGenerationException extends BinarixException {
  const PuzzleGenerationException(super.message);
}

final class InvalidBoardSizeException extends BinarixException {
  final int size;
  const InvalidBoardSizeException(this.size)
    : super('Geçersiz tahta boyutu: $size. Geçerli boyutlar: 4, 6, 8, 10, 12');
}

final class StorageException extends BinarixException {
  const StorageException(super.message);
}
```

### 18.2 Hata Yönetim Kuralları

| Kural | Açıklama |
|-------|----------|
| Spesifik exception yakala | `catch (e)` yerine tip bazlı yakalama |
| Hata mesajları Türkçe | Kullanıcıya gösterilen mesajlar Türkçe olmalı |
| Log'lama | Debug modda hata detayları konsola yazılır |
| Graceful degradation | Uygulama çökmemeli, kullanıcı bilgilendirilmeli |
| Retry mekanizması | Geçici hatalar için tekrar deneme seçeneği sun |

---

## 19. Test Stratejisi

### 19.1 Test Piramidi

| Test Tipi | Kapsam | Hedef Oran |
|-----------|--------|------------|
| Unit Test | Entities, UseCases, BLoC'lar | %70 |
| Widget Test | Bireysel widget'lar | %20 |
| Integration Test | Tam kullanıcı akışları | %10 |

### 19.2 Test Dosya Konumu

```
test/
├── features/
│   └── game/
│       ├── domain/
│       │   ├── entities/board_test.dart
│       │   └── usecases/validate_move_test.dart
│       ├── presentation/
│       │   ├── bloc/game_bloc_test.dart
│       │   └── widgets/cell_widget_test.dart
│       └── data/
│           └── repositories/game_repo_impl_test.dart
└── core/
    └── utils/
```

### 19.3 Test Örnekleri

```dart
// Unit test: ValidateMove
test('üç ardışık aynı değer reddedilmeli', () {
  final board = Board.fromList([[1, 1, null, 0], ...]);
  final result = validateMove(board: board, row: 0, col: 2, value: 1);
  expect(result.isValid, false);
  expect(result.errors, contains(ValidationError.threeConsecutive));
});

// BLoC test
blocTest<GameBloc, GameState>(
  'GameStarted → GameLoading → GameActive',
  build: () { /* mock setup */ return bloc; },
  act: (b) => b.add(GameStarted(boardSize: 6, difficulty: Difficulty.easy)),
  expect: () => [isA<GameLoading>(), isA<GameActive>()],
);
```

---

## 20. Performans Standartları

| Metrik | Hedef |
|--------|-------|
| Uygulama açılış süresi | < 2 saniye (cold start) |
| Puzzle üretme | < 500ms (6×6), < 2s (12×12) |
| Hücre animasyonu | 60 FPS |
| Bellek kullanımı | < 100MB (oyun sırasında) |
| APK boyutu | < 20MB (release build) |
| Dokunuş geri bildirimi | < 100ms |
| Hamle doğrulama | < 50ms |

### 20.1 Widget Rebuild Optimizasyonu

```dart
// 1. const constructor kullan
const CellWidget({super.key, required this.cell});

// 2. buildWhen ile gereksiz rebuild önle
BlocBuilder<GameBloc, GameState>(
  buildWhen: (prev, curr) {
    if (prev is GameActive && curr is GameActive) {
      return prev.board != curr.board;
    }
    return true;
  },
  builder: (context, state) => ...,
)

// 3. RepaintBoundary ile izole et
RepaintBoundary(child: BoardWidget(board: state.board))
```

### 20.2 Isolate Kullanımı

CPU yoğun işlemler (puzzle üretme, çözüm doğrulama) `compute()` veya Isolate ile yapılmalıdır.

---

## 21. Paket ve Araç Referansı

| Paket | Kullanım |
|-------|----------|
| `flutter_riverpod` | State yönetimi (önerilen) |
| `audioplayers` veya `just_audio` | SFX ve BGM |
| `lottie` | Tamamlama animasyonları |
| `google_fonts` | Tipografi (Nunito, Roboto Mono) |
| `sqflite` | Bulmaca veritabanı (PCG önbellek) |
| `firebase_analytics` | Kullanıcı davranış analizi |
| `firebase_remote_config` | A/B test flag yönetimi |
| `shared_preferences` | Kullanıcı tercihleri |
| `flutter_animate` | Basit UI animasyonları |

---

## 22. Kritik Yasaklar

> **Bu listedeki hiçbir madde ihlal edilemez.**

- ❌ Kural ihlali için **kırmızı renk veya alarm sesi** kullanma
- ❌ Bulmaca çözülürken **reklam gösterme**
- ❌ Bulmaca üretimini **ana thread üzerinde** çalıştırma
- ❌ Renk değerlerini **hardcoded hex** olarak yazma — token kullan
- ❌ İki farklı satırı **aynı içerikle** bırakma (benzersizlik kuralı ihlali)
- ❌ `0` ve `1`'i **yalnızca renkle** ayırt etme — şekil de kullan
- ❌ Domain katmanında **Flutter importu** kullanma
- ❌ BLoC içinde **doğrudan iş mantığı** yazma — UseCase kullan
- ❌ Widget'larda **hardcoded string** kullanma
- ❌ `var` kullanma — `final` kullan (immutability)
- ❌ Genel `catch (e)` kullanma — spesifik exception tipleri yakala
- ❌ Katman bağımlılığını **ters yönde** oluşturma

---

## 23. Kontrol Listeleri (Checklists)

### 23.1 Yeni Dosya Oluşturma

- [ ] Dosya doğru feature klasöründe mi? (`features/<feature>/<layer>/`)
- [ ] Dosya adı snake_case mi?
- [ ] Sınıf adı UpperCamelCase mi?
- [ ] Dokümantasyon yorumu (`///`) yazıldı mı?
- [ ] Katman kurallarına uyuyor mu? (domain'de Flutter import yok)
- [ ] Gerekli testler oluşturuldu mu?
- [ ] Mevcut bağımlılıklara aykırı import yok mu?

### 23.2 BLoC Oluşturma

- [ ] Event sınıfı sealed class mı?
- [ ] State sınıfı sealed class mı?
- [ ] Her event için handler tanımlı mı?
- [ ] İş mantığı UseCase'lere delege edildi mi?
- [ ] Async işlemler try-catch ile sarmalandı mı?
- [ ] Timer/Stream subscription close() ediliyor mu?
- [ ] bloc_test ile test yazıldı mı?

### 23.3 Widget Oluşturma

- [ ] Widget 200 satırdan kısa mı? (Değilse parçala)
- [ ] const constructor kullanıldı mı?
- [ ] Renkler ve stiller tema'dan mı alınıyor?
- [ ] Hardcoded string yok mu?
- [ ] Semantics label'ları tanımlı mı?
- [ ] Minimum dokunma alanı 48×48 dp mi?
- [ ] buildWhen kullanılarak gereksiz rebuild önlendi mi?

### 23.4 Game Logic Değişikliği

- [ ] Değişiklik domain/ klasöründe mi?
- [ ] Flutter importu yok mu?
- [ ] Fonksiyon saf mı? (Aynı girdi → aynı çıktı)
- [ ] Takuzu kuralları K1-K4 doğrulanıyor mu?
- [ ] Unit test yazıldı mı?
- [ ] Edge case'ler test edildi mi? (boş tahta, dolu tahta, 4×4, 12×12)

### 23.5 Pull Request / Kod İnceleme

- [ ] Kod isimlendirme kurallarına uyuyor mu?
- [ ] Katman bağımlılıkları doğru yönde mi? (Presentation → Domain ← Data)
- [ ] Yeni public API için dokümantasyon var mı?
- [ ] Performans hedefleri aşılmıyor mu?
- [ ] Accessibility standartları karşılanıyor mu?
- [ ] Hata yönetimi doğru yapılmış mı?
- [ ] Test coverage yeterli mi?
- [ ] Gereksiz dependency eklenmemiş mi?

### 23.6 Release Öncesi

- [ ] Tüm testler geçti mi?
- [ ] APK boyutu < 20MB mi?
- [ ] Performans metrikleri hedefleri karşılıyor mu?
- [ ] Accessibility taraması yapıldı mı?
- [ ] Tüm Türkçe metinler doğru mu?
- [ ] Release build'de debug log'lar kapalı mı?
- [ ] ProGuard/R8 kuralları doğru mu?
- [ ] Version numarası güncellendi mi?

### 23.7 Design Debt Kontrolü (Her Major Version)

- [ ] Tüm hardcoded renk değerleri token'a çevrildi mi?
- [ ] Tüm ekranlar hem light hem dark temada test edildi mi?
- [ ] Her yeni özellik mevcut bileşen kütüphanesini kullanıyor mu?
- [ ] Accessibility audit geçildi mi?
- [ ] Farklı ekran boyutlarında (küçük, orta, büyük) her ekran kontrol edildi mi?

---

## 24. Reklam Entegrasyonu

Reklam sistemi kasıtlı olarak geliştirmenin **en son aşamasına** bırakılmıştır.

- Temel oyun mekaniği, UX akışı ve ilerleme sistemi tamamlanmadan reklam kodu yazılmaz
- Bulmaca çözülürken veya tamamlanma sekansı sırasında **hiçbir zaman** reklam gösterilmez
- Reklam, magic circle'ı kıran en büyük unsurdur — yerleşimi dikkatle planlanmalı

---

## 25. İmplementasyon Durumu

> **Bu bölüm AI asistanlar için durum kaydıdır.**
> Son güncelleme: Mart 2026.
> Dosyaları okumadan bu bölüme dayanarak kod yazma — önce ilgili dosyayı oku, durumu doğrula.

---

### 25.1 Tamamlanan Bileşenler ✅

#### Engine (lib/engine/)
| Dosya | Durum | Notlar |
|---|---|---|
| `takuzu_board.dart` | ✅ Tam | Uint32List bitmasking; assert `size >= 4 && size <= 12`; public helper'lar: `rowOnesCount`, `rowFilledCount`, `colOnesCount`, `colFilledCount` |
| `takuzu_solver.dart` | ✅ Tam | CP + MRV Backtracking; `_maxIterations=2_000_000`; `_uniqueOnly` alanı; `_isLegalAt` kopyasız (set/check/clear) K1+K2+K3; `TakuzuSolveResult.hitIterationLimit` |
| `takuzu_generator.dart` | ✅ Tam | Tek solver çağrısı; `bestCandidate` fallback; `generateForIsolate` static metodu; `_maxAttempts=500`, `_maxAttemptsHard=500`; `_fillRandom` K1+K2 erken budaması |
| `takuzu_difficulty.dart` | ✅ Tam | `easy/medium/hard/expert`; `visibleCount()`; `matchesIterations(iterations, size)` — yalnızca üst sınır, 12×12 max, alt sınır yok |

#### Core (lib/core/)
| Dosya | Durum | Notlar |
|---|---|---|
| `errors/binarix_exception.dart` | ✅ Tam | Sealed hierarchy: `PuzzleGenerationException`, `StorageException`, `InvalidMoveException`, `NotFoundException` |
| `constants/app_constants.dart` | ✅ Tam | `maxGridSize=14`; `availableGridSizes=[4,6,8,10,12,14]`; spacing (8dp), animasyon süreleri, oyun sabitleri |
| `di/injection_container.dart` | ✅ Tam | GetIt; sqflite FFI Windows/Linux/macOS desteği dahil; `SettingsCubit` factory kayıtlı |
| `widgets/primary_button.dart` | ✅ Tam | FilledButton wrapper; `isLoading`, `icon` desteği |
| `widgets/binarix_scaffold.dart` | ✅ Tam | Standart Scaffold iskelet; `SafeArea` içerir |
| `widgets/difficulty_badge.dart` | ✅ Tam | Zorluk seviyesine göre renkli rozet |

#### App katmanı (lib/app/)
| Dosya | Durum | Notlar |
|---|---|---|
| `theme/app_colors.dart` | ✅ Tam | MD3 renk tokenları; `ruleViolation = Color(0xFFFFA000)` (Amber — kırmızı değil) |
| `theme/app_typography.dart` | ✅ Tam | Google Fonts Nunito; 15 MD3 text stili |
| `theme/app_theme.dart` | ✅ Tam | `useMaterial3: true`; light + dark ThemeData |
| `routes.dart` | ✅ Tam | `/`, `/game`, `/settings`, `/statistics` rotaları |
| `app.dart` | ✅ Tam | `BlocProvider<GameBloc>` + MaterialApp; `ThemeMode.system` hardcoded (⚠️ bak §25.2) |

#### Game feature (lib/features/game/)
| Dosya | Durum | Notlar |
|---|---|---|
| `domain/entities/cell.dart` | ✅ Tam | `value` (int?), `isGiven`, `hasViolation`; `copyWith(clearValue: bool)` |
| `domain/entities/board.dart` | ✅ Tam | Immutable 2D Cell grid; `setCell()` yeni instance döner |
| `domain/entities/game_session.dart` | ✅ Tam | Board, solution, elapsed, hintsUsed, moveCount, undoStack |
| `domain/repositories/game_repository.dart` | ✅ Tam | `ScoreRecord` value object burada tanımlı |
| `domain/usecases/` (5 dosya) | ✅ Tam | `GeneratePuzzle`, `ValidateMove`, `CheckCompletion`, `GetHint`, `CalculateScore` |
| `data/models/board_model.dart` | ✅ Tam | JSON serializasyonu; flat `values` + `givens` listeleri |
| `data/datasources/game_local_data_source.dart` | ✅ Tam | SharedPreferences (session) + SQLite (scores) |
| `data/repositories/game_repository_impl.dart` | ✅ Tam | `compute(_generateInIsolate, params)` ile Isolate üretimi |
| `presentation/bloc/game_event.dart` | ✅ Tam | Sealed: `GameStarted`, `CellTapped`, `TimerTicked`, `HintRequested`, `UndoRequested`, `BoardReset` |
| `presentation/bloc/game_state.dart` | ✅ Tam | Sealed: `GameInitial`, `GameLoading`, `GameInProgress`, `GameCompleted`, `GameError` |
| `presentation/bloc/game_bloc.dart` | ✅ Tam | Hücre döngüsü `null→1→0→null`; Timer; undo stack (maxUndoSteps=30) |
| `presentation/widgets/cell_widget.dart` | ✅ Tam | `AnimatedContainer`; flutter_animate scale; amber border ihlalde; Semantics |
| `presentation/widgets/board_widget.dart` | ✅ Tam | `LayoutBuilder` responsive; `RepaintBoundary` |
| `presentation/widgets/timer_widget.dart` | ✅ Tam | `mm:ss`; tabular figures |
| `presentation/pages/game_page.dart` | ✅ Tam | `BlocConsumer`; tamamlanma diyaloğu; reset onayı |

#### Menu feature (lib/features/menu/)
| Dosya | Durum | Notlar |
|---|---|---|
| `presentation/pages/menu_page.dart` | ✅ Tam | Grid boyutu + zorluk ChoiceChip; 4×4/6×6 seçilince zorluk easy/medium ile sınırlı; alt `NavigationBar` (istatistik ← ana sayfa → ayarlar); `BinarixScaffold` yerine doğrudan `Scaffold` kullanıyor |

#### Settings feature (lib/features/settings/)
| Dosya | Durum | Notlar |
|---|---|---|
| `presentation/cubit/settings_state.dart` | ✅ Tam | `soundEnabled`, `hapticEnabled`, `themeMode` |
| `presentation/cubit/settings_cubit.dart` | ✅ Tam | SharedPreferences'a okur/yazar |
| `presentation/pages/settings_page.dart` | ✅ Tam | SwitchListTile + SegmentedButton UI |

#### Statistics feature (lib/features/statistics/)
| Dosya | Durum | Notlar |
|---|---|---|
| `domain/entities/score_record.dart` | ✅ Tam | `game` modülünden bu modüle taşındı; Clean Arch uyumlu |
| `domain/usecases/get_scores.dart` | ✅ Tam | SQLite veritabanından istatistikleri çeken usecase |
| `presentation/cubit/statistics_cubit.dart` | ✅ Tam | `StatisticsState` (Initial, Loading, Loaded, Error) yönetimi |
| `presentation/pages/statistics_page.dart` | ✅ Tam | `BlocBuilder` ve `DifficultyBadge` ile modernize edildi |

#### Game feature (lib/features/game/)
| Dosya | Durum | Notlar |
| ... | ... | ... |
| `domain/usecases/get_hint.dart` | ✅ Tam | 3 aşamalı (Bölge -> Strateji -> Hücre) ipucu mantığı |
| `presentation/pages/game_page.dart` | ✅ Tam | `BinarixScaffold` ve `TimerWidget` (title) entegrasyonu; SnackBar ipuçları |

#### Assets
| Klasör | Durum | Notlar |
|---|---|---|
| `assets/audio/` | ✅ Mevcut | `just_audio` entegre (AudioService); dummy .ogg dosyaları ile çalışıyor |
| `assets/animations/` | ✅ Mevcut | `lottie` entegre; dummy .json dosyaları ile çalışıyor |

---

### 25.2 Eksik / Tamamlanmamış Bileşenler ❌

#### Kritik eksikler (oyun yayınlanmadan önce zorunlu)

| Bileşen | Açıklama | Durum |
|---|---|---|
| **Release yapılandırması** | `applicationId`, keystore, app icon, ProGuard/R8 kuralları, version yönetimi yapılmamış. | Çözülüyor: `android/app/build.gradle.kts` güncellendi, `proguard-rules.pro` eklendi, `key.properties.template` oluşturuldu |
| **Gerçek Assetler** | `assets/` altındaki dummy ses ve animasyon dosyaları yerine final tasarımların eklenmesi gerekiyor. | İncelemede: `pubspec.yaml` zaten asset dizinlerini kapsıyor; gerçek içerik eklenecek |

#### Düşük öncelik / Son aşama

| Bileşen | Açıklama |
|---|---|
| **Onboarding akışı** | §12.7: 4×4 interaktif tutorial, ilk 60 saniye rehberliği. |
| **Tam erişilebilirlik** | §16: 0/1 için daire/kare şekil farklılaştırması, satır/sütun koordinatlı Semantics etiketleri. |
| **Reklam entegrasyonu** | §24: Temel oyun mekaniği tamamlanmadan eklenmemeli. |

---

### 25.3 Bilinen Teknik Borçlar

| Sorun | Konum | Çözüm |
|---|---|---|
| `assets/audio/` ve `assets/animations/` boş | pubspec.yaml bu klasörleri tanımlamış | Gerçek dosyalar eklenene kadar pubspec'ten kaldırılabilir veya dummy dosyalarla devam edilebilir |

---

### 25.5 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 2)

**Mart 2026 Oturumunun Devamında Tamamlanan Özellikler:**

1. **3 Seviyeli İpucu Sistemi**: `HintData` (message, highlights, coordinates) entity'si oluşturuldu. `GameRepositoryImpl` içinde 3 aşamalı (Region Glow -> Strategy Text -> Cell Solution) mantık kuruldu. UI katmanında `SnackBar` ve parlatma animasyonları ile entegre edildi.
2. **Statistics Refaktörü (Clean Arch)**: `ScoreRecord` entity'si istatistik modülüne taşındı. `GetScores` usecase'i ve `StatisticsCubit` oluşturuldu. `StatisticsPage` tamamen Cubit tabanlı hale getirildi ve `DifficultyBadge` kullanımıyla görselleştirildi.
3. **Core Widget Entegrasyonu**: `BinarixScaffold`, `PrimaryButton` ve `DifficultyBadge` bileşenleri `MenuPage`, `SettingsPage`, `StatisticsPage` ve `GamePage` (başlıkta `TimerWidget` ile) içerisine entegre edilerek tutarlılık sağlandı.
4. **Test Suite Genişletme**: `mocktail` ve `bloc_test` kullanılarak Statistics use case ve Cubit testleri eklendi. Toplam 10 unit testin tamamı passed durumunda.
5. **APK Derleme Onayı**: `GamePage`'deki `TimerWidget` import hatası giderildi. `flutter build apk --debug` komutuyla başarılı bir şekilde build alındığı doğrulandı. 


---

### 25.6 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 3)

**Mart 2026 — Engine Hata Düzeltme Oturumu:**

**Sorun:** Yalnızca 4×4 Kolay modda bulmaca üretiliyordu; diğer tüm boyut/zorluk kombinasyonlarında "bulmaca üretilemedi" hatası veya sonsuz yüklenme ekranı oluşuyordu.

**Kök Nedenler ve Uygulanan Düzeltmeler:**

1. **`matchesIterations(iterations, size)` — ölçeklenebilir bantlar** (`takuzu_difficulty.dart`):
   - Eski: `iterations <= 50` gibi sabit bantlar, yalnızca 4×4 için kalibre edilmişti.
   - Yeni: `scale = (size²) ÷ 16` ile bantlar grid alanıyla orantılı ölçekleniyor. 6×6→×2, 8×8→×4, vb.

2. **`uniqueOnly` parametresinin gerçekten uygulanması** (`takuzu_solver.dart`):
   - Eski: Parametre kabul edilip hiç kullanılmıyordu; solver her zaman 2 çözüm arıyordu.
   - Yeni: `_uniqueOnly` alanı; `uniqueOnly:false` → limit=1, ilk çözümde durur.

3. **Zorluk ölçümü ve benzersizlik doğrulamasının ayrılması** (`takuzu_generator.dart`):
   - Eski: Tek solver çağrısı hem `matchesIterations` hem uniqueness için kullanılıyordu. `uniqueOnly:true` ile ölçülen iterasyon sayısı bantlarla uyumsuzdu.
   - Yeni: 3a) `uniqueOnly:false` ile iterasyon ölçümü → `matchesIterations`; 3b) yalnızca Hard/Expert için `uniqueOnly:true` ile ayrı benzersizlik doğrulaması.

4. **`_maxIterations` artışı** (`takuzu_solver.dart`):
   - Eski: 500.000 — Hard/Expert büyük gridlerde benzersizlik doğrulaması için yetersizdi.
   - Yeni: 2.000.000

5. **`hitIterationLimit` ile pragmatik benzersizlik kabulü** (`takuzu_solver.dart` + `takuzu_generator.dart`):
   - `TakuzuSolveResult.hitIterationLimit` alanı eklendi.
   - 2M iterasyonda ikinci çözüm bulunamadıysa ve bulmaca çözülebiliyorsa "muhtemelen benzersiz" kabul edilir.

6. **`_isLegalAt`'ta K3 budaması** (`takuzu_solver.dart`):
   - Artık K1 (triple) ve K2 (denge) yanı sıra K3'ü (duplicate satır/sütun) de kontrol eder.
   - Büyük gridlerde gereksiz backtrack dallarını daha erken budalar.

7. **`_fillRandom`'da K2 erken budaması** (`takuzu_generator.dart`):
   - Eski: Yalnızca K1 (triple) kontrol ediliyordu; denge ihlali ancak tahta dolunca fark ediliyordu.
   - Yeni: Her hücre yerleştirmesinde K2 de kontrol ediliyor; büyük gridlerde üretim çok daha az denemeyle başarıya ulaşıyor.

---

### 25.7 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 4)

**Mart 2026 — Performans Optimizasyonu ve UI Kısıtlama Oturumu:**

1. **`_isLegalAt` kopyasız optimizasyon** (`takuzu_solver.dart`):
   - Eski: Her çağrıda `TakuzuBoard.from(board)` ile O(N) derin kopya oluşturuluyordu.
   - Yeni: Mevcut tahta üzerinde `set` → kontrol → `clear` döngüsü. Kopya yok, O(1) bit işlemi.

2. **Tek solver çağrısına geçiş** (`takuzu_generator.dart`):
   - Eski: 3a (uniqueOnly:false) + 3b (uniqueOnly:true) olmak üzere iki ayrı solver çağrısı.
   - Yeni: Tek çağrı — Easy/Medium `uniqueOnly:false`, Hard/Expert `uniqueOnly:true`. Hem zorluk ölçümü hem benzersizlik aynı sonuçtan okunur.

3. **`bestCandidate` fallback** (`takuzu_generator.dart`):
   - Hard/Expert 500 denemede benzersiz bulamazsa çözülebilir en iyi adayı döndürür, `null` yerine.

4. **`generateForIsolate` static metodu** (`takuzu_generator.dart`):
   - `compute(TakuzuGenerator.generateForIsolate, params)` ile doğrudan kullanılabilir.
   - Ayrı top-level fonksiyon ihtiyacını ortadan kaldırır.

5. **4×4/6×6 zorluk kısıtlaması** (`menu_page.dart`):
   - Grid boyutu 4 veya 6 seçildiğinde zorluk listesi `[easy, medium]` ile sınırlandı.
   - `_onGridSizeChanged`: hard/expert seçiliyken küçük grid seçilince otomatik medium'a döner.

---

### 25.8 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 5)

**Mart 2026 — 14×14 Desteğinin Geri Getirilmesi.**
> **Sıradaki Asistanlar İçin:** Lütfen `task.md` dosyasına bakarak "Release Yapılandırması", "Onboarding Akışı" ve "Erişilebilirlik" gibi son aşama maddelerine odaklanın. Gerçek asset dosyalarının eklenmesi projenin mağaza kalitesini artıracaktır.

---

### 25.9 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 6)

**Mart 2026 — Alt Navigasyon Çubuğu (Bottom Navigation Bar):**

**Değişiklik:** `MenuPage`'in alt kısmına Material Design 3 `NavigationBar` eklendi.

**Etkilenen dosya:** `lib/features/menu/presentation/pages/menu_page.dart`

**Yapılanlar:**

1. **`BinarixScaffold` → `Scaffold` geçişi:**
   - `BinarixScaffold`, `bottomNavigationBar` parametresini desteklemediğinden `MenuPage` doğrudan `Scaffold` kullanacak şekilde güncellendi.
   - `SafeArea` body içine taşındı (daha önce `BinarixScaffold` içinde yönetiliyordu).

2. **AppBar aksiyon ikonlarının kaldırılması:**
   - Üst barda yer alan istatistik ve ayarlar `IconButton`'ları silindi.
   - İstatistik ve ayarlara erişim artık yalnızca alt navigasyon üzerinden yapılıyor.

3. **`NavigationBar` eklendi (Material 3):**
   - **Sol (index 0):** İstatistik — `Icons.bar_chart_outlined` / `Icons.bar_chart_rounded`
   - **Orta (index 1):** Ana Sayfa — `Icons.home_outlined` / `Icons.home_rounded` *(her zaman seçili)*
   - **Sağ (index 2):** Ayarlar — `Icons.settings_outlined` / `Icons.settings_rounded`

4. **Navigasyon davranışı (`_onNavTap`):**
   - `index == 0` → `Navigator.pushNamed(context, AppRoutes.statistics)`
   - `index == 1` → hiçbir işlem (zaten ana sayfadasınız)
   - `index == 2` → `Navigator.pushNamed(context, AppRoutes.settings)`
   - `selectedIndex` her zaman `1` — ana sayfa aktif görünür

5. **`_onNavTap` metodu eklendi** (`_MenuPageState` içinde).

**Tasarım notu:** İstatistik ve ayarlar sayfaları kendi `Scaffold`'larını koruyor (push-based navigasyon). Geri dönüldüğünde `MenuPage` otomatik olarak ana sayfa seçili halde görünür.

---

---

### 25.10 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 7)

**Mart 2026 — Binarix+ Oyun Modu:**

**Yeni Dosyalar:**

| Dosya | İçerik |
|---|---|
| `lib/engine/game_mode.dart` | `GameMode` enum: `classic`, `plus` |
| `lib/engine/plus_constraints.dart` | `ConstraintType` (equal/different), `PlusConstraint`, `PlusConstraints`; `getHorizontal()`, `getVertical()`, `checkCell()` metodları |

**Güncellenen Dosyalar:**

| Dosya | Değişiklik |
|---|---|
| `engine/takuzu_solver.dart` | `solve()`'a `PlusConstraints? constraints` parametresi; `_isLegalAt`'a K+ kısıt kontrolü eklendi |
| `engine/takuzu_generator.dart` | `generatePlus()` + `generatePlusForIsolate()` metodları; `_buildConstraints()`, `_plusFillRatio()`, `_constraintRatio()` yardımcıları |
| `domain/entities/game_session.dart` | `gameMode` ve `constraints` alanları eklendi |
| `domain/repositories/game_repository.dart` | `generatePuzzle()`'a `gameMode` parametresi |
| `domain/usecases/generate_puzzle.dart` | `gameMode` parametresi aktarımı |
| `data/repositories/game_repository_impl.dart` | Binarix+ için `_generatePlusInIsolate` Isolate yolu; `_GeneratePlusResult` sınıfı |
| `presentation/bloc/game_event.dart` | `GameStarted`'a `gameMode` alanı |
| `presentation/bloc/game_bloc.dart` | `_generatePuzzle()`'a `gameMode` geçişi |
| `presentation/pages/game_page.dart` | `gameMode` parametresi; `session` değişkeni ile tüm state'lerde `constraints` erişimi |
| `app/routes.dart` | `gameMode` argümanını parse eder, `GamePage`'e iletir |
| `features/menu/presentation/pages/menu_page.dart` | `SegmentedButton` ile Binarix / Binarix+ mod seçimi; `_GameModeSelector` widget'ı; Binarix+'ta tüm grid boyutlarında tüm zorluklar |
| `presentation/widgets/board_widget.dart` | `PlusConstraints?` parametresi; `_ConstraintGap` ve `_VerticalConstraintRow` widget'ları ile = ve × sembolleri render |

**Binarix+ Tasarım Kararları:**

1. **Kısıt üretimi:** Çözümdeki komşu hücre değerlerine göre `=` (aynı) veya `×` (farklı) atanır. Zorluk arttıkça kısıt oranı düşer:
   - easy: %35, medium: %25, hard: %15, expert: %10

2. **Doluluk oranları (Binarix+):** Kısıtlar ekstra bilgi sağladığından görünür hücre sayısı azaltılır:
   - easy: 0.50, medium: 0.38, hard: 0.27, expert: 0.18

3. **Solver entegrasyonu:** `_isLegalAt` K+ kısıt kontrolü ekler; her hücre yerleştirildiğinde komşu kısıtlar doğrulanır.

4. **Zorluk kısıtlaması:** Binarix+ modunda 4×4/6×6 gridlerde hard/expert seçilebilir (klasik modda bu kombine yasaktı). Kısıtlar ekstra bilgi sağladığından daha az hücreyle benzersizlik elde edilir.

5. **BoardWidget gap:** Her iki modda da sabit **4dp** (`AppConstants.spacingXS`). Semboller layout'a sıfır katkısı olan `Stack/Positioned` overlay olarak çizilir; hücre boyutunu ve boşluğu hiç değiştirmez.

6. **Menü başlığı:** Mod seçimine göre "Binarix" / "Binarix+" ve buna uygun renk/altyazı gösterilir.

---

### 25.11 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 9)

**Mart 2026 — Kalem Modu Kaldırma + Binarix+ Görsel Yeniden Yapılandırma + Renk Körü Erişilebilirlik:**

**Kalem Modu Kaldırma:**

| Dosya | Değişiklik |
|---|---|
| `domain/entities/cell.dart` | `isPencil` alanı kaldırıldı |
| `domain/entities/game_session.dart` | `isPencilModeActive` alanı ve `copyWith` kaldırıldı |
| `presentation/bloc/game_event.dart` | `PencilModeToggled` sealed class kaldırıldı |
| `presentation/bloc/game_bloc.dart` | `on<PencilModeToggled>` ve `_onPencilModeToggled` kaldırıldı |
| `data/models/board_model.dart` | `pencils` alanı, `fromEntity`/`toEntity`/`toJson`/`fromJson` kaldırıldı |
| `presentation/pages/game_page.dart` | AppBar kalem modu `IconButton` kaldırıldı |

**Binarix+ Sembol Layout Yeniden Yapılandırması:**

Önceki mimari: semboller için `14dp` ekstra gap → ızgara yayılıyordu.

Yeni mimari: `Stack/Positioned` overlay — **sıfır layout katkısı:**

```dart
// board_widget.dart
// Her iki modda da sabit gap
const gap = AppConstants.spacingXS; // 4dp

// Hücre boyutu hem genişlik hem yüksekliğe göre
final cellSize = math.min(rawW, rawH).clamp(cellSizeMin, cellSizeMax);

// Sembol konumu (overlay)
final step = cellSize + gap;
// Yatay: cx = col1*step + cellSize + gap/2, cy = row1*step + cellSize/2
// Dikey:  cx = col1*step + cellSize/2,      cy = row1*step + cellSize + gap/2
Positioned(left: cx - badgeSize/2, top: cy - badgeSize/2, child: _ConstraintBadge(...))
```

**`_ConstraintBadge` Boyut Değerleri (güncel):**

| Parametre | Normal Mod | Renk Körü Modu |
|---|---|---|
| `badgeSize` çarpanı | `cellSize * 0.34` | `cellSize * 0.43` |
| Clamp aralığı | 12–22 dp | 16–28 dp |
| `fontRatio` | `0.65` | `0.75` |
| `borderWidth` | `0.8` | `1.8` |
| `borderAlpha` | `0.18` | `0.55` |
| `textAlpha` | `0.82` | `1.0` |

**Çok Boyutlu Renk Körü Erişilebilirlik (`CellWidget`):**

5 bağımsız görsel boyut — renk tek başına yeterli değil:

| Boyut | Değer = 1 | Değer = 0 |
|---|---|---|
| Renk (Wong paleti) | `#0072B2` koyu mavi | `#E69F00` turuncu |
| Font ağırlığı | `w900` (extra bold) | `w400` (regular) |
| Font boyutu | `size * 0.50` (büyük) | `size * 0.38` (küçük) |
| Köşe yarıçapı | `10dp` (yuvarlak) | `3dp` (köşeli) |
| Kenar | ince `0.5dp` | kalın `2dp` koyu |

Animate key: `ValueKey('${cell.value}_$colorBlindMode')` — mod değişince animasyon yeniden tetiklenir.

---

### 25.13 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 11)

**Mart 2026 — 'Görsel ile Paylaş' (Success Card) + Koyu Mod (Dark Mode) Kontrast İyileştirmeleri:**

**'Görsel ile Paylaş' (Success Card) Özelliği:**

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | `screenshot: ^3.0.0` paketi eklendi |
| `l10n/app_tr.arb` / `app_en.arb` | `shareMessageWithImage` dinamik metin şablonu eklendi |
| `presentation/pages/game_page.dart` | `GameWinPage`'e `board`, `constraints`, `symbolTheme` ve `colorBlindMode` aktarımı |
| `presentation/pages/game_win_page.dart` | `ScreenshotController` entegrasyonu; `_buildShareCard` ile gradyanlı, filigranlı görsel kart tasarımı; `Share.shareXFiles` ile görsel+metin birleşik paylaşım |

**Koyu Mod (Dark Mode) Kontrast & Erişilebilirlik:**

| Dosya | Değişiklik |
|---|---|
| `app/theme/app_colors.dart` | `cellZeroDark` (#2C2C2C) ve `cellEmptyDark` (#1A1A1A) eklendi |
| `presentation/widgets/cell_widget.dart` | `Brightness.dark` kontrolü; '0' rakamı için `fontWeight: FontWeight.w900` ve hafif `Shadow` (glow) efekti; dinamik `textColor` yönetimi |
| `presentation/pages/game_win_page.dart` | Paylaşım kartı gradyanı koyu modda `#1A1A1A` ➔ `#0D0D0D` olarak güncellendi; metinlere parlama efekti (`Shadow`) eklendi |

**Teknik Düzeltmeler (Build Error Fixes):**
1. **Missing Import**: `GameWinPage`'e `binarix/generated/l10n/app_localizations.dart` importu eklendi.
2. **Undefined Variable**: `CellWidget`'daki `cs` (ColorScheme) değişkeni geri yüklendi.
3. **Invalid Const**: `TextStyle` içinde `withValues` kullanımı nedeniyle oluşan `const` hataları giderildi.
4. **Sync**: `flutter pub get` ve `flutter gen-l10n` komutları çalıştırıldı.

---

## 25. Seed Sistemi ve Kampanya (Campaign) Modu

Binarix v2.1 ile birlikte oyun, rastgele üretimden deterministic (belirlenmiş) üretime geçişi sağlayan "Seed Sistemi"ni destekler hale getirilmiştir.

### 25.1 Seed Mantığı

Her bulmaca bir tam sayı (seed) üzerinden üretilir. Aynı seed ve aynı grid boyutu, her zaman aynı bulmacayı ve çözümü üretir.
- **Normal Oyun:** Rastgele bir seed (`DateTime.now()`) kullanılır.
- **Kampanya Modu:** Önceden tanımlanmış sabit seed listelerinden (`GameLevels`) çekilen değerler kullanılır.

### 25.2 GameLevels (Sabit Seviyeler)

`lib/core/constants/game_levels.dart` içinde 4x4, 6x6, 8x8 ve 10x10 boyutları için toplam **500 adet (125x4)** önceden test edilmiş seed bulunmaktadır.
- `GameLevels.getSeed(size, levelIndex)` metodu ile ilgili seviyenin seed'i çekilir.

### 25.3 İlerleme Takibi (Progress Tracking)

Oyuncuların kampanya modu ilerlemesi `SharedPreferences` üzerinde her boyut için ayrı anahtarlarda saklanır:
- `level_progress_4x4`
- `level_progress_6x6`, vb.

Oyun başarıyla tamamlandığında, eğer oturum bir kampanya oturumuysa (`isCampaign: true`), ilerleme otomatik olarak bir artırılır.

---

### 25.14 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 12)

**Mart 2026 — Seed Tabanlı Üretim & Kampanya (Bölüm) Desteği:**

| Bileşen | Değişiklik |
|---|---|
| `core/constants/game_levels.dart` | 500 adet sabit seed içeren veri yapısı oluşturuldu. |
| `domain/entities/game_session.dart` | `isCampaign` ve `campaignLevel` alanları eklendi. |
| `presentation/bloc/` | `GameStarted` event'i `StartGame` olarak yeniden adlandırıldı; kampanya mantığı eklendi. |
| `data/datasources/game_local.dart` | `getLevelProgress` ve `incrementLevelProgress` (SharedPreferences) metodları eklendi. |
| `engine/takuzu_generator.dart` | `Random` nesnesi için seed fallback (`DateTime.now`) eklendi. |
| `app/routes.dart` | URL'lerden kampanya parametrelerinin (`isCampaign`, `campaignLevel`) GamePage'e aktarımı sağlandı. |

### 25.15 Yakın Zamanda Tamamlananlar (AI Asistan Tarafından - Etap 13)

**Mart 2026 — Ana Ekran (Home) UX Revizyonu:**

1. **Navigasyon:** MD3 NavigationBar 5 ikona çıkarıldı: İstatistik - Başarımlar - Binarix - Rehber - Ayarlar.
2. **Temizlik:** Üst kısımdaki özet skor kartı kaldırıldı, dikey boşluklar optimize edildi.
3. **Grid Düzeni:** Izgara boyutları 2x3 matris yapısına (4x4...14x14) dönüştürüldü.
4. **Zorluk:** 4 zorluk seviyesi tek satıra indirildi (Expanded).
5. **Mod Görseli:** Binarix/Binarix+ seçimi alt çizgiden kurtarılarak "Steel Blue" arka planlı modern buton yapısına geçildi.

---

*Bu belge Binarix v2.1 için hazırlanmıştır. Her büyük özellik eklendiğinde güncellenmesi önerilir.*
*Logiko © 2026*
