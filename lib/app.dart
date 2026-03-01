import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'navigation/app_router.dart';
import 'navigation/auth_notifier.dart';
import 'navigation/deep_link_notifier.dart';

class OporaApp extends StatefulWidget {
  final AuthNotifier authNotifier;
  final DeepLinkNotifier deepLinkNotifier;

  const OporaApp({
    super.key,
    required this.authNotifier,
    required this.deepLinkNotifier,
  });

  @override
  State<OporaApp> createState() => _OporaAppState();
}

class _OporaAppState extends State<OporaApp> {
  late final _router = buildRouter(
    authNotifier: widget.authNotifier,
    deepLinkNotifier: widget.deepLinkNotifier,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Opora',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.light,

      // Localization
      localizationsDelegates: const [
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: L10n.supportedLocales,

      // Router
      routerConfig: _router,
    );
  }
}
