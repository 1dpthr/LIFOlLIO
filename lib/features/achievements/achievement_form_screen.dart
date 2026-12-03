import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/local_store.dart';
import '../shared/categories.dart';
import '../shared/category_selector.dart';

class AchievementFormScreen extends StatefulWidget {
  const AchievementFormScreen({super.key, this.existing});
  final VaultRecord? existing;

  @override
  State<AchievementFormScreen> createState() => _AchievementFormScreenState();
}

class _AchievementFormScreenState extends State<AchievementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _organisation;
  late final TextEditingController _description;
  late final TextEditingController _skill;
  late String _category;
  late String _startDate;
  late String _endDate;
  late bool _ongoing;
  late List<String> _skills;
  bool _review = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final record = widget.existing;
    final metadata = record?.metadata ?? const <String, dynamic>{};
    _title = TextEditingController(text: record?.title ?? '');
    _organisation =
        TextEditingController(text: metadata['organisation']?.toString() ?? '');
    _description = TextEditingController(text: record?.description ?? '');
    _skill = TextEditingController();
    _category = record?.category ?? 'Certificate';
    _startDate = metadata['startDate']?.toString() ?? '';
    _endDate = metadata['endDate']?.toString() ?? record?.date ?? '';
    _ongoing = metadata['ongoing'] == true;
    _skills = List<String>.from(metadata['skills'] ?? const []);
  }

  @override
  void dispose() {
    _title.dispose();
    _organisation.dispose();
    _description.dispose();
    _skill.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(
              widget.existing == null ? 'Add achievement' : 'Edit achievement'),
          leading: IconButton(
              onPressed: () {
                if (_review) {
                  setState(() => _review = false);
                } else {
                  Navigator.pop(context);
                }
              },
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
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                    children: [
                      _progress(),
                      _heading(),
                      if (!_review) _detailsForm() else _reviewCard()
                    ]))),
        _actions()
      ])));

  Widget _progress() => Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Row(children: [
        for (var index = 0; index < 2; index++)
          Expanded(
              child: Container(
                  height: 3,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                      color: index == 0 || _review
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(4))))
      ]));

  Widget _heading() => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_review ? 'REVIEW · STEP 2 OF 2' : 'DETAILS · STEP 1 OF 2',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
            _review
                ? 'Review your milestone'
                : widget.existing == null
                    ? 'Add a milestone'
                    : 'Update this milestone',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(
            _review
                ? 'Check the details before saving this achievement.'
                : 'Capture the complete story behind your accomplishment.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant))
      ]));

  Widget _detailsForm() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Achievement type',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        CategorySelector(
            type: 'achievement',
            baseCategories: achievementCategories,
            value: _category,
            onChanged: (value) => setState(() => _category = value)),
        const SizedBox(height: 18),
        Text('Achievement details',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        TextFormField(
            key: const ValueKey('achievement-title'),
            controller: _title,
            decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Product Strategy certificate'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter an achievement title'
                : null),
        const SizedBox(height: 10),
        TextField(
            key: const ValueKey('achievement-organisation'),
            controller: _organisation,
            decoration: const InputDecoration(labelText: 'Organisation')),
        const SizedBox(height: 10),
        TextField(
            controller: _description,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What did you learn or accomplish?')),
        const SizedBox(height: 18),
        Text('Dates',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        _dateField('Start date', _startDate, (value) => _startDate = value),
        const SizedBox(height: 10),
        if (!_ongoing)
          _dateField('Issue / end date', _endDate, (value) => _endDate = value),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('No end date yet'),
            subtitle: Text(_ongoing
                ? 'This achievement is ongoing'
                : 'Enter an issue or end date'),
            value: _ongoing,
            onChanged: (value) => setState(() => _ongoing = value)),
        const SizedBox(height: 8),
        Text('Skills',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        if (_skills.isNotEmpty)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  children: _skills
                      .map((skill) => InputChip(
                          label: Text(skill),
                          onDeleted: () =>
                              setState(() => _skills.remove(skill))))
                      .toList())),
        Row(children: [
          Expanded(
              child: TextField(
                  controller: _skill,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addSkill(),
                  decoration: const InputDecoration(hintText: 'Add a skill'))),
          IconButton(
              tooltip: 'Add skill',
              onPressed: _addSkill,
              icon: const Icon(Icons.add_circle_outline))
        ])
      ]);

  Widget _dateField(
          String label, String value, ValueChanged<String> onChanged) =>
      InkWell(
          onTap: () async {
            final initial = DateTime.tryParse(value);
            final selected = await showDatePicker(
                context: context,
                firstDate: DateTime(1950),
                lastDate: DateTime(2100),
                initialDate: initial ?? DateTime.now());
            if (selected != null) {
              setState(() => onChanged(selected.toIso8601String()));
            }
          },
          child: InputDecorator(
              decoration: InputDecoration(
                  labelText: label,
                  suffixIcon: const Icon(Icons.calendar_month_outlined)),
              child: Text(_formatDate(value))));

  Widget _reviewCard() => Column(children: [
        Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border.all(color: const Color(0x66C6A66B)),
                borderRadius: BorderRadius.circular(17)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.workspace_premium_outlined,
                      size: 38, color: Color(0xFFC6A66B)),
                  const SizedBox(height: 10),
                  Text(_category.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Text(_title.text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  if (_organisation.text.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(_organisation.text,
                        style: Theme.of(context).textTheme.bodySmall)
                  ],
                  const Divider(height: 26),
                  Text(_description.text,
                      style: Theme.of(context).textTheme.bodySmall)
                ])),
        const SizedBox(height: 14),
        if (_skills.isNotEmpty)
          Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                  spacing: 7,
                  children: _skills
                      .map((skill) => Chip(label: Text(skill)))
                      .toList()))
      ]);

  Widget _actions() => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                  onPressed: _saving ? null : _continue,
                  child: Text(_review
                      ? widget.existing == null
                          ? 'Save achievement'
                          : 'Save changes'
                      : 'Continue')))));

  void _addSkill() {
    final value = _skill.text.trim();
    if (value.isEmpty || _skills.contains(value)) return;
    setState(() {
      _skills.add(value);
      _skill.clear();
    });
  }

  Future<void> _continue() async {
    if (!_review) {
      if (!_formKey.currentState!.validate()) return;
      setState(() => _review = true);
      return;
    }

    setState(() => _saving = true);
    final metadata = <String, dynamic>{
      'organisation': _organisation.text.trim(),
      'startDate': _startDate,
      'endDate': _endDate,
      'ongoing': _ongoing,
      'skills': _skills
    };
    try {
      if (widget.existing == null) {
        await LocalStore.instance.add(
            type: 'achievement',
            title: _title.text.trim(),
            category: _category,
            subtitle: _organisation.text.trim(),
            description: _description.text.trim(),
            date: _endDate,
            metadata: metadata);
      } else {
        await LocalStore.instance.update(widget.existing!.copyWith(
            title: _title.text.trim(),
            category: _category,
            subtitle: _organisation.text.trim(),
            description: _description.text.trim(),
            date: _endDate,
            metadata: metadata));
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save this achievement: $error')));
      }
    }
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    return date == null
        ? 'Select date'
        : DateFormat('dd / MM / yyyy').format(date);
  }
}
