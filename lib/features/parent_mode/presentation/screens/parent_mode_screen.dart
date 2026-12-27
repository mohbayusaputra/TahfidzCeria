import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../avatar/domain/avatar_catalog.dart';
import '../../../avatar/presentation/widgets/profile_border_avatar.dart';
import '../../../avatar/providers/avatar_provider.dart';
import '../../../daily_duas/data/daily_duas_catalog.dart';
import '../../../daily_duas/providers/daily_duas_provider.dart';
import '../../../games/providers/daily_challenge_provider.dart';
import '../../../gamification/domain/reward_catalog.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../../home/providers/home_profile_provider.dart';
import '../../../lafal_trainer/data/lafal_practice_catalog.dart';
import '../../../lafal_trainer/providers/lafal_trainer_provider.dart';
import '../../../mushaf/data/models/quran_page_model.dart';
import '../../../mushaf/data/repositories/mushaf_repository.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../../reminder/providers/reminder_provider.dart';
import '../../providers/parent_settings_provider.dart';

/// Mode Orang Tua & Laporan Perkembangan Anak (Redesign Bersih & Responsif):
/// Menampilkan gerbang keamanan orang tua (Matematika / PIN 4 digit),
/// profil nama panggilan & bingkai aktif anak, ringkasan progres hafalan,
/// pengaturan target harian, riwayat kuis/ayat, serta jadwal pengingat.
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
                      _isUnlocked
                          ? 'Laporan Hafalan ${profile.nickname}'
                          : 'Mode Orang Tua',
                      softWrap: true,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 19.5),
                    ),
                    Text(
                      _isUnlocked
                          ? 'Pantau progres mengaji & atur jadwal harian'
                          : 'Area pendamping belajar Ayah & Bunda',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (_isUnlocked) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _lockDashboard,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline_rounded, size: 16),
                  label: const Text('Kunci'),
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
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(
              CurvedSafePadding.cardRadiusLarge,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
              width: 1.6,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    usePin ? Icons.pin_rounded : Icons.verified_user_rounded,
                    size: 30,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Gerbang Khusus Ayah & Bunda',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(fontSize: 18.5),
              ),
              const SizedBox(height: 6),
              Text(
                usePin
                    ? 'Masukkan PIN 4 digit untuk membuka laporan perkembangan anak.'
                    : 'Jawab soal singkat berikut untuk membuka laporan & pengaturan:',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(height: 1.35),
              ),
              const SizedBox(height: 16),
              if (!usePin) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.secondary),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          parentState.mathChallenge.prompt,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Soal Baru',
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
                  hintText: usePin ? '••••' : 'Ketik jawaban...',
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
                label: const Text('Buka Mode Orang Tua'),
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
    final avatarCfg = ref.watch(avatarProvider.select((s) => s.config));
    final mushaf = ref.watch(mushafSessionProvider);
    final repo = ref.watch(mushafRepositoryProvider);
    final duas = ref.watch(dailyDuasProvider);
    final lafal = ref.watch(lafalTrainerProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final reminders = ref.watch(reminderProvider);
    final textTheme = Theme.of(context).textTheme;

    final allMemorizedKeys = <String>{
      ...mushaf.memorizedAyahKeys,
      ...gamif.rewardedAyahKeys,
      ...parentState.memorizedRecords.map((r) => r.ayahKey),
    };
    final totalMemorizedAyahs = allMemorizedKeys.length;

    final touchedSurahs = <int>{};
    int juz30MemorizedAyahs = 0;
    for (final key in allMemorizedKeys) {
      final sNum = int.tryParse(key.split(':').first);
      if (sNum != null) {
        touchedSurahs.add(sNum);
        if (sNum >= 78 && sNum <= 114) juz30MemorizedAyahs++;
      }
    }

    final juz30Surahs = repo.surahs.where((s) => s.number >= 78).toList();
    final juz30Total = juz30Surahs.isNotEmpty
        ? juz30Surahs.fold<int>(0, (sum, s) => sum + s.verses)
        : 564;
    final juz30Ratio =
        (juz30MemorizedAyahs / juz30Total).clamp(0.0, 1.0);

    final duaDone = duas.memorizedDuaIds.length;
    final duaTotal = DailyDuasCatalog.items.length;
    final duaRatio = (duaDone / duaTotal).clamp(0.0, 1.0);

    final lafalIds = <String>{
      ...lafal.completedCardIds,
      ...gamif.completedLafalIds,
    };
    final lafalDone = lafalIds.length;
    final lafalTotal = LafalPracticeCatalog.cards.length;
    final lafalRatio = (lafalDone / lafalTotal).clamp(0.0, 1.0);

    final badgeDone = gamif.earnedBadgeIds.length;
    final badgeTotal = RewardCatalog.badges.length;
    final badgeRatio = (badgeDone / badgeTotal).clamp(0.0, 1.0);

    final currentPage =
        mushaf.isInitialized ? mushaf.currentPage : profile.lastMushafPage;
    final currentJuz = MushafRepository.juzForPage(currentPage);
    final currentSurahLabel = _resolveMushafPosition(
      currentPage: currentPage,
      selectedSurahLatin: mushaf.selectedHotspot?.surahNameLatin,
      selectedAyahNumber: mushaf.selectedHotspot?.ayahNumber,
      surahs: repo.surahs,
      fallbackSurah: profile.lastSurahName,
    );

    final lastActivity = _resolveLastActivity(
      lastCompletedIso: gamif.lastCompletedDateIso,
      todayActivityIso:
          gamif.todayCompletedActivities > 0 ? gamif.todayActivityDateIso : null,
      latestMemIso: parentState.memorizedRecords.isNotEmpty
          ? parentState.memorizedRecords.first.memorizedDateIso
          : null,
      latestQuizIso: parentState.quizHistory.isNotEmpty
          ? parentState.quizHistory.first.playedAtIso
          : null,
    );

    final activeBorderLabel = AvatarCatalog.activeBorderLabelFor(avatarCfg);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(parentModeProvider.notifier).reloadParentData(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. KARTU RINGKASAN PROFIL ANAK DINAMIS
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.38),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const AvatarWithProfileBorder(
                        size: 62,
                        interactive: false,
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
                                  onTap: () => _showEditNameDialog(
                                    context,
                                    profile.nickname,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Ubah',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              gamif.completedToday
                                  ? '✓ Sudah belajar hari ini • Terakhir: $lastActivity'
                                  : 'Belum mulai hari ini • Terakhir: $lastActivity',
                              softWrap: true,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: gamif.completedToday
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                                fontWeight: gamif.completedToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            if (activeBorderLabel != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Bingkai: $activeBorderLabel',
                                softWrap: true,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.purplePlayful,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TwoColInfoGrid(
                    items: [
                      _MetricBox(
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.streakFlame,
                        title: 'Streak Konsisten',
                        value: '${gamif.streakDays} Hari',
                        detail:
                            'Rekor ${gamif.maxStreakReached} hr • Pelindung ${gamif.streakFreezeCount}/3',
                      ),
                      _MetricBox(
                        icon: Icons.menu_book_rounded,
                        color: AppColors.primaryDark,
                        title: 'Ayat Dihafal',
                        value: '$totalMemorizedAyahs Ayat',
                        detail: touchedSurahs.isEmpty
                            ? 'Posisi Hal. $currentPage (Juz $currentJuz)'
                            : '${touchedSurahs.length} Surah • Hal. $currentPage',
                      ),
                      _MetricBox(
                        icon: Icons.volunteer_activism_rounded,
                        color: const Color(0xFF0D9488),
                        title: 'Doa & Lafal',
                        value: '$duaDone/100 Doa',
                        detail: 'Studio Lafal: $lafalDone/$lafalTotal Lulus',
                      ),
                      _MetricBox(
                        icon: Icons.workspace_premium_rounded,
                        color: AppColors.purplePlayful,
                        title: 'Pencapaian',
                        value: '$badgeDone/$badgeTotal',
                        detail:
                            'Saldo ${gamif.stars} ⭐ • ${gamif.coins} Koin',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. RINGKASAN PROGRES KURIKULUM ANAK
            _CleanCard(
              icon: Icons.bar_chart_rounded,
              color: AppColors.primaryDark,
              title: 'Progres Belajar ${profile.nickname}',
              trailing: 'Hal. $currentPage • Juz $currentJuz',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CleanProgressRow(
                    label: 'Hafalan Juz 30',
                    valueText: '$juz30MemorizedAyahs/$juz30Total Ayat',
                    ratio: juz30Ratio,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  _CleanProgressRow(
                    label: '100 Doa Harian Anak',
                    valueText: '$duaDone/$duaTotal Doa',
                    ratio: duaRatio,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 10),
                  _CleanProgressRow(
                    label: 'Studio Lafal & Makhraj',
                    valueText: '$lafalDone/$lafalTotal Materi',
                    ratio: lafalRatio,
                    color: AppColors.purplePlayful,
                  ),
                  const SizedBox(height: 10),
                  _CleanProgressRow(
                    label: '50 Pencapaian & Bingkai',
                    valueText: '$badgeDone/$badgeTotal Terbuka',
                    ratio: badgeRatio,
                    color: const Color(0xFFD97706),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Bacaan Mushaf Aktif: $currentSurahLabel (Hal. $currentPage, Juz $currentJuz)',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. TARGET AKTIVITAS HARIAN ANAK
            _CleanCard(
              icon: Icons.flag_rounded,
              color: AppColors.primary,
              title: 'Target Aktivitas Harian Anak',
              trailing:
                  '${gamif.todayCompletedActivities}/${gamif.dailyTargetActivities} Hari Ini',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: gamif.dailyTargetProgressRatio,
                      minHeight: 8,
                      backgroundColor: AppColors.primarySoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _MiniDonePill(
                        label: 'Mushaf / Ngaji',
                        done: gamif.todayDidMushafOrNgaji,
                      ),
                      _MiniDonePill(
                        label: 'Doa Harian',
                        done: gamif.todayDidDua,
                      ),
                      _MiniDonePill(
                        label: 'Mini-Game',
                        done: gamif.todayDidGame,
                      ),
                      _MiniDonePill(
                        label: 'Tantangan Harian',
                        done: challenge.isCompletedToday,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [2, 3, 5].map((opt) {
                      final selected = gamif.dailyTargetActivities == opt;
                      return ChoiceChip(
                        label: Text('$opt Aktivitas / Hari'),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        labelStyle: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12.5,
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        onSelected: (_) => ref
                            .read(gamificationProvider.notifier)
                            .setDailyTargetActivities(opt),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 4. RIWAYAT & REKOR KUIS MINI-GAMES + HAFALAN TERBARU
            _CleanCard(
              icon: Icons.emoji_events_rounded,
              color: AppColors.accentDark,
              title: 'Riwayat & Rekor Kuis Mini-Games',
              trailing: '${gamif.miniGamesPlayedCount} Sesi',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ScorePill(
                        label: 'Sambung Ayat',
                        value: '${gamif.bestSambungAyatScore}%',
                      ),
                      _ScorePill(
                        label: 'Tebak Surah',
                        value: '${gamif.bestTebakSurahScore}%',
                      ),
                      _ScorePill(
                        label: 'Puzzle Ayat',
                        value: '${gamif.bestPuzzleAyatScore}%',
                      ),
                      _ScorePill(
                        label: 'Tantangan Harian',
                        value: '${challenge.totalDailyChallengesCompleted}x',
                      ),
                    ],
                  ),
                  if (parentState.quizHistory.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final q in parentState.quizHistory.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${q.gameTitle} • Benar ${q.correctCount}/${q.totalQuestions} (${_humanDate(q.playedAtIso)})',
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${q.scorePercent}%',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: q.scorePercent >= 80
                                      ? AppColors.primaryDark
                                      : AppColors.accentDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ] else ...[
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada sesi kuis yang diselesaikan oleh ${profile.nickname}.',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                  if (parentState.memorizedRecords.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1, color: AppColors.cardBorder),
                    ),
                    Text(
                      'Setoran Ayat Hafal Terbaru:',
                      style: textTheme.titleMedium?.copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(height: 6),
                    for (final rec in parentState.memorizedRecords.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              size: 15,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'QS. ${repo.surahByNumber(rec.surahNumber)?.latin ?? rec.surahNameLatin} : ${rec.ayahNumber}',
                                softWrap: true,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              _humanDate(rec.memorizedDateIso),
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 5. JADWAL PENGINGAT MURAJAAH & PIN ORANG TUA
            _CleanCard(
              icon: Icons.notifications_active_rounded,
              color: AppColors.coralReminder,
              title: 'Jadwal Pengingat Murajaah',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final sch in reminders.schedules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            TextButton.icon(
                              onPressed: () async {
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
                              icon: const Icon(
                                Icons.access_time_rounded,
                                size: 16,
                              ),
                              label: Text(
                                sch.formattedTime,
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                sch.label,
                                softWrap: true,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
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
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => context.push('/reminder'),
                        icon: const Icon(Icons.alarm_rounded, size: 17),
                        label: const Text('Pengingat Lengkap'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showPinDialog(
                          context,
                          parentState.hasCustomPin,
                        ),
                        icon: const Icon(Icons.pin_rounded, size: 17),
                        label: Text(
                          parentState.hasCustomPin
                              ? 'Ubah / Hapus PIN'
                              : 'Atur PIN 4 Digit',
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

  static String _resolveMushafPosition({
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
        return matches.length == 1
            ? 'QS. ${matches.first.latin}'
            : 'QS. ${matches.first.latin} – ${matches.last.latin}';
      }
    }
    return 'QS. $fallbackSurah';
  }

  static String _resolveLastActivity({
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
    if (candidates.isEmpty) return 'Belum tercatat';
    candidates.sort((a, b) => b.compareTo(a));
    return _humanDate(candidates.first);
  }

  static String _humanDate(String rawIso) {
    if (rawIso.isEmpty) return '-';
    final clean = rawIso.length >= 10 ? rawIso.substring(0, 10) : rawIso;
    final parsed = StreakDateHelper.tryParseIsoDate(clean);
    if (parsed == null) return clean;
    final diff = StreakDateHelper.calendarDayDiff(parsed, DateTime.now());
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
    final label =
        '${parsed.day} ${months[(parsed.month - 1).clamp(0, 11)]} ${parsed.year}';
    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return label;
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Nama Panggilan Anak'),
        content: TextField(
          controller: ctrl,
          maxLength: 24,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Masukkan nama panggilan anak',
            filled: true,
            fillColor: AppColors.surfaceCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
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
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _showPinDialog(BuildContext context, bool hasPin) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('PIN 4 Digit Orang Tua'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'Contoh: 1234',
            filled: true,
            fillColor: AppColors.surfaceCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        actions: [
          if (hasPin)
            TextButton(
              onPressed: () async {
                await ref.read(parentModeProvider.notifier).removeCustomPin();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Hapus PIN'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await ref
                  .read(parentModeProvider.notifier)
                  .setCustomPin(ctrl.text);
              if (ok && ctx.mounted) Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Simpan PIN'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }
}

class _CleanCard extends StatelessWidget {
  const _CleanCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  softWrap: true,
                  style: textTheme.titleLarge?.copyWith(fontSize: 15.5),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailing!,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TwoColInfoGrid extends StatelessWidget {
  const _TwoColInfoGrid({required this.items});

  final List<_MetricBox> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < 290 ? 1 : 2;
        const gap = 8.0;
        final rows = <Widget>[];
        for (int i = 0; i < items.length; i += cols) {
          if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int c = 0; c < cols; c++) ...[
                    if (c > 0) const SizedBox(width: gap),
                    Expanded(
                      child: i + c < items.length
                          ? items[i + c]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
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
          const SizedBox(height: 6),
          Text(
            value,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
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

class _CleanProgressRow extends StatelessWidget {
  const _CleanProgressRow({
    required this.label,
    required this.valueText,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String valueText;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                softWrap: true,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '$valueText ($pct%)',
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _MiniDonePill extends StatelessWidget {
  const _MiniDonePill({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
            size: 13,
            color: done ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: done ? AppColors.primaryDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
