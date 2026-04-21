/// Uygulama genelinde kullanılan enum tanımları.
library;

/// Başarım kategorileri.
enum AchievementCategory {
  basic,
  perfection,
  speed,
  quantity,
  binaryPlus,
  secret,
}

/// Hücre içi sembol teması.
///
/// | Değer      | 1 (bir)            | 0 (sıfır)              |
/// |------------|--------------------|------------------------|
/// | zeroOne    | '1'                | '0'                    |
/// | sunMoon    | Icons.wb_sunny     | Icons.brightness_2     |
/// | blackWhite | Icons.circle       | Icons.circle_outlined  |
/// | ox         | 'O'                | 'X'                    |
enum GameSymbolTheme {
  zeroOne,
  sunMoon,
  blackWhite,
  ox,
}
