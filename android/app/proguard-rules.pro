# Keep Flutter & Da Vinci Sense native MethodChannel classes under R8 minification
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.davincisense.da_vinci_sense.MainActivity { *; }
-keep class xyz.luan.audioplayers.** { *; }

# Flutter Engine optionally references Play Core deferred components (unused here)
-dontwarn com.google.android.play.core.**
