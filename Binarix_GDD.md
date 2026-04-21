# Binarix — Game Design Document

| Alan | Değer |
|---|---|
| **Versiyon** | 2.1 |
| **Tarih** | Nisan 2026 |
| **Geliştirici** | Logiko |
| **Platform** | Android (öncelikli) · iOS |
| **Tür** | Mantık Bulmacası — Takuzu / Binary Puzzle |
| **Durum** | v1.0 Yayında |

---

## İÇİNDEKİLER

1. [Vizyon, Konum & Hedefler](#1-vizyon-konum--hedefler)
2. [Oyunun Temel Kavramları](#2-oyunun-temel-kavramları)
3. [Oyun Döngüsü](#3-oyun-döngüsü)
4. [Temel Mekanikler](#4-temel-mekanikler)
5. [Oyun Modları](#5-oyun-modları)
6. [Zorluk Sistemi](#6-zorluk-sistemi)
7. [Bulmaca Üretimi & Çözücü Motoru](#7-bulmaca-üretimi--çözücü-motoru)
8. [İpucu Sistemi](#8-ipucu-sistemi)
9. [Skor & Yıldız Sistemi](#9-skor--yıldız-sistemi)
10. [Başarım Sistemi](#10-başarım-sistemi)
11. [Oyuncu Rank Sistemi](#11-oyuncu-rank-sistemi)
12. [UI/UX Akışı & Ekran Tasarımları](#12-uiux-akışı--ekran-tasarımları)
13. [Görsel Tasarım Sistemi](#13-görsel-tasarım-sistemi)
14. [Ses & Titreşim Sistemi](#14-ses--titreşim-sistemi)
15. [Animasyon Sistemi](#15-animasyon-sistemi)
16. [Ayarlar & Erişilebilirlik](#16-ayarlar--erişilebilirlik)
17. [İstatistikler, Profil & Bulut](#17-istatistikler-profil--bulut)
18. [Bulmaca ID Sistemi](#18-bulmaca-id-sistemi)
19. [Tutorial Sistemi](#19-tutorial-sistemi)
20. [Veri Modeli](#20-veri-modeli)
21. [Teknik Mimari](#21-teknik-mimari)
22. [Hata Yönetimi & Test Stratejisi](#22-hata-yönetimi--test-stratejisi)
23. [Tasarım Kısıtları (İhlal Edilemez)](#23-tasarım-kısıtları-i̇hlal-edilemez)
24. [Bilinen Eksikler & Geliştirme Backlog'u](#24-bilinen-eksikler--geliştirme-backlogu)

---

## 1. Vizyon, Konum & Hedefler

### 1.1 Vizyon Cümlesi

> **"Minimalist, tatmin edici ve akıcı bir binary bulmaca deneyimi — her çözüm saf mantığın ürünü olsun."**

Binarix, oyuncuya hiçbir zaman tahmin ettirmeyen, sezgiye değil tamamen mantıksal çıkarıma dayalı bir bulmaca deneyimi sunar. Görsel sadelik ve mekanik derinlik dengesini koruyarak hem yeni başlayanların hem de ileri seviye oyuncuların tatmin olacağı bir yapı hedeflenir.

### 1.2 Hedef Kitle

| Boyut | Tanım |
|---|---|
| **Yaş** | 22–45 (birincil), 15–55 (ikincil) |
| **Oyuncu Tipi** | Achiever + Explorer (Bartle Taksonomisi) |
| **Günlük Oturum** | 5–15 dakika |
| **Bağlam** | Kahve molası, toplu taşıma, uyumadan önce |
| **Deneyim** | Sudoku, Nonogram veya benzeri mantık bulmacası geçmişi tercih edilir |
| **Platform Beklentisi** | Reklamsız veya minimal reklam, offline çalışma, veri kaybı olmama |

**Achiever profili:** İlerleme çubuklarına, başarımlara ve ranklara motivasyon duyar. Güçlükle kazanılan ödüller için çaba gösterir.

**Explorer profili:** Oyunun sistemini anlamak ister; Binary+ gibi yeni katmanları keşfetmekten zevk alır, farklı grid boyutlarını ve zorlukları dener.

### 1.3 Temel Tasarım İlkeleri

| İlke | Açıklama | Pratik Yansıması |
|---|---|---|
| **Saf Mantık** | Oyuncu hiçbir zaman tahmin etmek zorunda kalmamalı | Benzersizlik garantisi; solver bulmacayı doğrular |
| **Sıfır Belirsizlik** | Her hamle ya kesin doğru ya kesin yanlış | İhlal anında bildirilir, gri bölge yoktur |
| **Agresif Olmayan Geri Bildirim** | Hata cezalandırıcı değil, yönlendirici hissettirmeli | Kırmızı değil amber; sallama değil titreme |
| **Erişilebilirlik** | Renk körlüğü olan oyuncular için eşit deneyim | 4 boyutlu farklılaştırma (renk, boyut, ağırlık, şekil) |
| **Sıfır Engel** | Oyuncu bulmaca seçer seçmez oynamaya başlar | Reklam/yükleme beklettirmez |

### 1.4 Başarı Metrikleri (KPI)

| Metrik | Hedef |
|---|---|
| D1 Retention | ≥ %40 |
| D7 Retention | ≥ %20 |
| Ortalama Oturum | ≥ 8 dakika |
| Günlük Aktif Kullanıcı (DAU) | Büyüme yönlü |
| Başarım Açılma Oranı | ≥ %60 (ID 1–10 arası) |
| Crash-Free Rate | ≥ %99.5 |
| APK Boyutu | < 20 MB |

---

## 2. Oyunun Temel Kavramları

### 2.1 Takuzu Nedir?

Takuzu (diğer adları: Binary Puzzle, Binario), N×N boyutlu bir ızgarayı yalnızca `0` ve `1` rakamlarıyla doldurmayı amaçlayan bir mantık oyunudur. Bazı hücreler başlangıçta verilmiştir; oyuncu kalanları doldurur. Özel olan nokta: tek bir geçerli çözüm vardır ve bu çözüme tamamen mantıksal adımlarla ulaşılabilir.

### 2.2 Üç Temel Kural

#### K1 — Ardışıklık Yasağı
Hiçbir satır veya sütunda **ardışık 3 veya daha fazla aynı rakam** yan yana veya alt alta olamaz.

```
YASAK:   [1][1][1][0]   ← üç ardışık 1
GEÇERLİ: [1][1][0][1]   ← en fazla iki ardışık
```

*Uygulama:* 3-bit kayan pencere ile bitmask kontrolü → O(1) per satır/sütun.

#### K2 — Denge
Her satır ve sütun **tam olarak N/2 adet 0 ve N/2 adet 1** içermelidir.

```
4×4 grid için: her satırda 2 tane 0, 2 tane 1
6×6 grid için: her satırda 3 tane 0, 3 tane 1
```

*Uygulama:* `popcount(_rows[i])` — dolu bitmaskteki 1'leri say. N/2'yi geçemez.

#### K3 — Benzersizlik
Hiçbir **iki satır** birbiriyle, hiçbir **iki sütun** birbiriyle özdeş olamaz.

```
YASAK:   Satır 2: [1][0][1][0]
         Satır 5: [1][0][1][0]  ← Satır 2 ile aynı
GEÇERLİ: Satır 2: [1][0][1][0]
         Satır 5: [0][1][0][1]  ← Farklı
```

*Uygulama:* Yalnızca **tam dolu** satır/sütunlar karşılaştırılır.

### 2.3 Desteklenen Grid Boyutları

| Boyut | Toplam Hücre | Min Verilen (Uzman) | Çözücü Limiti |
|---|---|---|---|
| 4×4 | 16 | ~5 | 500K iter. |
| 6×6 | 36 | ~11 | 500K iter. |
| 8×8 | 64 | ~19 | 500K iter. |
| 10×10 | 100 | ~23 | 1M iter. |
| 12×12 | 144 | ~26 | 3M iter. |
| 14×14 | 196 | ~33 | 10M iter. |

> N her zaman çift sayıdır; K2 kuralı böylece her zaman tam karşılanabilir.

### 2.4 Örnek Çözümlü 4×4 Bulmaca

```
Başlangıç:        Çözüm:
[_][1][_][0]      [0][1][1][0]
[1][_][_][1]      [1][0][0][1]
[_][0][1][_]      [1][0][1][0]   ← K1: max 2 ardışık
[0][_][_][1]      [0][1][0][1]

Kontrol:
Satır 0: 0+1+1+0 = 2 sıfır, 2 bir ✓  (K2)
Satır 1: 1+0+0+1 = 2 sıfır, 2 bir ✓
... tüm satırlar benzersiz ✓ (K3)
... tüm sütunlar benzersiz ✓ (K3)
```

---

## 3. Oyun Döngüsü

### 3.1 Makro Döngü (Aylık / Uzun Vadeli)

```
Yeni oyuncu
    ↓
[Onboarding] Tutorial (3 kural, görsel)
    ↓
[Keşif] Farklı boyut ve zorlukları dene
    ↓
[Uzmanlık] Zor / Uzman seviyeye geç
    ↓
[Binary+ Keşfi] Yeni mod katmanı
    ↓
[Meta Hedefler] 60 başarım, 100 rank
    ↓
[Sosyal] Puzzle ID paylaşımı, skor karşılaştırma
```

### 3.2 Mikro Döngü (Tek Oturum)

```
Menü
 ├─ Mod seç (Classic / Binary+)
 ├─ Boyut seç (4×4 ... 14×14)
 └─ Zorluk seç (Kolay ... Uzman)
         ↓
[Yükleme] Isolate'te bulmaca üretimi
         ↓
[Oyun] Timer başlar
  ├─ Hücre doldur → Kural kontrolü
  │    ├─ Geçerli → Ses + hafif haptic
  │    └─ İhlal  → Sallama + amber flash + medium haptic
  ├─ İpucu? → 3 aşama (bölge → strateji → değer)
  ├─ Geri Al? → Stack pop
  └─ Sıfırla? → Onay → temizle
         ↓
[Tamamlama] Tüm hücreler dolu & geçerli
         ↓
[Kazanma Sekansı] Confetti → Skor → Yıldız → Paylaş
         ↓
[Başarım Kontrolü] Yeni başarımlar varsa bildir
         ↓
Menü'ye dön
```

### 3.3 Oyuncu Motivasyon Döngüsü

| Kısa Vadeli | Orta Vadeli | Uzun Vadeli |
|---|---|---|
| Hücreyi doğru yerleştirmenin tatmini | Satır/sütun tamamlama sesi | 60 başarımı açma |
| İhlal sesinin giderilmesi | Bulmacayı tamamlama konfetisi | 100. Rank'a ulaşma |
| Timer'ın aşağı düşürülmesi | Yıldız ve skor artışı | 1.000 bulmacayı tamamlama |
| İpucu kullanmadan bitirme | Streak'i koruma | Logiko Ruhu başarımı |

---

## 4. Temel Mekanikler

### 4.1 Hücre Döngüsü

Oyuncu **boş** bir hücreye dokunduğunda değer döngüsel olarak ilerler:

```
boş (null) → 1 → 0 → boş (null) → 1 → ...
```

Her dokunuşta:
- `playCellTap()` — 3 ses varyantından rastgele biri çalar (monotonluğu önler)
- `HapticFeedback.selectionClick()` — hafif titreşim
- `_validateMove()` — kural kontrolü anında yapılır

**Verilen (given) hücreler:** Tıklanamaz. Görsel olarak hafif koyulaştırılmış (%82 opaklık) ve başlangıçta kilit ikonu gösterilir (350ms sonra fade-out).

### 4.2 Kural İhlali Tespiti & Bildirimi

**Tespit sırası** (`_detectViolationType`):
1. `consecutive` — Ardışık üçlü var mı? (K1)
2. `imbalance` — Parite bozulmuş mu? (K2)
3. `duplicate` — Özdeş satır/sütun oluştu mu? (K3)

**Bildirim zinciri:**
```
İhlal tespit edildi
    ↓
errorCount++
    ↓
İlgili satır/sütun → AnimationController.forward(from: 0)
    ├─ Shake: 300ms  [0→-4→4→-3→3→0 px]
    └─ Flash: 250ms  [0.0→0.20 opacity, amber #FFA000]
    ↓
HapticFeedback.mediumImpact()
    ↓
İhlal olan hücre(ler) Cell(hasViolation: true)
```

> **Tasarım Kararı:** Amber (turuncu) kullanılır, kırmızı kullanılmaz. Kırmızı "tehlike/hata" çağrışımı yapar ve oyuncuyu strese sokar. Amber "dikkat/uyarı" anlamında daha naziktir ve oyun akışını bozmaz.

### 4.3 Undo (Geri Al)

| Parametre | Değer |
|---|---|
| Maksimum adım | 30 (`AppConstants.maxUndoSteps`) |
| Veri yapısı | `List<Board>` (stack) |
| Tetikleyici | `UndoRequested` event |
| Davranış | Stack'ten pop → board restore → `undoCount++` |
| Sıfırlama | `BoardReset` → stack temizlenir |

**Dikkat:** `undoCount > 0` ise başarım #15 (Geri Almadan) açılamaz.

### 4.4 Reset (Sıfırla)

1. Onay dialogu gösterilir
2. Onaylanırsa:
   - Tüm `!isGiven` hücreleri `null` yapılır
   - `undoStack = []`
   - `AchievementCubit.recordReset()` çağrılır (başarım #53 sayacı için)
3. Timer devam eder (durmaz)

### 4.5 Timer

```
GameInProgress → Timer.periodic(Duration(seconds: 1))
    ↓ her saniye
TimerTicked event → elapsed += 1s

GamePaused  (Info dialog açıkken) → timer.cancel()
GameResumed (Info dialog kapanınca) → timer yeniden başlar
GameCompleted → timer dondurulur (elapsed sabit kalır)
```

**Penalty hesabı:** Her 10 saniye `timePenalty`'yi 1 artırır (bkz. Skor Sistemi).

### 4.6 Info Dialog (Künye)

Oyun sırasında `ℹ` butonuna basıldığında açılır:

| Alan | Açıklama |
|---|---|
| Boyut | "8 × 8" |
| Zorluk | Türkçe etiket (Kolay / Orta / Zor / Uzman) |
| Mod | "Binarix" veya "Binarix+" |
| Puzzle ID | Kopyalanabilir (BX-...) |
| İlerleme | "%62 tamamlandı" |
| Hamle Sayısı | Toplam CellTapped sayısı |

Dialog açıkken timer durur; kapandığında devam eder.

### 4.7 Kalem (Pencil/Note) Modu

> **Durum:** Henüz implemente edilmemiş. Planlanan özellik olarak `v2.0` backlog'unda yer almaktadır. Tasarım taslağı: yarı saydam overlay ile geçici işaretler, hamle sayısına dahil edilmez.

---

## 5. Oyun Modları

### 5.1 Classic (Binarix)

Standart Takuzu. Aktif kurallar: K1 + K2 + K3. Tüm grid boyutları ve zorluklar mevcuttur.

### 5.2 Binary+ (Binarix+)

Classic kurallarına ek olarak tahta üzerine **kısıt sembolleri** yerleştirilir. Bu semboller hücreler arasındaki boşlukta gösterilir.

#### Kısıt Tipleri

| Sembol | Enum | Yön | Kural |
|---|---|---|---|
| `=` | `ConstraintType.equal` | Yatay veya dikey | İki komşu hücre **aynı** değerde olmalı |
| `×` | `ConstraintType.different` | Yatay veya dikey | İki komşu hücre **farklı** değerde olmalı |

#### Örnek Binary+ Kısıtı

```
[1] = [?]    →  ? = 1  (eşitlik kısıtı: komşusuyla aynı)
[0] × [?]    →  ? = 1  (farklılık kısıtı: komşusundan farklı)
```

#### Kısıt Yoğunluğu (Difficulty'ye Göre)

| Zorluk | Kısıt Oranı | Açıklama |
|---|---|---|
| Kolay | %40 | Her 100 komşu hücre çiftinden 40'ına kısıt |
| Orta | %30 | Daha az ipucu, daha çok mantık |
| Zor | %25 | Kısıtlar seyrek, çözüm daha karmaşık |
| Uzman | %20 | Minimum kısıt, maksimum zorluk |

> **Tasarım Notu:** "Daha az kısıt = daha zor" çoğunlukla doğrudur; her kısıt bir bilgi kaynağıdır. Ancak kısıtların konumu da önemlidir: kritik hücrelerin yakınındaki kısıtlar çok daha fazla yol açar.

#### Görsel Gösterim

Kısıt rozeti (`_ConstraintBadge`): iki hücre arasındaki boşluğun tam ortasına, daire içinde `=` veya `×` sembolü olarak yerleştirilir.
- `=` rozeti: primary renk kenarlık
- `×` rozeti: ruleViolation rengi kenarlık

---

## 6. Zorluk Sistemi

### 6.1 Dört Zorluk Seviyesi — Tam Parametreler

| Parametre | Kolay | Orta | Zor | Uzman |
|---|---|---|---|---|
| **Etiket** | Başlangıç / Kolay | Orta Seviye | Zor Seviye | Uzman / Zorlu |
| **Renk** | `#4CAF50` (Yeşil) | `#5F91B8` (Mavi) | `#F44336` (Kırmızı) | `#9C27B0` (Mor) |
| **fillRatio** (genel) | %65 | %50 | %35 | %23,5 |
| **fillRatio** (size ≤ 6) | %75 | %60 | %45 | %30 |
| **maxLookAhead** | 0 | 2 | 4 | 8 |
| **Benzersizlik Zorunlu** | Hayır | Hayır | Evet | Evet |
| **Hipotez Gerektiren** | Hayır | Hayır | Evet | Evet |
| **Diff Çarpanı (Skor)** | 1.0× | 1.5× | 2.5× | 4.0× |

### 6.2 Boşaltma Oranı Tablosu

Jeneratör bu oranları `_getSafeEmptyRatio()` ile hesaplar. Her başarısız denemede oran 0.02 azaltılarak tekrar denenir.

| Grid Boyutu | Kolay | Orta | Zor | Uzman |
|---|---|---|---|---|
| 4×4, 6×6 | %30 | %40 | %50 | %60 |
| 8×8 | %30 | %40 | %50 | %55 |
| 10×10 | %25 | %35 | %45 | %50 |
| ≥12×12 | %20 | %28 | %35 | %42 |

### 6.3 Kalibrasyon — matchesScore Eşikleri

Üretilen bulmacenin hedeflenen zorluğa uygunluğu, solver'ın kullandığı iterasyon sayısına (skor) göre doğrulanır:

| Zorluk | Skor Aralığı | Açıklama |
|---|---|---|
| Kolay | 0 – 300 | Basit çıkarım, chain reaction yok |
| Orta | 301 – 1.500 | Kota ve benzersizlik stratejileri |
| Zor | 1.501 – 8.000 | Hipotez ve chain reaction gerekli |
| Uzman | 8.001+ | Maksimum çözücü çabası |

### 6.4 matchesIterations — Grid Boyutuna Göre Bant

`çarpan = gridSize² / 16`

| Zorluk | Limit (n=8 örneği, çarpan=4) |
|---|---|
| Kolay | 500.000 × 4 = 2.000.000 |
| Orta | 1.000.000 × 4 = 4.000.000 |
| Zor | 3.000.000 × 4 = 12.000.000 |
| Uzman | 10.000.000 × 4 = 40.000.000 |

---

## 7. Bulmaca Üretimi & Çözücü Motoru

### 7.1 Üretim Pipeline'ı (Adım Adım)

```
compute(generatePuzzle, params)   ← Flutter Isolate
    │
    ▼
ADIM 1: _getSeedSolution(n, difficulty)
    ├─ Cache'te çözüm var? → Kullan
    ├─ n ≥ 10? Hardcoded şablon var?
    │   └─ Şablon bul → _simpleShuffle() → döndür
    └─ Backtracking _simpleFill()
        ├─ Boş hücreye MRV ile değer ata
        ├─ K1+K2+K3 kontrol
        └─ Çözüm bulundu → cache'e kaydet

ADIM 2: _simpleShuffle(solution)   ← Her üretimde farklı puzzle
    ├─ Operasyon 1: Transpose (satır ↔ sütun)
    ├─ Operasyon 2: Satır çiftleri shuffle
    ├─ Operasyon 3: Sütun çiftleri shuffle
    └─ Operasyon 4: Invert (0 ↔ 1)
    [Birden fazla operasyon rastgele kombinasyonla uygulanır]

ADIM 3: _simpleMask(shuffled, difficulty)   ← Hücre boşaltma
    ├─ targetToClear = round(n² × emptyRatio)
    ├─ Rastgele sıralı hücre listesi oluştur
    ├─ For each hücre:
    │   ├─ Hücreyi boşalt
    │   ├─ solver.solve(uniqueOnly: true)
    │   │   ├─ Benzersiz çözüm var? → Boşaltma geçerli
    │   │   └─ Benzersiz değil? → Hücreyi geri doldur
    │   └─ targetToClear'a ulaşıldı? → Dur
    └─ Başarısız deneme → emptyRatio -= 0.02, tekrar dene

ADIM 4 (Binary+): generatePlus(masked, difficulty)
    ├─ Komşu hücre çiftlerini bul
    ├─ Kısıt oranına göre rastgele seç
    └─ Çözümden değerlere bakarak = veya × ata
```

### 7.2 Çözücü Algoritması — Detay

**Veri Yapısı (Bitmask):**
- `_rows[i]`: satır i'nin 1-bitlerini tutar
- `_filled[i]`: satır i'nin dolu bitlerini tutar

Bu yapı sayesinde kural kontrolleri O(1)'dir.

**Aşamalar:**

```
1. _propagateManaged()   ← Constraint Propagation
   └─ Forced hücreleri iteratif doldur
       ├─ K1: vv_ veya _vv → karşıt değer zorlanır
       ├─ K2: n/2 dolmuş → kalan hücreler diğer değere zorlanır
       └─ K3: (binary+ için) = veya × kısıtından zorlama

2. _selectCell(MRV)      ← En Az Seçenek Heuristiği
   └─ Boş hücreler arasında en az geçerli değeri olan seçilir
       ├─ 0 seçenek → çelişki (backtrack)
       ├─ 1 seçenek → erken zorlama
       └─ 2 seçenek → normal dal-buda

3. Backtracking           ← Dallı Arama
   └─ Seçilen hücreye 0 ve 1 sırayla dene
       ├─ Geçerli → recursive solve()
       └─ Geçersiz → backtrack

4. Benzersizlik Doğrulama ← uniqueOnly: true
   └─ İlk çözümü bul, sonra ikinci çözüm aramaya devam et
       ├─ İkinci çözüm bulundu → benzersizlik ihlali
       └─ İkinci çözüm yok → bulmaca geçerli ✓
```

**Maksimum İterasyon Limitleri:**

| Grid | Limit | Neden Farklı |
|---|---|---|
| n ≤ 8 | 500.000 | Küçük grid, hızlı çözülür |
| n ≤ 10 | 1.000.000 | Biraz daha derin arama |
| n ≤ 12 | 3.000.000 | Büyük search space |
| n = 14 | 10.000.000 | Maksimum güvenlik tamponu |

> Limiti aşan durumda generator yeniden dener (çözümsüz değil, sadece bu deneme başarısız).

### 7.3 Büyük Grid Optimizasyonu (n ≥ 10)

10×10, 12×12 ve 14×14 için hardcoded geçerli çözüm şablonları mevcuttur. Bu şablonlar:
- Üretim süresini dramatik biçimde düşürür
- `_simpleShuffle()` ile her seferinde farklı puzzle üretir (exponential varyasyon)
- 14×14 gibi büyük gridlerde bile 80–250ms hedefi tutturulur

### 7.4 Thread İzolasyonu

```dart
// Tüm üretim Isolate'te yapılır, UI thread asla bloklanmaz:
final puzzle = await compute(generatePuzzleIsolate, params);
```

Üretim sırasında UI'da loading spinner gösterilir.

---

## 8. İpucu Sistemi

### 8.1 Üç Aşamalı İpucu Akışı

Oyuncu "İpucu" düğmesine bastığında, aynı bulmaca için ardışık 3 aşama işler:

```
Aşama 1 — Bölge Vurgusu
    ├─ hintsUsed + 1
    ├─ İlgili satır/sütun/hücre(ler) vurgulanır
    └─ SnackBar: "İpucu: bu bölgeye bak"

Aşama 2 — Strateji Mesajı
    ├─ hintsUsed değişmez (zaten 1 arttı)
    └─ SnackBar: Strateji açıklaması
       (örn: "Bu satırda 3 tane 1 var, kalan 0 olmalı")

Aşama 3 — Değer Yerleştirme
    ├─ hintsUsed değişmez
    ├─ Hücreye doğru değer yazılır (isGiven = true yapılır)
    └─ Artık geri alınamaz
```

**Hata ipucu** (`hint.isError = true`): Oyuncunun hatalı doldurduğu hücre tespit edildiğinde:
- `hintsUsed` ARTMAZ
- Aşama 1 atlanır, doğrudan Aşama 2'den başlar
- Hücreye değer yazılmaz (düzeltme oyuncuya bırakılır)
- Bu "ücretsiz" ipucu olarak tasarlanmıştır

### 8.2 İpucu Motoru — 7 Strateji Seviyesi

Motor en hafif (en az puan gerektiren) stratejiden başlar, gerekirse ilerler.

| Sev. | Tür | Mantık | Zorluk | Örnek |
|---|---|---|---|---|
| 0 | `error` | Hatalı hücre tespiti (cur ≠ çözüm) | — | "Satır 2, sütun 3 yanlış girilmiş" |
| 1a | `consecutive` | Double Kuralı: `vv_` / `_vv` → karşı değer | Kolay | "İki 1'in yanına 0 gelmeli" |
| 1b | `gap` | Sandwich: `v_v` → orta ≠ v | Kolay | "1'ler arasındaki boş hücre 0 olmalı" |
| 2 | `quota` | n/2 kota dolduysa kalan hücreler diğer değer | Orta | "Bu sütunda 3 tane 0 var, kalan 1 olmalı" |
| 3 | `uniqueness` | Tek boş hücre: diğer satır/sütunla özdeşlik engelini aş | Zor | "Bu değer girilirse Satır 1 ile aynı olur" |
| 4 | `constant` | Max 50 tamamlamada hep sabit kalan hücre | Çok Zor | "Her geçerli çözümde bu hücre 1" |
| 5 | `chainReaction` | Deneme → propagasyon → çelişki → zorlama | Uzman | "Bu değer girilirse çelişki oluşur" |
| 6 | `fallback` | Çözüme bakarak ilk boş hücre | Yedek | — |

**Chain Reaction Çelişki Kontrol Sırası:**
1. Ardışık üçlü oluştu mu? (K1)
2. Parite taşması var mı? (K2 — değer sayısı n/2'yi aşıyor)
3. Ölü hücre var mı? (ne 0 ne 1 yerleştirilebilir)

**Limitler:**
- Maksimum propagasyon adımı: **200**
- Maksimum tamamlama üretimi (Aşama 4): **50**

### 8.3 İpucu Skor Etkisi

Her `hintsUsed` artışı:
- Skor'dan `30 saniye penalty` değerinde düşürür
- `hintsUsed > 0` → yıldız sayısı 3'ten aşağı düşer
- `hintsUsed > 0` → "Mükemmel Bonus" (+500) alınamaz

---

## 9. Skor & Yıldız Sistemi

### 9.1 Skor Formülü

```
base         = gridSize² × 10
diffMult     = easy:1.0 | medium:1.5 | hard:2.5 | expert:4.0
timePenalty  = ⌊elapsed_saniye ÷ 10⌋
hintPenalty  = hintsUsed × 30
perfectBonus = 500   eğer (hintsUsed == 0) VE (moveCount ≤ gridSize²)
               0     aksi halde

finalScore = clamp(0, 999.999,
             (base × diffMult) − timePenalty − hintPenalty + perfectBonus)
```

### 9.2 Formül Bileşenleri — Detay

**base:** Grid büyüdükçe artar. 4×4=160, 14×14=1.960. Zorluk çarpanı uygulanmadan önce bu değer geçerli.

**timePenalty:** Her 10 saniyede 1 puan düşer. 10 dakikalık bir oyunda 60 puan kaybolur. Yavaş oyuncuyu fazla cezalandırmamak için 10'a bölünmüştür.

**hintPenalty:** Her ipucu 30 saniyeye eşdeğer kayba yol açar. İki ipucu = 60 saniye = 6 puan kaybı. Agresif değil, ama yıldız üzerindeki etkisi daha belirleyicidir.

**perfectBonus:** Hız + verimlilik ödülü. Hiç ipucu kullanmadan ve en fazla N² hamle içinde bitirilmesi gerekir. 500 puan, küçük gridlerde önemli oran oluşturur (4×4 easy için toplam 660 puanın %76'sı).

### 9.3 Örnek Skor Hesaplamaları

| Grid | Zorluk | Süre | İpucu | Hamle | Skor |
|---|---|---|---|---|---|
| 4×4 | Kolay | 25s | 0 | 11 | 160 − 2 − 0 + 500 = **658** |
| 4×4 | Kolay | 25s | 1 | 11 | 160 − 2 − 30 + 0 = **128** |
| 8×8 | Zor | 5dk | 0 | 45 | 1600 − 30 − 0 + 500 = **2.070** |
| 10×10 | Uzman | 15dk | 2 | 80 | 4000 − 90 − 60 + 0 = **3.850** |
| 14×14 | Uzman | 20dk | 0 | 130 | 7840 − 120 − 0 + 500 = **8.220** |

### 9.4 Yıldız Sistemi

| İpucu Kullanımı | Yıldız | Anlamı |
|---|---|---|
| 0 | ★★★ | Kusursuz |
| 1 | ★★☆ | İyi |
| ≥ 2 | ★☆☆ | Tamamlandı |

> Yıldız, skora ek olarak görsel tatmin sağlar ve başarım koşullarında referans alınır.

### 9.5 ScoreRecord Veri Yapısı

| Alan | Tip | Açıklama |
|---|---|---|
| `gridSize` | int | 4, 6, 8, 10, 12 veya 14 |
| `difficulty` | String | "easy", "medium", "hard", "expert" |
| `duration` | Duration | Toplam geçen süre |
| `score` | int | Hesaplanan final skor |
| `stars` | int | 1, 2 veya 3 |
| `createdAt` | DateTime | Tamamlanma zamanı |

---

## 10. Başarım Sistemi

Toplam **60 başarım**, 6 kategoride. Başarımlar `SharedPreferences`'ta kalıcı olarak saklanır. Açılan başarım geri alınamaz.

**Tetikleme:** Her bulmaca tamamlanmasının 800ms sonrasında `AchievementCubit.checkAfterGame()` çağrılır.

---

### 10.1 Temel (ID 1–10) — İlk Adımlar & Keşif

| ID | Başlık | Koşul | Not |
|---|---|---|---|
| 1 | İlk Bit | `total ≥ 1` | İlk oyunda açılır |
| 2 | Sıfır ve Bir | `gridSize == 4` | Tüm 4×4 bitiricilerde |
| 3 | Izgara Ustası | `gridSize == 6` | |
| 4 | Sekizli Simetri | `gridSize == 8` | |
| 5 | On Kere On | `gridSize == 10` | |
| 6 | Onikinin Gücü | `gridSize == 12` | |
| 7 | Dev Izgara | `gridSize == 14` | En büyük grid |
| 8 | Tüm Boyutlar | Tüm 6 boyutta sizeCount ≥ 1 | 6 boyutu tamamla |
| 9 | Zorluk Avcısı | Tüm 4 difficulty'de diffCount ≥ 1 | 4 zorluğu dene |
| 10 | Binary Yolculuğu | `total ≥ 3` | Erken motivasyon |

---

### 10.2 Mükemmellik (ID 11–20) — Hatasız & İpuçsuz

| ID | Başlık | Koşul | Not |
|---|---|---|---|
| 11 | Tertemiz | `errorCount == 0` | Herhangi bir bulmaca |
| 12 | İpuçsuz | `hintsUsed == 0` | Herhangi bir bulmaca |
| 13 | Saf Mantık | `gridSize==10 && errorCount==0 && hintsUsed==0` | 10×10 mükemmel |
| 14 | Mükemmel Seri | `perfStreak ≥ 5` | 5 art arda hatasız |
| 15 | Geri Almadan | `undoCount == 0` | Hiç geri alma yok |
| 16 | Çelik Zihin | `difficulty==expert && errorCount==0 && hintsUsed==0` | Uzman mükemmel |
| 17 | Kristal Kafes | `perfStreak ≥ 10` | 10 art arda hatasız |
| 18 | Gölgesiz | `streak≥7 && perfectStreak>0` | Haftada hiç hata yok |
| 19 | Sonsuz Saf | `hintlessStreak ≥ 25` | 25 art arda ipuçsuz |
| 20 | Efsane | `gridSize==14 && difficulty==expert && errorCount==0 && hintsUsed==0` | Nihai zorluk |

---

### 10.3 Hız (ID 21–30) — Süre Tabanlı

| ID | Başlık | Koşul | Süre Limiti |
|---|---|---|---|
| 21 | Şimşek Parmaklı | `gridSize==4 && seconds≤30` | 30 sn |
| 22 | Fırtına Gibi | `gridSize==6 && seconds≤120` | 2 dk |
| 23 | Rüzgar Hızı | `gridSize==8 && seconds≤300` | 5 dk |
| 24 | Kronos | `gridSize==10 && seconds≤600` | 10 dk |
| 25 | Zaman Hırsızı | `todayCount ≥ 10` | 1 günde 10 bulmaca |
| 26 | Dur Durak Bilmez | `hourCount ≥ 5` | 1 saatte 5 bulmaca |
| 27 | Günün Rekoru | `seconds ≤ 300` | Herhangi boyutta 5 dk |
| 28 | Saniye Avcısı | `recordBroken ≥ 3` | Aynı boyutu 3 kez kır |
| 29 | Turbo Bit | `difficulty==easy && seconds≤20` | Kolay 20 sn |
| 30 | Işık Hızı | Tüm 6 boyutta bestTime set | Her boyutta rekor |

---

### 10.4 Miktar (ID 31–40) — Birikim & Düzenlilik

| ID | Başlık | Koşul |
|---|---|---|
| 31 | İlk Onluk | `total ≥ 10` |
| 32 | Elli Kez | `total ≥ 50` |
| 33 | Yüzlük | `total ≥ 100` |
| 34 | Beş Yüz Bit | `total ≥ 500` |
| 35 | Binarix Efendisi | `total ≥ 1.000` |
| 36 | Zorluk Koleksiyoncusu | Tüm 4 difficulty'de diffCount ≥ 10 |
| 37 | Haftanın Oyuncusu | `streak ≥ 7` |
| 38 | Ay Boyunca | `streak ≥ 30` |
| 39 | Mevsimlik | `streak ≥ 90` |
| 40 | Günlük Ritim | `streak ≥ 14` |

---

### 10.5 Binary+ (ID 41–50) — Binary+ Moduna Özel

| ID | Başlık | Koşul |
|---|---|---|
| 41 | Artı Keşfi | `isPlus && plusTotal ≥ 1` |
| 42 | Eşit mi Farklı mı | `isPlus && plusTotal ≥ 5` |
| 43 | Sembol Ustası | `isPlus && errorCount == 0` |
| 44 | Zincir Çözen | `isPlus && hintsUsed == 0` |
| 45 | Kısıtlar Üstü | `isPlus && difficulty == expert` |
| 46 | × ve = | `isPlus && plusTotal ≥ 25` |
| 47 | Sembolik Düşünür | `isPlus && tüm 4 difficulty'de plusDiff=true` |
| 48 | Artı Şampiyonu | `isPlus && plusTotal ≥ 50` |
| 49 | Kural Tanımaz | `isPlus && difficulty==expert && seconds≤300` |
| 50 | Tam Paket | `isPlus && gridSize==10 && errorCount==0 && hintsUsed==0 && undoCount==0` |

---

### 10.6 Gizli (ID 51–60) — Sessiz Keşifler

*Oyuncuya açıkça gösterilmez; kendiliğinden tetiklenmesi beklenir.*

| ID | Başlık | Koşul | İmplemente |
|---|---|---|---|
| 51 | Gece Kuşu | `hour ≥ 0 && hour < 4` (gece yarısı–sabah 4) | ✅ |
| 52 | Sabahçı | `hour < 6` (sabah 6'dan önce) | ✅ |
| 53 | Işıklarım Sönmedi | Aynı bulmacayı `≥5 kez sıfırla` | ✅ |
| 54 | Vazgeçmedim | `seconds ≥ 1800` (30 dk sonra tamamla) | ✅ |
| 55 | Yılbaşı Bulmacası | `month==1 && day==1` | ✅ |
| 56 | Doğum Günü Biti | Doğum günü tarihinde oyna | ⚠️ KOD YOK |
| 57 | Hızlı Terk | 10 saniyede bulmacadan çık | ⚠️ KOD YOK |
| 58 | Mükemmel Hafta | Bir haftada 7 gün bulmaca çöz | ⚠️ KOD YOK |
| 59 | Sonsuz Döngü | Aynı boyutu 50 kez oyna | ⚠️ KOD YOK |
| 60 | Logiko Ruhu | ID 1–59'un tamamı açık | ✅ |

> **⚠️ Geliştirici Notu:** ID 56, 57, 58, 59 için localization metinleri ve enum tanımları mevcuttur ancak `checkAfterGame()` içinde tetikleme kodu bulunmamaktadır. Bir sonraki sürümde tamamlanmalıdır.

---

## 11. Oyuncu Rank Sistemi

### 11.1 Hesaplama Formülü

```
rankIndex = ⌊(unlockedCount × 99) ÷ 60⌋

Örnekler:
  0 başarım  → rank 0   ("Çaylak")
  1 başarım  → rank 1   ("Bit Yabancısı")
  10 başarım → rank 16  ("Kurala Alışan" bölgesi)
  30 başarım → rank 49  ("Seri Üretici" bölgesi)
  60 başarım → rank 99  ("Binarix Efsanesi")
```

`achievementsToNextRank(n)`: bir sonraki rank değişimi için gereken başarım sayısını döndürür. Maksimum rankta `-1` döner.

### 11.2 100 Rank — Tam Liste

| Rank | Tier | Unvan |
|---|---|---|
| 0 | Başlangıç | Çaylak |
| 1 | Başlangıç | Bit Yabancısı |
| 2 | Başlangıç | Meraklı |
| 3 | Başlangıç | Izgaraya Yeni |
| 4 | Başlangıç | Bit Öğrencisi |
| 5 | Başlangıç | İkili Acemi |
| 6 | Başlangıç | Sayı Arayışçısı |
| 7 | Başlangıç | Mantık Çırağı |
| 8 | Başlangıç | Deneme Tahtası |
| 9 | Başlangıç | Işıklanmakta |
| 10 | Gelişiyor | Kurala Alışan |
| 11 | Gelişiyor | Bit Kaşifi |
| 12 | Gelişiyor | İkili Şakirt |
| 13 | Gelişiyor | Acemi Çözücü |
| 14 | Gelişiyor | Sayı Öğrencisi |
| 15 | Gelişiyor | Mantık Üretici |
| 16 | Gelişiyor | Izgara Adayı |
| 17 | Gelişiyor | Hamle Yapan |
| 18 | Gelişiyor | Kafayı Takan |
| 19 | Gelişiyor | Tekrar Deneyen |
| 20 | İlk Adımlar | Bit Toplayıcı |
| 21 | İlk Adımlar | Izgara Çırağı |
| 22 | İlk Adımlar | Çözüm Peşinde |
| 23 | İlk Adımlar | Zeki Aday |
| 24 | İlk Adımlar | Hesapçı |
| 25 | İlk Adımlar | Düzen Kuran |
| 26 | İlk Adımlar | Satır Dolduran |
| 27 | İlk Adımlar | İkili Gezgin |
| 28 | İlk Adımlar | Sıralayıcı |
| 29 | İlk Adımlar | Mantık Ekici |
| 30 | Orta Başlangıç | Bit Ekici |
| 31 | Orta Başlangıç | Izgara Gezgini |
| 32 | Orta Başlangıç | Kuralı Bilen |
| 33 | Orta Başlangıç | İkili Düşünür |
| 34 | Orta Başlangıç | Çözüm Üretici |
| 35 | Orta Başlangıç | Mantık Yürütücü |
| 36 | Orta Başlangıç | Sayı Dokuyan |
| 37 | Orta Başlangıç | Hesaplı Hamle |
| 38 | Orta Başlangıç | Örüntü Arayıcı |
| 39 | Orta Başlangıç | Sistemi Anlayan |
| 40 | Orta Seviye | Bit Zanaatkârı |
| 41 | Orta Seviye | Izgara Zanaatkârı |
| 42 | Orta Seviye | İkili Zanaatkâr |
| 43 | Orta Seviye | Mantık Zanaatkârı |
| 44 | Orta Seviye | Çözüm Zanaatkârı |
| 45 | Orta Seviye | Örüntü Bilen |
| 46 | Orta Seviye | Sayı Bilen |
| 47 | Orta Seviye | Hızlı Düşünen |
| 48 | Orta Seviye | Derin Bakışlı |
| 49 | Orta Seviye | Seri Üretici |
| 50 | Usta Adayı | Bit Ustası |
| 51 | Usta Adayı | Izgara Ustası |
| 52 | Usta Adayı | İkili Usta |
| 53 | Usta Adayı | Mantık Ustası |
| 54 | Usta Adayı | Çözüm Ustası |
| 55 | Usta Adayı | Örüntü Ustası |
| 56 | Usta Adayı | Sayı Ustası |
| 57 | Usta Adayı | Hız Ustası |
| 58 | Usta Adayı | Denge Ustası |
| 59 | Usta Adayı | Sessiz Usta |
| 60 | Şampiyon | Bit Şampiyonu |
| 61 | Şampiyon | Izgara Şampiyonu |
| 62 | Şampiyon | İkili Şampiyon |
| 63 | Şampiyon | Mantık Şampiyonu |
| 64 | Şampiyon | Çözüm Şampiyonu |
| 65 | Şampiyon | Örüntü Şampiyonu |
| 66 | Şampiyon | Sayı Şampiyonu |
| 67 | Şampiyon | Hız Şampiyonu |
| 68 | Şampiyon | Seri Şampiyon |
| 69 | Şampiyon | Gece Şampiyonu |
| 70 | Sihirbaz | Bit Sihirbazı |
| 71 | Sihirbaz | Izgara Sihirbazı |
| 72 | Sihirbaz | İkili Sihirbaz |
| 73 | Sihirbaz | Mantık Sihirbazı |
| 74 | Sihirbaz | Çözüm Sihirbazı |
| 75 | Sihirbaz | Örüntü Sihirbazı |
| 76 | Sihirbaz | Sayı Sihirbazı |
| 77 | Sihirbaz | Hız Sihirbazı |
| 78 | Sihirbaz | Gizem Sihirbazı |
| 79 | Sihirbaz | Sonsuz Sihirbaz |
| 80 | Bilge | Bit Bilgesi |
| 81 | Bilge | Izgara Bilgesi |
| 82 | Bilge | İkili Bilge |
| 83 | Bilge | Mantık Bilgesi |
| 84 | Bilge | Çözüm Bilgesi |
| 85 | Bilge | Örüntü Bilgesi |
| 86 | Bilge | Sayı Bilgesi |
| 87 | Bilge | Hız Bilgesi |
| 88 | Bilge | Derin Bilge |
| 89 | Bilge | Zamansız Bilge |
| 90 | Efsane | Bit Efsanesi |
| 91 | Efsane | Izgara Efsanesi |
| 92 | Efsane | İkili Efsane |
| 93 | Efsane | Mantık Efsanesi |
| 94 | Efsane | Çözüm Efsanesi |
| 95 | Efsane | Örüntü Efsanesi |
| 96 | Efsane | Sayı Efsanesi |
| 97 | Efsane | Gece Efsanesi |
| 98 | Efsane | Binarix Efendisi |
| **99** | **Efsane** | **Binarix Efsanesi** |

---

## 12. UI/UX Akışı & Ekran Tasarımları

### 12.1 Rota Haritası

```
/ (SplashPage)
    └─ /menu (MainWrapper — IndexedStack)
            ├─ index 0: /statistics  (İstatistikler)
            ├─ index 1: /achievements (Başarımlar)
            ├─ index 2: (Menü — varsayılan)
            ├─ index 3: (Profil)
            └─ index 4: /settings (Ayarlar)
                            └─ /tutorial (Nasıl Oynanır?)

/menu → /game (args: gridSize, difficulty, seed?, gameMode)
             └─ GameWinPage (push üstüne)
                       └─ /menu (pop × 2)

/menu → /achievements
/menu → /statistics
```

### 12.2 SplashPage

- Uygulama başladığında kısa splash animasyonu
- DI (GetIt) başlatılır, SharedPreferences yüklenir
- Otomatik yönlendirme: `/menu`

### 12.3 Ana Navigasyon (MainWrapper)

`BottomNavigationBar` + `IndexedStack`:

| Index | İkon | Sayfa | Durum |
|---|---|---|---|
| 0 | `leaderboard` | İstatistikler | Lazy load |
| 1 | `emoji_events` | Başarımlar | Lazy load |
| **2** | `home` (büyük) | **Menü** | **Başlangıç** |
| 3 | `person` | Profil | Lazy load |
| 4 | `settings` | Ayarlar | Lazy load |

Sekme 2 (Menü) ikonu diğerlerinden büyüktür — birincil aksiyon vurgusu.

### 12.4 Menü Sayfası — Detay

**Başlık Alanı:**
- Classic mod: "Binarix" + "Binary Puzzle" alt başlığı
- Binary+ mod: "Binarix+" + "Kısıtlı Binary Puzzle" alt başlığı

**Mod Seçici:**
- Animasyonlu tab: Classic ↔ Binary+
- Seçim değişince alt başlık da değişir

**Grid Boyutu Seçici:**
- 2 satırlık chip grid: `[4×4] [6×6] [8×8]` / `[10×10] [12×12] [14×14]`
- Seçili chip: primary renk dolgu

**Zorluk Seçici:**
- 4 chip: `[Kolay] [Orta] [Zor] [Uzman]`
- Her chip kendi zorluk rengini taşır

**Oyna Butonu:**
- Büyük, neon glow efektli
- Tüm parametreler seçilince aktif hale gelir

**"ID ile Aç" Butonu:**
- Text icon button (anahtar ikonu)
- Puzzle ID giriş alanı açar
- Format: `BX-{boyut}-{zorluk}-{mod}-{seed}`

### 12.5 Oyun Sayfası — Layout

```
┌─────────────────────────────────────┐
│  ← Binarix              [ℹ]        │  ← AppBar
├─────────────────────────────────────┤
│                                     │
│           00:04:32                  │  ← TimerWidget (ortalı)
│                                     │
│   ┌───────────────────────────┐     │
│   │                           │     │
│   │    BoardWidget            │     │  ← Expanded
│   │    (Tahta)                │     │
│   │                           │     │
│   └───────────────────────────┘     │
│                                     │
│  [💡 İpucu] [↩ Geri] [🔄 Sıfırla] │  ← Action Row
│                                     │
└─────────────────────────────────────┘
```

**Aksiyon Butonları:**
- Her buton: ikon + metin label
- İpucu: kullanım sayısı badge (sol üst)
- Geri Al: `session.canUndo == false` → gri/pasif
- Sıfırla: her zaman aktif

### 12.6 Tamamlama Sekansı — Zaman Çizelgesi

```
t=0ms    Tahta tam doldu, GameCompleted durumuna geç
t=0ms    Timer dondurulur
t=0ms    HapticFeedback.heavyImpact()
t=0ms    playPuzzleComplete() sesi
t=0ms    GameWinPage push (Navigator)
t=300ms  Lottie confetti başlar
t=600ms  ScaleTransition başlık görünür (500ms easeOutBack)
t=800ms  AchievementCubit.checkAfterGame() tetiklenir
t=1200ms İstatistik kartları görünür
t=1600ms Paylaş butonu fade-in başlar
t=2000ms "Menüye Dön" navigasyon seçeneği görünür
t=2800ms (varsa) İlk başarım SnackBar'ı gösterilir
```

### 12.7 GameWinPage — Başlık Mantığı

```dart
String _winTitle(GameCompleted state) {
  final s = state.session;
  if (s.elapsed.inSeconds < 45 && s.errorCount == 0)
    return "Işık Hızında Deha! ⚡";
  if (s.errorCount == 0 && s.hintsUsed == 0)
    return "Kusursuz Mantık! 🧠";
  if (s.gameMode == GameMode.plus && s.errorCount == 0)
    return "Sembollerin Efendisi! 👑";
  return "Harika İş Çıkardın! ✨";
}
```

**Paylaşım Metni Şablonu:**
```
"{başlık}
Binarix'te {N}×{N} {mod} bulmacasını {süre} sürede çözdüm!
İşte kanıtım! #Binarix"
```
Screenshot widget ile birlikte `share_plus` aracılığıyla paylaşılır.

### 12.8 Başarım Bildirimi

```dart
// 800ms gecikme (WinPage animasyonları tamamlansın)
await Future.delayed(const Duration(milliseconds: 800));

// Her başarım için sırayla
for (final achievement in unlocked) {
  ScaffoldMessenger.showSnackBar(
    SnackBar(content: Text("🏆 ${achievement.title}"),
             duration: Duration(seconds: 2),
             behavior: SnackBarBehavior.floating)
  );
  await Future.delayed(const Duration(milliseconds: 2200));
}
```

---

## 13. Görsel Tasarım Sistemi

### 13.1 Material Design 3

Uygulama `useMaterial3: true` ile Material 3'ü tam olarak benimser. `ColorScheme.fromSeed()` yerine tüm renkler elle tanımlanmıştır (tutarlı Steel Blue paleti için).

### 13.2 Renk Paleti — Tam Token Listesi

#### Temel Sistem Renkleri

| Token | Değer | Kullanım |
|---|---|---|
| `primary` | `#5F91B8` (Steel Blue) | Butonlar, aktif öğeler, vurgu |
| `onPrimary` | `#FFFFFF` | Primary üzerindeki metin |
| `primaryContainer` | `#BAD9F1` (Light Steel Blue) | Hint rengi, chip arka planı |
| `secondary` | `#5F91B8` | Binary+ vurgusu |
| `tertiary` | `#5F91B8` | (Turuncu sızıntısını önler) |
| `surface (light)` | `#F8F9FF` | Sayfa arka planı |
| `surface (dark)` | `#1E1E1E` | Koyu mod kart yüzeyi |
| `background (light)` | `#F2F3F5` | Genel arka plan |
| `background (dark)` | `#121212` | Koyu mod arka planı |

#### Oyun Hücre Renkleri

| Token | Değer | Kullanım |
|---|---|---|
| `cellOne` | `#5F91B8` | Değer 1 (normal) |
| `cellZero` | `#E8EAED` | Değer 0 (normal, light) |
| `cellZeroDark` | `#2C2C2C` | Değer 0 (dark mode) |
| `cellEmpty` | `#FFFFFF` | Boş hücre (light) |
| `cellEmptyDark` | `#1A1A1A` | Boş hücre (dark) |
| `cellOneColorBlind` | `#0072B2` | Renk körü — değer 1 |
| `cellZeroColorBlind` | `#E69F00` | Renk körü — değer 0 |

#### Geri Bildirim Renkleri

| Token | Değer | Kullanım |
|---|---|---|
| `ruleViolation` | `#FFA000` (Amber) | Kural ihlali — KIRMIZI DEĞİL |
| `success` | `#34A853` | Tamamlama, doğru |

#### Zorluk Renkleri

| Zorluk | Renk | Hex |
|---|---|---|
| Kolay | Yeşil | `#4CAF50` |
| Orta | Mavi | `#5F91B8` |
| Zor | Kırmızı | `#F44336` |
| Uzman | Mor | `#9C27B0` |

### 13.3 Tipografi Sistemi

| Sınıf | Font | Ağırlık | Boyut |
|---|---|---|---|
| Gövde & UI genel | Nunito | Regular (400) | 14–16 |
| Önemli UI metinleri | Nunito | SemiBold (600) | 14–18 |
| Başlıklar | Nunito | ExtraBold (800) | 20–32 |
| Hücre rakamları | Roboto Mono | Bold (700) | cellSize × 0.45 |
| Timer gösterimi | Roboto Mono | Bold (700) | 48, letterSpacing: 2 |

**Font dosyaları (assets/fonts/):**
`Nunito-Regular.ttf · Nunito-SemiBold.ttf · Nunito-Bold.ttf`

### 13.4 Spacing Sistemi (8dp Grid)

| Token | Değer | Kullanım |
|---|---|---|
| xs | 4dp | İkon–metin arası |
| sm | 8dp | Chip padding, ince boşluklar |
| md | 16dp | Kart padding, sayfa kenar boşluğu |
| lg | 24dp | Bölüm arası boşluklar |
| xl | 32dp | Büyük bölümler arası |
| xxl | 48dp | Hero alanları |

### 13.5 Grid & Hücre Boyutlandırma

```
cellSize = clamp(
    min(
        (maxWidth  - gap × (n-1)) / n,
        (maxHeight - gap × (n-1)) / n
    ),
    Spacing.minCellSize(n),   // n büyüdükçe min küçülür
    56.0                       // cellSizeMax — asla bu boyuttan büyük olmaz
)

gridSide = cellSize × n + gap × (n-1)
```

**Gap değeri:** Sabit `4.0dp` (tüm grid boyutlarında).

### 13.6 Hücre Görsel Sistemi — Tam Tablo

**Normal Mod (Renk Körü Kapalı):**

| Durum | Arka Plan | Metin Rengi | Font | Köşe | Border |
|---|---|---|---|---|---|
| Değer 1 (oyuncu) | `#5F91B8` | Beyaz | w700 | 8dp | outlineVariant ×0.4 |
| Değer 0 (oyuncu) | `#E8EAED` | onSurface | w900 | 8dp | outlineVariant ×0.4 |
| Değer 1 (verilen) | `#5F91B8` ×0.82 | Beyaz | w700 | 8dp | outlineVariant ×0.4 |
| Değer 0 (verilen) | `#E8EAED` ×0.82 | onSurface | w900 | 8dp | outlineVariant ×0.4 |
| Boş | surface ×0.07 | — | — | 8dp | outlineVariant ×0.15 |
| İhlal (1) | `#FFA000` ×0.85 | Beyaz | w700 | 8dp | `#FFA000` 2px |
| İhlal (0) | `#FFA000` ×0.25 | `#FFA000` | w700 | 8dp | `#FFA000` 2px |

**Renk Körü Modu (4 Boyutlu Farklılaştırma):**

| Değer | Renk | Font Boyutu | Font Ağırlığı | Köşe Yarıçapı |
|---|---|---|---|---|
| 1 | `#0072B2` (Wong Blue) | size × 0.50 | w900 | 10dp (yuvarlak) |
| 0 | `#E69F00` (Wong Orange) | size × 0.38 | w400 | 3dp (keskin) |

> Wong renk paleti, deuteranopia (kırmızı–yeşil renk körlüğü) ve protanopia için güvenli olduğu bilimsel çalışmalarla doğrulanmıştır.

### 13.7 Sembol Temaları

| Enum | 1 Sembolü | 0 Sembolü | Açıklama |
|---|---|---|---|
| `zeroOne` | "1" | "0" | Varsayılan — numerik |
| `sunMoon` | ☀️ Güneş | 🌙 Ay | Doğa temalı |
| `blackWhite` | ● Dolu daire | ○ Boş halka | Şekil tabanlı |
| `ox` | "O" | "X" | Sezgisel zıtlık |

Sembol teması renk sistemini etkilemez; yalnızca hücre içi simgeyi değiştirir.

---

## 14. Ses & Titreşim Sistemi

### 14.1 AudioService Mimarisi

- **Singleton pattern** — tüm uygulama boyunca tek örnek
- **3 eşzamanlı cell tap player** — ardışık hızlı dokunuşlarda kesinti olmaz
- **1 row complete player** — satır/sütun tamamlama
- **1 puzzle complete player** — bulmaca bitişi
- Hata sessizce yutulur (`catch _`) — ses hatası oyunu durdurmamalı
- `setEnabled(bool)` — global ses toggle

### 14.2 Ses Dosyaları

| Dosya | Format | Tetikleyici | Oyuncu |
|---|---|---|---|
| `cell_tap_1.ogg` | OGG | Her CellTapped (rastgele 1/3) | cell_tap_player[0] |
| `cell_tap_2.ogg` | OGG | Her CellTapped (rastgele 2/3) | cell_tap_player[1] |
| `cell_tap_3.ogg` | OGG | Her CellTapped (rastgele 3/3) | cell_tap_player[2] |
| `row_complete.ogg` | OGG | Yeni satır/sütun tamamlandığında | row_player |
| `puzzle_complete.ogg` | OGG | GameCompleted | puzzle_player |

> 3 farklı tap sesi kullanılmasının nedeni: tekrar eden aynı ses monotonluk yaratır. Rastgele seçim, hücre dokunuşunu daha "organik" hissettirmeyi sağlar.

### 14.3 Titreşim (Haptic Feedback)

| Olay | Metot | Şiddet | Hissettirme |
|---|---|---|---|
| Hücre dokunuşu | `selectionClick()` | Hafif | Onay, tık |
| Satır/sütun tamamlama | `mediumImpact()` | Orta | Başarı |
| Kural ihlali | `mediumImpact()` | Orta | Dikkat (cezalandırıcı değil) |
| Bulmaca tamamlama | `heavyImpact()` | Güçlü | Kutlama |

Haptic feedback `hapticEnabled` ayarından bağımsız çalışmaz — ayar kapalıysa hiç tetiklenmez.

### 14.4 Juice Tasarımı

| Olay | Ses | Haptic | Görsel | Toplam Etki |
|---|---|---|---|---|
| Bulmaca tamamlama | ✓ | ✓ (güçlü) | Confetti + yeşil ızgara | Yüksek |
| Satır/sütun tamamlama | ✓ | ✓ (orta) | Yeşil flash | Orta |
| Hücre dokunuşu | ✓ | ✓ (hafif) | Scale bounce | Hafif |
| Kural ihlali | — | ✓ (orta) | Sallama + amber | Minimal |

---

## 15. Animasyon Sistemi

### 15.1 Hücre Animasyonları

| Animasyon | Widget | Süre | Easing | Tetikleyici |
|---|---|---|---|---|
| Dokunuş ölçek | ScaleTransition | 150ms | easeOutBack | CellTapped |
| Kilit ikonu kaybolma | FadeTransition | 350ms | — (80ms gecikme) | Sayfa yüklenince |
| Renk geçişi | AnimatedContainer | 150ms | linear | Değer değişince |

### 15.2 BoardWidget — Satır/Sütun Animasyonları

**4 AnimationController:**

```
rowShakeCtrl (300ms) → rowShakeAnim [0→-4→4→-3→3→0 px] yatay
colShakeCtrl (300ms) → colShakeAnim [0→-4→4→-3→3→0 px] dikey
rowFlashCtrl (250ms) → rowFlashAnim [0.0→0.20 opacity] amber
colFlashCtrl (250ms) → colFlashAnim [0.0→0.20 opacity] amber
```

**Tamamlama yeşil flash (satır/sütun):**
- `_flashingRows` / `_flashingCols` set — kalıcı izleme
- 400ms, alpha 0.3, yeşil overlay
- `_completedRows` / `_completedCols` — tamamlanan satır/sütun hücrelerine kalıcı yeşil border

**İhlal türü tespiti (`_detectViolationType`):**
1. Consecutive (K1)
2. Imbalance (K2)
3. Duplicate (K3)

### 15.3 Tamamlanma Sekansı Animasyonları

| Animasyon | Gecikme | Süre | Yöntem |
|---|---|---|---|
| Lottie confetti | 0ms | ~2s | Lottie asset |
| Başlık ScaleTransition | 300ms | 500ms | easeOutBack |
| İstatistik kartları | 600ms | 300ms | FadeTransition |
| Paylaş butonu | 1600ms | 300ms | FadeTransition |
| Navigasyon seçeneği | 2000ms | 300ms | FadeTransition |

### 15.4 Navigasyon Animasyonları

| Animasyon | Süre | Easing |
|---|---|---|
| Tutorial sayfa geçişi (PageView) | 280ms | easeInOut |
| İlerleme noktası genişleme | 260ms | linear |
| Mod seçici tab (Menü) | 200ms | — |
| Başarım sayfa pop | Platform varsayılan | — |

---

## 16. Ayarlar & Erişilebilirlik

### 16.1 Altı Ayar — Detaylı

| Ayar | SharedPreferences Anahtarı | Tip | Varsayılan |
|---|---|---|---|
| Ses | `soundEnabled` | bool | `true` |
| Dokunsal geri bildirim | `hapticEnabled` | bool | `true` |
| Tema | `themeMode` | ThemeMode | `system` |
| Dil | `locale` | String | `'tr'` |
| Renk Körü Modu | `colorBlindMode` | bool | `false` |
| Sembol Teması | `activeSymbolTheme` | GameSymbolTheme | `zeroOne` |

Tüm değişiklikler anında `SharedPreferences`'a yazılır; uygulama kapanıp açıldığında korunur.

### 16.2 Ayarlar Sayfası Yapısı

```
GENEL & OYUN
├─ Ses (Switch)
├─ Dokunsal Geri Bildirim (Switch)
└─ Renk Körü Modu (Switch)

TEMA
├─ Açık Mod
├─ Koyu Mod
└─ Sistem Varsayılanı

TERCİHLER & YARDIM
├─ Dil (Türkçe / English)
├─ Sembol Teması (4 seçenek)
└─ Nasıl Oynanır? → /tutorial

HAKKINDA
├─ Uygulamayı Değerlendir → play.google.com/...
├─ Gizlilik Politikası → binarix.app/privacy
└─ Versiyon (package_info_plus'tan dinamik)
```

### 16.3 Renk Körü Erişilebilirliği — Tasarım Gerekçesi

Standart renk körü çözümü yalnızca rengi değiştirmektir. Binarix 4 boyutlu farklılaştırma uygular:

| Boyut | Normal | Renk Körü | Neden |
|---|---|---|---|
| **Renk** | Mavi (1) / Gri (0) | Wong Blue / Wong Orange | Deuteranopia/Protanopia güvenli |
| **Boyut** | Eşit | 1 büyük, 0 küçük | Renk görülmese bile boyut farkı okunur |
| **Ağırlık** | 1→w700, 0→w900 | 1→w900, 0→w400 | Font kalınlığı ek sinyal |
| **Şekil** | Aynı köşe | 1→10dp (yuvarlak), 0→3dp (keskin) | Şekil farkı renksiz de algılanır |

Bu 4 sinyal birlikte okunarak renk körü olan oyuncu hiçbir dezavantaj yaşamaz.

### 16.4 Dil Desteği

| Kod | Dil | Kapsam |
|---|---|---|
| `tr` | Türkçe | Tüm UI, başarımlar, rank isimleri |
| `en` | İngilizce | Tüm UI, başarımlar, rank isimleri |

`AppLocalizations.delegate` ile `flutter_localizations` entegrasyonu mevcuttur.

---

## 17. İstatistikler, Profil & Bulut

### 17.1 İstatistikler Sayfası

**Hero Banner:** Toplam çözülen bulmaca sayısı (büyük yazı)

**Mini Kartlar (3'lü):**
| Kart | İçerik |
|---|---|
| Ortalama Süre | Son N oyunun ortalaması |
| En İyi Süre | Tüm zamanların rekor süresi |
| Mevcut Streak | Ardışık günler |

**Hız Grafiği:**
- Son 7 oyun, fl_chart `LineChart`
- Y ekseni: dakika cinsinden süre
- X ekseni: 1–7 (en yeni sağda)
- Nokta hover: süre değeri tooltip

**Günlük Aktivite Izgarası:**
- 21 günlük görünüm (7 sütun × 3 hafta)
- Her kutu bir güne karşılık
- Boş: gri, oynanmış: primary renk tonu (oyun sayısına göre yoğunluk)

### 17.2 Streak Hesaplama

```dart
int calculateStreak(List<DateTime> gameDates) {
  // Tarihleri benzersiz günlere normalleştir
  final days = gameDates.map((d) => DateOnly(d)).toSet().toList()..sort();
  
  int streak = 0;
  DateTime check = DateOnly(DateTime.now());
  
  for (int i = days.length - 1; i >= 0; i--) {
    if (days[i] == check || days[i] == check.subtract(1 day)) {
      streak++;
      check = days[i];
    } else break;
  }
  return streak;
}
```

### 17.3 Profil Sayfası

| Bileşen | Açıklama |
|---|---|
| Kullanıcı adı | Misafir veya Google hesap adı |
| Avatar | Otomatik Google profil fotoğrafı (varsa) |
| Mevcut Rank | Rank adı + ilerleme çubuğu |
| Oyun İstatistikleri | Total / Ortalama süre / En iyi süre |
| Buluta Senkronize Et | Manuel tetikleme butonu |
| Çıkış Yap | Google hesabından çıkış |

### 17.4 Bulut Senkronizasyon

| Katman | Teknoloji |
|---|---|
| Kimlik Doğrulama | Firebase Authentication + Google Sign-In |
| Veri Depolama | Cloud Firestore |
| Yerel Depolama | sqflite (SQLite) |

**Senkronizasyon stratejisi:**
- Yerel DB her zaman önce kullanılır (offline-first)
- Giriş yapılınca veya "Senkronize Et" butonuna basılınca Firestore'a yazar
- Çakışma çözümü: sayaçlar için `max(local, cloud)`, best time için `min(local, cloud)`, settings için cloud kazanır

**Batch yazma güvenliği:**
- Firestore batch hard limit: 500 doc/batch
- `_uploadScores` 400'lük chunk'lara bölerek yazar — limit aşımı riski sıfır
- Skor dedup'u `created_at` alanı üzerinden yapılır (UNIQUE constraint)

---

## 18. Bulmaca ID Sistemi

### 18.1 Format Spesifikasyonu

```
BX-{boyut}-{zorlukChar}-{modChar}-{seedBase36}
```

| Alan | Değer Seti | Örnek |
|---|---|---|
| Prefix | Her zaman `BX` | `BX` |
| boyut | `4, 6, 8, 10, 12, 14` | `6` |
| zorlukChar | `E, M, H, X` | `H` |
| modChar | `C, P` | `C` |
| seedBase36 | Base-36 büyük harf, değişken uzunluk | `2CRPQ7KS` |

**Tam örnek:** `BX-6-H-C-2CRPQ7KS`

### 18.2 Karakter Eşlemeleri

| Zorluk | Char | Mod | Char |
|---|---|---|---|
| easy | `E` | Classic | `C` |
| medium | `M` | Binary+ | `P` |
| hard | `H` | | |
| expert | `X` | | |

### 18.3 Encode / Decode

```dart
// Encode:
String encode(int gridSize, TakuzuDifficulty diff, GameMode mode, int seed) {
  return "BX-$gridSize-${diff.char}-${mode.char}-${seed.toRadixString(36).toUpperCase()}";
}

// Decode:
PuzzleParams? decode(String id) {
  final parts = id.split('-');
  if (parts.length != 5 || parts[0] != 'BX') return null;
  final gridSize = int.tryParse(parts[1]);
  // ... validation ...
  final seed = int.parse(parts[4], radix: 36);
  return PuzzleParams(gridSize, diff, mode, seed);
}
```

Geçersiz format veya desteklenmeyen boyut → `null` döner, kullanıcıya hata mesajı gösterilir.

### 18.4 Kullanım Senaryoları

1. **Tekrar Oynama:** Oyuncu aynı bulmacayı çözmek için ID'yi kaydeder
2. **Arkadaşla Paylaşma:** "Bu bulmacayı çözebildin mi?" paylaşımı
3. **Streamer/İçerik Üretici:** Yayınlarında izleyicilere aynı bulmacayı verebilir
4. **Turnuva:** Organizatör aynı ID'yi tüm katılımcılara verir

---

## 19. Tutorial Sistemi

### 19.1 Erişim

`Ayarlar → Nasıl Oynanır?` → `/tutorial` rotası → `TutorialPage`

### 19.2 Yapı: 3 Sayfalık PageView

`PageView` + `PageController`, her sayfa bir kuralı kapsar. Yatay kaydırma veya butonlarla ilerlenir.

**Alt çubuk (tüm sayfalarda sabit):**
```
[Geri]   ● ● ●   [İleri / Tamam]
```
- Nokta göstergesi: aktif sayfa genişler (7dp → 20dp)
- Tamamlanan sayfalar yeşil dot
- Son sayfada "İleri" → "Tamam" olur ve Navigator.pop() tetiklenir

### 19.3 Sayfa 1 — Kural 1: Yan Yana Yasak

```
Kural 1     Yan Yana Yasak
────────────────────────────────────
Aynı rakamdan ardışık 3 veya daha
fazlası yan yana veya alt alta gelemez.

✗ Geçersiz — 3 aynı yan yana
 [1̲][1̲][1̲][0][ 0][ 1]
  ╰──╯ 3 ardışık!

✓ Geçerli — en fazla 2 aynı yan yana
 [1][1][0][ 1][ 0][ 0]
```

Amber renkte vurgulanan 3 ardışık hücre, alt bracket annotation ile işaretlenir. Yeşil vurgulu doğru örnek de gösterilir.

### 19.4 Sayfa 2 — Kural 2: Denge

```
Kural 2     Denge
────────────────────────────────────
Her satırda ve her sütunda eşit sayıda
0 ve 1 bulunmalıdır.

✗ Geçersiz — 3 tane 1, 1 tane 0
 [1][1][0][1]      1×3  0×1

✓ Geçerli — 2 tane 1, 2 tane 0
 [1][0][1][0]      1×2  0×2

ℹ Aynı kural sütunlar için de geçerlidir.
```

Sağda sayaç rozeti: `1×3 / 0×1` (kırmızı) vs `1×2 / 0×2` (yeşil).

### 19.5 Sayfa 3 — Kural 3: Benzersizlik

```
Kural 3     Benzersizlik
────────────────────────────────────
Hiçbir satır başka bir satırla,
hiçbir sütun başka bir sütunla
aynı olamaz.

✗ Geçersiz — özdeş iki satır
 [1][0][1][0]
    = Aynı!
 [1][0][1][0]

✓ Geçerli — her satır benzersiz
 [1][0][1][0]
    ≠ Farklı ✓
 [0][1][0][1]
```

---

## 20. Veri Modeli

### 20.1 TakuzuBoard

```dart
class TakuzuBoard {
  final int size;               // Grid boyutu (4, 6, 8, 10, 12, 14)
  List<int> _rows;              // Satır bitmask: 1-bitler
  List<int> _filled;            // Satır bitmask: dolu bitler
  List<Cell> _cells;            // Flat liste: size² Cell

  bool get isSolved;            // Tüm hücreler dolu ve geçerli
  bool hasTriple(int row);      // K1 kontrolü — O(1)
  bool rowBalanced(int row);    // K2 kontrolü — O(1)
  bool hasRowDuplicates();      // K3 kontrolü — O(n)
  Cell cellAt(int row, int col);
  TakuzuBoard copyWith(...);    // Immutable güncelleme
}
```

### 20.2 Cell

```dart
class Cell {
  final int?  value;        // null=boş, 0 veya 1
  final bool  isGiven;      // Başlangıçta verilen hücre
  final bool  hasViolation; // Kural ihlali marker
}
```

### 20.3 GameSession

```dart
class GameSession {
  final TakuzuBoard    board;
  final TakuzuDifficulty difficulty;
  final int            gridSize;
  final GameMode       gameMode;
  final String?        puzzleId;
  final PlusConstraints? constraints;  // Binary+ için
  final Duration       elapsed;
  final int            hintsUsed;
  final int            errorCount;
  final int            undoCount;
  final int            moveCount;
  final int            hintStage;      // 0, 1, 2, 3
  final HintData?      activeHint;
  final bool           canUndo;
}
```

### 20.4 PlusConstraints & PlusConstraint

```dart
class PlusConstraints {
  final List<PlusConstraint> items;
  bool get isEmpty => items.isEmpty;
}

class PlusConstraint {
  final int             row1, col1;     // İlk hücre pozisyonu
  final int             row2, col2;     // İkinci hücre pozisyonu
  final ConstraintType  type;           // equal veya different
  final bool            isHorizontal;   // Yatay mı dikey mi?
}

enum ConstraintType { equal, different }
```

### 20.5 HintData

```dart
class HintData {
  final HintType     type;         // consecutive, gap, quota, ...
  final int?         targetRow;
  final int?         targetCol;
  final int?         suggestedValue;
  final String       message;      // Oyuncuya gösterilecek metin
  final List<int>    hlRows;       // Vurgulanacak satırlar
  final List<int>    hlCols;       // Vurgulanacak sütunlar
  final List<(int,int)> hlCells;   // Vurgulanacak özel hücreler
  final bool         isError;      // Mevcut yanlış hücre mi?
}
```

### 20.6 ScoreRecord (SQLite)

```sql
CREATE TABLE scores (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  grid_size   INTEGER NOT NULL,
  difficulty  TEXT    NOT NULL,
  duration_ms INTEGER NOT NULL,
  score       INTEGER NOT NULL,
  stars       INTEGER NOT NULL CHECK(stars IN (1,2,3)),
  created_at  INTEGER NOT NULL  -- Unix timestamp (ms)
);
```

---

## 21. Teknik Mimari

### 21.1 Geliştirme Ortamı

| Bileşen | Versiyon |
|---|---|
| Flutter | 3.41.5 |
| Dart | 3.11.3 |
| Java | 21 |
| Kotlin | 2.2.20 |
| Gradle | 8.14 |
| AGP (Android Gradle Plugin) | 8.11.1 |
| compileSdk | 36 |
| minSdk | 24 (Android 7.0) |

### 21.2 Proje Klasör Yapısı

```
lib/
├── app/
│   ├── app.dart               # BinarixApp root widget
│   ├── routes.dart            # Tüm named route tanımları
│   └── theme/
│       ├── app_colors.dart    # Renk sabitleri
│       └── app_theme.dart     # Light & Dark ThemeData
├── core/
│   ├── constants/
│   │   ├── app_constants.dart # maxUndoSteps, cellSizeMax, ...
│   │   └── enums.dart         # GameSymbolTheme, ...
│   ├── di/
│   │   └── injection_container.dart  # GetIt kayıtları
│   ├── theme/
│   │   ├── color_tokens.dart  # Semantik renk token sistemi
│   │   ├── text_styles.dart   # AppTextStyles
│   │   └── spacing.dart       # Spacing sabitleri
│   ├── utils/
│   └── widgets/
│       ├── atoms/app_button.dart
│       └── binarix_scaffold.dart
├── engine/                    # Saf Dart — Flutter import YOK
│   ├── takuzu_board.dart
│   ├── takuzu_solver.dart
│   ├── takuzu_generator.dart
│   ├── takuzu_difficulty.dart
│   ├── game_mode.dart
│   ├── plus_constraints.dart
│   ├── hint_engine.dart
│   ├── puzzle_id_service.dart
│   └── main_wrapper.dart
├── features/
│   ├── achievements/
│   │   ├── domain/
│   │   └── presentation/
│   │       ├── cubit/achievement_cubit.dart
│   │       └── pages/achievements_page.dart
│   ├── auth/
│   │   └── presentation/cubit/auth_cubit.dart
│   ├── game/
│   │   ├── domain/
│   │   │   ├── entities/ (board.dart, game_session.dart, ...)
│   │   │   ├── repositories/game_repository.dart
│   │   │   └── usecases/ (generate_puzzle, validate_move, ...)
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── repositories/game_repository_impl.dart
│   │   │   └── datasources/
│   │   └── presentation/
│   │       ├── bloc/ (game_bloc, game_event, game_state)
│   │       ├── pages/ (game_page, game_win_page)
│   │       └── widgets/ (board_widget, cell_widget, timer_widget)
│   ├── menu/
│   │   └── presentation/pages/menu_page.dart
│   ├── settings/
│   │   └── presentation/
│   │       ├── cubit/ (settings_cubit, settings_state)
│   │       └── pages/settings_page.dart
│   ├── splash/
│   ├── statistics/
│   │   └── presentation/
│   │       ├── cubit/statistics_cubit.dart
│   │       └── pages/statistics_page.dart
│   └── tutorial/
│       └── tutorial_page.dart
├── generated/
│   └── l10n/ (app_localizations.dart, _tr.dart, _en.dart)
└── main.dart
```

### 21.3 Katmanlı Mimari

```
                    ┌────────────────────────────────┐
Presentation Layer  │  BLoC / Cubit + Flutter UI     │
                    │  game_bloc, settings_cubit, ... │
                    └──────────────┬─────────────────┘
                                   │ (UseCase calls)
                    ┌──────────────▼─────────────────┐
Domain Layer        │  Pure Dart — No Flutter Import  │
                    │  Entities, Repositories, UseCases│
                    └──────────────┬─────────────────┘
                                   │ (Repository impl)
                    ┌──────────────▼─────────────────┐
Data Layer          │  Repository Impls + DataSources  │
                    │  SQLite, SharedPrefs, Firestore  │
                    └────────────────────────────────┘
```

**Bağımlılık yönü:** Presentation → Domain ← Data (Clean Architecture)

### 21.4 BLoC Durum Makinesi

```
GameInitial
    │ StartGame(gridSize, difficulty, seed?, gameMode)
    ▼
GameLoading
    │ [compute() tamamlandı]
    ▼
GameInProgress
    ├─ CellTapped   → GameInProgress (updated board)
    ├─ UndoRequested → GameInProgress (previous board)
    ├─ HintRequested → GameInProgress (hint stage++)
    ├─ BoardReset    → GameInProgress (clean board)
    ├─ GamePaused    → GameInProgress (timer stopped)
    ├─ GameResumed   → GameInProgress (timer resumed)
    ├─ TimerTicked   → GameInProgress (elapsed++)
    └─ [Puzzle solved] → GameCompleted
GameCompleted (final)
GameError (final)
```

### 21.5 Dependency Injection (GetIt)

```
DataSources
  ├─ LocalGameDataSource (sqflite)
  ├─ SharedPreferences
  └─ FirebaseFirestore

Repositories
  ├─ GameRepository (LocalGameDataSource)
  ├─ SettingsRepository (SharedPreferences)
  └─ CloudRepository (Firestore)

UseCases
  ├─ GeneratePuzzle
  ├─ ValidateMove
  ├─ CheckCompletion
  ├─ GetHint
  └─ CalculateScore

BLoCs / Cubits
  ├─ GameBloc (GeneratePuzzle, ValidateMove, ...)
  ├─ SettingsCubit (SettingsRepository)
  ├─ AchievementCubit (SharedPreferences)
  ├─ StatisticsCubit (GameRepository)
  └─ AuthCubit (FirebaseAuth, GoogleSignIn)
```

### 21.6 Temel Paketler

**Üretim bağımlılıkları:**

| Paket | Sürüm | Kullanım |
|---|---|---|
| `flutter_bloc` | ^8.1.6 | State management |
| `equatable` | ^2.0.7 | Value equality |
| `get_it` | ^7.7.0 | Dependency injection |
| `shared_preferences` | ^2.3.3 | Yerel ayar kalıcılığı |
| `sqflite` | ^2.4.1 | İstatistik veritabanı |
| `sqflite_common_ffi` | ^2.3.4 | Desktop/test FFI desteği |
| `lottie` | ^3.1.3 | Confetti animasyonu |
| `fl_chart` | ^1.2.0 | İstatistik grafikleri |
| `just_audio` | ^0.9.40 | Ses sistemi |
| `firebase_core` | ^3.9.0 | Firebase başlatma |
| `firebase_auth` | ^5.4.0 | Kimlik doğrulama |
| `cloud_firestore` | ^5.5.0 | Bulut senkronizasyon |
| `google_sign_in` | ^6.2.2 | Google giriş |
| `share_plus` | ^10.1.4 | Sonuç paylaşımı |
| `url_launcher` | ^6.3.0 | Harici bağlantılar |
| `package_info_plus` | ^8.1.0 | Versiyon bilgisi |
| `flutter_animate` | ^4.5.2 | Implicit animasyonlar |
| `tutorial_coach_mark` | 1.3.3 | Tutorial overlay'leri |
| `screenshot` | ^3.0.0 | Ekran görüntüsü |
| `flutter_localizations` | SDK | i18n altyapısı |
| `intl` | ^0.20.2 | Yerelleştirme |

> **Not:** `google_fonts` paketi kaldırıldı. Nunito fontları `assets/fonts/` altında yerel olarak yüklenmektedir (offline destek + CDN bağımsızlığı).

**Geliştirme bağımlılıkları:**

| Paket | Sürüm | Kullanım |
|---|---|---|
| `flutter_test` | SDK | Widget & birim test altyapısı |
| `bloc_test` | ^9.1.7 | BLoC/Cubit test yardımcıları |
| `mocktail` | ^1.0.4 | Mock/fake oluşturma |
| `fake_cloud_firestore` | ^3.0.5 | In-memory Firestore (sync testleri) |
| `flutter_lints` | ^4.0.0 | Lint kuralları |
| `flutter_launcher_icons` | ^0.14.3 | Uygulama ikonu üretimi |

### 21.7 Performans Hedefleri

| Metrik | Hedef | Ölçüm Yöntemi |
|---|---|---|
| Uygulama soğuk açılış | < 2 saniye | SplashPage → MainWrapper |
| 4×4 bulmaca üretimi | < 5ms | Isolate içi |
| 6×6 bulmaca üretimi | < 10ms | Isolate içi |
| 8×8 bulmaca üretimi | 10–40ms | Isolate içi |
| 10×10 üretimi (Flutter) | < 500ms | Isolate dahil |
| 12×12 üretimi (Flutter) | < 2s | Isolate dahil |
| 14×14 üretimi | 80–250ms | Şablon optimizasyonu |
| Hücre animasyonu | 60 FPS | Frame monitoring |
| Bellek kullanımı | < 100MB | Android Profiler |
| APK boyutu | < 20MB | Release build |
| Crash-free rate | ≥ %99,5 | Firebase Crashlytics |

---

## 22. Hata Yönetimi & Test Stratejisi

### 22.1 Hata Yönetimi Prensipleri

| Kural | Gerekçe |
|---|---|
| Genel `catch(e)` yasak | Spesifik exception tipleri debugging'i kolaylaştırır |
| Ses hataları sessizce yutulur | Ses hatası oyunu durdurmamalı |
| Generator timeout → yeni deneme | Kullanıcıya gösterilmez, loglama yapılır |
| Network hataları graceful degradation | Offline modu her zaman çalışır |
| Firestore sync başarısız → local devam | Veri kaybı riski sıfır |

### 22.2 GameError Durumu

```
GameError(message: String)
```
Üretim başarısız olursa `GameError` durumuna geçilir ve kullanıcıya:
- "Bulmaca oluşturulamadı" mesajı
- "Menüye Dön" butonu gösterilir

### 22.3 Test Stratejisi

| Katman | Kapsam | Araç | Dosya | Test Sayısı |
|---|---|---|---|---|
| Engine | TakuzuBoard (K1/K2/K3) + TakuzuSolver | `flutter_test` | `test/engine/takuzu_solver_test.dart` | 36 |
| BLoC | GameBloc — tüm event'ler (StartGame, TimerTicked, UndoRequested, BoardReset, GamePaused/Resumed, HintRequested) | `bloc_test` + `mocktail` | `test/features/game/presentation/bloc/game_bloc_test.dart` | 17 |
| Servis | SyncService — achievement/settings merge, score upload/download, dedup | `fake_cloud_firestore` + `sqflite_common_ffi` | `test/core/sync/sync_service_test.dart` | 16 |

**Toplam: 69 birim testi** — tüm testler `flutter test` ile çalıştırılır.

> `CellTapped` event'i `AudioService.instance` (singleton) çağırdığından platform channel mock'u gerektirmekte; bu handler ayrı entegrasyon testlerine bırakılmıştır.

**Kritik test senaryoları:**
- 4×4 bulmaca K1/K2/K3 ihlali tespiti
- Benzersizlik garantisi (solver) + deterministik tekrar çalıştırma
- Achievement merge: `max()` sayaçlar, `min()` best-time, union unlocked
- Settings merge: cloud öncelikli overwrite
- Score dedup: aynı `created_at` iki kez eklenmemeli
- Undo stack geri yükleme ve temizlik
- Hint 3 aşamalı akış (stage 0→1→2→hücreye yerleştirme)

---

## 23. Tasarım Kısıtları (İhlal Edilemez)

Bu kurallar projenin kimliğini ve kalitesini korur. Hiçbir özellik geliştirme veya optimizasyon çalışması bu kuralları çiğnememelidir.

| # | Kural | Gerekçe |
|---|---|---|
| 1 | Kural ihlali rengi **amber `#FFA000`** — kırmızı YASAK | Kırmızı oyuncuyu strese sokar; amber uyarıcı ama nazik |
| 2 | 0 ve 1 hem **renk** hem **şekil** ile ayrılmalı | Renk tek başına erişilebilir değil |
| 3 | Domain katmanında **Flutter importu yasak** | Saf Dart → test edilebilirlik + taşınabilirlik |
| 4 | **BLoC içinde iş mantığı yasak** — her zaman UseCase | Mantık UI katmanına sızdığında test edilemez |
| 5 | **Hardcoded hex renk yasak** — token kullan | Tema değişikliklerinde tek kaynak |
| 6 | **Bulmaca üretimi sırasında ve tamamlanma sekansında reklam gösterilmez** | Akış kırılmamalı; bu anlarda oyuncu en yoğun deneyimdedir |
| 7 | `var` kullanma — **`final` kullan** | Immutability → yan etki azaltma |
| 8 | **Genel `catch(e)` yasak** — spesifik exception tipleri | Hata türleri bilinmeli ve özel işlenmeli |
| 9 | Hücre döngüsü: **boş → 1 → 0 → boş** (tek dokunuş) | Tutarlı UX; oyuncu her adımda ne olacağını bilir |
| 10 | Grid üretimi **her zaman `compute()` ile Isolate'te** | UI thread asla bloklanmaz; 60 FPS korunur |

---

## 24. Bilinen Eksikler & Geliştirme Backlog'u

### 24.1 Mevcut Eksikler (v1.0)

| # | Eksik | Etki | Öncelik |
|---|---|---|---|
| 1 | Başarım #56 (Doğum Günü Biti) — kod yok | Başarım açılamaz | Orta |
| 2 | Başarım #57 (Hızlı Terk) — kod yok | Başarım açılamaz | Düşük |
| 3 | Başarım #58 (Mükemmel Hafta) — kod yok | Başarım açılamaz | Orta |
| 4 | Başarım #59 (Sonsuz Döngü) — kod yok | Başarım açılamaz | Düşük |
| 5 | Kalem/Not modu yok | Gelişmiş oyuncular için eksik araç | Yüksek |
| 6 | Günlük bulmaca modu yok | Retention artırıcı özellik eksik | Yüksek |
| 7 | Leaderboard yok | Sosyal rekabet eksik | Orta |

### 24.2 v2.0 Feature Backlog'u

| Özellik | Açıklama | Öncelik |
|---|---|---|
| **Kalem/Not Modu** | Geçici işaretler, yarı saydam overlay | Yüksek |
| **Günlük Bulmaca** | Her gün aynı bulmaca, global streak | Yüksek |
| **Başarım #56–59 İmplementasyonu** | 4 eksik başarımın kodu yazılmalı | Orta |
| **Global Leaderboard** | Firestore tabanlı haftalık/aylık sıralama | Orta |
| **Tema Paketi** | Ek renk temaları (Orman, Okyanus, Gece) | Düşük |
| **Öğretici Bulmaca Modu** | Adım adım yönlendirmeli bulmacalar | Orta |
| **İstatistik Genişletme** | Grid boyutuna göre filtreleme, performans trendi | Düşük |
| **Widget Desteği** | Ana ekran bulmaca widget'ı (küçük grid) | Düşük |
| **Tablet Optimizasyonu** | Büyük ekranlarda iki sütunlu layout | Düşük |

### 24.3 Teknik Borç

| Alan | Sorun | Durum | Çözüm Önerisi |
|---|---|---|---|
| `settings_page.dart` | `updateColorBlindMode`, `updateSymbolTheme` hataları | Açık | SettingsCubit metodlarını güncelle |
| `game_page.dart` | `_InfoSectionHeader`, `_InfoLine`, `_InfoRule` — kullanılmıyor | Açık | Dead code temizliği |
| Tutorial | `tutorial_coach_mark` paketi kaldırıldı, l10n'de eski key'ler | **Geçersiz** | Paket hâlâ aktif (pubspec + tutorial_manager.dart), tüm key'ler kullanımda |
| `SyncService._uploadScores` | Firestore 500 doc/batch hard limiti → tek toplu yazım riski | **Çözüldü** | 400'lük chunk'lara bölündü (v2.1) |

---

*Binarix GDD v2.1 — Bu belge Binarix v1.0 kaynak kodundan eksiksiz olarak çıkarılmış ve detaylandırılmıştır.*  
*Son güncelleme: Nisan 2026 — Logiko*  
*v2.1 değişiklikleri: Paket versiyonları güncellendi · SyncService batch fix · 69 birim testi eklendi (Engine/BLoC/Sync) · Test stratejisi bölümü yeniden yazıldı · Teknik borç tablosu güncellendi*
