# flutter_local_notifications 18.x + Gson 2.8.9 (R8 full mode).
# Neither ships consumer rules; without these, scheduling and the boot receiver
# fail with "Missing type parameter".
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
-keepclassmembers,allowobfuscation class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keep class com.dexterous.** { *; }
-dontwarn sun.misc.**

# Firebase components (incl. Cloud Functions) are instantiated by class name
# from manifest meta-data. The SDKs bring the rest of their own rules.
-keep class * implements com.google.firebase.components.ComponentRegistrar { void <init>(); }

# Readable release stack traces in Crashlytics.
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
