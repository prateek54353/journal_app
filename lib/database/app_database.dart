import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('JournalEntry')
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get content => text().withLength(min: 1)();
  
  TextColumn get mood => text().withLength(max: 50)();
  TextColumn get tags => text().withLength(max: 500)(); // JSON array of tags
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  
  TextColumn get images => text().withLength(max: 2000)(); // JSON array of image paths
  TextColumn get audioNote => text().nullable()(); // Path to audio file
  
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  
  TextColumn get weather => text().nullable().withLength(max: 100)();
  TextColumn get location => text().nullable().withLength(max: 200)();
}

@DataClassName('AppSettings')
class Settings extends Table {
  IntColumn get id => integer().autoIncrement()();
  
  TextColumn get key => text().withLength(min: 1, max: 100)();
  TextColumn get value => text()();
  
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [JournalEntries, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Add migration logic when schema version changes
      },
    );
  }

  // Journal Entry CRUD Operations
  Future<List<JournalEntry>> getAllJournalEntries() => select(journalEntries).get();
  
  Future<List<JournalEntry>> getJournalEntriesByDateRange(DateTime start, DateTime end) {
    return (select(journalEntries)
      ..where((tbl) => tbl.createdAt.isBetweenValues(start, end))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<List<JournalEntry>> getFavoriteEntries() {
    return (select(journalEntries)
      ..where((tbl) => tbl.isFavorite.equals(true))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<List<JournalEntry>> searchJournalEntries(String query) {
    final lowerQuery = query.toLowerCase();
    return (select(journalEntries)
      ..where((tbl) => 
        tbl.title.like('%$lowerQuery%') | 
        tbl.content.like('%$lowerQuery%') |
        tbl.tags.like('%$lowerQuery%')
      )
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<List<JournalEntry>> getEntriesByTag(String tag) {
    return (select(journalEntries)
      ..where((tbl) => tbl.tags.like('%$tag%'))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<List<JournalEntry>> getEntriesByMood(String mood) {
    return (select(journalEntries)
      ..where((tbl) => tbl.mood.equals(mood))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])
    ).get();
  }

  Future<JournalEntry> getJournalEntryById(int id) =>
      (select(journalEntries)..where((tbl) => tbl.id.equals(id))).getSingle();

  Future<int> insertJournalEntry(JournalEntriesCompanion entry) =>
      into(journalEntries).insert(entry);

  Future<bool> updateJournalEntry(JournalEntry entry) =>
      update(journalEntries).replace(entry);

  Future<int> deleteJournalEntry(int id) =>
      (delete(journalEntries)..where((tbl) => tbl.id.equals(id))).go();

  Future<int> toggleFavorite(int id, bool isFavorite) {
    return (update(journalEntries)..where((tbl) => tbl.id.equals(id)))
        .write(JournalEntriesCompanion(isFavorite: Value(isFavorite)));
  }

  // Settings Operations
  Future<AppSetting?> getSetting(String key) =>
      (select(settings)..where((tbl) => tbl.key.equals(key))).getSingleOrNull();

  Future<void> setSetting(String key, String value) async {
    final existing = await getSetting(key);
    if (existing != null) {
      await (update(settings)..where((tbl) => tbl.key.equals(key)))
          .write(SettingsCompanion(value: Value(value)));
    } else {
      await into(settings).insert(SettingsCompanion(
        key: Value(key),
        value: Value(value),
      ));
    }
  }

  Future<void> deleteSetting(String key) =>
      (delete(settings)..where((tbl) => tbl.key.equals(key))).go();
}
