/// Binarix uygulama hata hiyerarşisi.
///
/// Tüm hatalar bu sealed class'tan türer; böylece exhaustive switch
/// ile tüm durumlar derleme zamanında ele alınır.
sealed class BinarixException implements Exception {
  final String message;
  const BinarixException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Bulmaca üretimi başarısız olduğunda fırlatılır.
class PuzzleGenerationException extends BinarixException {
  const PuzzleGenerationException([
    super.message = 'Bulmaca üretilemedi.',
  ]);
}

/// Veritabanı işlemlerinde hata oluştuğunda fırlatılır.
class StorageException extends BinarixException {
  const StorageException([
    super.message = 'Depolama hatası.',
  ]);
}

/// Geçersiz hamle yapılmaya çalışıldığında fırlatılır.
class InvalidMoveException extends BinarixException {
  const InvalidMoveException([
    super.message = 'Geçersiz hamle.',
  ]);
}

/// İstenen veri bulunamadığında fırlatılır.
class NotFoundException extends BinarixException {
  const NotFoundException([
    super.message = 'Kayıt bulunamadı.',
  ]);
}
