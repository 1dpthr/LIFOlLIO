import 'package:flutter/material.dart';
import '../../data/local_store.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  static const _currencies = {
    'PKR': 'Pakistani Rupee',
    'USD': 'US Dollar',
    'GBP': 'British Pound',
    'EUR': 'Euro',
    'AED': 'UAE Dirham'
  };
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = LocalStore.instance.preference('currency', defaultValue: 'PKR');
    if (!_currencies.containsKey(_selected)) _selected = 'PKR';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Preferred currency')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('CURRENCY PREFERENCE',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        Text('Choose a currency',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Use this preference when displaying asset values.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        RadioGroup<String>(
            groupValue: _selected,
            onChanged: _selectCurrency,
            child: Column(children: [
              for (final entry in _currencies.entries)
                Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: RadioListTile<String>(
                        value: entry.key,
                        title: Text(entry.key,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(entry.value)))
            ]))
      ]));

  Future<void> _selectCurrency(String? value) async {
    if (value == null) return;
    try {
      await LocalStore.instance.setPreference('currency', value);
      if (mounted) setState(() => _selected = value);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save this currency: $error')));
      }
    }
  }
}
