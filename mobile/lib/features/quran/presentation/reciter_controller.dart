import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../domain/reciter.dart';

class ReciterController extends Notifier<ReciterOption> {
  static const _prefKey = 'selected_reciter';

  @override
  ReciterOption build() {
    _loadSaved();
    return availableReciters.first;
  }

  Future<void> _loadSaved() async {
    final slug = await ref.read(appDatabaseProvider).getPreference(_prefKey);
    if (slug != null) {
      state = reciterBySlug(slug);
    }
  }

  Future<void> selectReciter(String slug) async {
    state = reciterBySlug(slug);
    await ref.read(appDatabaseProvider).setPreference(_prefKey, slug);
  }
}

final reciterControllerProvider =
    NotifierProvider<ReciterController, ReciterOption>(ReciterController.new);
