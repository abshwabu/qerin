import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/app_database.dart';

const supportedLanguageCodes = ['en', 'ar', 'am'];

class LocaleController extends Notifier<Locale> {
  static const _prefKey = 'preferred_language';

  @override
  Locale build() {
    _loadSavedLocale();
    return const Locale('en');
  }

  Future<void> _loadSavedLocale() async {
    final db = ref.read(appDatabaseProvider);
    final saved = await db.getPreference(_prefKey);
    if (saved != null && supportedLanguageCodes.contains(saved)) {
      state = Locale(saved);
    }
  }

  Future<void> setLocaleCode(String code) async {
    if (!supportedLanguageCodes.contains(code)) return;
    state = Locale(code);
    await ref.read(appDatabaseProvider).setPreference(_prefKey, code);
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
