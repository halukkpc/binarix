import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:binarix/app/app.dart';
import 'package:binarix/core/ads/ad_service.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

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

  // Reklam SDK'sını başlat
  await AdService.instance.initialize();

  runApp(const BinarixApp());
}
