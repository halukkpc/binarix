import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:binarix/generated/l10n/app_localizations.dart';

import 'package:binarix/engine/plus_constraints.dart';

/// 3 adımlı klasik ve 4 adımlı Binary+ etkileşimli öğreticileri yönetir.
class TutorialManager {
  static const _keyCompleted     = 'isTutorialCompleted';
  static const _keyPlusCompleted = 'isBinaryPlusTutorialCompleted';

  // ── Kalıcılık — Klasik ────────────────────────────────
  static bool isCompleted(SharedPreferences prefs) =>
      prefs.getBool(_keyCompleted) ?? false;

  static Future<void> markCompleted(SharedPreferences prefs) =>
      prefs.setBool(_keyCompleted, true);

  // ── Kalıcılık — Binary+ ───────────────────────────────
  static bool isPlusCompleted(SharedPreferences prefs) =>
      prefs.getBool(_keyPlusCompleted) ?? false;

  static Future<void> markPlusCompleted(SharedPreferences prefs) =>
      prefs.setBool(_keyPlusCompleted, true);

  // ── Klasik Tutorial ────────────────────────────────────
  /// [rowKey0] / [rowKey1]: BoardWidget içindeki 0. ve 1. satır Row'larının
  /// anahtarları. tutorial_coach_mark bu anahtarları doğrudan kullanarak
  /// spotlight'ı piksel-mükemmel konumlandırır.
  static TutorialCoachMark build({
    required GlobalKey        rowKey0,
    required GlobalKey        rowKey1,
    required AppLocalizations l10n,
    required VoidCallback     onFinish,
    required VoidCallback     onSkip,
  }) {
    return TutorialCoachMark(
      targets:       _buildTargets(rowKey0: rowKey0, rowKey1: rowKey1, l10n: l10n),
      colorShadow:   Colors.black,
      opacityShadow: 0.8,
      paddingFocus:  6,
      onFinish:      onFinish,
      onSkip:        () { onSkip(); return true; },
    );
  }

  // ── Binary+ Tutorial ───────────────────────────────────
  /// [gridKey]: BoardWidget içindeki SizedBox(gridSide×gridSide)'a atanan
  /// anahtar. Gerçek grid sınırlarını doğrudan okur; centering hatası olmaz.
  static TutorialCoachMark buildPlus({
    required GlobalKey        gridKey,
    required int              gridSize,
    required PlusConstraints  constraints,
    required AppLocalizations l10n,
    required VoidCallback     onFinish,
    required VoidCallback     onSkip,
  }) {
    return TutorialCoachMark(
      targets:       _buildPlusTargets(
        gridKey:     gridKey,
        gridSize:    gridSize,
        constraints: constraints,
        l10n:        l10n,
      ),
      colorShadow:   Colors.black,
      opacityShadow: 0.8,
      paddingFocus:  6,
      onFinish:      onFinish,
      onSkip:        () { onSkip(); return true; },
    );
  }

  /// Eğiticiyi UI render işlemi tamamlandıktan sonra güvenli bir şekilde gösterir.
  /// Ekranın siyah katmanda takılı kalma (stuck overlay) sorununu önlemek için 
  /// [WidgetsBinding] kullanır.
  static void show(BuildContext context, TutorialCoachMark tutorial) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tutorial.show(context: context);
    });
  }

  // ── Klasik Adımlar ─────────────────────────────────────
  static List<TargetFocus> _buildTargets({
    required GlobalKey        rowKey0,
    required GlobalKey        rowKey1,
    required AppLocalizations l10n,
  }) {
    final box0 = rowKey0.currentContext?.findRenderObject() as RenderBox?;
    final box1 = rowKey1.currentContext?.findRenderObject() as RenderBox?;

    // Adım 3 için iki satırın birleşik targetPosition'ı
    final rows01 = _combinedPosition(rowKey0, rowKey1);

    // Her adım için hedefin ekrandaki konumundan dinamik balon hizalaması
    final step1Align = _alignFromBox(box0);
    final step2Align = _alignFromBox(box1);
    final step3Align = rows01 != null
        ? _alignForCenterY(rows01.offset.dy + rows01.size.height / 2)
        : step1Align;

    return [
      // ── Adım 1: İlk satır — keyTarget ───────────────
      TargetFocus(
        identify:        'step_1',
        keyTarget:       rowKey0,
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step1Align,
            builder: (ctx, _) => _StepCard(
              step:  '1 / 3',
              title: l10n.tutorial_step_1_title,
              desc:  l10n.tutorial_step_1_desc,
              next:  l10n.tutorialNext,
              skip:  l10n.tutorialSkip,
            ),
          ),
        ],
      ),

      // ── Adım 2: İkinci satır — keyTarget ────────────
      TargetFocus(
        identify:        'step_2',
        keyTarget:       rowKey1,
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step2Align,
            builder: (ctx, _) => _StepCard(
              step:  '2 / 3',
              title: l10n.tutorial_step_2_title,
              desc:  l10n.tutorial_step_2_desc,
              next:  l10n.tutorialNext,
              skip:  l10n.tutorialSkip,
            ),
          ),
        ],
      ),

      // ── Adım 3: İlk iki satır birlikte — targetPosition ─
      TargetFocus(
        identify:        'step_3',
        keyTarget:       rows01 == null ? rowKey0 : null,
        targetPosition:  rows01,
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step3Align,
            builder: (ctx, _) => _StepCard(
              step:   '3 / 3',
              title:  l10n.tutorial_step_3_title,
              desc:   l10n.tutorial_step_3_desc,
              next:   l10n.tutorialFinish,
              skip:   l10n.tutorialSkip,
              isLast: true,
            ),
          ),
        ],
      ),
    ];
  }

  // ── Binary+ Adımları ───────────────────────────────────
  static List<TargetFocus> _buildPlusTargets({
    required GlobalKey        gridKey,
    required int              gridSize,
    required PlusConstraints  constraints,
    required AppLocalizations l10n,
  }) {
    final ctx = gridKey.currentContext;
    if (ctx == null) return [];
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return [];

    // gridKey, SizedBox(gridSide×gridSide)'a atandığından origin ve size
    // doğrudan gerçek grid sınırlarını verir. Centering offset hesabı yok.
    final origin   = box.localToGlobal(Offset.zero);
    final gridSide = box.size.width;

    const gap      = 4.0;
    final n        = gridSize;
    final cellSize = (gridSide - gap * (n - 1)) / n;
    final step     = cellSize + gap;

    final boardSize   = Size(gridSide, gridSide);
    final boardOffset = Offset(origin.dx, origin.dy);

    // ── Kısıt konumlarını hesapla ─────────────────────
    final equalC = constraints.items
        .where((c) => c.type == ConstraintType.equal)
        .firstOrNull;
    final diffC  = constraints.items
        .where((c) => c.type == ConstraintType.different)
        .firstOrNull;

    final equalArea = equalC != null
        ? _constraintArea(equalC, cellSize, step, origin.dx, origin.dy)
        : null;
    final diffArea  = diffC  != null
        ? _constraintArea(diffC,  cellSize, step, origin.dx, origin.dy)
        : null;

    // Adım 4: = ve × birleşik alanı
    TargetPosition step4Target;
    if (equalArea != null && diffArea != null) {
      final minX = math.min(equalArea.offset.dx, diffArea.offset.dx);
      final minY = math.min(equalArea.offset.dy, diffArea.offset.dy);
      final maxX = math.max(
          equalArea.offset.dx + equalArea.size.width,
          diffArea.offset.dx  + diffArea.size.width);
      final maxY = math.max(
          equalArea.offset.dy + equalArea.size.height,
          diffArea.offset.dy  + diffArea.size.height);
      step4Target = TargetPosition(Size(maxX - minX, maxY - minY), Offset(minX, minY));
    } else {
      step4Target = TargetPosition(boardSize, boardOffset);
    }

    // Dinamik balon hizalaması — her adım için hedefin ekran konumuna göre
    final step1Align = _alignFromBox(box);
    final step2Align = equalArea != null
        ? _alignForCenterY(equalArea.offset.dy + equalArea.size.height / 2)
        : step1Align;
    final step3Align = diffArea != null
        ? _alignForCenterY(diffArea.offset.dy + diffArea.size.height / 2)
        : step1Align;
    final step4Align = _alignForCenterY(
        step4Target.offset.dy + step4Target.size.height / 2);

    return [
      // ── Adım 1: Tüm tahta — keyTarget ───────────────
      TargetFocus(
        identify:        'plus_step_1',
        keyTarget:       gridKey,
        shape:           ShapeLightFocus.RRect,
        radius:          12,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step1Align,
            builder: (ctx, _) => _StepCard(
              step:  '1 / 4',
              title: l10n.tutorial_plus_step_1_title,
              desc:  l10n.tutorial_plus_step_1_desc,
              next:  l10n.tutorialNext,
              skip:  l10n.tutorialSkip,
            ),
          ),
        ],
      ),

      // ── Adım 2: = sembolü ve iki hücresi ─────────────
      TargetFocus(
        identify:        'plus_step_2',
        targetPosition:  equalArea != null
            ? TargetPosition(equalArea.size, equalArea.offset)
            : TargetPosition(boardSize, boardOffset),
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step2Align,
            builder: (ctx, _) => _StepCard(
              step:  '2 / 4',
              title: l10n.tutorial_plus_step_2_title,
              desc:  l10n.tutorial_plus_step_2_desc,
              next:  l10n.tutorialNext,
              skip:  l10n.tutorialSkip,
            ),
          ),
        ],
      ),

      // ── Adım 3: × sembolü ve iki hücresi ─────────────
      TargetFocus(
        identify:        'plus_step_3',
        targetPosition:  diffArea != null
            ? TargetPosition(diffArea.size, diffArea.offset)
            : TargetPosition(boardSize, boardOffset),
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step3Align,
            builder: (ctx, _) => _StepCard(
              step:  '3 / 4',
              title: l10n.tutorial_plus_step_3_title,
              desc:  l10n.tutorial_plus_step_3_desc,
              next:  l10n.tutorialNext,
              skip:  l10n.tutorialSkip,
            ),
          ),
        ],
      ),

      // ── Adım 4: = ve × birlikte ───────────────────────
      TargetFocus(
        identify:        'plus_step_4',
        targetPosition:  step4Target,
        shape:           ShapeLightFocus.RRect,
        radius:          8,
        enableTargetTab: true,
        contents: [
          TargetContent(
            align:   step4Align,
            builder: (ctx, _) => _StepCard(
              step:   '4 / 4',
              title:  l10n.tutorial_plus_step_4_title,
              desc:   l10n.tutorial_plus_step_4_desc,
              next:   l10n.tutorialFinish,
              skip:   l10n.tutorialSkip,
              isLast: true,
            ),
          ),
        ],
      ),
    ];
  }

  // ── Hizalama yardımcıları ──────────────────────────────

  /// Hedefin merkez Y koordinatına göre balon konumu belirler.
  /// Ekranın üst yarısındaki hedefler için balon aşağıya (bottom),
  /// alt yarısındaki hedefler için yukarıya (top) konumlandırılır.
  static ContentAlign _alignForCenterY(double centerY, {double threshold = 380.0}) =>
      centerY > threshold ? ContentAlign.top : ContentAlign.bottom;

  /// Bir RenderBox'ın merkez Y koordinatından balon hizalaması hesaplar.
  static ContentAlign _alignFromBox(RenderBox? box, {double threshold = 380.0}) {
    if (box == null) return ContentAlign.bottom;
    final origin  = box.localToGlobal(Offset.zero);
    final centerY = origin.dy + box.size.height / 2;
    return _alignForCenterY(centerY, threshold: threshold);
  }

  // ── Konum yardımcıları ─────────────────────────────────

  /// İki satır Row'unun RenderBox'larından birleşik [TargetPosition] hesaplar.
  static TargetPosition? _combinedPosition(GlobalKey key0, GlobalKey key1) {
    final box0 = key0.currentContext?.findRenderObject() as RenderBox?;
    final box1 = key1.currentContext?.findRenderObject() as RenderBox?;
    if (box0 == null || box1 == null) return null;

    final o0 = box0.localToGlobal(Offset.zero);
    final o1 = box1.localToGlobal(Offset.zero);

    final minX = math.min(o0.dx, o1.dx);
    final minY = math.min(o0.dy, o1.dy);
    final maxX = math.max(o0.dx + box0.size.width,  o1.dx + box1.size.width);
    final maxY = math.max(o0.dy + box0.size.height, o1.dy + box1.size.height);

    return TargetPosition(Size(maxX - minX, maxY - minY), Offset(minX, minY));
  }

  /// Bir kısıt için iki hücreyi kapsayan dikdörtgen alanı hesaplar.
  static _ConstraintArea _constraintArea(
    PlusConstraint c,
    double         cellSize,
    double         step,
    double         gridOriginX,
    double         gridOriginY,
  ) {
    final double x    = gridOriginX + c.col1 * step;
    final double y    = gridOriginY + c.row1 * step;
    final Size   size = c.isHorizontal
        ? Size(cellSize * 2 + 4.0, cellSize)
        : Size(cellSize, cellSize * 2 + 4.0);
    return _ConstraintArea(size: size, offset: Offset(x, y));
  }
}

// ── Yardımcı veri sınıfı ──────────────────────────────────────

class _ConstraintArea {
  final Size   size;
  final Offset offset;
  const _ConstraintArea({required this.size, required this.offset});
}

// ── İçerik kartı ──────────────────────────────────────────────

// Disleksi dostu metin davranışı: her text widget'ında tutarlı uygulanan sabit.
const _kTextHeightBehavior = TextHeightBehavior(
  applyHeightToFirstAscent: false,
  applyHeightToLastDescent: false,
  leadingDistribution:      TextLeadingDistribution.even,
);

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final String desc;
  final String next;
  final String skip;
  final bool   isLast;

  const _StepCard({
    required this.step,
    required this.title,
    required this.desc,
    required this.next,
    required this.skip,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding:     const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        color:        cs.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Adım numarası
          Text(
            step,
            textHeightBehavior: _kTextHeightBehavior,
            style: TextStyle(
              fontSize:            11,
              fontWeight:          FontWeight.w600,
              color:               cs.primary.withValues(alpha: 0.7),
              letterSpacing:       1.2,
              leadingDistribution: TextLeadingDistribution.even,
              height:              1.2,
            ),
          ),
          const SizedBox(height: 6),

          // Başlık
          FittedBox(
            fit:       BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              textHeightBehavior: _kTextHeightBehavior,
              style: TextStyle(
                fontSize:            17,
                fontWeight:          FontWeight.w800,
                color:               cs.onSurface,
                leadingDistribution: TextLeadingDistribution.even,
                height:              1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Açıklama: SizedBox(280) → text wraps at known width, FittedBox
          // sadece gerçekten taşarsa küçültür. maxLines: 3 ile kesilir.
          FittedBox(
            fit:       BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 280,
              child: Text(
                desc,
                maxLines:           3,
                overflow:           TextOverflow.ellipsis,
                textHeightBehavior: _kTextHeightBehavior,
                style: TextStyle(
                  fontSize:            20,
                  fontWeight:          FontWeight.bold,
                  color:               cs.onSurface.withValues(alpha: 0.75),
                  leadingDistribution: TextLeadingDistribution.even,
                  height:              1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Butonlar
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (!isLast)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: cs.onSurface.withValues(alpha: 0.45),
                    padding:        const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: null,
                  child: FittedBox(
                    child: Text(
                      skip,
                      textHeightBehavior: _kTextHeightBehavior,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                onPressed: null,
                child: FittedBox(
                  child: Text(
                    next,
                    textHeightBehavior: _kTextHeightBehavior,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
