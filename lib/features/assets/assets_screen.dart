import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import 'asset_form_screen.dart';
import '../records/record_detail_screen.dart';
import '../search/search_screen.dart';
import '../shared/categories.dart';
import '../shared/record_widgets.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  String category = 'All';
  String sort = 'Recent';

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
    final all = LocalStore.instance.ofType('asset');
    final filtered = all
        .where((record) => category == 'All' || record.category == category)
        .toList();
    if (sort == 'Name') {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    }

    return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 105),
                children: [
              ModuleHeader(
                  eyebrow: '${all.length} items',
                  title: 'My Assets',
                  subtitle: 'Everything you own, accounted for.',
                  onSearch: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()))),
              const SizedBox(height: 17),
              SizedBox(
                  height: 54,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final item in [
                      'All',
                      ...assetCategories,
                      ...LocalStore.instance.customCategoriesFor('asset')
                    ])
                      Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                              label: Text(item),
                              selected: category == item,
                              onSelected: (_) =>
                                  setState(() => category = item)))
                  ])),
              SectionHeading(
                  title: 'All assets',
                  action: 'Sort: $sort',
                  onTap: _chooseSort),
              if (filtered.isEmpty)
                _emptyState(context, all.isEmpty)
              else ...[
                _AssetCard(
                    record: filtered.first,
                    featured: true,
                    onTap: () => _openRecord(filtered.first)),
                if (filtered.length > 1) ...[
                  const SizedBox(height: 11),
                  for (var i = 1; i < filtered.length; i++)
                    _AssetCard(
                        record: filtered[i],
                        onTap: () => _openRecord(filtered[i]))
                ]
              ]
            ])));
  }

  Widget _emptyState(BuildContext context, bool noAssets) => Padding(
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
            child: Icon(Icons.inventory_2_outlined,
                size: 32, color: Theme.of(context).colorScheme.secondary)),
        const SizedBox(height: 17),
        Text(noAssets ? 'Your assets start here' : 'No assets in this category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
            noAssets
                ? 'Record your belongings, purchase details, warranties and maintenance history in one organised place.'
                : 'Choose another category or add an asset to this collection.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        FilledButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AssetFormScreen())),
            icon: const Icon(Icons.add),
            label: Text(noAssets ? 'Add your first asset' : 'Add asset'))
      ]));

  Future<void> _chooseSort() async {
    final selected = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final option in ['Recent', 'Name'])
                ListTile(
                    title: Text(option),
                    trailing: sort == option ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.pop(context, option))
            ])));
    if (selected != null) setState(() => sort = selected);
  }

  void _openRecord(VaultRecord record) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => RecordDetailScreen(record: record))).then((_) {
      if (mounted) setState(() {});
    });
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard(
      {required this.record, required this.onTap, this.featured = false});
  final VaultRecord record;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final price = record.metadata['purchasePrice']?.toString();
    final icon = switch (record.category) {
      'Vehicles' => Icons.directions_car_outlined,
      'Watches' => Icons.watch_outlined,
      'Home & Furniture' || 'Home & Living' => Icons.chair_outlined,
      'Phones & Tablets' => Icons.phone_iphone_outlined,
      _ => Icons.devices_other_outlined
    };
    return Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Theme.of(context).dividerColor)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap,
            child: featured
                ? Row(children: [
                    Expanded(flex: 5, child: _image(context, icon)),
                    Expanded(
                        flex: 6, child: _copy(context, price, compact: true))
                  ])
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        SizedBox(height: 105, child: _image(context, icon)),
                        _copy(context, price)
                      ])));
  }

  Widget _image(BuildContext context, IconData icon) => Container(
      height: featured ? 150 : 105,
      decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
        Theme.of(context).colorScheme.primary.withValues(alpha: .92),
        Theme.of(context).colorScheme.secondary.withValues(alpha: .7)
      ])),
      child: Center(
          child:
              Icon(icon, size: 42, color: Colors.white.withValues(alpha: .9))));

  Widget _copy(BuildContext context, String? price, {bool compact = false}) =>
      Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            StatusPill(record.category),
            const SizedBox(height: 7),
            Text(record.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            if (record.subtitle.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(record.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant))
            ],
            if (price != null && price.isNotEmpty) ...[
              SizedBox(height: compact ? 12 : 8),
              Text(price,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800))
            ]
          ]));
}
