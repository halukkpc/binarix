/// Takuzu ipucu analiz motoru.
///
/// Rehber §2 kural hiyerarşisine göre öncelik sırası:
///   0. Hata Tespiti             — yanlış yerleştirilmiş hücreyi bul
///   1. Double Kuralı            — 'XX_' / '_XX' desenleri (Direct Inference, puan=10)
///   1b. Sandwich Kuralı         — 'X_X' deseni         (Direct Inference, puan=10)
///   2. Balancing Kuralı         — kotası dolan satır/sütun (Counting Inference, puan=25)
///   3. Uniqueness Elimination   — benzersizlik kural elim. (Uniqueness Check, puan=75)
///   4. Sabit Değer Tespiti      — tüm tamamlamalarda sabit (Trial Depth-1, puan=200)
///   5. Advanced Contradiction   — çelişki analizi          (Trial Depth-N, puan=500+)
///   6. Fallback                 — çözüme bakarak ilk boş hücre
///
/// Isolate-safe: değiştirilebilir state yok, tüm fonksiyonlar top-level.
library;

import 'dart:math';

/// Strateji seviyesi.
enum HintEngineLevel {
  error,
  consecutive,
  gap,
  quota,
  uniqueness,
  constant,
  chainReaction,
  fallback,
}

/// Isolate'e gönderilecek parametreler.
class HintEngineParams {
  /// Izgara boyutu (n×n).
  final int size;

  /// Mevcut tahta: size*size düz liste, -1=boş, 0/1=dolu.
  final List<int> current;

  /// Çözüm tahtası: size*size düz liste, tümü dolu.
  final List<int> solution;

  const HintEngineParams({
    required this.size,
    required this.current,
    required this.solution,
  });
}

/// Isolate'ten dönen sonuç.
class HintEngineResult {
  final int            row;
  final int            col;

  /// Yerleştirilecek değer. Hata ipuçlarında `null`.
  final int?           value;

  final HintEngineLevel level;
  final String          message;

  /// Parlama uygulanacak satırlar.
  final List<int> hlRows;

  /// Parlama uygulanacak sütunlar.
  final List<int> hlCols;

  /// Parlama uygulanacak belirli hücreler: row * 100 + col.
  final List<int> hlCells;

  const HintEngineResult({
    required this.row,
    required this.col,
    this.value,
    required this.level,
    required this.message,
    this.hlRows  = const [],
    this.hlCols  = const [],
    this.hlCells = const [],
  });
}

// ── Isolate giriş noktası ─────────────────────────────────────────────────────

/// `compute(runHintEngine, params)` ile Isolate'te çalıştırılır.
HintEngineResult? runHintEngine(HintEngineParams p) {
  final n   = p.size;
  final cur = p.current;
  final sol = p.solution;

  int curAt(int r, int c) => cur[r * n + c];
  int solAt(int r, int c) => sol[r * n + c];

  // ── 0. HATA TESPİTİ ────────────────────────────────────────────────────────
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      final cv = curAt(r, c);
      if (cv != -1 && cv != solAt(r, c)) {
        return HintEngineResult(
          row:     r,
          col:     c,
          value:   null,
          level:   HintEngineLevel.error,
          message: 'Hatalı bir yerleşim yaptın; '
              'domino etkisi oluşmadan önce düzeltmelisin.',
          hlRows:  [r],
          hlCols:  [c],
          hlCells: [r * 100 + c],
        );
      }
    }
  }

  // ── 1a. DOUBLE KURALI — Yan yana iki aynı → uçları kapat ──────────────────
  // Rehber §2: A[i]=A[i+1]=v ⟹ A[i-1]=A[i+2]=¬v
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n - 2; c++) {
      final a = curAt(r, c);
      final b = curAt(r, c + 1);
      final d = curAt(r, c + 2);

      if (a != -1 && a == b && d == -1) {
        final forced = 1 - a;
        return HintEngineResult(
          row:     r,
          col:     c + 2,
          value:   forced,
          level:   HintEngineLevel.consecutive,
          message: 'Double Kuralı: Yan yana iki "$a" var; '
              'üçüncü yan yana aynı rakam yasak olduğundan '
              'sağına "$forced" yazılmalı.',
          hlRows:  [r],
          hlCells: [r * 100 + c, r * 100 + c + 1],
        );
      }

      if (a == -1 && b != -1 && b == d) {
        final forced = 1 - b;
        return HintEngineResult(
          row:     r,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.consecutive,
          message: 'Double Kuralı: Yan yana iki "$b" var; '
              'üçüncü yan yana aynı rakam yasak olduğundan '
              'soluna "$forced" yazılmalı.',
          hlRows:  [r],
          hlCells: [r * 100 + c + 1, r * 100 + c + 2],
        );
      }
    }
  }

  for (int c = 0; c < n; c++) {
    for (int r = 0; r < n - 2; r++) {
      final a = curAt(r, c);
      final b = curAt(r + 1, c);
      final d = curAt(r + 2, c);

      if (a != -1 && a == b && d == -1) {
        final forced = 1 - a;
        return HintEngineResult(
          row:     r + 2,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.consecutive,
          message: 'Double Kuralı: Alt alta iki "$a" var; '
              'üçüncü alt alta aynı rakam yasak olduğundan '
              'altına "$forced" yazılmalı.',
          hlCols:  [c],
          hlCells: [r * 100 + c, (r + 1) * 100 + c],
        );
      }

      if (a == -1 && b != -1 && b == d) {
        final forced = 1 - b;
        return HintEngineResult(
          row:     r,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.consecutive,
          message: 'Double Kuralı: Alt alta iki "$b" var; '
              'üçüncü alt alta aynı rakam yasak olduğundan '
              'üstüne "$forced" yazılmalı.',
          hlCols:  [c],
          hlCells: [(r + 1) * 100 + c, (r + 2) * 100 + c],
        );
      }
    }
  }

  // ── 1b. ARDIŞIKLİK KISITLAMASI — Ara Boşluk ───────────────────────────────
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n - 2; c++) {
      final a = curAt(r, c);
      final b = curAt(r, c + 1);
      final d = curAt(r, c + 2);

      if (a != -1 && b == -1 && d != -1 && a == d) {
        final forced = 1 - a;
        return HintEngineResult(
          row:     r,
          col:     c + 1,
          value:   forced,
          level:   HintEngineLevel.gap,
          // Rehber §2: Sandwich Kuralı — A[i]=A[i+2]=v ⟹ A[i+1]=¬v
          message: 'Sandwich Kuralı: İki yanı "$a" olan boşluk '
              'üç aynı bitişik rakam oluşturmamak için "$forced" olmalı.',
          hlRows:  [r],
          hlCells: [r * 100 + c, r * 100 + c + 2],
        );
      }
    }
  }

  for (int c = 0; c < n; c++) {
    for (int r = 0; r < n - 2; r++) {
      final a = curAt(r, c);
      final b = curAt(r + 1, c);
      final d = curAt(r + 2, c);

      if (a != -1 && b == -1 && d != -1 && a == d) {
        final forced = 1 - a;
        return HintEngineResult(
          row:     r + 1,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.gap,
          // Rehber §2: Sandwich Kuralı — dikey varyant
          message: 'Sandwich Kuralı: Üstü ve altı "$a" olan boşluk '
              'üç aynı bitişik rakam oluşturmamak için "$forced" olmalı.',
          hlCols:  [c],
          hlCells: [r * 100 + c, (r + 2) * 100 + c],
        );
      }
    }
  }

  // ── 2. PARİTE DENGESİ ──────────────────────────────────────────────────────
  final half = n ~/ 2;

  for (int r = 0; r < n; r++) {
    int ones = 0, zeros = 0, firstEmpty = -1;
    for (int c = 0; c < n; c++) {
      final v = curAt(r, c);
      if (v == 1) {
        ones++;
      } else if (v == 0) {
        zeros++;
      } else if (firstEmpty == -1) {
        firstEmpty = c;
      }
    }
    if (firstEmpty == -1) continue;

    if (ones == half) {
      return HintEngineResult(
        row:     r,
        col:     firstEmpty,
        value:   0,
        level:   HintEngineLevel.quota,
        // Rehber §2: Balancing (Dengeleme) Kuralı
        message: 'Balancing Kuralı: Bu satırda $half adet "1" kotası '
            'doldu; N/2=$half dengesi gereği kalan boşluklar "0" olmalı.',
        hlRows:  [r],
      );
    }
    if (zeros == half) {
      return HintEngineResult(
        row:     r,
        col:     firstEmpty,
        value:   1,
        level:   HintEngineLevel.quota,
        message: 'Balancing Kuralı: Bu satırda $half adet "0" kotası '
            'doldu; N/2=$half dengesi gereği kalan boşluklar "1" olmalı.',
        hlRows:  [r],
      );
    }
  }

  for (int c = 0; c < n; c++) {
    int ones = 0, zeros = 0, firstEmptyRow = -1;
    for (int r = 0; r < n; r++) {
      final v = curAt(r, c);
      if (v == 1) {
        ones++;
      } else if (v == 0) {
        zeros++;
      } else if (firstEmptyRow == -1) {
        firstEmptyRow = r;
      }
    }
    if (firstEmptyRow == -1) continue;

    if (ones == half) {
      return HintEngineResult(
        row:     firstEmptyRow,
        col:     c,
        value:   0,
        level:   HintEngineLevel.quota,
        message: 'Balancing Kuralı: Bu sütunda $half adet "1" kotası '
            'doldu; N/2=$half dengesi gereği kalan boşluklar "0" olmalı.',
        hlCols:  [c],
      );
    }
    if (zeros == half) {
      return HintEngineResult(
        row:     firstEmptyRow,
        col:     c,
        value:   1,
        level:   HintEngineLevel.quota,
        message: 'Balancing Kuralı: Bu sütunda $half adet "0" kotası '
            'doldu; N/2=$half dengesi gereği kalan boşluklar "1" olmalı.',
        hlCols:  [c],
      );
    }
  }

  // ── 3. BENZERSİZLİK ELİMİNASYONU (tek boş hücre) ──────────────────────────

  for (int r = 0; r < n; r++) {
    final empties = <int>[];
    for (int c = 0; c < n; c++) {
      if (curAt(r, c) == -1) empties.add(c);
    }
    if (empties.length != 1) continue;
    final emptyCol = empties[0];

    final rowVals = List.generate(n, (c) => curAt(r, c));

    for (final tryVal in [0, 1]) {
      rowVals[emptyCol] = tryVal;
      int? dupRow;
      for (int r2 = 0; r2 < n; r2++) {
        if (r2 == r) continue;
        bool full = true;
        bool same = true;
        for (int c = 0; c < n; c++) {
          final v2 = curAt(r2, c);
          if (v2 == -1) { full = false; break; }
          if (rowVals[c] != v2) same = false;
        }
        if (full && same) { dupRow = r2; break; }
      }

      if (dupRow != null) {
        rowVals[emptyCol] = -1;
        final forced = 1 - tryVal;
        return HintEngineResult(
          row:     r,
          col:     emptyCol,
          value:   forced,
          level:   HintEngineLevel.uniqueness,
          message: 'Benzersizlik Kuralı: "$tryVal" yazılsaydı bu satır '
              '${dupRow + 1}. satırla aynı olurdu; '
              'buraya "$forced" yazılmalı.',
          hlRows:  [r, dupRow],
        );
      }
      rowVals[emptyCol] = -1;
    }
  }

  for (int c = 0; c < n; c++) {
    final empties = <int>[];
    for (int r = 0; r < n; r++) {
      if (curAt(r, c) == -1) empties.add(r);
    }
    if (empties.length != 1) continue;
    final emptyRow = empties[0];

    final colVals = List.generate(n, (r) => curAt(r, c));

    for (final tryVal in [0, 1]) {
      colVals[emptyRow] = tryVal;
      int? dupCol;
      for (int c2 = 0; c2 < n; c2++) {
        if (c2 == c) continue;
        bool full = true;
        bool same = true;
        for (int r = 0; r < n; r++) {
          final v2 = curAt(r, c2);
          if (v2 == -1) { full = false; break; }
          if (colVals[r] != v2) same = false;
        }
        if (full && same) { dupCol = c2; break; }
      }

      if (dupCol != null) {
        colVals[emptyRow] = -1;
        final forced = 1 - tryVal;
        return HintEngineResult(
          row:     emptyRow,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.uniqueness,
          message: 'Benzersizlik Kuralı: "$tryVal" yazılsaydı bu sütun '
              '${dupCol + 1}. sütunla aynı olurdu; '
              'buraya "$forced" yazılmalı.',
          hlCols:  [c, dupCol],
        );
      }
      colVals[emptyRow] = -1;
    }
  }

  // ── 4. SABİT DEĞER TESPİTİ ────────────────────────────────────────────────

  for (int r = 0; r < n; r++) {
    final emptyPositions = <int>[];
    final rowVals        = List.generate(n, (c) => curAt(r, c));

    for (int c = 0; c < n; c++) {
      if (rowVals[c] == -1) emptyPositions.add(c);
    }
    if (emptyPositions.length < 2) continue;

    final currOnes    = rowVals.where((v) => v == 1).length;
    final currZeros   = rowVals.where((v) => v == 0).length;
    final onesNeeded  = half - currOnes;
    final zerosNeeded = half - currZeros;
    if (onesNeeded < 0 || zerosNeeded < 0 ||
        onesNeeded + zerosNeeded != emptyPositions.length) {
      continue;
    }

    final completeRows = _collectCompleteLines(cur, n, isRow: true, skip: r);
    final constants    = _findConstantPositions(rowVals, emptyPositions, onesNeeded, completeRows);
    for (final MapEntry(:key, :value) in constants.entries) {
      return HintEngineResult(
        row:     r,
        col:     key,
        value:   value,
        level:   HintEngineLevel.constant,
        message: 'Sabit Değer Tespiti: Bu satırdaki tüm geçerli tamamlama '
            'senaryolarında bu hücre "$value" değerini alıyor.',
        hlRows:  [r],
      );
    }
  }

  for (int c = 0; c < n; c++) {
    final emptyPositions = <int>[];
    final colVals        = List.generate(n, (r) => curAt(r, c));

    for (int r = 0; r < n; r++) {
      if (colVals[r] == -1) emptyPositions.add(r);
    }
    if (emptyPositions.length < 2) continue;

    final currOnes    = colVals.where((v) => v == 1).length;
    final currZeros   = colVals.where((v) => v == 0).length;
    final onesNeeded  = half - currOnes;
    final zerosNeeded = half - currZeros;
    if (onesNeeded < 0 || zerosNeeded < 0 ||
        onesNeeded + zerosNeeded != emptyPositions.length) {
      continue;
    }

    final completeCols = _collectCompleteLines(cur, n, isRow: false, skip: c);
    final constants    = _findConstantPositions(colVals, emptyPositions, onesNeeded, completeCols);
    for (final MapEntry(:key, :value) in constants.entries) {
      return HintEngineResult(
        row:     key,
        col:     c,
        value:   value,
        level:   HintEngineLevel.constant,
        message: 'Sabit Değer Tespiti: Bu sütundaki tüm geçerli tamamlama '
            'senaryolarında bu hücre "$value" değerini alıyor.',
        hlCols:  [c],
      );
    }
  }

  // ── 5. ZİNCİRLEME REAKSİYON / ÇIKMAZ SOKAK ANALİZİ ──────────────────────
  //
  // Her boş hücre için sırayla 0 ve 1 denenir. Deneme değeri kısıt yayılımı
  // (L1 + L2 kuralları) sonucunda bir çelişkiye yol açıyorsa, zıt değer
  // mantıksal olarak zorunludur. Oyuncuya adım adım kanıt sunulur.
  //
  // Tüm boyutlarda (6×6 – 14×14) çalışır; Isolate içinde güvenlidir.
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      if (curAt(r, c) != -1) continue;

      for (final tryVal in [0, 1]) {
        final cr = _tryChainReaction(cur, n, half, r, c, tryVal);
        if (cr == null) continue;

        final forced = 1 - tryVal;

        // Adım adım mesaj oluştur (max 3 adım + çelişki)
        // Rehber §2: Advanced Contradiction (Gelişmiş Çelişki Analizi)
        // "Bir boş hücreye tryVal koyduğumuzda diğer kurallar aracılığıyla
        //  bir çıkmaza giriyorsak, o hücreye forced konulmalıdır."
        final steps = cr.chain;
        final buf   = StringBuffer();
        buf.write('Advanced Contradiction (Gelişmiş Çelişki): '
            'Buraya "$tryVal" konulsaydı');
        if (steps.isEmpty) {
          buf.write(' hemen ');
        } else {
          buf.write(';\n');
          final shown = steps.length > 3 ? steps.sublist(0, 3) : steps;
          for (int i = 0; i < shown.length; i++) {
            final s    = shown[i];
            final ord  = _ordinal(i + 1);
            buf.write('$ord ${s.why}.\n');
          }
          if (steps.length > 3) buf.write('... (${steps.length - 3} adım daha)\n');
        }
        buf.write('→ ${cr.contradiction}\nDemek ki bu hücre "$forced" olmalı.');

        // Vurgulanan hücreler: başlangıç + zincir + çelişki noktası
        final hlCells = <int>[r * 100 + c];
        for (final s in steps.take(4)) {
          hlCells.add(s.row * 100 + s.col);
        }
        if (cr.conflictRow >= 0 && cr.conflictCol >= 0) {
          hlCells.add(cr.conflictRow * 100 + cr.conflictCol);
        }

        final hlRows = <int>{r};
        final hlCols = <int>{c};
        if (cr.conflictRow >= 0) hlRows.add(cr.conflictRow);
        if (cr.conflictCol >= 0) hlCols.add(cr.conflictCol);

        return HintEngineResult(
          row:     r,
          col:     c,
          value:   forced,
          level:   HintEngineLevel.chainReaction,
          message: buf.toString(),
          hlRows:  hlRows.toList(),
          hlCols:  hlCols.toList(),
          hlCells: hlCells,
        );
      }
    }
  }

  // ── 6. GERİ DÖNÜŞ — Çözüme bakarak ilk boş hücre ──────────────────────────
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      if (curAt(r, c) == -1) {
        final v = solAt(r, c);
        return HintEngineResult(
          row:     r,
          col:     c,
          value:   v,
          level:   HintEngineLevel.fallback,
          message: 'Stratejik analiz: Çözüm uzayını daraltarak ilerle; '
              'bu hücrenin "$v" olması gerektiğini görebilirsin.',
          hlRows:  [r],
          hlCols:  [c],
        );
      }
    }
  }

  return null;
}

// ── ZİNCİRLEME REAKSİYON — Veri yapıları ────────────────────────────────────

/// Kısıt yayılımı sırasında zorunlu kılınan bir hücre yerleşimi.
class _PropStep {
  final int    row, col, value;

  /// Oyuncuya gösterilecek kısa açıklama.
  final String why;

  const _PropStep(this.row, this.col, this.value, this.why);
}

/// Çelişki tespiti sonucu.
class _Contradiction {
  /// Oyuncuya gösterilecek açıklama.
  final String description;

  /// Çelişkinin gerçekleştiği hücre (-1 = satır/sütun düzeyi).
  final int conflictRow, conflictCol;

  const _Contradiction(this.description, this.conflictRow, this.conflictCol);
}

/// Zincirleme reaksiyon denemesinin sonucu.
class _ChainResult {
  final List<_PropStep> chain;
  final _Contradiction  contradiction;
  final int conflictRow;
  final int conflictCol;
  const _ChainResult(
    this.chain,
    this.contradiction,
    this.conflictRow,
    this.conflictCol,
  );
}

// ── ZİNCİRLEME REAKSİYON — Ana fonksiyon ────────────────────────────────────

/// [startRow,startCol] hücresine [tryVal] değeri konulduğunda kural ihlali
/// kaçınılmaz hale geliyorsa [_ChainResult] döner; aksi halde `null`.
///
/// Yayılım yalnızca L1 (ardışıklık) ve L2 (parite) kurallarını kullanır.
/// Maksimum [_kMaxPropSteps] adımda sonuçlanır (performans güvencesi).
_ChainResult? _tryChainReaction(
  List<int> baseCur,
  int       n,
  int       half,
  int       startRow,
  int       startCol,
  int       tryVal,
) {
  // Tahta kopyasını al; orijinali değiştirme.
  final board = List<int>.from(baseCur);
  final chain = <_PropStep>[];

  board[startRow * n + startCol] = tryVal;

  // Erken çelişki: başlangıç değeri zaten geçersizse
  final earlyContra = _checkContradiction(board, n, half);
  if (earlyContra != null) {
    return _ChainResult(
      chain, earlyContra,
      earlyContra.conflictRow, earlyContra.conflictCol,
    );
  }

  // Kısıt yayılım döngüsü
  const kMaxPropSteps = 200;
  for (int guard = 0; guard < kMaxPropSteps; guard++) {
    final step = _findForcedCell(board, n, half);
    if (step == null) break; // Artık zorunlu hücre yok

    board[step.row * n + step.col] = step.value;
    chain.add(step);

    final contra = _checkContradiction(board, n, half);
    if (contra != null) {
      return _ChainResult(
        chain, contra,
        contra.conflictRow, contra.conflictCol,
      );
    }
  }

  return null; // Çelişki yok
}

// ── ZİNCİRLEME REAKSİYON — Tek adımlı zorunlu hücre tespiti ────────────────

/// Her satır ve sütun için L1a → L1b → L2 → L3 kurallarını birlikte uygular.
/// Böylece aynı satır/sütundaki L3 fırsatları ayrı bir geçiş beklemeden
/// L1/L2 ile aynı anda yakalanır; zincirin daha az adımda tamamlanması sağlanır.
_PropStep? _findForcedCell(List<int> board, int n, int half) {
  int at(int r, int c) => board[r * n + c];

  // ── Satır taraması: her satır için L1a + L1b + L2 + L3 ──────────────────
  for (int r = 0; r < n; r++) {
    // L1a — "v v _" veya "_ v v"
    for (int c = 0; c < n - 2; c++) {
      final a = at(r, c), b = at(r, c + 1), d = at(r, c + 2);
      if (a != -1 && a == b && d == -1) {
        final f = 1 - a;
        return _PropStep(r, c + 2, f,
            'Satır ${r + 1}\'de "$a $a _" dizisi → (${r + 1},${c + 3}) "$f" olmak zorunda');
      }
      if (a == -1 && b != -1 && b == d) {
        final f = 1 - b;
        return _PropStep(r, c, f,
            'Satır ${r + 1}\'de "_ $b $b" dizisi → (${r + 1},${c + 1}) "$f" olmak zorunda');
      }
    }
    // L1b — "v _ v"
    for (int c = 0; c < n - 2; c++) {
      final a = at(r, c), b = at(r, c + 1), d = at(r, c + 2);
      if (a != -1 && b == -1 && d != -1 && a == d) {
        final f = 1 - a;
        return _PropStep(r, c + 1, f,
            'Satır ${r + 1}\'de "$a _ $a" dizisi → (${r + 1},${c + 2}) "$f" olmak zorunda');
      }
    }
    // L2 — Satır paritesi
    {
      int ones = 0, zeros = 0, firstEmpty = -1;
      for (int c = 0; c < n; c++) {
        final v = at(r, c);
        if (v == 1) { ones++; }
        else if (v == 0) { zeros++; }
        else if (firstEmpty == -1) { firstEmpty = c; }
      }
      if (firstEmpty != -1) {
        if (ones == half) {
          return _PropStep(r, firstEmpty, 0,
              'Satır ${r + 1}\'de "$half" adet "1" tamamlandı → kalan boşluklar "0" olmak zorunda');
        }
        if (zeros == half) {
          return _PropStep(r, firstEmpty, 1,
              'Satır ${r + 1}\'de "$half" adet "0" tamamlandı → kalan boşluklar "1" olmak zorunda');
        }
      }
    }
    // L3 — Benzersizlik (tek boş hücre)
    {
      int emptyCount = 0, emptyCol = -1;
      for (int c = 0; c < n; c++) {
        if (board[r * n + c] == -1) { emptyCount++; emptyCol = c; if (emptyCount > 1) break; }
      }
      if (emptyCount == 1) {
        for (final tryVal in [0, 1]) {
          bool dup = false;
          for (int r2 = 0; r2 < n && !dup; r2++) {
            if (r2 == r) continue;
            bool full = true, same = true;
            for (int c = 0; c < n; c++) {
              final v2 = at(r2, c);
              if (v2 == -1) { full = false; break; }
              if ((c == emptyCol ? tryVal : at(r, c)) != v2) same = false;
            }
            if (full && same) dup = true;
          }
          if (dup) {
            final f = 1 - tryVal;
            return _PropStep(r, emptyCol, f,
                'Satır ${r + 1}\'de tek boş: "$tryVal" mevcut bir satırla çakışırdı → "$f" zorunlu');
          }
        }
      }
    }
    // L4 — Sabit değer yayılımı (2–3 boş hücre, zincir içinde ucuz alt-küme)
    {
      final rowVals      = List.generate(n, (c) => board[r * n + c]);
      final empties      = [for (int c = 0; c < n; c++) if (rowVals[c] == -1) c];
      if (empties.length >= 2 && empties.length <= 3) {
        final ones       = rowVals.where((v) => v == 1).length;
        final onesNeeded = half - ones;
        final zerosNeeded= empties.length - onesNeeded;
        if (onesNeeded >= 0 && zerosNeeded >= 0) {
          final completeRows = _collectCompleteLines(board, n, isRow: true, skip: r);
          final constants    = _findConstantPositions(rowVals, empties, onesNeeded, completeRows);
          for (final MapEntry(:key, :value) in constants.entries) {
            return _PropStep(r, key, value,
                'Satır ${r + 1}\'de ${"${empties.length} boşlukta"} '
                'tek olası tamamlama: (${r + 1},${key + 1}) "$value" olmak zorunda');
          }
        }
      }
    }
  }

  // ── Sütun taraması: her sütun için L1a + L1b + L2 + L3 ──────────────────
  for (int c = 0; c < n; c++) {
    // L1a — "v v _" veya "_ v v"
    for (int r = 0; r < n - 2; r++) {
      final a = at(r, c), b = at(r + 1, c), d = at(r + 2, c);
      if (a != -1 && a == b && d == -1) {
        final f = 1 - a;
        return _PropStep(r + 2, c, f,
            'Sütun ${c + 1}\'de "$a $a _" dizisi → (${r + 3},${c + 1}) "$f" olmak zorunda');
      }
      if (a == -1 && b != -1 && b == d) {
        final f = 1 - b;
        return _PropStep(r, c, f,
            'Sütun ${c + 1}\'de "_ $b $b" dizisi → (${r + 1},${c + 1}) "$f" olmak zorunda');
      }
    }
    // L1b — "v _ v"
    for (int r = 0; r < n - 2; r++) {
      final a = at(r, c), b = at(r + 1, c), d = at(r + 2, c);
      if (a != -1 && b == -1 && d != -1 && a == d) {
        final f = 1 - a;
        return _PropStep(r + 1, c, f,
            'Sütun ${c + 1}\'de "$a _ $a" dizisi → (${r + 2},${c + 1}) "$f" olmak zorunda');
      }
    }
    // L2 — Sütun paritesi
    {
      int ones = 0, zeros = 0, firstEmptyRow = -1;
      for (int r = 0; r < n; r++) {
        final v = at(r, c);
        if (v == 1) { ones++; }
        else if (v == 0) { zeros++; }
        else if (firstEmptyRow == -1) { firstEmptyRow = r; }
      }
      if (firstEmptyRow != -1) {
        if (ones == half) {
          return _PropStep(firstEmptyRow, c, 0,
              'Sütun ${c + 1}\'de "$half" adet "1" tamamlandı → kalan boşluklar "0" olmak zorunda');
        }
        if (zeros == half) {
          return _PropStep(firstEmptyRow, c, 1,
              'Sütun ${c + 1}\'de "$half" adet "0" tamamlandı → kalan boşluklar "1" olmak zorunda');
        }
      }
    }
    // L3 — Benzersizlik (tek boş hücre)
    {
      int emptyCount = 0, emptyRow = -1;
      for (int r = 0; r < n; r++) {
        if (board[r * n + c] == -1) { emptyCount++; emptyRow = r; if (emptyCount > 1) break; }
      }
      if (emptyCount == 1) {
        for (final tryVal in [0, 1]) {
          bool dup = false;
          for (int c2 = 0; c2 < n && !dup; c2++) {
            if (c2 == c) continue;
            bool full = true, same = true;
            for (int r = 0; r < n; r++) {
              final v2 = at(r, c2);
              if (v2 == -1) { full = false; break; }
              if ((r == emptyRow ? tryVal : at(r, c)) != v2) same = false;
            }
            if (full && same) dup = true;
          }
          if (dup) {
            final f = 1 - tryVal;
            return _PropStep(emptyRow, c, f,
                'Sütun ${c + 1}\'de tek boş: "$tryVal" mevcut bir sütunla çakışırdı → "$f" zorunlu');
          }
        }
      }
    }
    // L4 — Sabit değer yayılımı (2–3 boş hücre, zincir içinde ucuz alt-küme)
    {
      final colVals      = List.generate(n, (r) => board[r * n + c]);
      final empties      = [for (int r = 0; r < n; r++) if (colVals[r] == -1) r];
      if (empties.length >= 2 && empties.length <= 3) {
        final ones       = colVals.where((v) => v == 1).length;
        final onesNeeded = half - ones;
        final zerosNeeded= empties.length - onesNeeded;
        if (onesNeeded >= 0 && zerosNeeded >= 0) {
          final completeCols = _collectCompleteLines(board, n, isRow: false, skip: c);
          final constants    = _findConstantPositions(colVals, empties, onesNeeded, completeCols);
          for (final MapEntry(:key, :value) in constants.entries) {
            return _PropStep(key, c, value,
                'Sütun ${c + 1}\'de ${"${empties.length} boşlukta"} '
                'tek olası tamamlama: (${key + 1},${c + 1}) "$value" olmak zorunda');
          }
        }
      }
    }
  }

  return null;
}

// ── ZİNCİRLEME REAKSİYON — Çelişki tespiti ──────────────────────────────────

/// Mevcut tahta durumunda herhangi bir kural ihlali varsa bunu döndürür.
/// İhlal yoksa `null` döner.
///
/// Kontrol sırası:
///   1. Ardışık üçlü (000 / 111) — satır ve sütunlar
///   2. Parite taşması (>half ones veya zeros) — satır ve sütunlar
///   3. Ölü hücre: boş hücrenin ne 0 ne 1 alabildiği durum
_Contradiction? _checkContradiction(List<int> board, int n, int half) {
  int at(int r, int c) => board[r * n + c];

  // 1. Ardışık üçlü — satır
  for (int r = 0; r < n; r++) {
    for (int c = 0; c <= n - 3; c++) {
      final v = at(r, c);
      if (v != -1 && v == at(r, c + 1) && v == at(r, c + 2)) {
        return _Contradiction(
          'Satır ${r + 1}\'de ardışık üç "$v" oluştu '
          '→ Ardışıklık Kısıtlaması ihlali',
          r, c,
        );
      }
    }
  }

  // 1. Ardışık üçlü — sütun
  for (int c = 0; c < n; c++) {
    for (int r = 0; r <= n - 3; r++) {
      final v = at(r, c);
      if (v != -1 && v == at(r + 1, c) && v == at(r + 2, c)) {
        return _Contradiction(
          'Sütun ${c + 1}\'de ardışık üç "$v" oluştu '
          '→ Ardışıklık Kısıtlaması ihlali',
          r, c,
        );
      }
    }
  }

  // 2. Parite taşması — satır
  for (int r = 0; r < n; r++) {
    int ones = 0, zeros = 0;
    for (int c = 0; c < n; c++) {
      final v = at(r, c);
      if (v == 1) {
        ones++;
      } else if (v == 0) {
        zeros++;
      }
    }
    if (ones > half) {
      return _Contradiction(
        'Satır ${r + 1}\'de "1" sayısı ${half + 1}\'e ulaştı '
        '→ Parite Dengesi ihlali',
        r, -1,
      );
    }
    if (zeros > half) {
      return _Contradiction(
        'Satır ${r + 1}\'de "0" sayısı ${half + 1}\'e ulaştı '
        '→ Parite Dengesi ihlali',
        r, -1,
      );
    }
  }

  // 2. Parite taşması — sütun
  for (int c = 0; c < n; c++) {
    int ones = 0, zeros = 0;
    for (int r = 0; r < n; r++) {
      final v = at(r, c);
      if (v == 1) {
        ones++;
      } else if (v == 0) {
        zeros++;
      }
    }
    if (ones > half) {
      return _Contradiction(
        'Sütun ${c + 1}\'de "1" sayısı ${half + 1}\'e ulaştı '
        '→ Parite Dengesi ihlali',
        -1, c,
      );
    }
    if (zeros > half) {
      return _Contradiction(
        'Sütun ${c + 1}\'de "0" sayısı ${half + 1}\'e ulaştı '
        '→ Parite Dengesi ihlali',
        -1, c,
      );
    }
  }

  // 3. Ölü hücre: boş ama hiçbir değer yerleştirilemez
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      if (at(r, c) != -1) continue;
      final can0 = _canPlace(board, n, r, c, 0, half);
      final can1 = _canPlace(board, n, r, c, 1, half);
      if (!can0 && !can1) {
        return _Contradiction(
          'Hücre (${r + 1},${c + 1}) ne "0" ne de "1" alabilir '
          '→ çözümsüz çıkmaz oluştu',
          r, c,
        );
      }
    }
  }

  return null;
}

// ── ZİNCİRLEME REAKSİYON — Anlık yerleştirme kontrolü ───────────────────────

/// [v] değeri (r,c) hücresine konulduğunda *anlık* kural ihlali oluşur mu?
///
/// Kontroller:
///   - Satır/sütunda ardışık üçlü
///   - Satır/sütun parite taşması
bool _canPlace(List<int> board, int n, int r, int c, int v, int half) {
  // Geçici yerleştir
  final old = board[r * n + c];
  board[r * n + c] = v;

  bool ok = true;

  // Satır ardışık üçlü kontrolü (etkilenen 3 pencere)
  for (int start = (c - 2).clamp(0, n - 3);
       start <= c.clamp(0, n - 3) && ok;
       start++) {
    if (board[r * n + start] == v &&
        board[r * n + start + 1] == v &&
        board[r * n + start + 2] == v) {
      ok = false;
    }
  }

  // Sütun ardışık üçlü kontrolü
  for (int start = (r - 2).clamp(0, n - 3);
       start <= r.clamp(0, n - 3) && ok;
       start++) {
    if (board[start * n + c] == v &&
        board[(start + 1) * n + c] == v &&
        board[(start + 2) * n + c] == v) {
      ok = false;
    }
  }

  // Satır parite taşması
  if (ok) {
    int cnt = 0;
    for (int cc = 0; cc < n; cc++) {
      if (board[r * n + cc] == v) cnt++;
    }
    if (cnt > half) ok = false;
  }

  // Sütun parite taşması
  if (ok) {
    int cnt = 0;
    for (int rr = 0; rr < n; rr++) {
      if (board[rr * n + c] == v) cnt++;
    }
    if (cnt > half) ok = false;
  }

  // Geri al
  board[r * n + c] = old;
  return ok;
}

// ── Mesaj yardımcısı ─────────────────────────────────────────────────────────

/// Adım sırası için Unicode dairesel rakam (① ② ③ ...).
String _ordinal(int n) {
  const symbols = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧'];
  return n <= symbols.length ? symbols[n - 1] : '($n)';
}

// ── SABİT DEĞER TESPİTİ — Yardımcılar ───────────────────────────────────────

List<List<int>> _collectCompleteLines(
  List<int> cur,
  int       n, {
  required bool isRow,
  required int  skip,
}) {
  final result = <List<int>>[];
  for (int i = 0; i < n; i++) {
    if (i == skip) continue;
    final vals = <int>[];
    bool full  = true;
    for (int j = 0; j < n; j++) {
      final v = isRow ? cur[i * n + j] : cur[j * n + i];
      if (v == -1) { full = false; break; }
      vals.add(v);
    }
    if (full) result.add(vals);
  }
  return result;
}

/// Bir satır/sütunun tüm geçerli tamamlamalarını inceler ve her boş pozisyon
/// için tüm tamamlamalarda aynı değer varsa o değeri döner.
///
/// Eski sabit-50 sınırının yerine geçer. Artık:
///   • Aday kalmayınca (tüm pozisyonlar elenince) erken çıkar — gereksiz
///     tamamlama üretmez.
///   • 2000 tamamlama güvenlik sınırı büyük tablolarda sonsuz döngüyü engeller.
///
/// Dönüş: {pozisyon → zorunlu_değer} (boş ise sabit değer yok demektir).
Map<int, int> _findConstantPositions(
  List<int>       vals,
  List<int>       empties,
  int             onesNeeded,
  List<List<int>> completeLines,
) {
  if (empties.isEmpty) return {};

  // candidates[i]: -2=henüz görülmedi, -1=elendi, ≥0=zorunlu değer adayı
  final candidates = List<int>.filled(empties.length, -2);
  int activeCount  = empties.length; // henüz elenmemiş pozisyon sayısı
  int checked      = 0;             // geçerli tamamlama sayısı

  void explore(int idx, int onesLeft) {
    if (activeCount == 0 || checked >= 2000) return;

    if (idx == empties.length) {
      // Mevcut tamamlama mevcut tam satırlardan biriyle aynıysa geçersiz.
      for (final line in completeLines) {
        if (_listsEqual(vals, line)) return;
      }
      checked++;
      for (int i = 0; i < empties.length; i++) {
        if (candidates[i] == -1) continue;
        final v = vals[empties[i]];
        if (candidates[i] == -2) {
          candidates[i] = v; // ilk tamamlama: değeri kaydet
        } else if (candidates[i] != v) {
          candidates[i] = -1; // farklı değer → bu pozisyon sabit değil
          activeCount--;
          if (activeCount == 0) return;
        }
      }
      return;
    }

    final pos       = empties[idx];
    final remaining = empties.length - idx;
    final zerosLeft = remaining - onesLeft;

    if (zerosLeft > 0) {
      vals[pos] = 0;
      if (!_tripleAtPos(vals, pos)) explore(idx + 1, onesLeft);
      vals[pos] = -1;
    }
    if (onesLeft > 0) {
      vals[pos] = 1;
      if (!_tripleAtPos(vals, pos)) explore(idx + 1, onesLeft - 1);
      vals[pos] = -1;
    }
  }

  explore(0, onesNeeded);

  if (checked == 0) return {}; // Hiç geçerli tamamlama yok

  return {
    for (int i = 0; i < empties.length; i++)
      if (candidates[i] >= 0) empties[i]: candidates[i],
  };
}

bool _tripleAtPos(List<int> vals, int pos) {
  final n = vals.length;
  final v = vals[pos];
  if (v == -1) return false;

  if (pos >= 2 &&
      vals[pos - 1] != -1 &&
      vals[pos - 2] != -1 &&
      vals[pos - 1] == v &&
      vals[pos - 2] == v) {
    return true;
  }

  if (pos >= 1 &&
      pos < n - 1 &&
      vals[pos - 1] != -1 &&
      vals[pos + 1] != -1 &&
      vals[pos - 1] == v &&
      vals[pos + 1] == v) {
    return true;
  }

  if (pos < n - 2 &&
      vals[pos + 1] != -1 &&
      vals[pos + 2] != -1 &&
      vals[pos + 1] == v &&
      vals[pos + 2] == v) {
    return true;
  }

  return false;
}

bool _listsEqual(List<int> a, List<int> b) {
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// ── MANTIKSAL ÇÖZÜLEBİLİRLİK DOĞRULAMASI ────────────────────────────────────

/// Bulmacayı salt insan mantığıyla (L1–L5) simüle eder.
/// [solvable]: hiç fallback gerekmeden çözülebildi mi.
/// [levelsUsed]: çözüm boyunca kullanılan hint seviyeleri.
({bool solvable, Set<HintEngineLevel> levelsUsed}) analyzeLogicDepth(
  List<int> puzzle,
  List<int> solution,
  int size,
) {
  final current    = List<int>.from(puzzle);
  final levelsUsed = <HintEngineLevel>{};
  while (current.contains(-1)) {
    final result = runHintEngine(HintEngineParams(
      size: size, current: current, solution: solution,
    ));
    if (result == null || result.level == HintEngineLevel.fallback) {
      return (solvable: false, levelsUsed: levelsUsed);
    }
    if (result.value == null) return (solvable: false, levelsUsed: levelsUsed);
    levelsUsed.add(result.level);
    current[result.row * size + result.col] = result.value!;
  }
  return (solvable: true, levelsUsed: levelsUsed);
}

/// Kolaylık sarmalayıcı: yalnızca çözülebilirliği kontrol eder.
bool isLogicSolvable(List<int> puzzle, List<int> solution, int size) =>
    analyzeLogicDepth(puzzle, solution, size).solvable;

// ── BASİT İPUCU — Oyun içi "İpucu" butonu için ──────────────────────────────
//
// Yukarıdaki kural hiyerarşisi (runHintEngine) sadece bulmaca üretimindeki
// mantıksal çözülebilirlik kontrolü (analyzeLogicDepth) için kullanılır.
// Oyuncuya gösterilen ipucu artık kural mesajı içermiyor; bunun yerine
// rastgele olmayan ama basit bir kriter ("yan yana iki aynı rakam → boş
// uca zıt değer") ile bir hücre seçer; bu desen tahtada yoksa rastgele bir
// boş hücreye çözümden doğru değer yazılır.

final Random _simpleHintRng = Random();

/// Basit ipucu sonucu — yalnızca hangi hücreye hangi değerin yazılacağını taşır.
class SimpleHintResult {
  final int row;
  final int col;
  final int value;
  const SimpleHintResult(this.row, this.col, this.value);
}

/// `compute(findSimpleHint, params)` ile Isolate'te çalıştırılır.
SimpleHintResult? findSimpleHint(HintEngineParams p) {
  final n   = p.size;
  final cur = p.current;
  final sol = p.solution;

  int curAt(int r, int c) => cur[r * n + c];

  // "XX_" / "_XX" deseni — yan yana iki aynı rakam, boş uca zıt değer zorunlu.
  final candidates = <SimpleHintResult>[];

  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n - 2; c++) {
      final a = curAt(r, c);
      final b = curAt(r, c + 1);
      final d = curAt(r, c + 2);
      if (a != -1 && a == b && d == -1) {
        candidates.add(SimpleHintResult(r, c + 2, 1 - a));
      }
      if (a == -1 && b != -1 && b == d) {
        candidates.add(SimpleHintResult(r, c, 1 - b));
      }
    }
  }

  for (int c = 0; c < n; c++) {
    for (int r = 0; r < n - 2; r++) {
      final a = curAt(r, c);
      final b = curAt(r + 1, c);
      final d = curAt(r + 2, c);
      if (a != -1 && a == b && d == -1) {
        candidates.add(SimpleHintResult(r + 2, c, 1 - a));
      }
      if (a == -1 && b != -1 && b == d) {
        candidates.add(SimpleHintResult(r, c, 1 - b));
      }
    }
  }

  if (candidates.isNotEmpty) {
    return candidates[_simpleHintRng.nextInt(candidates.length)];
  }

  // Desen yoksa: rastgele bir boş hücreye çözümden doğru değer yazılır.
  final empties = <int>[];
  for (int r = 0; r < n; r++) {
    for (int c = 0; c < n; c++) {
      if (curAt(r, c) == -1) empties.add(r * n + c);
    }
  }
  if (empties.isEmpty) return null;

  final pos = empties[_simpleHintRng.nextInt(empties.length)];
  final row = pos ~/ n;
  final col = pos % n;
  return SimpleHintResult(row, col, sol[pos]);
}
