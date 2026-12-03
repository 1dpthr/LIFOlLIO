import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/local_store.dart';
import '../shared/categories.dart';
import '../shared/category_selector.dart';

class AssetFormScreen extends StatefulWidget {
  const AssetFormScreen({super.key, this.existing});
  final VaultRecord? existing;

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _price;
  late final TextEditingController _retailer;
  late final TextEditingController _serial;
  late final TextEditingController _provider;
  late final TextEditingController _notes;
  late String _category;
  late String _purchaseDate;
  late String _expiryDate;
  late bool _hasWarranty;
  String _imagePath = '';
  int _step = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final record = widget.existing;
    final metadata = record?.metadata ?? const <String, dynamic>{};
    _name = TextEditingController(text: record?.title ?? '');
    _brand = TextEditingController(text: metadata['brand']?.toString() ?? '');
    _model = TextEditingController(text: metadata['model']?.toString() ?? '');
    _price = TextEditingController(
        text: metadata['purchasePrice']?.toString() ?? '');
    _retailer =
        TextEditingController(text: metadata['retailer']?.toString() ?? '');
    _serial =
        TextEditingController(text: metadata['serialNumber']?.toString() ?? '');
    _provider = TextEditingController(
        text: metadata['warrantyProvider']?.toString() ?? '');
    _notes = TextEditingController(text: record?.description ?? '');
    _category = record?.category ?? assetCategories.first;
    _purchaseDate = metadata['purchaseDate']?.toString() ?? record?.date ?? '';
    _expiryDate = metadata['warrantyExpiry']?.toString() ?? '';
    _hasWarranty = metadata['hasWarranty'] == true;
    _imagePath = metadata['imagePath']?.toString() ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _model.dispose();
    _price.dispose();
    _retailer.dispose();
    _serial.dispose();
    _provider.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(widget.existing == null ? 'Add asset' : 'Edit asset'),
          leading: IconButton(
              tooltip: 'Back',
              onPressed: _step > 1 ? () => setState(() => _step--) : null,
              icon: const Icon(Icons.arrow_back)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'))
          ]),
      body: SafeArea(
          child: Column(children: [
        Expanded(
            child: Form(
                key: _formKey,
                child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      _progress(),
                      _heading(),
                      if (_step == 1) _basics(),
                      if (_step == 2) _ownership(),
                      if (_step == 3) _review()
                    ]))),
        _actions()
      ])));

  Widget _progress() => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(children: [
        for (var step = 1; step <= 3; step++)
          Expanded(
              child: Container(
                  height: 3,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                      color: step <= _step
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(4))))
      ]));

  Widget _heading() {
    final (eyebrow, title, subtitle) = switch (_step) {
      1 => (
          'STEP 1 OF 3 · BASICS',
          widget.existing == null
              ? 'Tell us about it'
              : 'Update the essentials',
          'Add the information that makes this asset easy to recognise.'
        ),
      2 => (
          'STEP 2 OF 3 · OWNERSHIP',
          'Purchase and coverage',
          'Keep purchase, identification and warranty information together.'
        ),
      _ => (
          'STEP 3 OF 3 · REVIEW',
          'Finish your record',
          'Review your asset details before saving.'
        )
    };
    return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(eyebrow,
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
          const SizedBox(height: 5),
          Text(subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant))
        ]));
  }

  Widget _basics() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        OutlinedButton(
            onPressed: _pickImage,
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(104),
                side: BorderSide(
                    color: Theme.of(context).colorScheme.secondary,
                    style: BorderStyle.solid),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15))),
            child: Column(children: [
              Icon(_imagePath.isEmpty
                  ? Icons.add_a_photo_outlined
                  : Icons.check_circle_outline),
              const SizedBox(height: 5),
              Text(_imagePath.isEmpty ? 'Add photos' : 'Photo selected'),
              Text('Up to 8 images · optional',
                  style: Theme.of(context).textTheme.bodySmall)
            ])),
        const SizedBox(height: 20),
        Text('Asset details',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
                labelText: 'Asset name', hintText: 'e.g. MacBook Pro 14”'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter an asset name'
                : null),
        const SizedBox(height: 10),
        CategorySelector(
            type: 'asset',
            baseCategories: assetCategories,
            value: _category,
            onChanged: (value) => setState(() => _category = value)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: TextField(
                  controller: _brand,
                  decoration: const InputDecoration(labelText: 'Brand'))),
          const SizedBox(width: 10),
          Expanded(
              child: TextField(
                  controller: _model,
                  decoration: const InputDecoration(labelText: 'Model')))
        ])
      ]);

  Widget _ownership() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Purchase information',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        _dateField(
            'Purchase date', _purchaseDate, (value) => _purchaseDate = value),
        const SizedBox(height: 10),
        TextFormField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Purchase price', prefixText: '\$ '),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a purchase price'
                : null),
        const SizedBox(height: 10),
        TextFormField(
            controller: _retailer,
            decoration: const InputDecoration(labelText: 'Retailer')),
        const SizedBox(height: 10),
        TextFormField(
            controller: _serial,
            decoration: const InputDecoration(
                labelText: 'Serial number',
                hintText: 'Serial, VIN or reference')),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Warranty details',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                Text('Add coverage information',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant))
              ])),
          Switch(
              value: _hasWarranty,
              onChanged: (value) => setState(() => _hasWarranty = value))
        ]),
        if (_hasWarranty) ...[
          const SizedBox(height: 8),
          TextFormField(
              controller: _provider,
              decoration: const InputDecoration(labelText: 'Warranty provider'),
              validator: (value) =>
                  _hasWarranty && (value == null || value.trim().isEmpty)
                      ? 'Enter the provider'
                      : null),
          const SizedBox(height: 10),
          _dateField('Expiry date', _expiryDate, (value) => _expiryDate = value)
        ]
      ]);

  Widget _dateField(
      String label, String value, ValueChanged<String> onChanged) {
    final date = DateTime.tryParse(value);
    return InkWell(
        onTap: () async {
          final selected = await showDatePicker(
              context: context,
              firstDate: DateTime(1950),
              lastDate: DateTime(2100),
              initialDate: date ?? DateTime.now());
          if (selected != null) {
            setState(() => onChanged(selected.toIso8601String()));
          }
        },
        child: InputDecorator(
            decoration: InputDecoration(
                labelText: label,
                suffixIcon: const Icon(Icons.calendar_month_outlined)),
            child: Text(date == null
                ? 'Select date'
                : DateFormat('dd / MM / yyyy').format(date))));
  }

  Widget _review() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextFormField(
            controller: _notes,
            maxLines: 4,
            decoration: const InputDecoration(
                labelText: 'Notes',
                hintText:
                    'Condition, accessories or anything worth remembering')),
        const SizedBox(height: 18),
        _reviewCard(
            'Asset',
            _name.text,
            [
              _category,
              if (_brand.text.isNotEmpty) _brand.text,
              if (_model.text.isNotEmpty) _model.text
            ].join(' · ')),
        const SizedBox(height: 12),
        _reviewCard(
            'Ownership summary',
            _price.text.isEmpty ? 'No price provided' : '\$${_price.text}',
            [
              if (_purchaseDate.isNotEmpty)
                'Purchased ${_formatDate(_purchaseDate)}',
              if (_retailer.text.isNotEmpty) _retailer.text,
              if (_hasWarranty && _expiryDate.isNotEmpty)
                'Warranty until ${_formatDate(_expiryDate)}'
            ].join(' · '))
      ]);

  Widget _reviewCard(String label, String title, String subtitle) => Card(
      child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                    letterSpacing: 1)),
            const SizedBox(height: 5),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant))
          ])));

  Widget _actions() => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(children: [
            if (_step > 1) ...[
              OutlinedButton(
                  onPressed: () => setState(() => _step--),
                  child: const Text('Back')),
              const SizedBox(width: 10)
            ],
            Expanded(
                child: FilledButton(
                    onPressed: _saving ? null : _continue,
                    child: Text(_step < 3
                        ? 'Continue'
                        : widget.existing == null
                            ? 'Save asset'
                            : 'Save changes')))
          ])));

  Future<void> _continue() async {
    if (_step == 1 && !_formKey.currentState!.validate()) return;
    if (_step == 2 && !_formKey.currentState!.validate()) return;
    if (_step < 3) {
      setState(() => _step++);
      return;
    }

    setState(() => _saving = true);
    final metadata = <String, dynamic>{
      'brand': _brand.text.trim(),
      'model': _model.text.trim(),
      'purchasePrice': _price.text.trim(),
      'retailer': _retailer.text.trim(),
      'serialNumber': _serial.text.trim(),
      'purchaseDate': _purchaseDate,
      'hasWarranty': _hasWarranty,
      'warrantyProvider': _provider.text.trim(),
      'warrantyExpiry': _expiryDate,
      'imagePath': _imagePath
    };
    try {
      if (widget.existing == null) {
        await LocalStore.instance.add(
            type: 'asset',
            title: _name.text.trim(),
            category: _category,
            subtitle: [_brand.text.trim(), _model.text.trim()]
                .where((value) => value.isNotEmpty)
                .join(' · '),
            description: _notes.text.trim(),
            date: _purchaseDate,
            metadata: metadata);
      } else {
        await LocalStore.instance.update(widget.existing!.copyWith(
            title: _name.text.trim(),
            category: _category,
            subtitle: [_brand.text.trim(), _model.text.trim()]
                .where((value) => value.isNotEmpty)
                .join(' · '),
            description: _notes.text.trim(),
            date: _purchaseDate,
            metadata: metadata));
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save this asset: $error')));
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
          type: FileType.image, allowMultiple: false, withData: false);
      if (result?.files.single.path case final String path) {
        setState(() => _imagePath = path);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not select an image: $error')));
      }
    }
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null ? value : DateFormat('dd MMM yyyy').format(date);
  }
}
