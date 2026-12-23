# WorkManager (PendingSyncWorker) keeps its state in a Room database. Room
# creates the generated WorkDatabase_Impl by reflection through its no-argument
# constructor, which R8 removes in release builds, crashing the app at start-up
# ("NoSuchMethodException: androidx.work.impl.WorkDatabase_Impl.<init> []").
-keep class * extends androidx.room.RoomDatabase { <init>(); }
