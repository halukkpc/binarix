import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:binarix/app/app.dart';
import 'package:binarix/core/di/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Yalnızca dikey mod
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Bağımlılık enjeksiyonu başlat
  try {
    await di.init();
  } catch (e, st) {
    // DI başlatma hatası — uygulamayı yine de göster,
    // hata FlutterError.onError üzerinden loglanır.
    debugPrint('DI init hatası: $e\n$st');
  }

  runApp(const BinarixApp());
}
