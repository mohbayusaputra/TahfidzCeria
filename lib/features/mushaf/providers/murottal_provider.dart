import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../data/repositories/mushaf_repository.dart';
import '../services/mushaf_audio_service.dart';
import 'mushaf_providers.dart';

/// Cakupan Mode Murottal.
enum MurottalScope {
  page('1 Halaman'),
  ayahRange('Rentang Ayat'),
  surah('1 Surah'),
  juz('1 Juz');

  const MurottalScope(this.label);
  final String label;
}

class MurottalItem {
  const MurottalItem({
    required this.surah,
    required this.surahName,
    required this.ayah,
    required this.page,
  });

  final int surah;
  final String surahName;
  final int ayah;
  final int page;
}

class MurottalState {
  const MurottalState({
    this.active = false,
    this.loading = false,
    this.playing = false,
    this.items = const [],
    this.index = 0,
    this.title = '',
    this.repeat = 1,
    this.loopAll = false,
    this.speed = 1.0,
    this.followMushaf = false,
    this.notice,
    this.noticeSerial = 0,
  });

  final bool active;
  final bool loading;
  final bool playing;
  final List<MurottalItem> items;
  final int index;
  final String title;

  /// Ulang per ayat: 1, 3, atau 5.
  final int repeat;
  final bool loopAll;
  final double speed;
  final bool followMushaf;
  final String? notice;
  final int noticeSerial;

  MurottalItem? get current =>
      active && index >= 0 && index < items.length ? items[index] : null;

  MurottalState copyWith({
    bool? active,
    bool? loading,
    bool? playing,
    List<MurottalItem>? items,
    int? index,
    String? title,
    int? repeat,
    bool? loopAll,
    double? speed,
    bool? followMushaf,
    String? notice,
    int? noticeSerial,
  }) {
    return MurottalState(
      active: active ?? this.active,
      loading: loading ?? this.loading,
      playing: playing ?? this.playing,
      items: items ?? this.items,
      index: index ?? this.index,
      title: title ?? this.title,
      repeat: repeat ?? this.repeat,
      loopAll: loopAll ?? this.loopAll,
      speed: speed ?? this.speed,
      followMushaf: followMushaf ?? this.followMushaf,
      notice: notice ?? this.notice,
      noticeSerial: noticeSerial ?? this.noticeSerial,
    );
  }
}

final murottalProvider = NotifierProvider<MurottalNotifier, MurottalState>(
  MurottalNotifier.new,
);

class MurottalNotifier extends Notifier<MurottalState> {
  late final MushafAudioService _audio;
  int _startToken = 0;

  @override
  MurottalState build() {
    _audio = MushafAudioService()
      ..onPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.playing != playing) {
          state = state.copyWith(playing: playing);
        }
      }
      ..onSequenceIndexChanged = _onIndexChanged
      ..onPlaybackFailed = () {
        if (!ref.mounted) return;
        _fail(
          'Yah, murottal belum bisa diputar karena internet sedang mati. '
          'Nyalakan internet sekali saja ya, nanti ayatnya tersimpan dan '
          'bisa didengar tanpa internet! 😊',
        );
      };
    ref.onDispose(() => unawaited(_audio.dispose()));
    return const MurottalState();
  }

  void _fail(String message) {
    state = state.copyWith(
      active: false,
      playing: false,
      loading: false,
      notice: message,
      noticeSerial: state.noticeSerial + 1,
    );
  }

  void _onIndexChanged(int idx) {
    if (!ref.mounted || !state.active) return;
    if (idx < 0 || idx >= state.items.length) return;
    state = state.copyWith(index: idx);
    if (state.followMushaf) {
      final item = state.items[idx];
      ref
          .read(mushafSessionProvider.notifier)
          .followMurottal(
            page: item.page,
            surah: item.surah,
            ayah: item.ayah,
          );
    }
  }

  Future<List<MurottalItem>> _collect({
    required int firstPage,
    required int lastPage,
    required bool Function(int surah, int ayah) accept,
  }) async {
    final repo = ref.read(mushafRepositoryProvider);
    final seen = <String>{};
    final result = <MurottalItem>[];
    for (var p = firstPage; p <= lastPage; p++) {
      final data = await repo.getPage(p);
      for (final h in data.hotspots) {
        if (!accept(h.surahNumber, h.ayahNumber)) continue;
        if (!seen.add(h.ayahKey)) continue;
        result.add(
          MurottalItem(
            surah: h.surahNumber,
            surahName: h.surahNameLatin,
            ayah: h.ayahNumber,
            page: p,
          ),
        );
      }
    }
    return result;
  }

  /// Memulai Mode Murottal sesuai cakupan yang dipilih.
  Future<void> start({
    required MurottalScope scope,
    int page = 1,
    int surah = 1,
    int startAyah = 1,
    int endAyah = 1,
    int juz = 30,
    required int repeat,
    required bool loopAll,
    required double speed,
    required bool followMushaf,
  }) async {
    final token = ++_startToken;
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();
    state = state.copyWith(
      loading: true,
      repeat: repeat,
      loopAll: loopAll,
      speed: speed,
      followMushaf: followMushaf,
    );

    List<MurottalItem> items;
    String title;
    switch (scope) {
      case MurottalScope.page:
        final p = page.clamp(1, 604);
        items = await _collect(firstPage: p, lastPage: p, accept: (_, _) => true);
        title = 'Halaman $p';
      case MurottalScope.surah:
        final info = repo.surahByNumber(surah);
        items = await _collect(
          firstPage: info?.startPage ?? 1,
          lastPage: info?.endPage ?? 1,
          accept: (s, _) => s == surah,
        );
        title = 'Surah ${info?.latin ?? surah}';
      case MurottalScope.ayahRange:
        final info = repo.surahByNumber(surah);
        final lo = startAyah <= endAyah ? startAyah : endAyah;
        final hi = startAyah <= endAyah ? endAyah : startAyah;
        items = await _collect(
          firstPage: info?.startPage ?? 1,
          lastPage: info?.endPage ?? 1,
          accept: (s, a) => s == surah && a >= lo && a <= hi,
        );
        title = '${info?.latin ?? surah} ayat $lo–$hi';
      case MurottalScope.juz:
        final j = juz.clamp(1, 30);
        final first = MushafRepository.juzStartPages[j - 1];
        final last = j == 30
            ? MushafRepository.maxMushafPage
            : MushafRepository.juzStartPages[j] - 1;
        items = await _collect(
          firstPage: first,
          lastPage: last,
          accept: (_, _) => true,
        );
        title = 'Juz $j';
    }

    if (!ref.mounted || token != _startToken) return;
    if (items.isEmpty) {
      _fail('Ayat untuk pilihan ini belum ditemukan. Coba pilihan lain ya!');
      return;
    }
    state = state.copyWith(
      active: true,
      items: items,
      index: 0,
      title: title,
      loading: false,
    );
    ref.read(gamificationProvider.notifier).recordMurottalSessionStarted();
    await _play(0);
  }

  Future<void> _play(int startIndex) async {
    final repo = ref.read(mushafRepositoryProvider);
    final qari = ref.read(mushafSessionProvider).qariProfile;
    final playItems = <AyahPlayItem>[
      for (final it in state.items)
        (
          surah: it.surah,
          ayah: it.ayah,
          bundledAsset: repo.resolveBundledAyahMp3(
            qari: qari,
            surahNumber: it.surah,
            ayahNumber: it.ayah,
          ),
          urls: repo.resolveStreamingAyahUrls(
            qari: qari,
            surahNumber: it.surah,
            ayahNumber: it.ayah,
          ),
        ),
    ];
    // Ayat awal langsung disorot / halaman Mushaf dipindahkan.
    state = state.copyWith(index: startIndex);
    _onIndexChanged(startIndex);

    // Hentikan murottal Mushaf biasa agar tidak bertumpuk.
    unawaited(ref.read(mushafSessionProvider.notifier).stopAudio());

    final result = await _audio.playAyahRangeSmart(
      items: playItems,
      speed: state.speed,
      repeatPerAyah: state.repeat,
      loopAll: state.loopAll,
      startIndex: startIndex,
    );
    if (!ref.mounted) return;
    if (result == AyahAudioPlayResult.unavailableOffline) {
      _fail(
        'Yah, murottal belum bisa diputar karena internet sedang mati. '
        'Nyalakan internet sekali saja ya, nanti ayatnya tersimpan dan '
        'bisa didengar tanpa internet! 😊',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (!state.active) return;
    if (state.playing) {
      await _audio.pauseOrStopMurottal();
    } else {
      await _audio.resumeMurottal();
    }
  }

  Future<void> next() async {
    if (!state.active || state.items.isEmpty) return;
    var i = state.index + 1;
    if (i >= state.items.length) i = 0;
    await _audio.seekToAyah(i);
  }

  Future<void> previous() async {
    if (!state.active || state.items.isEmpty) return;
    var i = state.index - 1;
    if (i < 0) i = state.items.length - 1;
    await _audio.seekToAyah(i);
  }

  Future<void> stop() async {
    _startToken++;
    await _audio.stopMurottal();
    if (!ref.mounted) return;
    state = state.copyWith(active: false, playing: false, loading: false);
  }

  Future<void> setRepeat(int repeat) async {
    state = state.copyWith(repeat: repeat);
    if (state.active) await _play(state.index);
  }

  Future<void> setLoopAll(bool loop) async {
    state = state.copyWith(loopAll: loop);
    if (state.active) await _play(state.index);
  }

  Future<void> setSpeed(double speed) async {
    state = state.copyWith(speed: speed);
    await _audio.setPlaybackSpeed(speed);
  }
}
