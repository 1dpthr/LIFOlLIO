import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class VaultRecord {
  VaultRecord(
      {required this.id,
      required this.type,
      required this.title,
      required this.category,
      this.subtitle = '',
      this.description = '',
      this.date = '',
      this.filePath = '',
      this.metadata = const {},
      this.links = const [],
      this.createdAt = ''});
  final String id,
      type,
      title,
      category,
      subtitle,
      description,
      date,
      filePath,
      createdAt;
  final Map<String, dynamic> metadata;
  final List<String> links;
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'category': category,
        'subtitle': subtitle,
        'description': description,
        'date': date,
        'filePath': filePath,
        'metadata': metadata,
        'links': links,
        'createdAt': createdAt
      };
  factory VaultRecord.fromJson(Map<String, dynamic> j) => VaultRecord(
      id: j['id'] ?? '',
      type: j['type'] ?? 'asset',
      title: j['title'] ?? '',
      category: j['category'] ?? 'Personal / Other',
      subtitle: j['subtitle'] ?? '',
      description: j['description'] ?? '',
      date: j['date'] ?? '',
      filePath: j['filePath'] ?? '',
      metadata: j['metadata'] == null
          ? const {}
          : Map<String, dynamic>.from(j['metadata'] as Map),
      links: List<String>.from(j['links'] ?? []),
      createdAt: j['createdAt'] ?? '');
  VaultRecord copyWith(
          {String? title,
          String? category,
          String? subtitle,
          String? description,
          String? date,
          String? filePath,
          Map<String, dynamic>? metadata,
          List<String>? links}) =>
      VaultRecord(
          id: id,
          type: type,
          title: title ?? this.title,
          category: category ?? this.category,
          subtitle: subtitle ?? this.subtitle,
          description: description ?? this.description,
          date: date ?? this.date,
          filePath: filePath ?? this.filePath,
          metadata: metadata ?? this.metadata,
          links: links ?? this.links,
          createdAt: createdAt);
}

class LocalStore {
  LocalStore._();
  static final instance = LocalStore._();
  static const _recordsKey = 'lifolio_records_v1';
  static const _customAssetCategoriesKey = 'lifolio_asset_categories_v1';
  static const _customAchievementCategoriesKey =
      'lifolio_achievement_categories_v1';
  static const _customDocumentCategoriesKey = 'lifolio_document_categories_v1';
  static const _themeKey = 'lifolio_theme_v1';
  static const _welcomeKey = 'lifolio_welcome_complete_v1';
  late SharedPreferences _prefs;
  final _uuid = const Uuid();
  List<VaultRecord> records = [];
  List<String> customAssetCategories = [];
  List<String> customAchievementCategories = [];
  List<String> customDocumentCategories = [];
  String themeMode = 'system';
  bool welcomeComplete = false;
  final ValueNotifier<int> changes = ValueNotifier<int>(0);
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    themeMode = _prefs.getString(_themeKey) ?? 'system';
    welcomeComplete = _prefs.getBool(_welcomeKey) ?? false;
    records = [];
    customAssetCategories = _loadCustomCategories(_customAssetCategoriesKey);
    customAchievementCategories =
        _loadCustomCategories(_customAchievementCategoriesKey);
    customDocumentCategories =
        _loadCustomCategories(_customDocumentCategoriesKey);
    final raw = _prefs.getString(_recordsKey);
    if (raw != null) {
      try {
        records = (jsonDecode(raw) as List)
            .map((e) => VaultRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {
        records = [];
      }
    }
  }

  List<String> _loadCustomCategories(String key) {
    final rawCategories = _prefs.getString(key);
    if (rawCategories == null) return [];
    try {
      final storedCategories = jsonDecode(rawCategories) as List<dynamic>;
      final categories = <String>[];
      for (final value in storedCategories) {
        if (value is! String) continue;
        final name = value.trim();
        if (name.isNotEmpty &&
            !categories.any(
                (category) => category.toLowerCase() == name.toLowerCase())) {
          categories.add(name);
        }
      }
      return categories;
    } catch (_) {
      return [];
    }
  }

  List<String> customCategoriesFor(String type) {
    switch (type) {
      case 'asset':
        return customAssetCategories;
      case 'achievement':
        return customAchievementCategories;
      case 'document':
        return customDocumentCategories;
      default:
        throw ArgumentError.value(type, 'type', 'Unsupported record type');
    }
  }

  String _customCategoriesKeyFor(String type) {
    switch (type) {
      case 'asset':
        return _customAssetCategoriesKey;
      case 'achievement':
        return _customAchievementCategoriesKey;
      case 'document':
        return _customDocumentCategoriesKey;
      default:
        throw ArgumentError.value(type, 'type', 'Unsupported record type');
    }
  }

  Future<void> _save() async {
    await _prefs.setString(
        _recordsKey, jsonEncode(records.map((e) => e.toJson()).toList()));
    changes.value++;
  }

  Future<void> setTheme(String value) async {
    themeMode = value;
    await _prefs.setString(_themeKey, value);
    changes.value++;
  }

  Future<void> completeWelcome() async {
    welcomeComplete = true;
    await _prefs.setBool(_welcomeKey, true);
    changes.value++;
  }

  String preference(String key, {String defaultValue = ''}) =>
      _prefs.getString('lifolio_$key') ?? defaultValue;

  bool booleanPreference(String key, {bool defaultValue = false}) =>
      _prefs.getBool('lifolio_$key') ?? defaultValue;

  Future<void> setPreference(String key, String value) async {
    await _prefs.setString('lifolio_$key', value);
    changes.value++;
  }

  Future<void> setBooleanPreference(String key, bool value) async {
    await _prefs.setBool('lifolio_$key', value);
    changes.value++;
  }

  Future<void> addCustomCategory(String type, String value) async {
    final name = value.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(
          value, 'value', 'Category name cannot be empty');
    }
    final categories = customCategoriesFor(type);
    if (categories
        .any((category) => category.toLowerCase() == name.toLowerCase())) {
      throw StateError('A category with this name already exists');
    }
    categories.add(name);
    await _prefs.setString(
        _customCategoriesKeyFor(type), jsonEncode(categories));
    changes.value++;
  }

  Future<void> add(
      {required String type,
      required String title,
      required String category,
      String subtitle = '',
      String description = '',
      String date = '',
      String filePath = '',
      Map<String, dynamic> metadata = const {},
      List<String> links = const []}) async {
    records.insert(
        0,
        VaultRecord(
            id: _uuid.v4(),
            type: type,
            title: title,
            category: category,
            subtitle: subtitle,
            description: description,
            date: date,
            filePath: filePath,
            metadata: metadata,
            links: links,
            createdAt: DateTime.now().toIso8601String()));
    await _save();
  }

  Future<void> update(VaultRecord record) async {
    final i = records.indexWhere((e) => e.id == record.id);
    if (i >= 0) {
      records[i] = record;
      await _save();
    }
  }

  Future<void> delete(String id) async {
    records.removeWhere((e) => e.id == id);
    await _save();
  }

  List<VaultRecord> ofType(String type) =>
      records.where((e) => e.type == type).toList();
  Future<void> clear() async {
    records = [];
    await _save();
  }
}
