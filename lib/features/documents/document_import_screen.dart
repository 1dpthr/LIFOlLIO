import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/local_store.dart';
import '../records/record_form_screen.dart'
    show recordTypeName, suggestDocumentCategory;
import '../shared/categories.dart';
import '../shared/category_selector.dart';

class DocumentImportScreen extends StatefulWidget {
  const DocumentImportScreen({super.key});

  @override
  State<DocumentImportScreen> createState() => _DocumentImportScreenState();
}

class _DocumentImportScreenState extends State<DocumentImportScreen> {
  PlatformFile? _file;
  String _category = documentCategories.last;
  String? _linkedRecord;
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Import document')),
      body: SafeArea(
          child: Column(children: [
        Expanded(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
              if (_file == null) ...[
                _intro(),
                const SizedBox(height: 26),
                _selectFile(context),
                const SizedBox(height: 12),
                _privacyNote(context)
              ] else ...[
                _reviewHeader(context),
                const SizedBox(height: 20),
                _fileCard(context),
                const SizedBox(height: 22),
                Text('Suggested category',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                CategorySelector(
                    type: 'document',
                    baseCategories: documentCategories,
                    value: _category,
                    onChanged: (value) => setState(() => _category = value)),
                const SizedBox(height: 20),
                Text('Link to a record · Optional',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                _recordPicker(context),
                const SizedBox(height: 20),
                _privacyNote(context)
              ]
            ])),
        if (_file != null) _confirmAction()
      ])));

  Widget _intro() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('IMPORT · STEP 1 OF 2',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Bring in a document',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
            'Choose a PDF or image. You’ll review and confirm where it belongs.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant))
      ]);

  Widget _selectFile(BuildContext context) => OutlinedButton(
      onPressed: _pickDocument,
      style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(150),
          side: BorderSide(color: Theme.of(context).colorScheme.secondary),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.upload_file_outlined,
            size: 34, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(height: 10),
        const Text('Choose from device',
            style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('PDF, JPG or PNG · up to 25 MB',
            style: Theme.of(context).textTheme.bodySmall)
      ]));

  Widget _reviewHeader(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('REVIEW · STEP 2 OF 2',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Review document',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Check the category and optional record link before filing.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant))
      ]);

  Widget _fileCard(BuildContext context) {
    final file = _file!;
    final extension =
        p.extension(file.name).replaceFirst('.', '').toUpperCase();
    return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(15)),
        child: Row(children: [
          Container(
              width: 48,
              height: 54,
              decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(11)),
              child: Center(
                  child: Text(extension,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w900)))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(_formatBytes(file.size),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant))
              ])),
          IconButton(
              tooltip: 'Choose a different file',
              onPressed: _pickDocument,
              icon: const Icon(Icons.swap_horiz))
        ]));
  }

  Widget _recordPicker(BuildContext context) {
    final records = LocalStore.instance.records;
    if (records.isEmpty) {
      return Text('Add an asset or achievement to link it here.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant));
    }
    return DropdownButtonFormField<String?>(
        initialValue: _linkedRecord,
        decoration: const InputDecoration(labelText: 'Related record'),
        items: [
          const DropdownMenuItem<String?>(
              value: null, child: Text('No linked record')),
          ...records.map((record) => DropdownMenuItem<String?>(
              value: record.id,
              child: Text('${record.title} · ${recordTypeName(record.type)}',
                  overflow: TextOverflow.ellipsis)))
        ],
        onChanged: (value) => setState(() => _linkedRecord = value));
  }

  Widget _privacyNote(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(13)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.shield_outlined,
            color: Theme.of(context).colorScheme.secondary, size: 19),
        const SizedBox(width: 10),
        Expanded(
            child: Text(
                'Your file stays in private app storage. You confirm its category before it is added to your LIFOLIO.',
                style: Theme.of(context).textTheme.bodySmall))
      ]));

  Widget _confirmAction() => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                  onPressed: _saving ? null : _saveDocument,
                  icon: const Icon(Icons.check),
                  label: Text(_saving ? 'Saving…' : 'Confirm category')))));

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
          allowMultiple: false,
          withData: false);
      if (result == null) return;
      final file = result.files.single;
      if (file.path == null) {
        _showError('The selected file could not be accessed.');
        return;
      }
      if (file.size > 25 * 1024 * 1024) {
        _showError('Choose a file smaller than 25 MB.');
        return;
      }
      setState(() {
        _file = file;
        _category =
            suggestDocumentCategory(p.basenameWithoutExtension(file.name));
      });
    } catch (error) {
      _showError('Could not access files on this device: $error');
    }
  }

  Future<void> _saveDocument() async {
    final selected = _file;
    if (selected == null || selected.path == null) {
      _showError('Choose a document before continuing.');
      return;
    }
    setState(() => _saving = true);
    String? copiedPath;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final targetDirectory =
          Directory(p.join(directory.path, 'lifolio_documents'));
      await targetDirectory.create(recursive: true);
      copiedPath = p.join(targetDirectory.path,
          '${const Uuid().v4()}${p.extension(selected.name)}');
      await File(selected.path!).copy(copiedPath);
      await LocalStore.instance.add(
          type: 'document',
          title: p.basenameWithoutExtension(selected.name),
          category: _category,
          subtitle:
              p.extension(selected.name).replaceFirst('.', '').toUpperCase(),
          filePath: copiedPath,
          links: _linkedRecord == null ? const [] : [_linkedRecord!],
          metadata: {
            'fileName': selected.name,
            'fileSize': selected.size,
            'fileType': p.extension(selected.name).replaceFirst('.', ''),
            'addedAt': DateTime.now().toIso8601String(),
            'needsReview': false
          });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      var message = 'Could not import this document: $error';
      if (copiedPath != null) {
        try {
          final copiedFile = File(copiedPath);
          if (await copiedFile.exists()) await copiedFile.delete();
        } catch (cleanupError) {
          message =
              '$message The temporary copy could not be removed: $cleanupError';
        }
      }
      if (mounted) {
        setState(() => _saving = false);
        _showError(message);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
