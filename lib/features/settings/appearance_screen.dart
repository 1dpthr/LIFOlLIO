import 'package:flutter/material.dart';
import '../../data/local_store.dart';

class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});

  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  @override
  Widget build(BuildContext context) {
    final mode = LocalStore.instance.themeMode;
    return Scaffold(
        appBar: AppBar(title: const Text('Appearance')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text('THEME PREFERENCE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 7),
          Text('Choose your look',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
              'LIFOLIO keeps the same clear hierarchy and contrast in every theme.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          RadioGroup<String>(
              groupValue: mode,
              onChanged: _setTheme,
              child: Column(children: [
                for (final option in const [
                  (
                    'system',
                    'System',
                    'Match device settings',
                    Icons.brightness_auto
                  ),
                  (
                    'light',
                    'Light',
                    'Bright and refined',
                    Icons.light_mode_outlined
                  ),
                  (
                    'dark',
                    'Dark',
                    'Comfortable in low light',
                    Icons.dark_mode_outlined
                  )
                ])
                  Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: RadioListTile<String>(
                          value: option.$1,
                          secondary: Icon(option.$4),
                          title: Text(option.$2,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(option.$3)))
              ])),
          const SizedBox(height: 12),
          const Card(
              child: ListTile(
                  leading: Icon(Icons.bolt_outlined),
                  title: Text('Instant preview'),
                  subtitle: Text(
                      'Your selection is applied across every LIFOLIO screen.')))
        ]));
  }

  Future<void> _setTheme(String? value) async {
    if (value == null) return;
    try {
      await LocalStore.instance.setTheme(value);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save this theme: $error')));
      }
    }
  }
}
