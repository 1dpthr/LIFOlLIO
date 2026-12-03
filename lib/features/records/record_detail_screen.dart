import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import '../../data/local_store.dart';
import '../achievements/achievement_form_screen.dart';
import '../assets/asset_form_screen.dart';
import 'record_form_screen.dart';

class RecordDetailScreen extends StatefulWidget {
  const RecordDetailScreen({super.key, required this.record});
  final VaultRecord record;
  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  late VaultRecord r = widget.record;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(recordTypeName(r.type)), actions: [
        IconButton(onPressed: _edit, icon: const Icon(Icons.edit_outlined)),
        IconButton(
            onPressed: () => _delete(), icon: const Icon(Icons.delete_outline))
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(r.title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(r.category,
            style: TextStyle(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 20),
        if (r.filePath.isNotEmpty)
          Card(
              child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(p.basename(r.filePath)),
                  subtitle: const Text('Stored in private app storage'),
                  trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => OpenFilex.open(r.filePath)))),
        if (r.type == 'document') ...[
          detailRow(
              context,
              'Filename',
              _metadata('fileName').isEmpty
                  ? p.basename(r.filePath)
                  : _metadata('fileName')),
          detailRow(context, 'File type', _metadata('fileType').toUpperCase()),
          detailRow(
              context, 'File size', _formatFileSize(r.metadata['fileSize'])),
          detailRow(context, 'Date added', _metadata('addedAt')),
          if (r.links.isNotEmpty)
            detailRow(
                context,
                'Linked record',
                r.links
                    .map((id) => LocalStore.instance.records
                        .where((record) => record.id == id)
                        .map((record) => record.title)
                        .firstOrNull)
                    .whereType<String>()
                    .join(', '))
        ],
        if (r.type == 'document')
          detailRow(context, 'Reference / issuer', r.subtitle),
        if (r.type == 'asset' &&
            _metadata('brand').isEmpty &&
            _metadata('model').isEmpty)
          detailRow(context, 'Brand / model', r.subtitle),
        if (r.type == 'achievement' && _metadata('organisation').isEmpty)
          detailRow(context, 'Organisation / issuer', r.subtitle),
        detailRow(
            context,
            r.type == 'asset'
                ? 'Purchase date'
                : r.type == 'achievement'
                    ? 'Issue date'
                    : 'Document date',
            r.date),
        if (r.type == 'asset') ...[
          detailRow(context, 'Brand', _metadata('brand')),
          detailRow(context, 'Model', _metadata('model')),
          detailRow(context, 'Purchase price', _metadata('purchasePrice')),
          detailRow(context, 'Retailer', _metadata('retailer')),
          detailRow(context, 'Serial number', _metadata('serialNumber')),
          detailRow(
              context, 'Warranty provider', _metadata('warrantyProvider')),
          detailRow(context, 'Warranty expiry', _metadata('warrantyExpiry'))
        ],
        if (r.type == 'achievement') ...[
          detailRow(context, 'Organisation', _metadata('organisation')),
          detailRow(context, 'Start date', _metadata('startDate')),
          if (r.metadata['ongoing'] == true)
            detailRow(context, 'Status', 'Ongoing'),
          detailRow(context, 'Skills', _metadata('skills'))
        ],
        detailRow(context, 'Notes', r.description)
      ]));

  String _metadata(String key) {
    final value = r.metadata[key];
    if (value is List) return value.map((item) => item.toString()).join(', ');
    return value?.toString() ?? '';
  }

  String _formatFileSize(Object? value) {
    final size = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (size == null || size < 0) return '';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _edit() async {
    if (r.type == 'asset') {
      await Navigator.push(context,
          MaterialPageRoute(builder: (_) => AssetFormScreen(existing: r)));
    } else if (r.type == 'achievement') {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AchievementFormScreen(existing: r)));
    } else {
      await showRecordForm(context: context, type: r.type, existing: r);
    }
    if (mounted) {
      setState(() {
        r = LocalStore.instance.records
            .firstWhere((e) => e.id == r.id, orElse: () => r);
      });
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Delete this record?'),
                content: const Text('This action cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Delete'))
                ]));
    if (ok == true) {
      try {
        if (r.type == 'document' && r.filePath.isNotEmpty) {
          final file = File(r.filePath);
          if (await file.exists()) await file.delete();
        }
        await LocalStore.instance.delete(r.id);
        if (mounted) Navigator.pop(context);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not delete this record: $error')));
        }
      }
    }
  }
}

Widget detailRow(BuildContext c, String label, String value) =>
    isEmptyValue(value)
        ? const SizedBox.shrink()
        : Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Theme.of(c).cardColor,
                borderRadius: BorderRadius.circular(15)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: Theme.of(c).textTheme.labelSmall?.copyWith(
                      color: Theme.of(c).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 5),
              Text(value)
            ]));
bool isEmptyValue(String s) => s.trim().isEmpty;
