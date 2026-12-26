import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../avatar/presentation/widgets/animated_muslim_avatar.dart';
import '../../../daily_duas/data/daily_duas_catalog.dart';
import '../../../daily_duas/providers/daily_duas_provider.dart';
import '../../../games/providers/daily_challenge_provider.dart';
import '../../../gamification/domain/reward_catalog.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../../home/providers/home_profile_provider.dart';
import '../../../mushaf/data/models/quran_page_model.dart';
import '../../../mushaf/data/repositories/mushaf_repository.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../../reminder/providers/reminder_provider.dart';
import '../../providers/parent_settings_provider.dart';

/// Layar Mode Orang Tua & Laporan Hafalan Anak:
/// 1. Gerbang Keamanan Orang Tua (Soal Matematika Singkat / PIN 4 Digit)
/// 2. Profil Anak Dinamis + Ringkasan Metrik Utama (Streak, Ayat, Doa, Lencana)
/// 3. Progres Hafalan Al-Qur'an & Doa + Aktivitas Terakhir
/// 4. Target Aktivitas Harian & Rincian Belajar Hari Ini
/// 5. Riwayat Hafalan Ayat & Performa Kuis Mini-Games
/// 6. Pengingat Murajaah & Pengaturan PIN Orang Tua.
class ParentModeScreen extends ConsumerStatefulWidget {
  const ParentModeScreen({super.key});

  @override
  ConsumerState<ParentModeScreen> createState() => _ParentModeScreenState();
}

class _ParentModeScreenState extends ConsumerState<ParentModeScreen> {
  final TextEditingController _gateInputCtrl = TextEditingController();
  bool _isUnlocked = false;
  bool _forceMathMode = false;
  String? _gateError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = ref.read(parentModeProvider.notifier);
      notifier.regenerateMathChallenge();
      unawaited(notifier.reloadParentData());
      unawaited(_ensureMushafMetadataLoaded());
    });
  }

  Future<void> _ensureMushafMetadataLoaded() async {
    try {
      await ref.read(mushafRepositoryProvider).ensureInitialized();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _gateInputCtrl.dispose();
    super.dispose();
  }

  void _submitGateVerification(ParentModeState parentState) {
    final notifier = ref.read(parentModeProvider.notifier);
    final usePin = parentState.hasCustomPin && !_forceMathMode;
    final ok = usePin
        ? notifier.verifyPin(_gateInputCtrl.text)
        : notifier.verifyMathAnswer(_gateInputCtrl.text);

    if (ok) {
      FocusScope.of(context).unfocus();
      setState(() {
        _isUnlocked = true;
        _gateError = null;
      });
      unawaited(notifier.reloadParentData());
    } else {
      setState(() {
        _gateError = usePin
            ? 'PIN belum tepat. Silakan coba lagi atau gunakan soal matematika.'
            : 'Jawaban belum tepat. Yuk hitung sekali lagi, Ayah/Bunda.';
      });
    }
  }

  void _lockDashboard() {
    _gateInputCtrl.clear();
    ref.read(parentModeProvider.notifier).regenerateMathChallenge();
    setState(() {
      _isUnlocked = false;
      _forceMathMode = false;
      _gateError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final parentState = ref.watch(parentModeProvider);
    final profile = ref.watch(homeProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 12,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Navigasi Mode Orang Tua
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali ke Beranda',
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                child: Container(
                  width: CurvedSafePadding.minTouchTarget,
                  height: CurvedSafePadding.minTouchTarget,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isUnlocked ? 'Laporan Hafalan' : 'Mode Orang Tua',
                      softWrap: true,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                    ),
                    Text(
                      _isUnlocked
                          ? 'Ringkasan perkembangan belajar ${profile.nickname}'
                          : 'Area khusus orang tua & pendamping belajar',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (_isUnlocked) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Kunci kembali Mode Orang Tua',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _lockDashboard,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Kunci',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: _isUnlocked
                ? _buildUnlockedDashboard(context, parentState)
                : _buildParentalGate(context, parentState),
          ),
        ],
      ),
    );
  }

  Widget _buildParentalGate(
    BuildContext context,
    ParentModeState parentState,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final usePin = parentState.hasCustomPin && !_forceMathMode;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(
              CurvedSafePadding.cardRadiusLarge,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 66,
                  height: 66,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    usePin ? Icons.pin_rounded : Icons.shield_outlined,
                    size: 34,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Verifikasi Orang Tua',
                textAlign: TextAlign.center,
                softWrap: true,
                style: textTheme.titleLarge?.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 6),
              Text(
                usePin
                    ? 'Masukkan PIN 4 digit untuk membuka laporan perkembangan belajar.'
                    : 'Selesaikan hitungan singkat berikut untuk membuka laporan & pengaturan:',
                textAlign: TextAlign.center,
                softWrap: true,
                style: textTheme.bodyMedium?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 16),
              if (!usePin) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.8),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          parentState.mathChallenge.prompt,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Ganti Soal Lain',
                        onPressed: () {
                          _gateInputCtrl.clear();
                          setState(() => _gateError = null);
                          ref
                              .read(parentModeProvider.notifier)
                              .regenerateMathChallenge();
                        },
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.accentDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TextField(
                key: const ValueKey('parent_gate_input'),
                controller: _gateInputCtrl,
                keyboardType: TextInputType.number,
                obscureText: usePin,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                onSubmitted: (_) => _submitGateVerification(parentState),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: usePin ? '••••' : 'Jawaban angka...',
                  errorText: _gateError,
                  errorMaxLines: 2,
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _submitGateVerification(parentState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('Buka Laporan Hafalan'),
              ),
              if (parentState.hasCustomPin) ...[
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () {
                    _gateInputCtrl.clear();
                    setState(() {
                      _forceMathMode = !_forceMathMode;
                      _gateError = null;
                    });
                  },
                  child: Text(
                    usePin
                        ? 'Lupa PIN? Gunakan Soal Matematika'
                        : 'Gunakan PIN 4 Digit',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnlockedDashboard(
    BuildContext context,
    ParentModeState parentState,
  ) {
    final profile = ref.watch(homeProfileProvider);
    final gamif = ref.watch(gamificationProvider);
    final mushaf = ref.watch(mushafSessionProvider);
    final repo = ref.watch(mushafRepositoryProvider);
    final duas = ref.watch(dailyDuasProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final reminders = ref.watch(reminderProvider);
    final textTheme = Theme.of(context).textTheme;

    // Gabungkan seluruh kunci ayat yang sudah dihafal dari session & riwayat persisten.
    final allMemorizedKeys = <String>{
      ...mushaf.memorizedAyahKeys,
      ...parentState.memorizedRecords.map((r) => r.ayahKey),
    };
    final totalMemorizedAyahs = allMemorizedKeys.length;

    final touchedSurahs = <int>{};
    int juz30MemorizedAyahs = 0;
    for (final key in allMemorizedKeys) {
      final parts = key.split(':');
      if (parts.isNotEmpty) {
        final sNum = int.tryParse(parts.first);
        if (sNum != null) {
          touchedSurahs.add(sNum);
          if (sNum >= 78 && sNum <= 114) {
            juz30MemorizedAyahs++;
          }
        }
      }
    }
    final otherJuzMemorizedAyahs = totalMemorizedAyahs - juz30MemorizedAyahs;

    final juz30Surahs = repo.surahs.where((s) => s.number >= 78).toList();
    final int juz30TotalVerses = juz30Surahs.isNotEmpty
        ? juz30Surahs.fold<int>(0, (sum, s) => sum + s.verses)
        : 564;
    final double juz30Ratio = juz30TotalVerses > 0
        ? (juz30MemorizedAyahs / juz30TotalVerses).clamp(0.0, 1.0)
        : 0.0;

    final int memorizedDuaCount = duas.memorizedDuaIds.length;
    final int totalDuaCount = DailyDuasCatalog.items.length;
    final double duaRatio = totalDuaCount > 0
        ? (memorizedDuaCount / totalDuaCount).clamp(0.0, 1.0)
        : 0.0;

    // Posisi Mushaf aktif secara dinamis (30 Juz).
    final int currentPage = mushaf.isInitialized
        ? mushaf.currentPage
        : profile.lastMushafPage;
    final int currentJuz = MushafRepository.juzForPage(currentPage);
    final String currentSurahDetail = _resolveCurrentMushafPositionLabel(
      currentPage: currentPage,
      selectedSurahLatin: mushaf.selectedHotspot?.surahNameLatin,
      selectedAyahNumber: mushaf.selectedHotspot?.ayahNumber,
      surahs: repo.surahs,
      fallbackSurah: profile.lastSurahName,
    );

    // Waktu aktivitas terakhir yang tercatat secara dinamis.
    final String lastActivityLabel = _resolveLastActivityLabel(
      lastCompletedIso: gamif.lastCompletedDateIso,
      todayActivityIso: gamif.todayCompletedActivities > 0
          ? gamif.todayActivityDateIso
          : null,
      latestMemIso: parentState.memorizedRecords.isNotEmpty
          ? parentState.memorizedRecords.first.memorizedDateIso
          : null,
      latestQuizIso: parentState.quizHistory.isNotEmpty
          ? parentState.quizHistory.first.playedAtIso
          : null,
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(parentModeProvider.notifier).reloadParentData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. KARTU PROFIL DINAMIS & METRIK INTI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEAFBF8), Color(0xFFFFF8EC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const AnimatedMuslimAvatar(
                          size: 56,
                          interactive: false,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.nickname,
                                    softWrap: true,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontSize: 19,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => _showEditChildNameDialog(
                                    context,
                                    profile.nickname,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.edit_rounded,
                                          size: 12,
                                          color: AppColors.primaryDark,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Nama',
                                          style: TextStyle(
                                            fontFamily: 'Nunito',
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _StatusPill(
                                  icon: gamif.completedToday
                                      ? Icons.check_circle_rounded
                                      : Icons.schedule_rounded,
                                  label: gamif.completedToday
                                      ? 'Sudah belajar hari ini'
                                      : 'Belum mulai hari ini',
                                  backgroundColor: gamif.completedToday
                                      ? AppColors.primarySoft
                                      : Colors.white,
                                  foregroundColor: gamif.completedToday
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                ),
                                if (gamif.usedFreezeToday)
                                  _StatusPill(
                                    icon: Icons.ac_unit_rounded,
                                    label: 'Pelindung terpakai',
                                    backgroundColor: AppColors.streakFreezeIce
                                        .withValues(alpha: 0.14),
                                    foregroundColor: AppColors.streakFreezeIce,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ResponsiveMetricGrid(
                    tiles: [
                      _SummaryMetricTile(
                        label: 'Streak Belajar',
                        value: '${gamif.streakDays} Hari',
                        subtitle:
                            'Pelindung: ${gamif.streakFreezeCount}/${RewardCatalog.maxStreakFreezeStock}',
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.streakFlame,
                      ),
                      _SummaryMetricTile(
                        label: 'Ayat Dihafal',
                        value: '$totalMemorizedAyahs Ayat',
                        subtitle: touchedSurahs.isEmpty
                            ? 'Belum ada surah'
                            : '${touchedSurahs.length} Surah dipelajari',
                        icon: Icons.menu_book_rounded,
                        color: AppColors.primaryDark,
                      ),
                      _SummaryMetricTile(
                        label: 'Doa Harian',
                        value: '$memorizedDuaCount/$totalDuaCount',
                        subtitle: '${(duaRatio * 100).round()}% doa dikuasai',
                        icon: Icons.volunteer_activism_rounded,
                        color: AppColors.accentDark,
                      ),
                      _SummaryMetricTile(
                        label: 'Capaian & Bintang',
                        value: '${gamif.stars} ⭐',
                        subtitle:
                            '${gamif.earnedBadgeIds.length}/${RewardCatalog.badges.length} Lencana • ${gamif.totalSessionsCompleted} Sesi',
                        icon: Icons.workspace_premium_rounded,
                        color: AppColors.purplePlayful,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. RINGKASAN PROGRES HAFALAN & AKTIVITAS TERAKHIR
            _ParentSectionCard(
              icon: Icons.insights_rounded,
              iconColor: AppColors.primaryDark,
              title: 'Progres Hafalan & Aktivitas Terakhir',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProgressBarRow(
                    title: 'Hafalan Juz 30',
                    trailing: '$juz30MemorizedAyahs / $juz30TotalVerses Ayat',
                    ratio: juz30Ratio,
                    color: AppColors.primary,
                    footnote: otherJuzMemorizedAyahs > 0
                        ? '+$otherJuzMemorizedAyahs ayat dihafal di Juz lainnya (Mushaf 30 Juz)'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _ProgressBarRow(
                    title: 'Hafalan Doa Harian',
                    trailing: '$memorizedDuaCount / $totalDuaCount Doa',
                    ratio: duaRatio,
                    color: AppColors.accent,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: AppColors.cardBorder),
                  ),
                  _KeyValueInfoRow(
                    icon: Icons.history_rounded,
                    label: 'Aktivitas Terakhir',
                    value: lastActivityLabel,
                  ),
                  const SizedBox(height: 8),
                  _KeyValueInfoRow(
                    icon: Icons.import_contacts_rounded,
                    label: 'Posisi Mushaf',
                    value:
                        'Hal. $currentPage • Juz $currentJuz ($currentSurahDetail)',
                  ),
                  const SizedBox(height: 8),
                  _KeyValueInfoRow(
                    icon: Icons.checklist_rounded,
                    label: 'Ceklis Murajaah',
                    value: mushaf.murajaahChecks.isEmpty
                        ? 'Belum ada blok halaman diceklis'
                        : '${mushaf.murajaahChecks.length} blok halaman dituntaskan',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. TARGET HARIAN & KEGIATAN HARI INI
            _ParentSectionCard(
              icon: Icons.flag_rounded,
              iconColor: AppColors.primary,
              title: 'Target Harian ${profile.nickname}',
              trailingBadge:
                  '${gamif.todayCompletedActivities}/${gamif.dailyTargetActivities} Selesai',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: gamif.dailyTargetProgressRatio,
                      minHeight: 9,
                      backgroundColor: AppColors.primarySoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Bonus target harian otomatis +${GamificationNotifier.dailyTargetBonusStars} ⭐ dan +${GamificationNotifier.dailyTargetBonusCoins} Koin saat terpenuhi.',
                    softWrap: true,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _ActivityCheckChip(
                        label: 'Mushaf / Ngaji',
                        done: gamif.todayDidMushafOrNgaji,
                      ),
                      _ActivityCheckChip(
                        label: 'Doa Harian',
                        done: gamif.todayDidDua,
                      ),
                      _ActivityCheckChip(
                        label: 'Mini-Game',
                        done: gamif.todayDidGame,
                      ),
                      _ActivityCheckChip(
                        label: 'Tantangan Harian',
                        done: challenge.isCompletedToday,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Atur Target Aktivitas per Hari:',
                    softWrap: true,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [2, 3, 5].map((targetOpt) {
                      final selected = gamif.dailyTargetActivities == targetOpt;
                      return ChoiceChip(
                        label: Text('$targetOpt Aktivitas'),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        labelStyle: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        onSelected: (_) => ref
                            .read(gamificationProvider.notifier)
                            .setDailyTargetActivities(targetOpt),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4. RIWAYAT AYAT YANG SUDAH DIHAFAL
            _ParentSectionCard(
              icon: Icons.auto_stories_rounded,
              iconColor: AppColors.primaryDark,
              title: 'Riwayat Hafalan Ayat Terbaru',
              trailingBadge: parentState.memorizedRecords.isEmpty
                  ? null
                  : '${parentState.memorizedRecords.length} Tercatat',
              child: parentState.memorizedRecords.isEmpty
                  ? _EmptyInfoBox(
                      icon: Icons.menu_book_outlined,
                      message:
                          'Belum ada ayat yang ditandai hafal oleh ${profile.nickname}. Ayat yang ditandai "Sudah Hafal" di Mushaf atau lulus di Mode Ngaji akan muncul di sini.',
                    )
                  : Column(
                      children: parentState.memorizedRecords.take(6).map((rec) {
                        final resolvedSurah =
                            repo.surahByNumber(rec.surahNumber)?.latin ??
                            (rec.surahNameLatin.isNotEmpty
                                ? rec.surahNameLatin
                                : 'Surah ${rec.surahNumber}');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primarySoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    size: 17,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'QS. $resolvedSurah : Ayat ${rec.ayahNumber}',
                                        softWrap: true,
                                        style: const TextStyle(
                                          fontFamily: 'Fredoka',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Surah ke-${rec.surahNumber}',
                                        softWrap: true,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  flex: 0,
                                  child: Text(
                                    _formatHumanDate(rec.memorizedDateIso),
                                    textAlign: TextAlign.right,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 14),

            // 5. PERFORMA & RIWAYAT KUIS MINI-GAMES
            _ParentSectionCard(
              icon: Icons.emoji_events_rounded,
              iconColor: AppColors.accentDark,
              title: 'Evaluasi & Kuis Murajaah',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ResponsiveScoreGrid(
                    items: [
                      _BestScoreItem(
                        label: 'Sambung Ayat',
                        value: '${gamif.bestSambungAyatScore}%',
                      ),
                      _BestScoreItem(
                        label: 'Tebak Surah',
                        value: '${gamif.bestTebakSurahScore}%',
                      ),
                      _BestScoreItem(
                        label: 'Puzzle Ayat',
                        value: '${gamif.bestPuzzleAyatScore}%',
                      ),
                      _BestScoreItem(
                        label: 'Tantangan Harian',
                        value:
                            '${challenge.totalDailyChallengesCompleted}x Tuntas',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (parentState.quizHistory.isEmpty)
                    _EmptyInfoBox(
                      icon: Icons.extension_outlined,
                      message:
                          'Belum ada riwayat sesi kuis yang dimainkan ${profile.nickname}.',
                    )
                  else
                    ...parentState.quizHistory.take(5).map((q) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${q.gameTitle}${q.isDailyChallenge ? " • Harian" : ""}',
                                      softWrap: true,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Benar ${q.correctCount}/${q.totalQuestions} • ${_formatHumanDate(q.playedAtIso)}',
                                      softWrap: true,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: q.scorePercent >= 80
                                      ? AppColors.primarySoft
                                      : AppColors.secondarySoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${q.scorePercent}% (+${q.earnedStars}⭐)',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: q.scorePercent >= 80
                                        ? AppColors.primaryDark
                                        : AppColors.accentDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 6. JADWAL PENGINGAT MURAJAAH & PENGATURAN KEAMANAN
            _ParentSectionCard(
              icon: Icons.notifications_active_rounded,
              iconColor: AppColors.coralReminder,
              title: 'Pengingat Murajaah & Keamanan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...reminders.schedules.map((sch) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay(
                                    hour: sch.hour,
                                    minute: sch.minute,
                                  ),
                                );
                                if (picked != null) {
                                  await ref
                                      .read(reminderProvider.notifier)
                                      .updateScheduleTime(
                                        sch.id,
                                        picked.hour,
                                        picked.minute,
                                      );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      sch.formattedTime,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.access_time_rounded,
                                      size: 14,
                                      color: AppColors.primaryDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                sch.label,
                                softWrap: true,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Switch(
                              value: sch.isEnabled,
                              activeColor: AppColors.primary,
                              onChanged: (val) => ref
                                  .read(reminderProvider.notifier)
                                  .toggleSchedule(sch.id, val),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => context.push('/reminder'),
                        icon: const Icon(Icons.alarm_add_rounded, size: 18),
                        label: const Text('Kelola Jadwal Pengingat'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showConfigurePinDialog(
                          context,
                          parentState.hasCustomPin,
                        ),
                        icon: const Icon(Icons.lock_rounded, size: 18),
                        label: Text(
                          parentState.hasCustomPin
                              ? 'Ubah / Hapus PIN'
                              : 'Pasang PIN 4 Digit',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _resolveCurrentMushafPositionLabel({
    required int currentPage,
    required String? selectedSurahLatin,
    required int? selectedAyahNumber,
    required List<SurahInfo> surahs,
    required String fallbackSurah,
  }) {
    if (selectedSurahLatin != null && selectedSurahLatin.trim().isNotEmpty) {
      if (selectedAyahNumber != null && selectedAyahNumber > 0) {
        return 'QS. $selectedSurahLatin: $selectedAyahNumber';
      }
      return 'QS. $selectedSurahLatin';
    }
    if (surahs.isNotEmpty) {
      final matches = surahs
          .where((s) => currentPage >= s.startPage && currentPage <= s.endPage)
          .toList();
      if (matches.isNotEmpty) {
        if (matches.length == 1) {
          return 'QS. ${matches.first.latin}';
        }
        return 'QS. ${matches.first.latin} – ${matches.last.latin}';
      }
    }
    return 'QS. $fallbackSurah';
  }

  static String _resolveLastActivityLabel({
    required String? lastCompletedIso,
    required String? todayActivityIso,
    required String? latestMemIso,
    required String? latestQuizIso,
  }) {
    final candidates = <String>[
      if (todayActivityIso != null && todayActivityIso.isNotEmpty)
        todayActivityIso,
      if (lastCompletedIso != null && lastCompletedIso.isNotEmpty)
        lastCompletedIso,
      if (latestMemIso != null &&
          latestMemIso.isNotEmpty &&
          latestMemIso != '2026-01-01')
        latestMemIso,
      if (latestQuizIso != null && latestQuizIso.length >= 10)
        latestQuizIso.substring(0, 10),
    ];

    if (candidates.isEmpty) {
      return 'Belum ada aktivitas tercatat';
    }
    candidates.sort((a, b) => b.compareTo(a));
    return _formatHumanDate(candidates.first);
  }

  static String _formatHumanDate(String rawIso) {
    if (rawIso.isEmpty) return '-';
    final clean = rawIso.length >= 10 ? rawIso.substring(0, 10) : rawIso;
    final parsed = StreakDateHelper.tryParseIsoDate(clean);
    if (parsed == null) return clean;

    final now = DateTime.now();
    final diff = StreakDateHelper.calendarDayDiff(parsed, now);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final formatted =
        '${parsed.day} ${months[(parsed.month - 1).clamp(0, 11)]} ${parsed.year}';
    if (diff == 0) return 'Hari ini ($formatted)';
    if (diff == 1) return 'Kemarin ($formatted)';
    return formatted;
  }

  Future<void> _showEditChildNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Nama Panggilan Anak'),
          content: TextField(
            controller: ctrl,
            maxLength: 24,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Masukkan nama panggilan anak',
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final trimmed = ctrl.text.trim();
                if (trimmed.isNotEmpty) {
                  ref
                      .read(homeProfileProvider.notifier)
                      .updateProfile(nickname: trimmed);
                }
                Navigator.of(dialogCtx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _showConfigurePinDialog(
    BuildContext context,
    bool alreadyHasPin,
  ) async {
    final pinCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('PIN 4 Digit Orang Tua'),
          content: TextField(
            controller: pinCtrl,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'Masukkan 4 angka (contoh: 1234)',
              filled: true,
              fillColor: AppColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          actions: [
            if (alreadyHasPin)
              TextButton(
                onPressed: () async {
                  await ref.read(parentModeProvider.notifier).removeCustomPin();
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                },
                child: const Text('Hapus PIN'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final ok = await ref
                    .read(parentModeProvider.notifier)
                    .setCustomPin(pinCtrl.text);
                if (ok && dialogCtx.mounted) {
                  Navigator.of(dialogCtx).pop();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan PIN'),
            ),
          ],
        );
      },
    );
    pinCtrl.dispose();
  }
}

class _ParentSectionCard extends StatelessWidget {
  const _ParentSectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
    this.trailingBadge,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingBadge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.cardBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  softWrap: true,
                  style: textTheme.titleLarge?.copyWith(fontSize: 16.5),
                ),
              ),
              if (trailingBadge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailingBadge!,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ResponsiveMetricGrid extends StatelessWidget {
  const _ResponsiveMetricGrid({required this.tiles});

  final List<_SummaryMetricTile> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0) return const SizedBox.shrink();
        final int cols = constraints.maxWidth >= 560
            ? 4
            : (constraints.maxWidth < 270 ? 1 : 2);
        const double gap = 10.0;

        final rows = <Widget>[];
        for (int i = 0; i < tiles.length; i += cols) {
          if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
          final children = <Widget>[];
          for (int c = 0; c < cols; c++) {
            if (c > 0) children.add(const SizedBox(width: gap));
            final idx = i + c;
            if (idx < tiles.length) {
              children.add(Expanded(child: tiles[idx]));
            } else {
              children.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  softWrap: true,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foregroundColor.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foregroundColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBarRow extends StatelessWidget {
  const _ProgressBarRow({
    required this.title,
    required this.trailing,
    required this.ratio,
    required this.color,
    this.footnote,
  });

  final String title;
  final String trailing;
  final double ratio;
  final Color color;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final percent = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                softWrap: true,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: Text(
                '$trailing ($percent%)',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        if (footnote != null) ...[
          const SizedBox(height: 4),
          Text(
            footnote!,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ],
    );
  }
}

class _KeyValueInfoRow extends StatelessWidget {
  const _KeyValueInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(text: '$label: '),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivityCheckChip extends StatelessWidget {
  const _ActivityCheckChip({
    required this.label,
    required this.done,
  });

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: done ? AppColors.primarySoft : AppColors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: done
              ? AppColors.primary.withValues(alpha: 0.45)
              : AppColors.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 14,
            color: done ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: done ? AppColors.primaryDark : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BestScoreItem {
  const _BestScoreItem({required this.label, required this.value});

  final String label;
  final String value;
}

class _ResponsiveScoreGrid extends StatelessWidget {
  const _ResponsiveScoreGrid({required this.items});

  final List<_BestScoreItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0) return const SizedBox.shrink();
        final int cols = constraints.maxWidth >= 520
            ? 4
            : (constraints.maxWidth < 260 ? 1 : 2);
        const double gap = 8.0;

        final rows = <Widget>[];
        for (int i = 0; i < items.length; i += cols) {
          if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
          final children = <Widget>[];
          for (int c = 0; c < cols; c++) {
            if (c > 0) children.add(const SizedBox(width: gap));
            final idx = i + c;
            if (idx < items.length) {
              final item = items[idx];
              children.add(
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          softWrap: true,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          softWrap: true,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            } else {
              children.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _EmptyInfoBox extends StatelessWidget {
  const _EmptyInfoBox({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              softWrap: true,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
