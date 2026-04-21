-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.example.binarix.** { *; }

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
