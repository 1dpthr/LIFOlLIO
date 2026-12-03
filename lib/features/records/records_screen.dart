import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import '../shared/categories.dart';
import '../shared/record_widgets.dart';
import '../search/search_screen.dart';
import 'record_form_screen.dart';
import 'record_tile.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.type});
  final String type;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  String query = '', filter = 'All';

  @override
  void initState() {
    super.initState();
    LocalStore.instance.changes.addListener(_changed);
  }

  @override
  void dispose() {
    LocalStore.instance.changes.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  String get title => switch (widget.type) {
        'asset' => 'My Assets',
        'achievement' => 'Achievements',
        _ => 'Documents',
      };

  @override
  Widget build(BuildContext context) {
    final all = LocalStore.instance.ofType(widget.type);
    final filtered = all
        .where(
          (r) =>
              (r.title.toLowerCase().contains(query.toLowerCase()) ||
                  r.category.toLowerCase().contains(query.toLowerCase())) &&
              (filter == 'All' || r.category == filter),
        )
        .toList();
    final cats = widget.type == 'asset'
        ? assetCategories
        : widget.type == 'achievement'
            ? achievementCategories
            : [
                ...documentCategories,
                ...LocalStore.instance.customCategoriesFor(widget.type)
              ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 105),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        '${all.length} ${widget.type == 'document' ? 'FILES' : 'ITEMS'}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                        widget.type == 'asset'
                            ? 'Everything you own, accounted for.'
                            : widget.type == 'achievement'
                                ? 'Qualifications, experience and skills.'
                                : 'Smartly organised. Always in your control.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant))
                  ])),
              IconButton(
                  tooltip: 'Search all records',
                  style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).cardColor),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen())),
                  icon: const Icon(Icons.search))
            ]),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search your records',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', ...cats]
                    .map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: filter == c,
                          onSelected: (_) => setState(() => filter = c),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              emptyModule(context, widget.type,
                  onAdd: () =>
                      showRecordForm(context: context, type: widget.type)),
            ...filtered
                .map((r) => recordTile(context, r, () => setState(() {}))),
          ],
        ),
      ),
    );
  }
}
