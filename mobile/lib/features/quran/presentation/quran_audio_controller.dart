import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/storage/quran_database.dart';
import '../data/audio_cache_service.dart';
import '../domain/reciter.dart';
import 'reciter_controller.dart';

enum QuranLoopMode { off, ayah, range }

class RepeatStepResult {
  const RepeatStepResult({
    required this.nextIndex,
    required this.nextRepeat,
    required this.finished,
  });

  final int nextIndex;
  final int nextRepeat;
  final bool finished;
}

class PlaybackRepeatEngine {
  const PlaybackRepeatEngine._();

  static RepeatStepResult nextStep({
    required int currentIndex,
    required int totalAyahs,
    required int currentRepeat,
    required int repeatPerAyah,
    required bool repeatRange,
    bool loopAyah = false,
  }) {
    if (totalAyahs <= 0) {
      return const RepeatStepResult(nextIndex: 0, nextRepeat: 1, finished: true);
    }
    if (loopAyah) {
      return RepeatStepResult(
        nextIndex: currentIndex,
        nextRepeat: currentRepeat < repeatPerAyah ? currentRepeat + 1 : 1,
        finished: false,
      );
    }
    if (currentRepeat < repeatPerAyah) {
      return RepeatStepResult(
        nextIndex: currentIndex,
        nextRepeat: currentRepeat + 1,
        finished: false,
      );
    }
    if (currentIndex + 1 < totalAyahs) {
      return RepeatStepResult(
        nextIndex: currentIndex + 1,
        nextRepeat: 1,
        finished: false,
      );
    }
    if (repeatRange) {
      return const RepeatStepResult(
        nextIndex: 0,
        nextRepeat: 1,
        finished: false,
      );
    }
    return const RepeatStepResult(
      nextIndex: 0,
      nextRepeat: 1,
      finished: true,
    );
  }
}

class QuranAudioState {
  const QuranAudioState({
    this.isPlaying = false,
    this.currentIndex = 0,
    this.currentRepeat = 1,
    this.repeatPerAyah = 1,
    this.loopMode = QuranLoopMode.off,
    this.speed = 1.0,
    this.isCaching = false,
    this.isRangeCached = false,
    this.surahNumber,
    this.ayahs = const [],
  });

  final bool isPlaying;
  final int currentIndex;
  final int currentRepeat;
  final int repeatPerAyah;
  final QuranLoopMode loopMode;
  final double speed;

  bool get repeatRange => loopMode == QuranLoopMode.range;
  bool get loopAyah => loopMode == QuranLoopMode.ayah;
  final bool isCaching;
  final bool isRangeCached;
  final int? surahNumber;
  final List<QuranAyahRow> ayahs;

  QuranAyahRow? get currentAyah =>
      (currentIndex >= 0 && currentIndex < ayahs.length)
          ? ayahs[currentIndex]
          : null;

  QuranAudioState copyWith({
    bool? isPlaying,
    int? currentIndex,
    int? currentRepeat,
    int? repeatPerAyah,
    QuranLoopMode? loopMode,
    double? speed,
    bool? isCaching,
    bool? isRangeCached,
    int? surahNumber,
    List<QuranAyahRow>? ayahs,
  }) {
    return QuranAudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentIndex: currentIndex ?? this.currentIndex,
      currentRepeat: currentRepeat ?? this.currentRepeat,
      repeatPerAyah: repeatPerAyah ?? this.repeatPerAyah,
      loopMode: loopMode ?? this.loopMode,
      speed: speed ?? this.speed,
      isCaching: isCaching ?? this.isCaching,
      isRangeCached: isRangeCached ?? this.isRangeCached,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahs: ayahs ?? this.ayahs,
    );
  }
}

class QuranAudioController extends Notifier<QuranAudioState> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerSub;
  bool _handlingCompletion = false;

  AudioPlayer get _audioPlayer {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _player = p;
    _playerSub = p.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        _onAyahCompleted();
      }
    });
    return p;
  }

  @override
  QuranAudioState build() {
    ref.onDispose(() {
      _playerSub?.cancel();
      _player?.dispose();
    });
    return const QuranAudioState();
  }

  Future<void> loadRange({
    required int surahNumber,
    required List<QuranAyahRow> ayahs,
  }) async {
    if (_player != null) {
      await _player!.stop();
    }
    final reciter = ref.read(reciterControllerProvider);
    final cached = await ref.read(audioCacheServiceProvider).isRangeCached(
          reciter: reciter,
          surahNumber: surahNumber,
          ayahs: ayahs,
        );

    state = state.copyWith(
      surahNumber: surahNumber,
      ayahs: ayahs,
      currentIndex: 0,
      currentRepeat: 1,
      isPlaying: false,
      isRangeCached: cached,
    );
  }

  Future<void> playIndex(int index) async {
    if (index < 0 || index >= state.ayahs.length || state.surahNumber == null) {
      return;
    }

    state = state.copyWith(
      currentIndex: index,
      currentRepeat: 1,
      isPlaying: true,
    );
    await _playCurrentAyah();
  }

  Future<void> togglePlayPause() async {
    if (state.ayahs.isEmpty) return;

    if (state.isPlaying) {
      await _audioPlayer.pause();
      state = state.copyWith(isPlaying: false);
    } else {
      state = state.copyWith(isPlaying: true);
      if (_audioPlayer.processingState == ProcessingState.idle ||
          _audioPlayer.processingState == ProcessingState.completed) {
        await _playCurrentAyah();
      } else {
        await _audioPlayer.play();
      }
    }
  }

  Future<void> setRepeatPerAyah(int count) async {
    state = state.copyWith(repeatPerAyah: count);
  }

  void toggleRepeatRange() {
    final next = switch (state.loopMode) {
      QuranLoopMode.off => QuranLoopMode.ayah,
      QuranLoopMode.ayah => QuranLoopMode.range,
      QuranLoopMode.range => QuranLoopMode.off,
    };
    state = state.copyWith(loopMode: next);
  }

  Future<void> setSpeed(double speed) async {
    state = state.copyWith(speed: speed);
    await _audioPlayer.setSpeed(speed);
  }

  Future<void> cacheCurrentRange() async {
    if (state.surahNumber == null || state.ayahs.isEmpty || state.isCaching) {
      return;
    }
    state = state.copyWith(isCaching: true);
    try {
      final reciter = ref.read(reciterControllerProvider);
      await ref.read(audioCacheServiceProvider).cacheRange(
            reciter: reciter,
            surahNumber: state.surahNumber!,
            ayahs: state.ayahs,
          );
      state = state.copyWith(isCaching: false, isRangeCached: true);
    } catch (_) {
      state = state.copyWith(isCaching: false);
    }
  }

  Future<void> _playCurrentAyah() async {
    final ayah = state.currentAyah;
    final fallbackSurahNumber = state.surahNumber;
    if (ayah == null || fallbackSurahNumber == null) return;

    final colonIdx = ayah.verseKey.indexOf(':');
    final surahNumber = colonIdx > 0
        ? (int.tryParse(ayah.verseKey.substring(0, colonIdx)) ??
            fallbackSurahNumber)
        : fallbackSurahNumber;

    final ReciterOption reciter = ref.read(reciterControllerProvider);
    final cache = ref.read(audioCacheServiceProvider);
    final localFile = await cache.localFileFor(
      reciter: reciter,
      surahNumber: surahNumber,
      ayahNumber: ayah.numberInSurah,
    );

    final player = _audioPlayer;
    await player.setSpeed(state.speed);
    if (localFile.existsSync() && localFile.lengthSync() > 0) {
      await player.setFilePath(localFile.path);
    } else {
      await player.setUrl(reciter.audioUrlFor(surahNumber, ayah.numberInSurah));
    }
    await player.play();
  }

  Future<void> _onAyahCompleted() async {
    if (_handlingCompletion) return;
    _handlingCompletion = true;
    try {
      final step = PlaybackRepeatEngine.nextStep(
        currentIndex: state.currentIndex,
        totalAyahs: state.ayahs.length,
        currentRepeat: state.currentRepeat,
        repeatPerAyah: state.repeatPerAyah,
        repeatRange: state.repeatRange,
        loopAyah: state.loopAyah,
      );

      if (step.finished) {
        await _audioPlayer.stop();
        state = state.copyWith(
          isPlaying: false,
          currentIndex: 0,
          currentRepeat: 1,
        );
        return;
      }

      state = state.copyWith(
        currentIndex: step.nextIndex,
        currentRepeat: step.nextRepeat,
        isPlaying: true,
      );
      await _playCurrentAyah();
    } finally {
      _handlingCompletion = false;
    }
  }
}

final quranAudioControllerProvider =
    NotifierProvider<QuranAudioController, QuranAudioState>(
  QuranAudioController.new,
);
