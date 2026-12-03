import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifolio/app/lifolio_app.dart';
import 'package:lifolio/data/local_store.dart';
import 'package:lifolio/features/achievements/achievement_form_screen.dart';
import 'package:lifolio/features/assets/asset_form_screen.dart';
import 'package:lifolio/features/assets/assets_screen.dart';
import 'package:lifolio/features/achievements/achievements_screen.dart';
import 'package:lifolio/features/documents/document_import_screen.dart';
import 'package:lifolio/features/documents/documents_screen.dart';
import 'package:lifolio/features/home/home_screen.dart';
import 'package:lifolio/features/settings/appearance_screen.dart';
import 'package:lifolio/features/settings/currency_screen.dart';
import 'package:lifolio/features/settings/privacy_screen.dart';
import 'package:lifolio/features/settings/settings_screen.dart';
import 'package:lifolio/features/search/search_screen.dart';
import 'package:lifolio/features/shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('record serialisation preserves core fields', () {
    final record = VaultRecord(
        id: '1',
        type: 'asset',
        title: 'Camera',
        category: 'Electronics',
        subtitle: 'Sony',
        description: 'Body and lens',
        metadata: const {'price': '2399.00', 'covered': true});
    final restored = VaultRecord.fromJson(record.toJson());
    expect(restored.title, 'Camera');
    expect(restored.category, 'Electronics');
    expect(restored.subtitle, 'Sony');
    expect(restored.metadata, {'price': '2399.00', 'covered': true});
  });

  testWidgets('welcome flow uses the new logo and opens the dashboard',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LifolioApp());
    await tester.pumpAndSettle();

    final logoPath = 'assets/branding/lifolio_app_icon.png';
    expect(
        find.byWidgetPredicate((widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == logoPath),
        findsWidgets);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(tester.getRect(find.text('Get started')).bottom,
        lessThanOrEqualTo(852));

    await tester.tap(find.text('Get started'));
    await tester.pump();
    expect(find.text('Preparing your LIFOLIO…'), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Your life, neatly accounted for.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Assets'), findsWidgets);
    expect(find.text('Achievements'), findsWidgets);
    expect(find.text('Documents'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('achievement review saves its structured metadata',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await tester.pumpWidget(const MaterialApp(home: AchievementFormScreen()));

    await tester.enterText(
        find.byKey(const ValueKey('achievement-title')), 'UX Certificate');
    await tester.enterText(
        find.byKey(const ValueKey('achievement-organisation')),
        'Design Academy');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save achievement'));
    await tester.pumpAndSettle();

    final achievement = LocalStore.instance.ofType('achievement').single;
    expect(achievement.title, 'UX Certificate');
    expect(achievement.metadata['organisation'], 'Design Academy');
    expect(achievement.metadata['skills'], isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('documents empty state opens the dedicated import flow',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await tester.pumpWidget(const MaterialApp(home: DocumentsScreen()));

    expect(find.text('Documents'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Keep your important documents together'), findsOneWidget);
    await tester.tap(find.text('Import document'));
    await tester.pumpAndSettle();

    expect(find.text('Bring in a document'), findsOneWidget);
    expect(find.text('Choose from device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom document categories persist and appear in Documents',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: DocumentsScreen()));

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('custom-category-name')), 'Medical receipts');
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pumpAndSettle();

    expect(LocalStore.instance.customDocumentCategories, ['Medical receipts']);
    expect(find.text('Medical receipts'), findsWidgets);
    await LocalStore.instance.init();
    expect(LocalStore.instance.customDocumentCategories, ['Medical receipts']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom asset category can be selected when saving an asset',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await tester.pumpWidget(const MaterialApp(home: AssetFormScreen()));

    await tester.enterText(find.byType(TextFormField).first, 'Travel camera');
    await tester.tap(find.widgetWithText(TextButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('custom-category-name')), 'Photography gear');
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '1200');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save asset'));
    await tester.pumpAndSettle();

    expect(LocalStore.instance.ofType('asset').single.category,
        'Photography gear');
    expect(LocalStore.instance.customAssetCategories, ['Photography gear']);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'custom achievement category can be selected when saving an achievement',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await tester.pumpWidget(const MaterialApp(home: AchievementFormScreen()));

    await tester.enterText(
        find.byKey(const ValueKey('achievement-title')), 'Design milestone');
    await tester.tap(find.widgetWithText(TextButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('custom-category-name')), 'Community work');
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save achievement'));
    await tester.pumpAndSettle();

    expect(LocalStore.instance.ofType('achievement').single.category,
        'Community work');
    expect(LocalStore.instance.customAchievementCategories, ['Community work']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home shows an upcoming saved warranty expiry', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    final expiry = DateTime.now().add(const Duration(days: 8));
    await LocalStore.instance.add(
        type: 'asset',
        title: 'Camera',
        category: 'Electronics',
        metadata: {
          'hasWarranty': true,
          'warrantyExpiry': expiry.toIso8601String()
        });
    final daysUntil = DateUtils.dateOnly(expiry)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;

    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: HomeScreen())));
    await tester.pumpAndSettle();

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Warranty · Camera'), findsOneWidget);
    expect(find.text('Expires in $daysUntil days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance selection persists the chosen theme', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await tester.pumpWidget(const MaterialApp(home: AppearanceScreen()));

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(LocalStore.instance.themeMode, 'dark');
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile screens fit a compact phone viewport', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStore.instance.init();
    await LocalStore.instance
        .addCustomCategory('asset', 'Photography equipment for collectors');
    await LocalStore.instance.add(
        type: 'asset',
        title: 'Limited edition travel camera',
        category: 'Photography equipment for collectors',
        subtitle: 'A camera with a long model description');
    await LocalStore.instance
        .addCustomCategory('achievement', 'Community awards and recognitions');
    await LocalStore.instance.add(
        type: 'achievement',
        title: 'Community design award',
        category: 'Community awards and recognitions',
        metadata: {
          'skills': ['Community research and service design']
        });
    await LocalStore.instance
        .addCustomCategory('document', 'Medical and travel receipts');
    await LocalStore.instance.add(
        type: 'document',
        title: 'Annual health reimbursement receipt',
        category: 'Medical and travel receipts',
        subtitle: 'PDF');
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final screens = <Widget>[
      const Scaffold(body: HomeScreen()),
      const AssetsScreen(),
      const AchievementsScreen(),
      const DocumentsScreen(),
      AssetFormScreen(existing: LocalStore.instance.ofType('asset').single),
      AchievementFormScreen(
          existing: LocalStore.instance.ofType('achievement').single),
      const DocumentImportScreen(),
      const SearchScreen(),
      const SettingsScreen(),
      const AppearanceScreen(),
      const CurrencyScreen(),
      const PrivacyScreen(),
      const AppShell(),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();
      final exception = tester.takeException();
      expect(exception, isNull,
          reason: '${screen.runtimeType} should fit a compact phone screen');
    }
  });
}
