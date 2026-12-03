import 'package:flutter/material.dart';
import '../data/local_store.dart';
import '../features/screens.dart';
import '../features/shell.dart';

class LifolioApp extends StatefulWidget {
  const LifolioApp({super.key});
  @override
  State<LifolioApp> createState() => _LifolioAppState();
}

class _LifolioAppState extends State<LifolioApp> {
  bool _isInitialized = false;
  bool _isStarting = false;
  Object? _initializationError;
  Object? _startError;

  Future<void> _startApp() async {
    setState(() {
      _isStarting = true;
      _startError = null;
    });
    final startedAt = DateTime.now();
    try {
      await LocalStore.instance.completeWelcome();
      final remaining = const Duration(milliseconds: 700) -
          DateTime.now().difference(startedAt);
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
      if (mounted) {
        setState(() => _isStarting = false);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _startError = error);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await LocalStore.instance.init();
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _initializationError = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
        valueListenable: LocalStore.instance.changes,
        builder: (context, _, __) {
          final mode = switch (LocalStore.instance.themeMode) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system
          };
          return MaterialApp(
              title: 'LIFOLIO',
              debugShowCheckedModeBanner: false,
              themeMode: mode,
              theme: _theme(false),
              darkTheme: _theme(true),
              home: !_isInitialized
                  ? LoadingScreen(error: _initializationError)
                  : _isStarting
                      ? LoadingScreen(
                          message: 'Preparing your LIFOLIO…',
                          error: _startError,
                        )
                      : LocalStore.instance.welcomeComplete
                          ? const AppShell()
                          : WelcomeScreen(onStart: _startApp));
        });
  }

  ThemeData _theme(bool dark) {
    const navy = Color(0xFF172B4D);
    const blue = Color(0xFF416A96);
    const ink = Color(0xFF263238);
    final scheme = ColorScheme.fromSeed(
        seedColor: navy,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: dark ? const Color(0xFF789DC4) : navy,
        secondary: dark ? const Color(0xFF789DC4) : blue,
        surface: dark ? const Color(0xFF172B4D) : Colors.white);
    return ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor:
            dark ? const Color(0xFF0D1726) : const Color(0xFFDCE8F2),
        appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            scrolledUnderElevation: 0),
        cardTheme: CardThemeData(
            color: dark ? const Color(0xFF172B4D) : Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            margin: EdgeInsets.zero),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: dark ? const Color(0xFF203854) : const Color(0xFFF3F6F9),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 15)),
        dividerColor: dark ? const Color(0xFF30445B) : const Color(0xFFD3DDE7),
        textTheme:
            ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
                .textTheme
                .apply(
                    bodyColor: dark ? const Color(0xFFF4F7FB) : ink,
                    displayColor: dark ? const Color(0xFFF4F7FB) : ink),
        extensions: const []);
  }
}
