import 'package:flutter/material.dart';

class ModuleHeader extends StatelessWidget {
  const ModuleHeader(
      {super.key,
      required this.eyebrow,
      required this.title,
      required this.subtitle,
      this.onSearch});
  final String eyebrow;
  final String title;
  final String subtitle;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow.toUpperCase(),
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
          Text(subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant))
        ])),
        if (onSearch != null)
          IconButton(
              tooltip: 'Search',
              style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).cardColor),
              onPressed: onSearch,
              icon: const Icon(Icons.search))
      ]);
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
      {super.key, required this.title, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 11),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800))),
        if (action != null)
          TextButton(
              onPressed: onTap,
              child: Text(action!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)))
      ]));
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.gold = false});
  final String label;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = gold
        ? const Color(0xFFF4EEE2)
        : theme.colorScheme.primary.withValues(alpha: .08);
    final foreground =
        gold ? const Color(0xFF8C6C31) : theme.colorScheme.secondary;
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark && gold
                ? const Color(0xFF3B3323)
                : background,
            borderRadius: BorderRadius.circular(7)),
        child: Text(label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: foreground,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .5)));
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      this.accent = false});
  final IconData icon;
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(children: [
        Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: .08),
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon,
                size: 16, color: Theme.of(context).colorScheme.secondary)),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      accent ? Theme.of(context).colorScheme.secondary : null,
                  fontWeight: FontWeight.w600))
        ]))
      ]));
}

Widget brandMark(BuildContext context) =>
    Row(mainAxisSize: MainAxisSize.min, children: [
      ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset('assets/branding/lifolio_app_icon.png',
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.folder_copy_outlined,
                      color: Colors.white)))),
      const SizedBox(width: 8),
      Text('LIFOLIO',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.5))
    ]);
Widget sectionHeader(BuildContext c, String title, String sub) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: Theme.of(c)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800)),
      Text(sub,
          style: Theme.of(c)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(c).colorScheme.onSurfaceVariant))
    ]);
Widget moduleCard(
        BuildContext c, String title, String sub, int count, IconData icon,
        {bool wide = false, required VoidCallback onTap}) =>
    ExpandedIfNeeded(
        wide: wide,
        child: Material(
            color: Theme.of(c).cardColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(c).dividerColor)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                onTap: onTap,
                child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: wide
                        ? Row(children: [
                            _moduleIcon(c, icon),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(sub,
                                      style: Theme.of(c)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: Theme.of(c)
                                                  .colorScheme
                                                  .onSurfaceVariant))
                                ])),
                            Text('$count',
                                style: Theme.of(c)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            const SizedBox(width: 7),
                            Icon(Icons.chevron_right,
                                color: Theme.of(c).colorScheme.onSurfaceVariant)
                          ])
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                _moduleIcon(c, icon),
                                const SizedBox(height: 12),
                                Text('$count',
                                    style: Theme.of(c)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                                Text(title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text(sub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(c)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            color: Theme.of(c)
                                                .colorScheme
                                                .onSurfaceVariant))
                              ])))));

Widget _moduleIcon(BuildContext context, IconData icon) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(10)),
    child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 19));

class ExpandedIfNeeded extends StatelessWidget {
  const ExpandedIfNeeded({super.key, required this.child, this.wide = false});
  final Widget child;
  final bool wide;
  @override
  Widget build(BuildContext context) => wide
      ? SizedBox(width: double.infinity, child: child)
      : Expanded(child: child);
}

Widget emptyCard(BuildContext c, String title, String desc) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
        color: Theme.of(c).cardColor, borderRadius: BorderRadius.circular(18)),
    child: Column(children: [
      Icon(Icons.auto_awesome_outlined,
          size: 32, color: Theme.of(c).colorScheme.secondary),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      Text(desc,
          textAlign: TextAlign.center, style: Theme.of(c).textTheme.bodySmall)
    ]));
Widget emptyModule(BuildContext c, String type,
        {required VoidCallback onAdd}) =>
    Padding(
        padding: const EdgeInsets.only(top: 40, bottom: 30),
        child: Column(children: [
          Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                  color: Theme.of(c).colorScheme.primary.withValues(alpha: .08),
                  shape: BoxShape.circle),
              child: Icon(
                  type == 'asset'
                      ? Icons.inventory_2_outlined
                      : type == 'achievement'
                          ? Icons.workspace_premium_outlined
                          : Icons.description_outlined,
                  size: 34,
                  color: Theme.of(c).colorScheme.primary)),
          const SizedBox(height: 18),
          Text(
              type == 'asset'
                  ? 'Your assets start here'
                  : type == 'achievement'
                      ? 'Your achievements deserve a place'
                      : 'Keep your important documents together',
              style: Theme.of(c)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
              type == 'asset'
                  ? 'Record your belongings, purchase details, warranties and maintenance history in one organised place.'
                  : type == 'achievement'
                      ? 'Preserve qualifications, professional experience and the milestones that shape your story.'
                      : 'Bring important files into one central place where they can be reviewed, organised and connected.',
              textAlign: TextAlign.center,
              style: Theme.of(c).textTheme.bodySmall),
          const SizedBox(height: 18),
          FilledButton(
              onPressed: onAdd,
              child: Text(type == 'asset'
                  ? '+ Add your first asset'
                  : type == 'achievement'
                      ? 'Add achievement'
                      : '+ Import document'))
        ]));
