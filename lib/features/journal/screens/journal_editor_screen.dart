import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:journal_app/core/providers/database_provider.dart';
import 'package:journal_app/core/constants/app_constants.dart';
import 'package:journal_app/database/app_database.dart';
import 'package:uuid/uuid.dart';

class JournalEditorScreen extends ConsumerStatefulWidget {
  final int? entryId;

  const JournalEditorScreen({super.key, this.entryId});

  @override
  ConsumerState<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends ConsumerState<JournalEditorScreen> {
  final _titleController = TextEditingController();
  final _tagsController = TextEditingController();
  late quill.QuillController _quillController;
  String _selectedMood = AppConstants.moods[0];
  final List<String> _selectedTags = [];
  final List<String> _imagePaths = [];
  String? _audioPath;
  bool _isLoading = false;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _quillController = quill.QuillController.basic();
    if (widget.entryId != null) {
      _loadEntry();
    }
  }

  Future<void> _loadEntry() async {
    setState(() => _isLoading = true);
    final db = ref.read(databaseProvider);
    final entry = await db.getJournalEntryById(widget.entryId!);
    
    if (mounted) {
      setState(() {
        _titleController.text = entry.title;
        _selectedMood = entry.mood;
        _selectedTags = (jsonDecode(entry.tags) as List).cast<String>();
        _imagePaths = (jsonDecode(entry.images) as List).cast<String>();
        _audioPath = entry.audioNote;
        _isFavorite = entry.isFavorite;
        
        final delta = quill.Delta()..insert(entry.content);
        _quillController.document = quill.Document.fromDelta(delta);
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _imagePaths.add(image.path));
    }
  }

  Future<void> _saveEntry() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final db = ref.read(databaseProvider);
    final now = DateTime.now();
    final content = _quillController.document.toPlainText();

    try {
      if (widget.entryId != null) {
        final existing = await db.getJournalEntryById(widget.entryId!);
        final updated = existing.copyWith(
          title: _titleController.text,
          content: content,
          mood: _selectedMood,
          tags: jsonEncode(_selectedTags),
          images: jsonEncode(_imagePaths),
          audioNote: Value(_audioPath),
          isFavorite: _isFavorite,
          updatedAt: now,
        );
        await db.updateJournalEntry(updated);
      } else {
        final entry = JournalEntriesCompanion(
          title: _titleController.text,
          content: content,
          mood: _selectedMood,
          tags: Value(jsonEncode(_selectedTags)),
          images: Value(jsonEncode(_imagePaths)),
          audioNote: Value(_audioPath),
          isFavorite: Value(_isFavorite),
          createdAt: Value(now),
          updatedAt: Value(now),
        );
        await db.insertJournalEntry(entry);
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving entry: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entryId != null ? 'Edit Entry' : 'New Entry'),
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _saveEntry,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleController,
                    style: Theme.of(context).textTheme.headlineSmall,
                    decoration: const InputDecoration(
                      hintText: 'Entry title...',
                      border: InputBorder.none,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedMood,
                    decoration: const InputDecoration(
                      labelText: 'How are you feeling?',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.moods.map((mood) {
                      return DropdownMenuItem(value: mood, child: Text(mood));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedMood = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  quill.QuillEditor.basic(
                    controller: _quillController,
                    readOnly: false,
                  ),
                  const SizedBox(height: 16),
                  quill.QuillToolbar.basic(controller: _quillController),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _tagsController,
                    decoration: InputDecoration(
                      labelText: 'Tags (comma separated)',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          final tag = _tagsController.text.trim();
                          if (tag.isNotEmpty && !_selectedTags.contains(tag)) {
                            setState(() {
                              _selectedTags.add(tag);
                              _tagsController.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _selectedTags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        onDeleted: () {
                          setState(() => _selectedTags.remove(tag));
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Add Photo'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () {
                          // TODO: Implement voice recording
                        },
                        icon: const Icon(Icons.mic),
                        label: const Text('Add Voice Note'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_imagePaths.isNotEmpty) ...[
                    const Text('Attachments:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imagePaths.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _imagePaths[index],
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 100,
                                        height: 100,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.broken_image),
                                      );
                                    },
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: IconButton(
                                    icon: const Icon(Icons.close, color: Colors.white),
                                    onPressed: () {
                                      setState(() => _imagePaths.removeAt(index));
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    _quillController.dispose();
    super.dispose();
  }
}
