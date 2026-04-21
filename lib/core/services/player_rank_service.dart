/// Açılan başarım sayısına göre kullanıcıya unvan atar.
///
/// 60 başarım → 100 unvan eşlemesi:
///   rankIndex = (unlockedCount * 99) ~/ 60
/// Böylece 0→ index 0, 30→ index 49, 60→ index 99 olur.
abstract final class PlayerRankService {
  /// [unlockedCount] kadar başarım açılmışken kullanıcının unvanı.
  static String rankFor(int unlockedCount) {
    final clamped = unlockedCount.clamp(0, 60);
    final index = clamped >= 60 ? 99 : (clamped * 99) ~/ 60;
    return _ranks[index];
  }

  /// Bir sonraki unvana kaç başarım gerektiğini döndürür.
  /// Maksimum ranksa -1 döner.
  static int achievementsToNextRank(int unlockedCount) {
    if (unlockedCount >= 60) return -1;
    final currentIndex = (unlockedCount * 99) ~/ 60;
    // Bir sonraki rank index'ini bulana kadar sayacı artır
    for (int n = unlockedCount + 1; n <= 60; n++) {
      final nextIndex = n >= 60 ? 99 : (n * 99) ~/ 60;
      if (nextIndex > currentIndex) return n - unlockedCount;
    }
    return -1;
  }

  // ── 100 Unvan Listesi ──────────────────────────────────────────────────────
  //
  //  0– 9 : Başlangıç seviyesi
  // 10–19 : Gelişiyor
  // 20–29 : İlk adımlar
  // 30–39 : Orta başlangıç
  // 40–49 : Orta seviye
  // 50–59 : Usta adayı
  // 60–69 : Şampiyon
  // 70–79 : Sihirbaz
  // 80–89 : Bilge
  // 90–99 : Efsane

  static const List<String> _ranks = [
    // ── 0–9  Başlangıç ───────────────────────────────────────────────────────
    'Çaylak',
    'Bit Yabancısı',
    'Meraklı',
    'Izgaraya Yeni',
    'Bit Öğrencisi',
    'İkili Acemi',
    'Sayı Arayışçısı',
    'Mantık Çırağı',
    'Deneme Tahtası',
    'Işıklanmakta',

    // ── 10–19  Gelişiyor ──────────────────────────────────────────────────────
    'Kurala Alışan',
    'Bit Kaşifi',
    'İkili Şakirt',
    'Acemi Çözücü',
    'Sayı Öğrencisi',
    'Mantık Üretici',
    'Izgara Adayı',
    'Hamle Yapan',
    'Kafayı Takan',
    'Tekrar Deneyen',

    // ── 20–29  İlk Adımlar ───────────────────────────────────────────────────
    'Bit Toplayıcı',
    'Izgara Çırağı',
    'Çözüm Peşinde',
    'Zeki Aday',
    'Hesapçı',
    'Düzen Kuran',
    'Satır Dolduran',
    'İkili Gezgin',
    'Sıralayıcı',
    'Mantık Ekici',

    // ── 30–39  Orta Başlangıç ─────────────────────────────────────────────────
    'Bit Ekici',
    'Izgara Gezgini',
    'Kuralı Bilen',
    'İkili Düşünür',
    'Çözüm Üretici',
    'Mantık Yürütücü',
    'Sayı Dokuyan',
    'Hesaplı Hamle',
    'Örüntü Arayıcı',
    'Sistemi Anlayan',

    // ── 40–49  Orta Seviye ────────────────────────────────────────────────────
    'Bit Zanaatkârı',
    'Izgara Zanaatkârı',
    'İkili Zanaatkâr',
    'Mantık Zanaatkârı',
    'Çözüm Zanaatkârı',
    'Örüntü Bilen',
    'Sayı Bilen',
    'Hızlı Düşünen',
    'Derin Bakışlı',
    'Seri Üretici',

    // ── 50–59  Usta Adayı ─────────────────────────────────────────────────────
    'Bit Ustası',
    'Izgara Ustası',
    'İkili Usta',
    'Mantık Ustası',
    'Çözüm Ustası',
    'Örüntü Ustası',
    'Sayı Ustası',
    'Hız Ustası',
    'Denge Ustası',
    'Sessiz Usta',

    // ── 60–69  Şampiyon ───────────────────────────────────────────────────────
    'Bit Şampiyonu',
    'Izgara Şampiyonu',
    'İkili Şampiyon',
    'Mantık Şampiyonu',
    'Çözüm Şampiyonu',
    'Örüntü Şampiyonu',
    'Sayı Şampiyonu',
    'Hız Şampiyonu',
    'Seri Şampiyon',
    'Gece Şampiyonu',

    // ── 70–79  Sihirbaz ───────────────────────────────────────────────────────
    'Bit Sihirbazı',
    'Izgara Sihirbazı',
    'İkili Sihirbaz',
    'Mantık Sihirbazı',
    'Çözüm Sihirbazı',
    'Örüntü Sihirbazı',
    'Sayı Sihirbazı',
    'Hız Sihirbazı',
    'Gizem Sihirbazı',
    'Sonsuz Sihirbaz',

    // ── 80–89  Bilge ─────────────────────────────────────────────────────────
    'Bit Bilgesi',
    'Izgara Bilgesi',
    'İkili Bilge',
    'Mantık Bilgesi',
    'Çözüm Bilgesi',
    'Örüntü Bilgesi',
    'Sayı Bilgesi',
    'Hız Bilgesi',
    'Derin Bilge',
    'Zamansız Bilge',

    // ── 90–99  Efsane ─────────────────────────────────────────────────────────
    'Bit Efsanesi',
    'Izgara Efsanesi',
    'İkili Efsane',
    'Mantık Efsanesi',
    'Çözüm Efsanesi',
    'Örüntü Efsanesi',
    'Sayı Efsanesi',
    'Gece Efsanesi',
    'Binarix Efendisi',
    'Binarix Efsanesi',
  ];
}
