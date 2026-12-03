import 'package:flutter/material.dart';
import '../shared/record_widgets.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({
    super.key,
    this.error,
    this.message = 'Loading your records…',
  });
  final Object? error;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = error != null;
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                  'assets/branding/lifolio_app_icon.png',
                                  width: 88,
                                  height: 88)),
                          const SizedBox(height: 24),
                          brandMark(context),
                          const SizedBox(height: 32),
                          if (hasError)
                            Text('Unable to load LIFOLIO.',
                                style: theme.textTheme.titleMedium)
                          else ...[
                            const SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator()),
                            const SizedBox(height: 16),
                            Text(message, style: theme.textTheme.bodyMedium)
                          ]
                        ])))));
  }
}
