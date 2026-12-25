import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../data/models/ayah_hotspot_model.dart';
import '../data/repositories/mushaf_repository.dart';

/// 3 Pilihan Tema Kertas Mushaf ramah mata (PRD Bab 3.4).
enum MushafPaperTheme {
  white(
    id: 'white',
    label: 'Putih Bersih',
    paperColor: AppColors.mushafPaperWhite,
    borderColor: Color(0xFFD9E2EC),
    isDark: false,
  ),
  sepia(
    id: 'sepia',
    label: 'Krem Mushaf',
    paperColor: AppColors.mushafPaperSepia,
    borderColor: Color(0xFFE2D3B3),
    isDark: false,
  ),
  night(
    id: 'night',
    label: 'Mode Malam',
    paperColor: AppColors.mushafPaperNight,
    borderColor: Color(0xFF34384B),
    isDark: true,
  );

  const MushafPaperTheme({
    required this.id,
    required this.label,
    required this.paperColor,
    required this.borderColor,
    required this.isDark,
  });

  final String id;
  final String label;
  final Color paperColor;
  final Color borderColor;
  final bool isDark;

  static MushafPaperTheme fromId(String? id) {
    return MushafPaperTheme.values.firstWhere(
      (e) => e.id == id,
      orElse: () => MushafPaperTheme.sepia,
    );
  }
}

/// Pilihan jumlah pengulangan per ayat (PRD Bab 3.1).
enum AyahRepeatCount {
  once(1, '1x'),
  threeTimes(3, '3x'),
  fiveTimes(5, '5x'),
  infinite(-1, '∞');

  const AyahRepeatCount(this.count, this.label);
  final int count;
  final String label;

  AyahRepeatCount get next {
    final idx = AyahRepeatCount.values.indexOf(this);
    return AyahRepeatCount.values[(idx + 1) % AyahRepeatCount.values.length];
  }
}

/// State lengkap sesi layar Mushaf 15 Baris (termasuk Tajwid Warna Fase 5A).
@immutable
class MushafSessionState {
  const MushafSessionState({
    required this.isInitialized,
    required this.currentPage,
    required this.paperTheme,
    required this.qariProfile,
    required this.use3dPageFlip,
    required this.enablePaperSfx,
    required this.tajwidColorMode,
    required this.hideVersesMode,
    required this.peekedHotspotIds,
    required this.memorizedAyahKeys,
    required this.repeatCount,
    required this.playbackSpeed,
    required this.isPlayingAudio,
    required this.isRangeLoopActive,
    required this.isZoomedOrMultiTouch,
    required this.isRecordingVoice,
    required this.isPlayingRecordedVoice,
    required this.showTranslationPanel,
    required this.showKeywordColumn,
    required this.murajaahChecks,
    this.isControlsVisible = true,
    this.audioNoticeMessage,
    this.audioNoticeSerial = 0,
    this.selectedHotspot,
    this.rangeStartAyah,
    this.rangeEndAyah,
    this.latestRecordingPath,
  });

  final bool isInitialized;
  final int currentPage;
  final MushafPaperTheme paperTheme;
  final QariProfile qariProfile;
  final bool use3dPageFlip;
  final bool enablePaperSfx;
  final bool tajwidColorMode;
  final bool hideVersesMode;
  final Set<String> peekedHotspotIds;
  final Set<String> memorizedAyahKeys;
  final AyahRepeatCount repeatCount;
  final double playbackSpeed;
  final bool isPlayingAudio;
  final bool isRangeLoopActive;
  final bool isZoomedOrMultiTouch;
  final bool isRecordingVoice;
  final bool isPlayingRecordedVoice;
  final bool showTranslationPanel;
  final bool showKeywordColumn;
  final bool isControlsVisible;
  final String? audioNoticeMessage;
  final int audioNoticeSerial;

  /// Kotak ceklis murajaah, kunci `halaman:blok` (blok 1–3).
  final Set<String> murajaahChecks;
  final AyahHotspot? selectedHotspot;
  final int? rangeStartAyah;
  final int? rangeEndAyah;
  final String? latestRecordingPath;

  factory MushafSessionState.initial() {
    return const MushafSessionState(
      isInitialized: false,
      currentPage: 604,
      paperTheme: MushafPaperTheme.sepia,
      qariProfile: QariProfile.childFriendly,
      use3dPageFlip: true,
      enablePaperSfx: true,
      tajwidColorMode: false,
      hideVersesMode: false,
      peekedHotspotIds: <String>{},
      memorizedAyahKeys: <String>{},
      repeatCount: AyahRepeatCount.once,
      playbackSpeed: 1.0,
      isPlayingAudio: false,
      isRangeLoopActive: false,
      isZoomedOrMultiTouch: false,
      isRecordingVoice: false,
      isPlayingRecordedVoice: false,
      showTranslationPanel: false,
      showKeywordColumn: false,
      isControlsVisible: true,
      murajaahChecks: <String>{},
    );
  }

  MushafSessionState copyWith({
    bool? isInitialized,
    int? currentPage,
    MushafPaperTheme? paperTheme,
    QariProfile? qariProfile,
    bool? use3dPageFlip,
    bool? enablePaperSfx,
    bool? tajwidColorMode,
    bool? hideVersesMode,
    Set<String>? peekedHotspotIds,
    Set<String>? memorizedAyahKeys,
    AyahRepeatCount? repeatCount,
    double? playbackSpeed,
    bool? isPlayingAudio,
    bool? isRangeLoopActive,
    bool? isZoomedOrMultiTouch,
    bool? isRecordingVoice,
    bool? isPlayingRecordedVoice,
    bool? showTranslationPanel,
    bool? showKeywordColumn,
    bool? isControlsVisible,
    String? audioNoticeMessage,
    int? audioNoticeSerial,
    Set<String>? murajaahChecks,
    AyahHotspot? selectedHotspot,
    bool clearSelectedHotspot = false,
    int? rangeStartAyah,
    int? rangeEndAyah,
    bool clearRange = false,
    String? latestRecordingPath,
  }) {
    return MushafSessionState(
      isInitialized: isInitialized ?? this.isInitialized,
      currentPage: currentPage ?? this.currentPage,
      paperTheme: paperTheme ?? this.paperTheme,
      qariProfile: qariProfile ?? this.qariProfile,
      use3dPageFlip: use3dPageFlip ?? this.use3dPageFlip,
      enablePaperSfx: enablePaperSfx ?? this.enablePaperSfx,
      tajwidColorMode: tajwidColorMode ?? this.tajwidColorMode,
      hideVersesMode: hideVersesMode ?? this.hideVersesMode,
      peekedHotspotIds: peekedHotspotIds ?? this.peekedHotspotIds,
      memorizedAyahKeys: memorizedAyahKeys ?? this.memorizedAyahKeys,
      repeatCount: repeatCount ?? this.repeatCount,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      isPlayingAudio: isPlayingAudio ?? this.isPlayingAudio,
      isRangeLoopActive: isRangeLoopActive ?? this.isRangeLoopActive,
      isZoomedOrMultiTouch: isZoomedOrMultiTouch ?? this.isZoomedOrMultiTouch,
      isRecordingVoice: isRecordingVoice ?? this.isRecordingVoice,
      isPlayingRecordedVoice:
          isPlayingRecordedVoice ?? this.isPlayingRecordedVoice,
      showTranslationPanel: showTranslationPanel ?? this.showTranslationPanel,
      showKeywordColumn: showKeywordColumn ?? this.showKeywordColumn,
      isControlsVisible: isControlsVisible ?? this.isControlsVisible,
      audioNoticeMessage: audioNoticeMessage ?? this.audioNoticeMessage,
      audioNoticeSerial: audioNoticeSerial ?? this.audioNoticeSerial,
      murajaahChecks: murajaahChecks ?? this.murajaahChecks,
      selectedHotspot: clearSelectedHotspot
          ? null
          : (selectedHotspot ?? this.selectedHotspot),
      rangeStartAyah: clearRange
          ? null
          : (rangeStartAyah ?? this.rangeStartAyah),
      rangeEndAyah: clearRange ? null : (rangeEndAyah ?? this.rangeEndAyah),
      latestRecordingPath: latestRecordingPath ?? this.latestRecordingPath,
    );
  }
}
