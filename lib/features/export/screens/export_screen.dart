import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:journal_app/core/providers/database_provider.dart';
import 'package:journal_app/core/constants/app_constants.dart';
import 'package:path_provider/path_provider.dart';

class ExportScreen extends ConsumerWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Journal'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildExportOption(
            context,
            ref,
            Icons.description,
            'Markdown',
            'Export as Markdown file',
            () => _exportAsMarkdown(context, ref),
          ),
          _buildExportOption(
            context,
            ref,
            Icons.code,
            'JSON',
            'Export as JSON backup',
            () => _exportAsJSON(context, ref),
          ),
          _buildExportOption(
            context,
            ref,
            Icons.folder_zip,
            'ZIP',
            'Export as ZIP with attachments',
            () => _exportAsZIP(context, ref),
          ),
          _buildExportOption(
            context,
            ref,
            Icons.picture_as_pdf,
            'PDF',
            'Export as printable PDF',
            () => _exportAsPDF(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOption(
    BuildContext context,
    WidgetRef ref,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<void> _exportAsMarkdown(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(databaseProvider);
      final entries = await db.getAllJournalEntries();

      final markdown = StringBuffer();
      markdown.writeln('# Journal Export\n');
      markdown.writeln('Exported on: ${DateTime.now()}\n');
      markdown.writeln('---\n');

      for (final entry in entries) {
        markdown.writeln('## ${entry.title}');
        markdown.writeln('**Date:** ${entry.createdAt}');
        markdown.writeln('**Mood:** ${entry.mood}');
        markdown.writeln('\n${entry.content}\n');
        markdown.writeln('---\n');
      }

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/journal_export.md');
      await file.writeAsString(markdown.toString());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to ${file.path}')),
        );
        await Share.shareXFiles([XFile(file.path)]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting: $e')),
        );
      }
    }
  }

  Future<void> _exportAsJSON(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(databaseProvider);
      final entries = await db.getAllJournalEntries();

      final exportData = {
        'version': AppConstants.appVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'entries': entries.map((e) => e.toJson()).toList(),
      };

      final jsonString = jsonEncode(exportData);

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/journal_backup.json');
      await file.writeAsString(jsonString);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to ${file.path}')),
        );
        await Share.shareXFiles([XFile(file.path)]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting: $e')),
        );
      }
    }
  }

  Future<void> _exportAsZIP(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(databaseProvider);
      final entries = await db.getAllJournalEntries();

      final exportData = {
        'version': AppConstants.appVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'entries': entries.map((e) => e.toJson()).toList(),
      };

      final jsonString = jsonEncode(exportData);

      final directory = await getApplicationDocumentsDirectory();
      final jsonFile = File('${directory.path}/journal_backup.json');
      await jsonFile.writeAsString(jsonString);

      // TODO: Add images and audio to ZIP
      // For now, just export JSON

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ZIP export - JSON only for now')),
        );
        await Share.shareXFiles([XFile(jsonFile.path)]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting: $e')),
        );
      }
    }
  }

  Future<void> _exportAsPDF(BuildContext context, WidgetRef ref) async {
    try {
      final db = ref.read(databaseProvider);
      final entries = await db.getAllJournalEntries();

      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  text: 'Journal Export',
                ),
                pw.Text('Exported on: ${DateTime.now()}'),
                pw.SizedBox(height: 20),
                ...entries.map((entry) {
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Header(
                        level: 2,
                        text: entry.title,
                      ),
                      pw.Text('Date: ${entry.createdAt}'),
                      pw.Text('Mood: ${entry.mood}'),
                      pw.SizedBox(height: 10),
                      pw.Text(entry.content),
                      pw.SizedBox(height: 20),
                      pw.Divider(),
                      pw.SizedBox(height: 20),
                    ],
                  );
                }),
              ],
            );
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/journal_export.pdf');
      await file.writeAsBytes(await pdf.save());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to ${file.path}')),
        );
        await Share.shareXFiles([XFile(file.path)]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting: $e')),
        );
      }
    }
  }
}
