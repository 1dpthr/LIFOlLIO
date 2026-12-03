import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/local_store.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  late bool _previews;
  late bool _usage;

  @override
  void initState() {
    super.initState();
    _previews = LocalStore.instance
        .booleanPreference('notification_previews', defaultValue: true);
    _usage = LocalStore.instance.booleanPreference('share_anonymous_usage');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Privacy preferences')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: .08),
                borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined,
                  size: 25, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Your information stays on this device',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 5),
                    Text(
                        'LIFOLIO MVP stores records and imported documents in local app storage. It does not upload your files.',
                        style: Theme.of(context).textTheme.bodySmall)
                  ]))
            ])),
        const SizedBox(height: 22),
        Text('PRIVACY CONTROLS',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 8),
        Card(
            child: Column(children: [
          SwitchListTile(
              secondary: const Icon(Icons.notifications_none_outlined),
              title: const Text('Notification previews'),
              subtitle: const Text('Show record names in reminders'),
              value: _previews,
              onChanged: (value) =>
                  _savePreference('notification_previews', value)),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SwitchListTile(
              secondary: const Icon(Icons.analytics_outlined),
              title: const Text('Share anonymous usage'),
              subtitle: const Text('Off by default'),
              value: _usage,
              onChanged: (value) =>
                  _savePreference('share_anonymous_usage', value))
        ])),
        const SizedBox(height: 22),
        Text('LOCAL DATA CONTROLS',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(letterSpacing: 1.2)),
        const SizedBox(height: 8),
        Card(
            child: ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Clear local records'),
                subtitle: const Text('Permanently remove saved records'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _confirmClear))
      ]));

  Future<void> _savePreference(String key, bool value) async {
    try {
      await LocalStore.instance.setBooleanPreference(key, value);
      if (mounted) {
        setState(() {
          if (key == 'notification_previews') {
            _previews = value;
          } else {
            _usage = value;
          }
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save this preference: $error')));
      }
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
                title: const Text('Clear all records?'),
                content: const Text(
                    'This permanently removes all locally stored LIFOLIO records.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Clear records'))
                ]));
    if (confirmed != true) return;
    try {
      for (final document in LocalStore.instance.ofType('document')) {
        if (document.filePath.isNotEmpty) {
          final file = File(document.filePath);
          if (await file.exists()) await file.delete();
        }
      }
      await LocalStore.instance.clear();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not clear records: $error')));
      }
    }
  }
}
