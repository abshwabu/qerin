import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import 'core/localization/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/salah/data/salah_notification_service.dart';
import 'features/salah/presentation/salah_settings_controller.dart';

class HifzCompanionApp extends ConsumerStatefulWidget {
  const HifzCompanionApp({super.key});

  @override
  ConsumerState<HifzCompanionApp> createState() => _HifzCompanionAppState();
}

class _HifzCompanionAppState extends ConsumerState<HifzCompanionApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref
          .read(salahNotificationServiceProvider)
          .requestPermissionOnFirstLaunch();
      await ref
          .read(salahSettingsControllerProvider.notifier)
          .rescheduleNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeControllerProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('am'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
