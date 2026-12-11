import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/quran_database.dart';
import '../domain/reciter.dart';

class AudioCacheService {
  AudioCacheService(this._dio);

  final Dio _dio;

  Future<File> localFileFor({
    required ReciterOption reciter,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final sss = surahNumber.toString().padLeft(3, '0');
    final aaa = ayahNumber.toString().padLeft(3, '0');
    return File(p.join(docsDir.path, 'audio_cache', reciter.slug, '$sss$aaa.mp3'));
  }

  Future<bool> isAyahCached({
    required ReciterOption reciter,
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final file = await localFileFor(
      reciter: reciter,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    return file.existsSync() && file.lengthSync() > 0;
  }

  int _surahForAyah(QuranAyahRow ayah, int fallbackSurahNumber) {
    final colonIdx = ayah.verseKey.indexOf(':');
    if (colonIdx > 0) {
      return int.tryParse(ayah.verseKey.substring(0, colonIdx)) ??
          fallbackSurahNumber;
    }
    return fallbackSurahNumber;
  }

  Future<bool> isRangeCached({
    required ReciterOption reciter,
    required int surahNumber,
    required List<QuranAyahRow> ayahs,
  }) async {
    for (final ayah in ayahs) {
      final cached = await isAyahCached(
        reciter: reciter,
        surahNumber: _surahForAyah(ayah, surahNumber),
        ayahNumber: ayah.numberInSurah,
      );
      if (!cached) return false;
    }
    return ayahs.isNotEmpty;
  }

  Future<void> cacheRange({
    required ReciterOption reciter,
    required int surahNumber,
    required List<QuranAyahRow> ayahs,
    void Function(int completed, int total)? onProgress,
  }) async {
    for (var i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      final ayahSurah = _surahForAyah(ayah, surahNumber);
      final file = await localFileFor(
        reciter: reciter,
        surahNumber: ayahSurah,
        ayahNumber: ayah.numberInSurah,
      );
      if (!file.existsSync() || file.lengthSync() == 0) {
        await file.parent.create(recursive: true);
        final url = reciter.audioUrlFor(ayahSurah, ayah.numberInSurah);
        await _dio.download(url, file.path);
      }
      onProgress?.call(i + 1, ayahs.length);
    }
  }
}

final audioCacheServiceProvider = Provider<AudioCacheService>((ref) {
  return AudioCacheService(ref.watch(dioProvider));
});
