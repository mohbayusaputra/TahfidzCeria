import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'arabic_tts_bridge.dart';

/// Sumber audio aktual yang sedang dipakai untuk memutar item Lafal / Doa.
enum StructuredAudioSourceMode {
  /// Memutar file rekaman MP3 asli dari `assets/audio/lafal/<id>.mp3`
  /// atau `assets/audio/duas/<id>.mp3` menggunakan `just_audio`.
  localMp3,

  /// File MP3 lokal belum ada di `assets/`, sehingga otomatis memakai
  /// fallback TTS Arab berharakat akurat.
  arabicTtsFallback,
}

/// Hasil permintaan pemutaran audio terstruktur berbasis ID.
class StructuredAudioPlayResult {
  const StructuredAudioPlayResult({
    required this.started,
    required this.mode,
    required this.itemId,
    required this.assetPath,
    this.ttsVoiceAvailable = true,
  });

  final bool started;
  final StructuredAudioSourceMode mode;
  final String itemId;
  final String assetPath;
  final bool ttsVoiceAvailable;
}

/// Arsitektur audio terpusat berbasis asset lokal terstruktur:
/// - `assets/audio/lafal/<id>.mp3`
/// - `assets/audio/duas/<id>.mp3`
///
/// Fitur keamanan sinkronisasi:
/// 1. Selalu menghentikan (`stop()`) pemutaran MP3 & TTS sebelumnya sebelum
///    memutar item baru (lintas layar/fitur).
/// 2. Mengikat setiap pemutaran pada `itemId` unik + token monotonik
///    (`_requestToken`) sehingga kebal race condition saat tombol ditekan cepat
///    atau saat anak berpindah materi/doa dengan cepat.
/// 3. Otomatis memeriksa keberadaan file MP3 di `AssetManifest`:
///    bila ada -> langsung putar via `just_audio`;
///    bila belum ada -> fallback rapi ke TTS Arab berharakat akurat.
class StructuredArabicAudioService {
  StructuredArabicAudioService({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static StructuredArabicAudioService? _activeInstance;
  static Set<String>? _manifestAssetsCache;
  static Future<Set<String>>? _manifestLoadFuture;
  static final Map<String, bool> _verifiedMp3Cache = <String, bool>{};

  final AssetBundle _bundle;
  final ArabicTtsPlatformBridge _tts = createArabicTtsBridge();
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerSub;
  Timer? _fallbackSimTimer;

  int _requestToken = 0;
  String? _activeItemId;
  int _activeToken = 0;

  /// Callback yang selalu menyertakan `itemId` yang sedang aktif (`null` bila berhenti).
  void Function(String? playingItemId, StructuredAudioSourceMode? mode)?
  onPlaybackStateChanged;

  String? get activeItemId => _activeItemId;

  /// Memeriksa secara otomatis apakah file MP3 asli sudah ada dan valid di `assets/`.
  Future<bool> hasBundledMp3(String assetPath) async {
    final cached = _verifiedMp3Cache[assetPath];
    if (cached != null) return cached;

    try {
      final manifestSet = await _loadManifestAssets();
      if (!manifestSet.contains(assetPath)) {
        _verifiedMp3Cache[assetPath] = false;
        return false;
      }
      final data = await _bundle.load(assetPath);
      final valid = data.lengthInBytes > 256;
      _verifiedMp3Cache[assetPath] = valid;
      return valid;
    } catch (_) {
      _verifiedMp3Cache[assetPath] = false;
      return false;
    }
  }

  /// Nilai sinkron bila status keberadaan MP3 sudah pernah diperiksa.
  static bool? isBundledMp3Known(String assetPath) =>
      _verifiedMp3Cache[assetPath];

  Future<Set<String>> _loadManifestAssets() {
    if (_manifestAssetsCache != null) {
      return Future<Set<String>>.value(_manifestAssetsCache!);
    }
    return _manifestLoadFuture ??= () async {
      try {
        final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
        final set = manifest.listAssets().toSet();
        _manifestAssetsCache = set;
        return set;
      } catch (_) {
        return const <String>{};
      } finally {
        _manifestLoadFuture = null;
      }
    }();
  }

  AudioPlayer? _ensurePlayer() {
    if (_player != null) return _player;
    try {
      final p = AudioPlayer();
      _player = p;
      _playerSub = p.playerStateStream.listen((st) {
        final tokenSnap = _activeToken;
        final idSnap = _activeItemId;
        if (idSnap == null || tokenSnap != _requestToken) return;
        if (st.processingState == ProcessingState.completed) {
          _activeItemId = null;
          onPlaybackStateChanged?.call(null, null);
        }
      });
      return p;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _claimExclusive() async {
    final prev = _activeInstance;
    if (prev != null && !identical(prev, this)) {
      await prev.stop();
    }
    _activeInstance = this;
  }

  /// Menghentikan seluruh pemutaran MP3 & TTS saat ini secara deterministik.
  Future<void> stop() async {
    _requestToken++;
    _activeToken = _requestToken;
    final hadActive = _activeItemId != null;
    _activeItemId = null;
    _fallbackSimTimer?.cancel();
    _fallbackSimTimer = null;

    await _tts.stop();
    try {
      await _player?.stop();
    } catch (_) {}

    if (hadActive) {
      onPlaybackStateChanged?.call(null, null);
    }
  }

  /// Memutar item berdasarkan `itemId`:
  /// - Hentikan audio sebelumnya terlebih dahulu (`await _stopInternal()`).
  /// - Jika `assetPath` tersedia di `assets/`, putar MP3 via `just_audio`.
  /// - Jika belum ada di `assets/`, jalankan fallback TTS Arab berharakat akurat.
  Future<StructuredAudioPlayResult> playById({
    required String itemId,
    required String assetPath,
    required String ttsArabicText,
    int repeatCount = 1,
    double speed = 1.0,
  }) async {
    final token = ++_requestToken;
    await _claimExclusive();

    // Pastikan audio sebelumnya benar-benar berhenti sebelum memuat item baru.
    _fallbackSimTimer?.cancel();
    _fallbackSimTimer = null;
    _activeItemId = null;
    await _tts.stop();
    try {
      await _player?.stop();
    } catch (_) {}

    if (token != _requestToken) {
      return StructuredAudioPlayResult(
        started: false,
        mode: StructuredAudioSourceMode.arabicTtsFallback,
        itemId: itemId,
        assetPath: assetPath,
      );
    }

    final safeRepeat = repeatCount.clamp(1, 5);
    final mp3Exists = await hasBundledMp3(assetPath);
    if (token != _requestToken) {
      return StructuredAudioPlayResult(
        started: false,
        mode: mp3Exists
            ? StructuredAudioSourceMode.localMp3
            : StructuredAudioSourceMode.arabicTtsFallback,
        itemId: itemId,
        assetPath: assetPath,
      );
    }

    if (mp3Exists) {
      final player = _ensurePlayer();
      if (player == null) {
        // Lingkungan widget test tanpa plugin native just_audio
        _activeToken = token;
        _activeItemId = itemId;
        onPlaybackStateChanged?.call(
          itemId,
          StructuredAudioSourceMode.localMp3,
        );
        _scheduleSimulatedFinish(token, itemId, const Duration(milliseconds: 900));
        return StructuredAudioPlayResult(
          started: true,
          mode: StructuredAudioSourceMode.localMp3,
          itemId: itemId,
          assetPath: assetPath,
        );
      }

      try {
        await player.stop();
        if (token != _requestToken) {
          return StructuredAudioPlayResult(
            started: false,
            mode: StructuredAudioSourceMode.localMp3,
            itemId: itemId,
            assetPath: assetPath,
          );
        }
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        if (safeRepeat > 1) {
          await player.setAudioSources(
            List<AudioSource>.generate(
              safeRepeat,
              (_) => AudioSource.asset(assetPath),
            ),
          );
        } else {
          await player.setAsset(assetPath);
        }
        await player.setLoopMode(LoopMode.off);

        if (token != _requestToken) {
          await player.stop();
          return StructuredAudioPlayResult(
            started: false,
            mode: StructuredAudioSourceMode.localMp3,
            itemId: itemId,
            assetPath: assetPath,
          );
        }

        _activeToken = token;
        _activeItemId = itemId;
        onPlaybackStateChanged?.call(
          itemId,
          StructuredAudioSourceMode.localMp3,
        );
        unawaited(
          player.play().catchError((Object _) {
            if (token == _requestToken && _activeItemId == itemId) {
              _activeItemId = null;
              onPlaybackStateChanged?.call(null, null);
            }
          }),
        );
        return StructuredAudioPlayResult(
          started: true,
          mode: StructuredAudioSourceMode.localMp3,
          itemId: itemId,
          assetPath: assetPath,
        );
      } catch (_) {
        // Bila MP3 rusak/gagal didekode, lanjut fallback ke TTS Arab di bawah.
      }
    }

    // Fallback rapi ke TTS Arab dengan teks berharakat/pelafalan akurat.
    final repeatedTtsText = safeRepeat > 1
        ? List<String>.filled(safeRepeat, ttsArabicText).join(' ، ')
        : ttsArabicText;

    _activeToken = token;
    _activeItemId = itemId;
    onPlaybackStateChanged?.call(
      itemId,
      StructuredAudioSourceMode.arabicTtsFallback,
    );

    final sessionId = '${itemId}_$token';
    final ttsRate = (speed * 0.86).clamp(0.55, 1.15);
    final spoke = await _tts.speak(
      arabicText: repeatedTtsText,
      rate: ttsRate,
      sessionId: sessionId,
      onComplete: (sid) {
        if (token == _requestToken &&
            _activeItemId == itemId &&
            sid == sessionId) {
          _activeItemId = null;
          onPlaybackStateChanged?.call(null, null);
        }
      },
    );

    if (token != _requestToken) {
      await _tts.stop();
      return StructuredAudioPlayResult(
        started: false,
        mode: StructuredAudioSourceMode.arabicTtsFallback,
        itemId: itemId,
        assetPath: assetPath,
        ttsVoiceAvailable: spoke,
      );
    }

    if (!spoke) {
      // Mesin TTS Arab belum terpasang di OS desktop / lingkungan test:
      // tetap tampilkan indikator visual fallback sesaat tanpa crash.
      final estMs = (repeatedTtsText.runes.length * 65).clamp(1100, 3200);
      _scheduleSimulatedFinish(token, itemId, Duration(milliseconds: estMs));
    }

    return StructuredAudioPlayResult(
      started: true,
      mode: StructuredAudioSourceMode.arabicTtsFallback,
      itemId: itemId,
      assetPath: assetPath,
      ttsVoiceAvailable: spoke,
    );
  }

  void _scheduleSimulatedFinish(int token, String itemId, Duration duration) {
    _fallbackSimTimer?.cancel();
    _fallbackSimTimer = Timer(duration, () {
      if (token == _requestToken && _activeItemId == itemId) {
        _activeItemId = null;
        onPlaybackStateChanged?.call(null, null);
      }
    });
  }

  Future<void> dispose() async {
    await stop();
    if (identical(_activeInstance, this)) {
      _activeInstance = null;
    }
    await _playerSub?.cancel();
    try {
      await _player?.dispose();
    } catch (_) {}
  }
}
