/// Uygulama genelinde kullanılan sabitler.
abstract final class AppConstants {
  // ── Izgara ──────────────────────────────────────────────
  static const int minGridSize  = 4;
  static const int maxGridSize  = 14;
  static const int defaultGridSize = 8;

  static const List<int> availableGridSizes = [4, 6, 8, 10, 12, 14];

  // ── Spacing (8dp sistemi) ────────────────────────────────
  static const double spacingXS  = 4.0;
  static const double spacingS   = 8.0;
  static const double spacingM   = 16.0;
  static const double spacingL   = 24.0;
  static const double spacingXL  = 32.0;
  static const double spacingXXL = 48.0;

  // ── Border radius ────────────────────────────────────────
  static const double radiusS  = 4.0;
  static const double radiusM  = 8.0;
  static const double radiusL  = 16.0;
  static const double radiusXL = 24.0;

  // ── Hücre boyutları ──────────────────────────────────────
  static const double cellSizeMin = 28.0;
  static const double cellSizeMax = 56.0;

  // ── Animasyon süreleri ───────────────────────────────────
  static const Duration durationFast   = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow   = Duration(milliseconds: 600);

  // ── Oyun ────────────────────────────────────────────────
  static const int maxUndoSteps = 30;
  static const int hintPenaltySeconds = 30;
  static const int scorePerfectBonus  = 500;
}
