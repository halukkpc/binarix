# NOT (2026-07): io.flutter.**, com.logiko.binarix.**, androidx.lifecycle.**
# ve androidx.annotation.** için buradaki toptan -keep kuralları kaldırıldı.
# Flutter embedding AAR'ı ve androidx kütüphaneleri kendi consumer proguard
# kurallarını zaten taşıyor; toptan keep'ler R8 optimizasyon/karartma oranını
# %30'a düşürüyordu (Play Console "Teknik kalite" uyarısı).
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep Parcelable implementation classes
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator CREATOR;
}

# Perf: allow obfuscation of non-public classes
-dontwarn io.flutter.embedding.engine.FlutterEngine
-dontwarn androidx.lifecycle.**
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# flutter_local_notifications — R8 full mode'da BroadcastReceiver silinmesini önle
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# AGP 9 (R8 9.x): Room, veritabanı impl sınıfını yansımayla yüklüyor
# (Class.forName + newInstance). R8 bunu göremeyip WorkDatabase_Impl'in
# üyelerini (parametresiz kurucu dahil) siliyordu; uygulama açılışta
# "Failed to create an instance of WorkDatabase" ile çöküyordu (1.3.0+13).
# WorkManager'ı reklam SDK'sı (play-services-ads) çekiyor.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# Firebase de bileşen kayıtçılarını yansımayla yüklüyor (ComponentDiscovery →
# Class.forName + newInstance). Toptan io.flutter.plugins.** keep'i kaldırılınca
# R8 9, FlutterFire kayıtçılarını budadı; uygulama "FirebaseCrashlytics
# component is not present" ile Firebase'siz kalıyordu (çökme yok ama
# Crashlytics/Analytics sessizce devre dışı). Kayıtçılar küçük sınıflardır;
# tamamını korumak boyutu ölçülür şekilde etkilemez.
-keep class com.google.firebase.components.ComponentRegistrar { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
