import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'app_database.dart';

class AppDatabaseConnection {
  static AppDatabase? _instance;

  static AppDatabase get instance {
    if (_instance != null) return _instance!;
    throw Exception('Database not initialized. Call initialize() first.');
  }

  static Future<void> initialize() async {
    if (_instance != null) return;

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'journal.db'));
    
    // Apply SQLite optimizations for Flutter
    sqlite3.open(file.path).dispose();

    _instance = AppDatabase(
      LazyDatabase(() async {
        return NativeDatabase.createInBackground(file);
      }),
    );
  }

  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }
}
