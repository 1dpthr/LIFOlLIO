import 'package:flutter/material.dart';
import '../../data/local_store.dart';
import 'appearance_screen.dart';
import 'currency_screen.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final mode = LocalStore.instance.themeMode;
    final currency =
        LocalStore.instance.preference('currency', defaultValue: 'PKR');
    return Scaffold(
        appBar: AppBar(title: const Text('Profile & Settings')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.asset('assets/branding/lifolio_app_icon.png',
                        width: 52, height: 52, fit: BoxFit.cover)),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Your LIFOLIO',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('Your personal record space',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.white70))
                    ])),
                const Icon(Icons.chevron_right, color: Colors.white70)
              ])),
          const SizedBox(height: 22),
          Text('PREFERENCES',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(letterSpacing: 1.4)),
          const SizedBox(height: 8),
          Card(
              child: Column(children: [
            ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Appearance'),
                subtitle: Text(mode[0].toUpperCase() + mode.substring(1)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AppearanceScreen()))),
            ListTile(
                leading: const Icon(Icons.currency_exchange),
                title: const Text('Currency'),
                subtitle: Text(currency),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CurrencyScreen())))
          ])),
          const SizedBox(height: 20),
          Text('PRIVACY & DATA',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(letterSpacing: 1.4)),
          const SizedBox(height: 8),
          Card(
              child: Column(children: [
            ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Privacy preferences'),
                subtitle: const Text('Local data and privacy controls'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()))),
            const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('About LIFOLIO'),
                subtitle: Text('Everything you own. Everything you’ve earned.'))
          ])),
        ]));
  }
}
