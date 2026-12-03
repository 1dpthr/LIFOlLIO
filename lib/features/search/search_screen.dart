import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import '../shared/record_widgets.dart';
import '../records/record_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final results = LocalStore.instance.records
        .where(
          (r) =>
              r.title.toLowerCase().contains(q.toLowerCase()) ||
              r.category.toLowerCase().contains(q.toLowerCase()) ||
              r.subtitle.toLowerCase().contains(q.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => q = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search assets, achievements, documents',
            ),
          ),
          const SizedBox(height: 18),
          if (q.isEmpty)
            Text(
              'Search across everything in your LIFOLIO.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          if (q.isNotEmpty && results.isEmpty)
            emptyCard(context, 'No records found',
                'Try a different name, category or organisation.'),
          ...results.map((r) => recordTile(context, r, () => setState(() {}))),
        ],
      ),
    );
  }
}
