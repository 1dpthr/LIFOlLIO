import 'package:flutter/material.dart';
import 'package:lifolio/data/local_store.dart';
import 'record_detail_screen.dart';

Widget recordTile(BuildContext context, VaultRecord r, VoidCallback refresh) =>
    Card(
        margin: const EdgeInsets.only(bottom: 9),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Theme.of(context).dividerColor)),
        child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(
                    r.type == 'asset'
                        ? Icons.inventory_2_outlined
                        : r.type == 'achievement'
                            ? Icons.workspace_premium_outlined
                            : Icons.description_outlined,
                    color: Theme.of(context).colorScheme.primary)),
            title: Text(r.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                    [r.category, r.subtitle]
                        .where((e) => e.isNotEmpty)
                        .join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => RecordDetailScreen(record: r)))
                .then((_) => refresh())));
