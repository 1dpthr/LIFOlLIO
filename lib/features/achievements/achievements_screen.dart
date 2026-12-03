import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import 'achievement_form_screen.dart';
import '../records/record_tile.dart';
import '../search/search_screen.dart';
import '../shared/categories.dart';
import '../shared/record_widgets.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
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
    final all = LocalStore.instance.ofType('achievement');
    final filtered = all
        .where((record) => category == 'All' || record.category == category)
        .toList();
    final categories = {
      ...achievementCategories,
      ...LocalStore.instance.customCategoriesFor('achievement'),
      ...all.map((record) => record.category)
    }.toList();
    final skills = all
        .expand((record) => (record.metadata['skills'] as List? ?? const []))
        .map((skill) => skill.toString())
        .toSet()
        .take(3)
        .toList();

    return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 105),
                children: [
              ModuleHeader(
                  eyebrow: 'Your professional story',
                  title: 'Achievements',
                  subtitle: 'Qualifications, experience and skills.',
                  onSearch: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()))),
              const SizedBox(height: 17),
              _PortfolioCard(count: all.length, skills: skills),
              SizedBox(
                  height: 45,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final item in ['All', ...categories])
                      Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ChoiceChip(
                              label: Text(
                                  item == 'All' ? 'All ${all.length}' : item),
                              selected: category == item,
                              onSelected: (_) =>
                                  setState(() => category = item)))
                  ])),
              SectionHeading(
                  title: 'Recent milestones',
                  action: 'Add',
                  onTap: _addAchievement),
              if (filtered.isEmpty)
                _emptyState(context, all.isEmpty)
              else
                ...filtered.map((record) =>
                    recordTile(context, record, () => setState(() {})))
            ])));
  }

  Widget _emptyState(BuildContext context, bool noAchievements) => Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(children: [
        Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
                color: const Color(0xFFC6A66B).withValues(alpha: .14),
                shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_outlined,
                size: 33, color: Color(0xFFC6A66B))),
        const SizedBox(height: 17),
        Text(
            noAchievements
                ? 'Your achievements deserve a place'
                : 'No achievements in this category',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
            noAchievements
                ? 'Preserve qualifications, professional experience and the milestones that shape your story.'
                : 'Choose another category or add a new milestone.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        FilledButton.icon(
            onPressed: _addAchievement,
            icon: const Icon(Icons.add),
            label: const Text('Add achievement'))
      ]));

  void _addAchievement() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const AchievementFormScreen()));
  }
}

class _PortfolioCard extends StatelessWidget {
  const _PortfolioCard({required this.count, required this.skills});
  final int count;
  final List<String> skills;

  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF172B4D), Color(0xFF28496D)]),
          borderRadius: BorderRadius.circular(17)),
      child: Row(children: [
        Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x77D2B477))),
            child: const Icon(Icons.workspace_premium_outlined,
                color: Color(0xFFD2B477))),
        const SizedBox(width: 13),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('PORTFOLIO OVERVIEW',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFFADC0D3),
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text('$count verified milestones',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
                spacing: 5,
                children: skills
                    .map((skill) => Chip(
                        label: Text(skill,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 9)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white.withValues(alpha: .12),
                        side: BorderSide.none))
                    .toList())
          ]
        ]))
      ]));
}
