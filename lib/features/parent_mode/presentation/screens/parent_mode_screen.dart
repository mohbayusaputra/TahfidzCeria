import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../daily_duas/data/daily_duas_catalog.dart';
import '../../../daily_duas/providers/daily_duas_provider.dart';
import '../../../games/providers/daily_challenge_provider.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../../home/providers/home_profile_provider.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../../reminder/providers/reminder_provider.dart';
import '../../providers/parent_settings_provider.dart';

/// Layar Aktif Mode Orang Tua (Fase 6A):
/// 1. Dilindungi Gerbang Keamanan (Soal Matematika Singkat / PIN 4 Digit)
/// 2. Ringkasan Progres Hafalan Juz 30 & 100 Doa + Pengatur Target Harian Anak
/// 3. Riwayat Kuis & Rekor Mini-Games
/// 4. Kontrol Cepat Pengingat Murajaah & Pengaturan PIN Orang Tua.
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
      notifier.reloadParentData();
    });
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
      notifier.reloadParentData();
    } else {
      setState(() {
        _gateError = usePin
            ? 'PIN belum tepat. Silakan coba lagi atau gunakan soal matematika.'
            : 'Jawaban belum tepat. Yuk hitung sekali lagi, Ayah/Bunda!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentState = ref.watch(parentModeProvider);
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 12,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Kembali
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
                      'Mode Orang Tua',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                    ),
                    Text(
                      _isUnlocked
                          ? 'Pantau capaian hafalan, kuis & jadwal murajaah ananda'
                          : 'Verifikasi singkat khusus Ayah & Bunda',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (_isUnlocked)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        size: 16,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Terbuka',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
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
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(
              CurvedSafePadding.cardRadiusLarge,
            ),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.45),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.10),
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
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    usePin ? Icons.pin_rounded : Icons.calculate_rounded,
                    size: 38,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Gerbang Khusus Ayah & Bunda',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                usePin
                    ? 'Masukkan PIN 4 digit Mode Orang Tua Anda untuk melanjutkan.'
                    : 'Jawab soal hitung singkat berikut agar halaman ini tidak sengaja terbuka oleh ananda:',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),

              if (!usePin)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7E6),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.secondary, width: 1.6),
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
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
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
              if (!usePin) const SizedBox(height: 14),

              TextField(
                key: const ValueKey('parent_gate_input'),
                controller: _gateInputCtrl,
                keyboardType: TextInputType.number,
                obscureText: usePin,
                maxLength: usePin ? 4 : 4,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                onSubmitted: (_) => _submitGateVerification(parentState),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: usePin ? '••••' : 'Ketik jawaban angka...',
                  errorText: _gateError,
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
                ),
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('Buka Mode Orang Tua'),
              ),

              if (parentState.hasCustomPin) ...[
                const SizedBox(height: 8),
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
    final mushaf = ref.watch(mushafSessionProvider);
    final duas = ref.watch(dailyDuasProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final reminders = ref.watch(reminderProvider);
    final textTheme = Theme.of(context).textTheme;

    final memorizedAyahCount = parentState.memorizedRecords.length >
            mushaf.memorizedAyahKeys.length
        ? parentState.memorizedRecords.length
        : mushaf.memorizedAyahKeys.length;
    final memorizedDuaCount = duas.memorizedDuaIds.length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. RINGKASAN PROGRES HAFALAN ANANDA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE6FAF7), Color(0xFFFFF6E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.40),
                width: 1.6,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Laporan Hafalan ${profile.nickname}',
                  style: textTheme.titleLarge?.copyWith(fontSize: 18.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'Posisi Mushaf terakhir: Hal. ${mushaf.currentPage} (${mushaf.selectedHotspot?.surahNameLatin ?? "Juz 30"})',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth <= 0) {
                      return const SizedBox.shrink();
                    }
                    final cols = constraints.maxWidth >= 560 ? 4 : 2;
                    const gap = 10.0;
                    final w =
                        (constraints.maxWidth - (gap * (cols - 1))) / cols;
                    final metrics = [
                      _SummaryMetricTile(
                        label: 'Ayat Dihafal',
                        value: '$memorizedAyahCount Ayat',
                        icon: Icons.menu_book_rounded,
                        color: AppColors.primaryDark,
                      ),
                      _SummaryMetricTile(
                        label: 'Doa Dihafal',
                        value: '$memorizedDuaCount/${DailyDuasCatalog.items.length}',
                        icon: Icons.volunteer_activism_rounded,
                        color: AppColors.accentDark,
                      ),
                      _SummaryMetricTile(
                        label: 'Daily Streak',
                        value: '${gamif.streakDays} Hari',
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.streakFlame,
                      ),
                      _SummaryMetricTile(
                        label: 'Total Bintang',
                        value: '${gamif.stars} ⭐',
                        icon: Icons.star_rounded,
                        color: AppColors.starGold,
                      ),
                    ];
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: metrics
                          .map((m) => SizedBox(width: w, child: m))
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. PENGATUR TARGET HARIAN ANAK
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.flag_rounded,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Target Aktivitas Harian Anak',
                        style: textTheme.titleLarge?.copyWith(fontSize: 17),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Capaian hari ini: ${gamif.todayCompletedActivities}/${gamif.dailyTargetActivities} aktivitas (Bonus otomatis +15 ⭐ saat tercapai).',
                  style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [2, 3, 5].map((targetOpt) {
                    final selected = gamif.dailyTargetActivities == targetOpt;
                    return ChoiceChip(
                      label: Text('$targetOpt Aktivitas / Hari'),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontFamily: 'Fredoka',
                        color: selected ? Colors.white : AppColors.textPrimary,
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
          const SizedBox(height: 16),

          // 3. RIWAYAT AYAT JUZ 30 YANG SUDAH DIHAFAL
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Riwayat Hafalan Ayat Terakhir',
                        style: textTheme.titleLarge?.copyWith(fontSize: 17),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (parentState.memorizedRecords.isEmpty)
                  Text(
                    'Belum ada ayat yang ditandai hafal. Ajak ananda menekan "Tandai Hafal" di Mushaf atau meraih skor Mumtaz di Mode Ngaji.',
                    style: textTheme.bodyMedium,
                  )
                else
                  ...parentState.memorizedRecords.take(6).map((rec) {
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
                            const Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${rec.surahNameLatin} • Ayat ${rec.ayahNumber}',
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              rec.memorizedDateIso,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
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
          const SizedBox(height: 16),

          // 4. RIWAYAT & REKOR KUIS MINI-GAMES
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Riwayat & Rekor Kuis Mini-Games',
                        style: textTheme.titleLarge?.copyWith(fontSize: 17),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniScoreChip(
                      label: 'Sambung Ayat',
                      score: '${gamif.bestSambungAyatScore}%',
                    ),
                    _MiniScoreChip(
                      label: 'Tebak Surah',
                      score: '${gamif.bestTebakSurahScore}%',
                    ),
                    _MiniScoreChip(
                      label: 'Puzzle Ayat',
                      score: '${gamif.bestPuzzleAyatScore}%',
                    ),
                    _MiniScoreChip(
                      label: 'Tantangan Harian',
                      score: '${challenge.totalDailyChallengesCompleted}x Tuntas',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (parentState.quizHistory.isEmpty)
                  Text(
                    'Belum ada riwayat sesi kuis yang tercatat.',
                    style: textTheme.bodyMedium,
                  )
                else
                  ...parentState.quizHistory.take(6).map((q) {
                    final dateShort = q.playedAtIso.length >= 10
                        ? q.playedAtIso.substring(0, 10)
                        : q.playedAtIso;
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${q.gameTitle}${q.isDailyChallenge ? " (Harian)" : ""}',
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Benar ${q.correctCount}/${q.totalQuestions} • $dateShort',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${q.scorePercent}% (+${q.earnedStars}⭐)',
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 12,
                                  color: AppColors.accentDark,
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
          const SizedBox(height: 16),

          // 5. PENGATURAN PENGINGAT MURAJAAH & PIN ORANG TUA
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_rounded,
                      color: AppColors.coralReminder,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Jadwal Pengingat Murajaah',
                        style: textTheme.titleLarge?.copyWith(fontSize: 17),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...reminders.schedules.map((sch) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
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
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Text(
                                sch.formattedTime,
                                style: const TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              sch.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyLarge?.copyWith(
                                fontSize: 13.5,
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
                      label: const Text('Kelola Jadwal & Tes Alarm'),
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
          const SizedBox(height: 18),
        ],
      ),
    );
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
            decoration: const InputDecoration(
              hintText: 'Masukkan 4 angka (contoh: 1234)',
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

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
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
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniScoreChip extends StatelessWidget {
  const _MiniScoreChip({required this.label, required this.score});

  final String label;
  final String score;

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
        '$label: $score',
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 12,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
