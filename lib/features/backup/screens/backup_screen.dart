import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:journal_app/core/providers/database_provider.dart';
import 'package:journal_app/database/app_database.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Backup'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 48, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  const Text(
                    'Import a JSON backup file to restore your journal entries.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Note: This will merge with existing entries. Duplicate entries will be skipped.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _importBackup(context, ref),
            icon: const Icon(Icons.upload_file),
            label: const Text('Select Backup File'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return;
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString);

      if (!jsonData.containsKey('entries')) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid backup file format')),
          );
        }
        return;
      }

      final db = ref.read(databaseProvider);
      final entriesList = jsonData['entries'] as List;
      int imported = 0;
      int skipped = 0;

      for (final entryData in entriesList) {
        try {
          final entry = JournalEntry.fromJson(entryData as Map<String, dynamic>);
          
          // Check if entry already exists
          final existing = await (db.select(db.journalEntries)
            ..where((tbl) => tbl.id.equals(entry.id))
          ).getSingleOrNull();

          if (existing == null) {
            await db.insertJournalEntry(JournalEntriesCompanion(
              id: Value(entry.id),
              title: Value(entry.title),
              content: Value(entry.content),
              mood: Value(entry.mood),
              tags: Value(entry.tags),
              images: Value(entry.images),
              audioNote: Value(entry.audioNote),
              isFavorite: Value(entry.isFavorite),
              weather: Value(entry.weather),
              location: Value(entry.location),
              createdAt: Value(entry.createdAt),
              updatedAt: Value(entry.updatedAt),
            ));
            imported++;
          } else {
            skipped++;
          }
        } catch (e) {
          // Skip invalid entries
          skipped++;
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported $imported entries, skipped $skipped'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error importing backup: $e')),
        );
      }
    }
  }
}
