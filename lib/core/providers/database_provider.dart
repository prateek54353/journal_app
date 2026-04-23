import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/database/app_database.dart';
import 'package:journal_app/database/database_connection.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabaseConnection.instance;
});

final journalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getAllJournalEntries().watch();
});

final favoriteEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getFavoriteEntries().watch();
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.family<List<JournalEntry>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final db = ref.watch(databaseProvider);
  return db.searchJournalEntries(query);
});
