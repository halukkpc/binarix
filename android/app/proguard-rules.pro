-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.logiko.binarix.** { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep Parcelable implementation classes
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator CREATOR;
}

# Keep map markers and UI state classes
-keep class androidx.lifecycle.** { *; }
-keep class androidx.annotation.** { *; }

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
