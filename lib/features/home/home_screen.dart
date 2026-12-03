import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/local_store.dart';
import '../shared/record_widgets.dart';
import '../assets/assets_screen.dart';
import '../achievements/achievements_screen.dart';
import '../records/record_tile.dart';
import '../records/record_detail_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../assets/asset_form_screen.dart';
import '../documents/documents_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    final s = LocalStore.instance;
    final assets = s.ofType('asset'),
        ach = s.ofType('achievement'),
        docs = s.ofType('document');
    final recent = s.records.take(4).toList();
    final upcoming = _upcomingWarranties(s.records);
    return RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
            children: [
              Row(children: [
                brandMark(context),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SettingsScreen()))
                        .then((_) => setState(() {})),
                    tooltip: 'Profile and settings',
                    style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context).cardColor),
                    icon: const Icon(Icons.tune_rounded))
              ]),
              const SizedBox(height: 12),
              Text(
                  DateFormat('EEEE, d MMMM')
                      .format(DateTime.now())
                      .toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text('Your life, neatly accounted for.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, letterSpacing: -.4)),
              const SizedBox(height: 5),
              Text('Everything you own. Everything you’ve earned.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 18),
              InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SearchScreen())),
                  child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                          borderRadius: BorderRadius.circular(13)),
                      child: Row(children: [
                        Icon(Icons.search,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text('Search your LIFOLIO',
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant))),
                        Icon(Icons.arrow_forward,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary)
                      ]))),
              Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                      color: const Color(0xFF172B4D),
                      borderRadius: BorderRadius.circular(18)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text('YOUR LIFOLIO',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                          color: Colors.white70,
                                          letterSpacing: 1.5))),
                          const Icon(Icons.verified_user_outlined,
                              color: Colors.white70, size: 16),
                          const SizedBox(width: 5),
                          Flexible(
                              child: Text('Organised',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: Colors.white70)))
                        ]),
                        const SizedBox(height: 5),
                        Text('${s.records.length} records',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                        const SizedBox(height: 14),
                        const Divider(color: Colors.white24, height: 1),
                        const SizedBox(height: 13),
                        Row(children: [
                          _summary(context, 'Assets', assets.length,
                              Icons.inventory_2_outlined, 'asset'),
                          _summary(context, 'Achievements', ach.length,
                              Icons.workspace_premium_outlined, 'achievement'),
                          _summary(context, 'Documents', docs.length,
                              Icons.description_outlined, 'document')
                        ])
                      ])),
              const SizedBox(height: 24),
              Text('Coming up',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (upcoming.isEmpty)
                _noUpcomingReminders(context)
              else
                ...upcoming
                    .take(3)
                    .map((reminder) => _warrantyReminder(context, reminder)),
              const SizedBox(height: 24),
              sectionHeader(context, 'Recently added', 'Your latest records'),
              const SizedBox(height: 10),
              if (recent.isEmpty)
                emptyCard(context, 'Your LIFOLIO starts here',
                    'Add an asset, achievement or document to begin.'),
              if (recent.isEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: FilledButton.icon(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AssetFormScreen())),
                        icon: const Icon(Icons.add),
                        label: const Text('Add your first asset'))),
              ...recent
                  .map((r) => recordTile(context, r, () => setState(() {})))
            ]));
  }

  List<MapEntry<VaultRecord, DateTime>> _upcomingWarranties(
      List<VaultRecord> records) {
    final today = DateUtils.dateOnly(DateTime.now());
    final reminders = <MapEntry<VaultRecord, DateTime>>[];
    for (final record in records) {
      if (record.type != 'asset' || record.metadata['hasWarranty'] != true) {
        continue;
      }
      final date = DateTime.tryParse(
          record.metadata['warrantyExpiry']?.toString() ?? '');
      if (date == null) continue;
      final expiry = DateUtils.dateOnly(date);
      if (!expiry.isBefore(today)) {
        reminders.add(MapEntry(record, expiry));
      }
    }
    reminders.sort((a, b) => a.value.compareTo(b.value));
    return reminders;
  }

  Widget _warrantyReminder(
      BuildContext context, MapEntry<VaultRecord, DateTime> reminder) {
    final record = reminder.key;
    final expiry = reminder.value;
    final daysUntil =
        expiry.difference(DateUtils.dateOnly(DateTime.now())).inDays;
    return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => RecordDetailScreen(record: record))),
            leading: Container(
                width: 44,
                height: 48,
                decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(DateFormat('dd').format(expiry),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(DateFormat('MMM').format(expiry).toUpperCase(),
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(fontSize: 9))
                    ])),
            title: Text('Warranty · ${record.title}',
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(daysUntil == 0
                ? 'Expires today'
                : 'Expires in $daysUntil days'),
            trailing: const Icon(Icons.chevron_right)));
  }

  Widget _noUpcomingReminders(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor)),
      child: Row(children: [
        Icon(Icons.event_available_outlined,
            color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 12),
        Expanded(
            child: Text('No upcoming warranty expiries',
                style: Theme.of(context).textTheme.bodyMedium))
      ]));

  Widget _summary(BuildContext context, String title, int count, IconData icon,
      String type) {
    return Expanded(
        child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => type == 'asset'
                        ? const AssetsScreen()
                        : type == 'achievement'
                            ? const AchievementsScreen()
                            : const DocumentsScreen())),
            child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(children: [
                  Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(9)),
                      child: Icon(icon, size: 16, color: Colors.white)),
                  const SizedBox(width: 7),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('$count',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15)),
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 9))
                      ]))
                ]))));
  }
}
