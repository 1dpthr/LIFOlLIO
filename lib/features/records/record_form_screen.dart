import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../data/local_store.dart';
import '../shared/categories.dart';
import '../shared/category_selector.dart';

Future<void> showRecordForm(
    {required BuildContext context,
    required String type,
    VaultRecord? existing}) async {
  final title = TextEditingController(text: existing?.title ?? ''),
      subtitle = TextEditingController(text: existing?.subtitle ?? ''),
      desc = TextEditingController(text: existing?.description ?? '');
  String category = existing?.category ??
      (type == 'asset'
          ? assetCategories.first
          : type == 'achievement'
              ? achievementCategories.first
              : documentCategories.last);
  String date = existing?.date ?? '';
  String filePath = existing?.filePath ?? '';
  final isDoc = type == 'document';
  final categories = type == 'asset'
      ? assetCategories
      : type == 'achievement'
          ? achievementCategories
          : [
              ...documentCategories,
              ...LocalStore.instance.customDocumentCategories
            ];
  if (isDoc && existing == null) {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: false);
    if (result == null || result.files.single.path == null) return;
    final source = File(result.files.single.path!);
    final dir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(dir.path, 'lifolio_documents'));
    await targetDir.create(recursive: true);
    filePath = p.join(
        targetDir.path, '${const Uuid().v4()}${p.extension(source.path)}');
    await source.copy(filePath);
    title.text = p.basenameWithoutExtension(source.path);
    category = suggestDocumentCategory(title.text);
  }
  if (!context.mounted) return;
  await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, set) => Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: SingleChildScrollView(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        existing == null
                            ? 'Add ${recordTypeName(type)}'
                            : 'Edit ${recordTypeName(type)}',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 18),
                    TextField(
                        controller: title,
                        decoration: InputDecoration(
                            labelText: isDoc ? 'Document name' : 'Name',
                            hintText:
                                isDoc ? 'e.g. Passport' : 'Enter a name')),
                    const SizedBox(height: 12),
                    CategorySelector(
                        type: type,
                        baseCategories: categories,
                        value: category,
                        onChanged: (value) => set(() => category = value)),
                    const SizedBox(height: 12),
                    TextField(
                        controller: subtitle,
                        decoration: InputDecoration(
                            labelText: type == 'asset'
                                ? 'Brand / model'
                                : type == 'achievement'
                                    ? 'Organisation / issuer'
                                    : 'Reference / issuer')),
                    const SizedBox(height: 12),
                    TextField(
                        controller: desc,
                        maxLines: 3,
                        decoration: const InputDecoration(
                            labelText: 'Notes / description')),
                    const SizedBox(height: 12),
                    TextField(
                        readOnly: true,
                        controller: TextEditingController(text: date),
                        decoration: InputDecoration(
                            labelText: type == 'asset'
                                ? 'Purchase date'
                                : type == 'achievement'
                                    ? 'Issue / start date'
                                    : 'Document date',
                            suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_month),
                                onPressed: () async {
                                  final d = await showDatePicker(
                                      context: ctx,
                                      firstDate: DateTime(1950),
                                      lastDate: DateTime(2100),
                                      initialDate: DateTime.now());
                                  if (d != null) {
                                    set(() => date =
                                        DateFormat('d MMM yyyy').format(d));
                                  }
                                }))),
                    if (isDoc && filePath.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('Stored privately on this device',
                              style: Theme.of(ctx).textTheme.bodySmall)),
                    const SizedBox(height: 20),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: () async {
                              if (title.text.trim().isEmpty) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(
                                        content: Text('Please enter a name.')));
                                return;
                              }
                              final store = LocalStore.instance;
                              if (existing == null) {
                                await store.add(
                                    type: type,
                                    title: title.text.trim(),
                                    category: category,
                                    subtitle: subtitle.text.trim(),
                                    description: desc.text.trim(),
                                    date: date,
                                    filePath: filePath);
                              } else {
                                await store.update(existing.copyWith(
                                    title: title.text.trim(),
                                    category: category,
                                    subtitle: subtitle.text.trim(),
                                    description: desc.text.trim(),
                                    date: date,
                                    filePath: filePath));
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                            child: Text(existing == null
                                ? 'Save ${recordTypeName(type)}'
                                : 'Save changes')))
                  ])))));
}

String suggestDocumentCategory(String name) {
  final s = name.toLowerCase();
  if (s.contains('degree') ||
      s.contains('transcript') ||
      s.contains('university')) {
    return 'Education';
  }
  if (s.contains('passport') || s.contains('identity') || s.contains('cnic')) {
    return 'Identity';
  }
  if (s.contains('receipt') || s.contains('invoice')) {
    return 'Receipts & Invoices';
  }
  if (s.contains('certificate')) return 'Certificates';
  if (s.contains('warranty') || s.contains('insurance')) {
    return 'Insurance & Warranty';
  }
  if (s.contains('cv') || s.contains('resume') || s.contains('employment')) {
    return 'Career & Work';
  }
  return 'Uncategorised / Review';
}

String recordTypeName(String t) => t == 'asset'
    ? 'Asset'
    : t == 'achievement'
        ? 'Achievement'
        : 'Document';
