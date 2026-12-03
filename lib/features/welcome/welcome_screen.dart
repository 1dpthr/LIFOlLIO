import 'package:flutter/material.dart';
import '../shared/record_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
        body: Container(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [theme.scaffoldBackgroundColor, theme.cardColor],
                    stops: const [.58, .58])),
            child: SafeArea(
                child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight: constraints.maxHeight),
                            child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 4, 24, 18),
                                child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                              onPressed: onStart,
                                              child: const Text('Skip'))),
                                      SizedBox(
                                          height: (constraints.maxHeight * .41)
                                              .clamp(270, 350),
                                          child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                Container(
                                                    width: 245,
                                                    height: 245,
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: theme
                                                                .colorScheme
                                                                .secondary
                                                                .withValues(
                                                                    alpha:
                                                                        .25)))),
                                                Container(
                                                    width: 170,
                                                    height: 170,
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                            color: theme
                                                                .colorScheme
                                                                .secondary
                                                                .withValues(
                                                                    alpha:
                                                                        .25)))),
                                                ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                    child: Image.asset(
                                                        'assets/branding/lifolio_app_icon.png',
                                                        width: 64,
                                                        height: 64,
                                                        fit: BoxFit.cover)),
                                                Positioned(
                                                    left: 0,
                                                    top: 76,
                                                    child: _welcomeFloat(
                                                        context,
                                                        Icons
                                                            .inventory_2_outlined,
                                                        'Assets')),
                                                Positioned(
                                                    right: 0,
                                                    top: 122,
                                                    child: _welcomeFloat(
                                                        context,
                                                        Icons
                                                            .workspace_premium_outlined,
                                                        'Achievements')),
                                                Positioned(
                                                    left: 14,
                                                    bottom: 34,
                                                    child: _welcomeFloat(
                                                        context,
                                                        Icons
                                                            .description_outlined,
                                                        'Documents'))
                                              ])),
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            brandMark(context),
                                            const SizedBox(height: 20),
                                            Text.rich(
                                                TextSpan(children: [
                                                  const TextSpan(
                                                      text:
                                                          'Everything you own.\n'),
                                                  TextSpan(
                                                      text:
                                                          'Everything you’ve earned.',
                                                      style: TextStyle(
                                                          color: theme
                                                              .colorScheme
                                                              .secondary))
                                                ]),
                                                style: theme
                                                    .textTheme.headlineSmall
                                                    ?.copyWith(
                                                        height: 1.18,
                                                        letterSpacing: -.5,
                                                        fontWeight:
                                                            FontWeight.w800)),
                                            const SizedBox(height: 11),
                                            Text(
                                                'Your private, beautifully organised record of life’s most important things.',
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                        color: theme.colorScheme
                                                            .onSurfaceVariant,
                                                        height: 1.55))
                                          ]),
                                      Column(children: [
                                        SizedBox(
                                            width: double.infinity,
                                            height: 54,
                                            child: FilledButton(
                                                onPressed: onStart,
                                                style: FilledButton.styleFrom(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15))),
                                                child: const Row(children: [
                                                  Expanded(
                                                      child: Text('Get started',
                                                          textAlign: TextAlign
                                                              .center)),
                                                  Icon(Icons.arrow_forward)
                                                ]))),
                                        const SizedBox(height: 13),
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.shield_outlined,
                                                  size: 15,
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant),
                                              const SizedBox(width: 6),
                                              Text('Private by design',
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                          color: theme
                                                              .colorScheme
                                                              .onSurfaceVariant))
                                            ])
                                      ])
                                    ]))))))));
  }
}

Widget _welcomeFloat(BuildContext context, IconData icon, String label) =>
    Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .08),
                  blurRadius: 16,
                  offset: const Offset(0, 7))
            ]),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 6),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(fontWeight: FontWeight.w700))
        ]));
