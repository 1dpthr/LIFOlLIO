import 'package:flutter/material.dart';
import '../../data/local_store.dart';

Future<String?> addCustomCategoryFromDialog(
  BuildContext context, {
  required String type,
  required List<String> existingCategories,
}) async {
  final formKey = GlobalKey<FormState>();
  var categoryName = '';
  final typeLabel = switch (type) {
    'asset' => 'asset',
    'achievement' => 'achievement',
    _ => 'document'
  };
  final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
              title: Text('Add $typeLabel category'),
              content: Form(
                  key: formKey,
                  child: TextFormField(
                      key: const ValueKey('custom-category-name'),
                      autofocus: true,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.sentences,
                      decoration:
                          const InputDecoration(labelText: 'Category name'),
                      onChanged: (value) => categoryName = value,
                      validator: (value) {
                        final candidate = value?.trim() ?? '';
                        if (candidate.isEmpty) return 'Enter a category name';
                        final exists = existingCategories.any((category) =>
                            category.toLowerCase() == candidate.toLowerCase());
                        return exists ? 'That category already exists' : null;
                      })),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.pop(dialogContext, categoryName.trim());
                      }
                    },
                    child: const Text('Add category'))
              ]));
  if (name == null || !context.mounted) return null;
  try {
    await LocalStore.instance.addCustomCategory(type, name);
    return name;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not add this category: $error')));
    }
    return null;
  }
}

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.type,
    required this.baseCategories,
    required this.value,
    required this.onChanged,
  });

  final String type;
  final List<String> baseCategories;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      ...baseCategories,
      ...LocalStore.instance.customCategoriesFor(type),
      value,
    }.toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value,
          decoration: const InputDecoration(labelText: 'Category'),
          items: categories
              .map((item) => DropdownMenuItem(
                  value: item,
                  child:
                      Text(item, maxLines: 1, overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: (item) {
            if (item != null) onChanged(item);
          }),
      Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
              onPressed: () async {
                final name = await addCustomCategoryFromDialog(context,
                    type: type, existingCategories: categories);
                if (name != null) onChanged(name);
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add category')))
    ]);
  }
}
