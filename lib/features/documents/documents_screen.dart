import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import '../records/record_tile.dart';
import '../search/search_screen.dart';
import '../shared/categories.dart';
import '../shared/category_selector.dart';
import '../shared/record_widgets.dart';
import 'document_import_screen.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  String category = 'All';

  @override
  void initState() {
    super.initState();
    LocalStore.instance.changes.addListener(_refresh);
  }

  @override
  void dispose() {
    LocalStore.instance.changes.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final all = LocalStore.instance.ofType('document');
    final reviewCount = all
        .where((record) =>
            record.metadata['needsReview'] == true ||
            record.category == documentCategories.last)
        .length;
    final filtered = all
        .where((record) => category == 'All' || record.category == category)
        .toList();
    final visibleCategories = [
      ...documentCategories.take(6),
      ...documentCategories
          .skip(6)
          .where((item) => all.any((record) => record.category == item)),
      ...LocalStore.instance.customDocumentCategories
    ];

    return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 105),
                children: [
              ModuleHeader(
                  eyebrow: '${all.length} files',
                  title: 'Documents',
                  subtitle: 'Smartly organised. Always in your control.',
                  onSearch: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()))),
              const SizedBox(height: 17),
              if (reviewCount > 0) _reviewBanner(reviewCount),
              SectionHeading(
                  title: 'Browse categories',
                  action: 'Add',
                  onTap: _addCategory),
              GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 9,
                  childAspectRatio: 2.35,
                  children: [
                    for (final item in visibleCategories)
                      _categoryCard(item, all)
                  ]),
              SectionHeading(
                  title: category == 'All' ? 'Recent documents' : category,
                  action: category == 'All' ? null : 'View all',
                  onTap: category == 'All'
                      ? null
                      : () => setState(() => category = 'All')),
              if (filtered.isEmpty)
                _emptyState(context, all.isEmpty)
              else
                ...filtered.map((record) =>
                    recordTile(context, record, () => setState(() {})))
            ])));
  }

  Widget _categoryCard(String label, List<VaultRecord> records) {
    final count = records.where((record) => record.category == label).length;
    final selected = category == label;
    final icon = switch (label) {
      'Education' => Icons.school_outlined,
      'Identity' => Icons.person_outline,
      'Receipts & Invoices' => Icons.receipt_long_outlined,
      'Certificates' => Icons.workspace_premium_outlined,
      'Insurance & Warranty' => Icons.shield_outlined,
      'Career & Work' => Icons.work_outline,
      _ => Icons.folder_outlined
    };
    return Card(
        margin: EdgeInsets.zero,
        color: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: .08)
            : Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Theme.of(context).dividerColor)),
        child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => category = selected ? 'All' : label),
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(children: [
                  Container(
                      width: 31,
                      height: 31,
                      decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(9)),
                      child: Icon(icon,
                          size: 17,
                          color: Theme.of(context).colorScheme.secondary)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Text('$count ${count == 1 ? 'document' : 'documents'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall)
                      ])),
                  Icon(Icons.chevron_right,
                      size: 17,
                      color: Theme.of(context).colorScheme.onSurfaceVariant)
                ]))));
  }

  Widget _reviewBanner(int count) => Card(
      color: Theme.of(context).colorScheme.secondary.withValues(alpha: .1),
      child: ListTile(
          leading: Icon(Icons.fact_check_outlined,
              color: Theme.of(context).colorScheme.secondary),
          title: Text(
              '$count ${count == 1 ? 'document' : 'documents'} need review',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('Confirm a category before filing'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => setState(() => category = documentCategories.last)));

  Widget _emptyState(BuildContext context, bool noDocuments) => Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(children: [
        Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: .08),
                shape: BoxShape.circle),
            child: Icon(Icons.description_outlined,
                size: 33, color: Theme.of(context).colorScheme.secondary)),
        const SizedBox(height: 17),
        Text(
            noDocuments
                ? 'Keep your important documents together'
                : 'No documents in this category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
            noDocuments
                ? 'Bring important files into one central place where they can be reviewed, organised and connected.'
                : 'Choose another category or import a document.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        FilledButton.icon(
            onPressed: _import,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Import document'))
      ]));

  void _import() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const DocumentImportScreen()));
  }

  Future<void> _addCategory() async {
    final name = await addCustomCategoryFromDialog(context,
        type: 'document',
        existingCategories: [
          ...documentCategories,
          ...LocalStore.instance.customCategoriesFor('document')
        ]);
    if (name != null && mounted) setState(() => category = name);
  }
}
