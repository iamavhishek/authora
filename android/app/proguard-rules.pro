# SQLCipher's native bindings must retain their JNI entry points.
-keep class net.sqlcipher.** { *; }
-keep class net.zetetic.database.sqlcipher.** { *; }
