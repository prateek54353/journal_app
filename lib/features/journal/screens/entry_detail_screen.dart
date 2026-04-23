import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:journal_app/core/providers/database_provider.dart';
import 'package:journal_app/database/app_database.dart';

class EntryDetailScreen extends ConsumerStatefulWidget {
  final int entryId;

  const EntryDetailScreen({super.key, required this.entryId});

  @override
  ConsumerState<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends ConsumerState<EntryDetailScreen> {
  JournalEntry? _entry;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEntry();
  }

  Future<void> _loadEntry() async {
    final db = ref.read(databaseProvider);
    final entry = await db.getJournalEntryById(widget.entryId);
    setState(() {
      _entry = entry;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_entry == null) return;
    final db = ref.read(databaseProvider);
    final newValue = !_entry!.isFavorite;
    await db.toggleFavorite(_entry!.id, newValue);
    setState(() {
      _entry = _entry!.copyWith(isFavorite: newValue);
    });
  }

  Future<void> _deleteEntry() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = ref.read(databaseProvider);
      await db.deleteJournalEntry(widget.entryId);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Entry')),
        body: const Center(child: Text('Entry not found')),
      );
    }

    final tags = (jsonDecode(_entry!.tags) as List).cast<String>();
    final images = (jsonDecode(_entry!.images) as List).cast<String>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_entry!.title),
        actions: [
          IconButton(
            icon: Icon(_entry!.isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: _toggleFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/editor?id=${_entry!.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteEntry,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sentiment_satisfied_alt, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  _entry!.mood,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(_entry!.createdAt),
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            const Divider(height: 32),
            Text(
              _entry!.content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            if (tags.isNotEmpty) ...[
              const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: tags.map((tag) => Chip(label: Text(tag))).toList(),
              ),
              const SizedBox(height: 24),
            ],
            if (images.isNotEmpty) ...[
              const Text('Photos:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      images[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
            if (_entry!.weather != null) ...[
              Row(
                children: [
                  const Icon(Icons.cloud, size: 20),
                  const SizedBox(width: 8),
                  Text(_entry!.weather!),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (_entry!.location != null) ...[
              Row(
                children: [
                  const Icon(Icons.location_on, size: 20),
                  const SizedBox(width: 8),
                  Text(_entry!.location!),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
