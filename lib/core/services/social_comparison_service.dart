import 'package:cloud_firestore/cloud_firestore.dart';

/// Günlük bulmaca çözüm sürelerini anonim olarak Firestore'a kaydeder
/// (kullanıcı kimliği yok — sadece süre + tarih) ve kullanıcının o günün
/// diğer oyuncularına göre yüzdelik dilimini hesaplar.
class SocialComparisonService {
  static const _collection = 'daily_puzzle_times';

  /// Yüzdelik dilimin anlamlı olması için gereken asgari örnek sayısı.
  static const minSamples = 5;

  final FirebaseFirestore _firestore;

  SocialComparisonService(this._firestore);

  String _todayKey() {
    final now = DateTime.now().toUtc();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  /// Çözüm süresini anonim olarak kaydeder. Bu özellik opsiyonel olduğundan
  /// Firestore'a erişilemezse (offline, izin hatası vb.) sessizce yutulur —
  /// oyun akışını bloklamaz.
  Future<void> recordTime(int durationSeconds) async {
    try {
      await _firestore.collection(_collection).add({
        'durationSeconds': durationSeconds,
        'date': _todayKey(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Sessizce yut.
    }
  }

  /// Bugün kaydedilen sürelere göre kullanıcının oyuncuların yüzde kaçından
  /// daha hızlı olduğunu döndürür (0-100). Firestore'a erişilemiyorsa veya
  /// örnek sayısı [minSamples]'ın altındaysa null döner — bu durumda mesaj
  /// hiç gösterilmemeli.
  Future<int?> fasterThanPercentage(int durationSeconds) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('date', isEqualTo: _todayKey())
          .get();

      final times = snapshot.docs
          .map((doc) => doc.data()['durationSeconds'] as int?)
          .whereType<int>()
          .toList();

      if (times.length < minSamples) return null;

      final slowerCount = times.where((t) => t > durationSeconds).length;
      return ((slowerCount / times.length) * 100).round();
    } catch (_) {
      return null;
    }
  }
}
