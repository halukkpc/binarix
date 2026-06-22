/// Toplam çözülen bulmaca sayısına dayalı, sınırsız büyüyen seviye sistemi.
///
/// Başarım/unvan (rank) sisteminden bağımsızdır — rank 60 başarımda
/// tavan yaparken, seviye sistemi oyuncu oynadıkça sonsuza dek büyür.
/// Tema: "Kuark'tan Ejderha'ya" — parçacık fiziği → kimya/biyokimya →
/// hücre biyolojisi → evrim (omurgasızlar → balıklar → sürüngenler →
/// dinozorlar) → dünya mitolojilerinden efsanevi yaratıklar → ejderha
/// takımları. 100. seviyeden sonra her ~1500 çözümde bir seviye atlanır,
/// isim/emoji/kategori son basamakta ("Altın Ejderha") sabitlenir.
class LevelInfo {
  final int    level;
  final String name;
  final String emoji;
  final String category;
  final int    currentThreshold;
  final int    nextThreshold;

  const LevelInfo({
    required this.level,
    required this.name,
    required this.emoji,
    required this.category,
    required this.currentThreshold,
    required this.nextThreshold,
  });

  /// Özel tasarım ikon dosyasının beklenen yolu — "level_001.png" ... "level_100.png".
  /// 100'ü aşan seviyeler (sonsuz kuyruk) hep 100. ikonu kullanır.
  /// Dosya henüz yoksa [LevelIcon] widget'ı otomatik olarak [emoji]'ye döner.
  String get iconAssetPath {
    final clamped = level > 100 ? 100 : level;
    return 'assets/levels/level_${clamped.toString().padLeft(3, '0')}.png';
  }

  /// [totalSolved] bu seviye aralığında ne kadar ilerlemiş, 0.0–1.0.
  double progressFor(int totalSolved) {
    final span = nextThreshold - currentThreshold;
    if (span <= 0) return 1.0;
    return ((totalSolved - currentThreshold) / span).clamp(0.0, 1.0);
  }
}

abstract final class PlayerLevelService {
  /// [totalSolved] kadar bulmaca çözülmüşken oyuncunun seviyesi.
  static LevelInfo levelFor(int totalSolved) {
    final total = totalSolved < 0 ? 0 : totalSolved;

    if (total < _thresholds.last) {
      var idx = 0;
      for (var i = 0; i < _thresholds.length; i++) {
        if (total >= _thresholds[i]) {
          idx = i;
        } else {
          break;
        }
      }
      final next = idx + 1 < _thresholds.length ? _thresholds[idx + 1] : _thresholds.last;
      return LevelInfo(
        level:            idx + 1,
        name:             _names[idx],
        emoji:            _emojis[idx],
        category:         _categories[idx],
        currentThreshold: _thresholds[idx],
        nextThreshold:    next,
      );
    }

    // 100. seviyeden sonra: her +1500 çözümde bir seviye, isim/sembol sabit.
    final extra       = total - _thresholds.last;
    final extraLevels = extra ~/ _extraPerLevel;
    final current     = _thresholds.last + extraLevels * _extraPerLevel;
    return LevelInfo(
      level:            _thresholds.length + extraLevels,
      name:             _names.last,
      emoji:            _emojis.last,
      category:         _categories.last,
      currentThreshold: current,
      nextThreshold:    current + _extraPerLevel,
    );
  }

  /// Bir sonraki seviyeye kaç bulmaca kaldığını döndürür.
  static int puzzlesToNextLevel(int totalSolved) {
    final info = levelFor(totalSolved);
    return (info.nextThreshold - totalSolved).clamp(0, info.nextThreshold);
  }

  static const int _extraPerLevel = 1500;

  // ── Seviye eşikleri (kümülatif çözülen bulmaca sayısı) ──────────────────────
  //
  // 1–30: elle ayarlanmış erken/orta oyun temposu (hızlı ilk dopamin, sonra
  // kademeli yavaşlama). 31–100: 30. seviyedeki son artışın (~+400) üzerine
  // her adımda +15 eklenerek üretilen, gittikçe yavaşlayan uzun-vade eğrisi —
  // 100. seviye ~70 bin çözümle, yıllarca süren özel bir hedef olarak kalır.
  static final List<int> _thresholds = _buildThresholds();

  static List<int> _buildThresholds() {
    final result = <int>[
      0, 3, 7, 12, 18, 25, 35, 45, 60, 75,
      95, 120, 150, 185, 225, 270, 320, 380, 450, 530,
      620, 720, 830, 950, 1100, 1300, 1550, 1850, 2200, 2600,
    ];
    var increment = 450;
    for (var i = 0; i < 70; i++) {
      result.add(result.last + increment);
      increment += 15;
    }
    return result;
  }

  // ── Seviye isimleri — "Kuark'tan Ejderha'ya" ────────────────────────────────
  static const List<String> _names = [
    // 1–20  Bilim (parçacık fiziği → abiyogenez)
    'Kuark', 'Lepton', 'Bozon', 'Elektron', 'Proton',
    'Nötron', 'Atom', 'Molekül', 'Amino Asit', 'Nükleotit',
    'RNA', 'DNA', 'Protein', 'Enzim', 'Hücre Zarı',
    'Prokaryot', 'Ökaryot', 'Mitokondri', 'Çekirdek', 'İlk Hücre',
    // 21–75 Evrim (mikrop → omurgasız → balık → sürüngen → dinozor)
    'Arke', 'Bakteri', 'Siyanobakteri', 'Alg', 'Volvox',
    'Denizanası', 'Mercan', 'Sünger', 'Deniz Yıldızı', 'Deniz Salyangozu',
    'Deniz Solucanı', 'Karides', 'Yengeç', 'Trilobit', 'Akrep',
    'Örümcek', 'Böcek', 'Kelebek', 'Lancelet', 'İlk Balık',
    'Zırhlı Balık', 'Köpekbalığı', 'Fener Balığı', 'Kılıçbalığı', 'Dev Müren',
    'Coelacanth', 'İlk Çıkan', 'Kurbağa', 'Semender', 'Dev Semender',
    'Kertenkele', 'Yılan', 'Timsah', 'Kaplumbağa', 'Denizkaplumbağası',
    'Mosasaurus', 'Plesiosaurus', 'Ichthyosaurus', 'Pterosaur', 'Quetzalcoatlus',
    'Plateosaurus', 'Stegosaurus', 'Triceratops', 'Ankylosaurus', 'Brachiosaurus',
    'Argentinosaurus', 'Allosaurus', 'Velociraptor', 'Spinosaurus', 'T-Rex',
    'Giganotosaurus', 'Carnotaurus', 'Therizinosaurus', 'Mosasaurus Rex', 'Son Dinozor',
    // 76–90 Efsanevi (dünya mitolojilerinden ejderhalar)
    'Lindworm', 'Wyvern', 'Basilisk', 'Drakon', 'Hydra',
    'Leviathan', 'Nidhogg', 'Jörmungandr', 'Fafnir', 'Tiamat',
    'Vritra', 'Ryujin', 'Long', 'Smaug', 'Ejderha Ana',
    // 91–100 Ejderhalar (zirve)
    'Toprak Ejderhası', 'Su Ejderhası', 'Rüzgar Ejderhası', 'Şimşek Ejderhası', 'Zehir Ejderhası',
    'Gölge Ejderhası', 'Buz Ejderhası', 'Ateş Ejderhası', 'Kadim Ejderha', 'Altın Ejderha',
  ];

  // ── Kategori alt başlıkları ──────────────────────────────────────────────────
  static const List<String> _categories = [
    'Parçacık fiziği', 'Parçacık fiziği', 'Parçacık fiziği', 'Parçacık fiziği', 'Parçacık fiziği',
    'Parçacık fiziği', 'Kimya', 'Kimya', 'Biyokimya', 'Biyokimya',
    'Biyokimya', 'Biyokimya', 'Biyokimya', 'Biyokimya', 'Hücre biyolojisi',
    'Hücre biyolojisi', 'Hücre biyolojisi', 'Hücre biyolojisi', 'Hücre biyolojisi', 'Abiyogenez',
    'Arke bakterisi', 'Prokaryot', 'Fotosentez', 'Protist', 'Koloni alg',
    'Knidaria', 'Knidaria', 'Porifera', 'Ekinoderm', 'Mollusca',
    'Anelid', 'Kabuklu', 'Kabuklu', 'Paleozoyik', 'Arakhnida',
    'Arakhnida', 'Insecta', 'Insecta', 'İlk kordal', 'Ağızsız balık',
    'Placoderm', 'Kondriktiyer', 'Derin deniz', 'Osteichthyes', 'Anguilliformes',
    'Lob yüzgeçli', 'Tetrapod atası', 'Amfibi', 'Amfibi', 'Amfibi',
    'Squamata', 'Squamata', 'Krokodilya', 'Testudines', 'Testudines',
    'Deniz sürüngeni', 'Deniz sürüngeni', 'Deniz sürüngeni', 'Uçan sürüngen', 'Dev pterosaur',
    'İlk dinozor', 'Thyreophora', 'Ceratopsia', 'Thyreophora', 'Sauropoda',
    'Sauropoda', 'Theropoda', 'Dromaeosauridae', 'Theropoda', 'Theropoda',
    'Theropoda', 'Abelisauridae', 'Therizinosauria', 'Kretase sonu', 'Kretase sonu',
    'İskandinav efsanesi', 'Ortaçağ efsanesi', 'Yunan efsanesi', 'Yunan efsanesi', 'Yunan efsanesi',
    'İbrani efsanesi', 'Norse mitoloji', 'Norse mitoloji', 'Norse efsanesi', 'Mezopotamya',
    'Hint mitolojisi', 'Japon mitoloji', 'Çin mitoloji', 'Ejderha arketip', 'Efsanevi köken',
    'Ejderha', 'Ejderha', 'Ejderha', 'Ejderha', 'Ejderha',
    'Ejderha', 'Ejderha', 'Ejderha', 'Son patron', 'Efsanevi patron',
  ];

  static const List<String> _emojis = [
    '🔹', '🔸', '⚪', '🔵', '🔴',
    '⚫', '⚛️', '🧬', '🧪', '🔗',
    '🧬', '🧬', '🔬', '⚡', '🫧',
    '🧫', '🦠', '🔋', '🎯', '🦠',
    '🌋', '🦠', '☀️', '🌿', '🫐',
    '🪼', '🪸', '🧽', '⭐', '🐌',
    '🪱', '🦐', '🦀', '🦴', '🦂',
    '🕷️', '🪲', '🦋', '🪱', '🐟',
    '🛡️', '🦈', '🏮', '🗡️', '🐍',
    '🐠', '🦶', '🐸', '🦎', '🦎',
    '🦎', '🐍', '🐊', '🐢', '🐢',
    '🌊', '🐋', '🐬', '🦅', '🪽',
    '🦴', '🛡️', '🦏', '🛡️', '🦕',
    '🦕', '🦖', '🐾', '🐊', '🦖',
    '🦖', '🦏', '🐾', '🌊', '💥',
    '🐍', '🐲', '👑', '🐍', '🐲',
    '🐋', '🐲', '🐍', '🐲', '🐲',
    '🐍', '🌊', '🐲', '🐲', '🥚',
    '🐉', '🐉', '🐉', '🐉', '🐉',
    '🐉', '🐉', '🐉', '🐉', '🐉',
  ];
}
