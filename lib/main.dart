import 'dart:async';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'package:binarix/app/app.dart';
import 'package:binarix/core/ads/ad_service.dart';
import 'package:binarix/core/ads/purchase_service.dart';
import 'package:binarix/core/di/injection_container.dart' as di;
import 'package:binarix/core/services/audio_service.dart';
import 'package:binarix/firebase_options.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);

  // recordFlutterFatalError DEĞİL: layout overflow gibi widget-katmanı
  // hataları uygulamayı çökertmez, sadece kırmızı/sarı şerit gösterir.
  // Bunları "fatal" işaretlemek Crashlytics'te gerçek olmayan çökme
  // raporları üretiyordu (örn. "RenderFlex overflowed by 28 pixels").
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Yalnızca dikey mod
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await AdService.instance.initialize();

  // Ses dosyalarını önceden yükle — splash ekranı zaten gösteriliyor
  // olduğundan başlangıcı bloklamaya gerek yok.
  unawaited(AudioService.instance.preload());

  // Bağımlılık enjeksiyonu başlat
  try {
    await di.init();
    await PurchaseService.instance.initialize(di.sl());
  } catch (e, st) {
    // DI başlatma hatası — uygulamayı yine de göster,
    // hata FlutterError.onError üzerinden loglanır.
    debugPrint('DI init hatası: $e\n$st');
  }

  runApp(const BinarixApp());
}
