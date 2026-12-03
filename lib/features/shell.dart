import 'package:flutter/material.dart';
import 'screens.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final pages = const [
    HomeScreen(),
    AssetsScreen(),
    AchievementsScreen(),
    DocumentsScreen()
  ];
  void refresh() => setState(() {});
  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: SafeArea(
          top: false,
          child: BottomAppBar(
              height: 72,
              padding: EdgeInsets.zero,
              shape: const CircularNotchedRectangle(),
              notchMargin: 7,
              child: Row(children: [
                _destination(
                    0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                _destination(1, Icons.inventory_2_outlined,
                    Icons.inventory_2_rounded, 'Assets'),
                const SizedBox(width: 64),
                _destination(2, Icons.workspace_premium_outlined,
                    Icons.workspace_premium_rounded, 'Achievements'),
                _destination(3, Icons.folder_open_outlined,
                    Icons.folder_rounded, 'Documents')
              ]))),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _addSheet(context),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add, size: 28)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked);

  Widget _destination(
      int destination, IconData icon, IconData selectedIcon, String label) {
    final selected = index == destination;
    final color = selected
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Expanded(
        child: InkWell(
            onTap: () => setState(() => index = destination),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(selected ? selectedIcon : icon, color: color, size: 21),
              const SizedBox(height: 3),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500))
            ])));
  }

  Future<void> _addSheet(BuildContext context) async {
    await showModalBottomSheet(
        context: context,
        showDragHandle: true,
        backgroundColor: Theme.of(context).cardColor,
        builder: (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ADD TO YOUR LIFOLIO',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.5,
                          color: Theme.of(context).colorScheme.secondary)),
                  const SizedBox(height: 8),
                  Text('What would you like to add?',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  _action(
                      ctx,
                      Icons.inventory_2_outlined,
                      'Add Asset',
                      'Record something you own',
                      () => _create(context, ctx, 'asset')),
                  _action(
                      ctx,
                      Icons.workspace_premium_outlined,
                      'Add Achievement',
                      'Capture a milestone',
                      () => _create(context, ctx, 'achievement')),
                  _action(
                      ctx,
                      Icons.upload_file_outlined,
                      'Import Document',
                      'Upload, scan and organise',
                      () => _create(context, ctx, 'document'))
                ])));
    refresh();
  }

  Widget _action(BuildContext ctx, IconData icon, String title, String sub,
          VoidCallback tap) =>
      ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
              backgroundColor:
                  Theme.of(ctx).colorScheme.primary.withValues(alpha: .09),
              child: Icon(icon, color: Theme.of(ctx).colorScheme.primary)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(sub),
          trailing: const Icon(Icons.chevron_right),
          onTap: tap);
  Future<void> _create(
      BuildContext root, BuildContext sheet, String type) async {
    Navigator.pop(sheet);
    if (type == 'asset') {
      await Navigator.push(
          root, MaterialPageRoute(builder: (_) => const AssetFormScreen()));
    } else if (type == 'achievement') {
      await Navigator.push(root,
          MaterialPageRoute(builder: (_) => const AchievementFormScreen()));
    } else {
      await Navigator.push(root,
          MaterialPageRoute(builder: (_) => const DocumentImportScreen()));
    }
    refresh();
  }
}
