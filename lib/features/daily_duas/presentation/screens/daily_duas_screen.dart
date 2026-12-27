import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../data/daily_duas_catalog.dart';
import '../../domain/dua_item.dart';
import '../../providers/daily_duas_provider.dart';

/// Halaman 100 Doa Harian Anak Offline (Fase 6B — Visual 3D Category Explorer):
/// 1. Menampilkan pemilihan **Kartu Kategori 3D Bergambar** terlebih dahulu
///    (Aktivitas Tidur, Makan, Rumah, Ibadah Masjid, Belajar, Keluarga/Adab,
///    Perjalanan/Alam, dan Perlindungan/Dzikir) agar sangat mudah dipahami anak.
/// 2. Mengetuk salah satu kategori (atau mengetik di kotak pencarian) membuka
///    daftar judul doa di dalamnya lengkap dengan ceklis cepat `'Sudah Hafal'`.
class DailyDuasScreen extends ConsumerWidget {
  const DailyDuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyDuasProvider);
    final notifier = ref.read(dailyDuasProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    const totalCount = 100;
    final memorizedCount = state.memorizedDuaIds.length;
    final progressRatio = (memorizedCount / totalCount).clamp(0.0, 1.0);
    final progressPercent = (progressRatio * 100).round();

    final hasActiveSearch = state.searchQuery.trim().isNotEmpty;
    final showCategoryGrid = state.isBrowsingCategories && !hasActiveSearch;

    final filteredDuas = DailyDuasCatalog.items.where((dua) {
      final matchesCat =
          hasActiveSearch ||
          state.selectedCategory == DuaCategory.all ||
          dua.category == state.selectedCategory;
      if (!matchesCat) return false;

      final isMem = state.memorizedDuaIds.contains(dua.id);
      if (state.memorizationFilter == DuaMemorizationFilter.memorized &&
          !isMem) {
        return false;
      }
      if (state.memorizationFilter == DuaMemorizationFilter.unmemorized &&
          isMem) {
        return false;
      }

      final q = state.searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return '${dua.number}' == q ||
          dua.title.toLowerCase().contains(q) ||
          dua.latinText.toLowerCase().contains(q) ||
          dua.meaningId.toLowerCase().contains(q);
    }).toList();

    return CurvedSafeScaffold(
      verticalPadding: 12,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header Kontekstual (Kembali ke Kategori atau Kembali ke Beranda)
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: !showCategoryGrid && !hasActiveSearch
                    ? 'Kembali ke Pilihan Kategori Doa'
                    : 'Kembali ke Beranda',
                onTap: () {
                  notifier.stopAudio();
                  if (!showCategoryGrid && !hasActiveSearch) {
                    notifier.backToCategoryExplorer();
                    return;
                  }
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
                      showCategoryGrid
                          ? '100 Doa Harian Anak'
                          : (hasActiveSearch
                                ? 'Hasil Pencarian Doa'
                                : state.selectedCategory.label),
                      style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                      softWrap: true,
                    ),
                    Text(
                      showCategoryGrid
                          ? 'Pilih kategori bergambar untuk mulai menghafal!'
                          : 'Ketuk judul untuk detail • Centang bila sudah hafal',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Kartu Banner 3D Anak Berdoa + Progress Bar Hafalan X/100
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF6E8), Color(0xFFE9FBF8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.7),
                width: 1.6,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    showCategoryGrid
                        ? 'assets/images/illus_doa_anak.png'
                        : state.selectedCategory.category3dAsset,
                    width: 62,
                    height: 62,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 62,
                      height: 62,
                      color: AppColors.accentSoft,
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.accentDark,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Progres Hafalan Doamu',
                            softWrap: true,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 14.5,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$memorizedCount/${DailyDuasCatalog.items.length} ($progressPercent%)',
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 9,
                          backgroundColor: Colors.white,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Kolom Pencarian Cepat Lintas 100 Doa
          TextField(
            onChanged: notifier.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Cari dari 100 doa (misal: tidur, makan, hujan, ilmu)...',
              hintStyle: const TextStyle(fontSize: 13.5),
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              filled: true,
              fillColor: AppColors.surfaceCard,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 4. Konten Utama: GRID KATEGORI 3D atau DAFTAR JUDUL DOA
          Expanded(
            child: showCategoryGrid
                ? _buildVisualCategoryExplorer(context, state, notifier)
                : _buildDuaTitlesList(
                    context,
                    state,
                    notifier,
                    filteredDuas,
                    hasActiveSearch,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualCategoryExplorer(
    BuildContext context,
    DailyDuasState state,
    DailyDuasNotifier notifier,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final categories = DuaCategory.visualGridCategories;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Pilih Kategori Doa',
                softWrap: true,
                style: textTheme.titleLarge?.copyWith(fontSize: 17.5),
              ),
              TextButton.icon(
                onPressed: () => notifier.openCategory(DuaCategory.all),
                icon: const Icon(Icons.list_alt_rounded, size: 18),
                label: const Text('Lihat Semua (100)'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 0) return const SizedBox.shrink();
              final cols = constraints.maxWidth >= 620 ? 3 : 2;
              const spacing = 12.0;
              final itemW =
                  (constraints.maxWidth - (spacing * (cols - 1))) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: categories.map((cat) {
                  final catItems = DailyDuasCatalog.items
                      .where((d) => d.category == cat)
                      .toList();
                  final catMemCount = catItems
                      .where((d) => state.memorizedDuaIds.contains(d.id))
                      .length;

                  return SizedBox(
                    width: itemW > 0 ? itemW : constraints.maxWidth,
                    child: _VisualCategoryCard3D(
                      category: cat,
                      totalCount: catItems.length,
                      memorizedCount: catMemCount,
                      onTap: () => notifier.openCategory(cat),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildDuaTitlesList(
    BuildContext context,
    DailyDuasState state,
    DailyDuasNotifier notifier,
    List<DuaItem> filteredDuas,
    bool hasActiveSearch,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Baris Navigasi Kembali ke Semua Kategori + Filter Status Hafal (Tinggi Adaptif)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (!hasActiveSearch)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(
                      Icons.apps_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    backgroundColor: AppColors.primarySoft,
                    label: const Text(
                      'Semua Kategori',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    onPressed: notifier.backToCategoryExplorer,
                  ),
                ),
              ...DuaMemorizationFilter.values.map((flt) {
                final selected = state.memorizationFilter == flt;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(flt.label),
                    selected: selected,
                    selectedColor: AppColors.accent,
                    labelStyle: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) => notifier.setMemorizationFilter(flt),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 10),

        Expanded(
          child: filteredDuas.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada doa yang cocok dengan filter pencarianmu.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge,
                  ),
                )
              : ListView.separated(
                  itemCount: filteredDuas.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final dua = filteredDuas[index];
                    final isMemorized = state.memorizedDuaIds.contains(dua.id);
                    final isPlayingThis = state.isPlayingDua(dua.id);
                    final hasLocalMp3 = state.hasLocalMp3For(dua.id);

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isMemorized
                            ? const Color(0xFFF3FCF9)
                            : AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isMemorized
                              ? AppColors.primary.withValues(alpha: 0.60)
                              : dua.category.color.withValues(alpha: 0.28),
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: BouncyTapWrapper(
                              semanticLabel: 'Buka ${dua.title}',
                              onTap: () {
                                unawaited(notifier.stopAudio());
                                context.push('/daily-duas/${dua.id}');
                              },
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(
                                      dua.category.category3dAsset,
                                      width: 46,
                                      height: 46,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 46,
                                        height: 46,
                                        color: dua.category.color.withValues(
                                          alpha: 0.14,
                                        ),
                                        child: Icon(
                                          dua.category.icon,
                                          color: dua.category.color,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${dua.number}. ${dua.title}',
                                          softWrap: true,
                                          style: textTheme.titleLarge?.copyWith(
                                            fontSize: 15.5,
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${dua.category.label} • ${hasLocalMp3 ? 'MP3' : 'TTS Arab'} • ${dua.sourceNote}',
                                          softWrap: true,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          BouncyTapWrapper(
                            semanticLabel: isPlayingThis
                                ? 'Hentikan audio ${dua.title}'
                                : 'Putar audio ${dua.title}',
                            onTap: () => notifier.togglePlayDuaById(dua.id),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isPlayingThis
                                    ? AppColors.accent
                                    : (hasLocalMp3
                                          ? AppColors.primarySoft
                                          : AppColors.purpleSoft),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isPlayingThis
                                      ? AppColors.accent
                                      : AppColors.cardBorder,
                                  width: 1.4,
                                ),
                              ),
                              child: Icon(
                                isPlayingThis
                                    ? Icons.stop_rounded
                                    : Icons.volume_up_rounded,
                                color: isPlayingThis
                                    ? Colors.white
                                    : (hasLocalMp3
                                          ? AppColors.primaryDark
                                          : AppColors.purplePlayful),
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          BouncyTapWrapper(
                            semanticLabel: isMemorized
                                ? 'Batalkan hafal ${dua.title}'
                                : 'Ceklis hafal ${dua.title}',
                            onTap: () async {
                              final added = await notifier.toggleMemorizedDua(
                                dua.id,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppColors.textPrimary,
                                    duration: const Duration(
                                      milliseconds: 1400,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    content: Text(
                                      added
                                          ? 'Alhamdulillah! "${dua.title}" ditandai Sudah Hafal!'
                                          : 'Tanda hafal "${dua.title}" dibatalkan.',
                                    ),
                                  ),
                                );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isMemorized
                                    ? AppColors.primary
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isMemorized
                                      ? AppColors.primary
                                      : AppColors.cardBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                isMemorized
                                    ? Icons.check_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: isMemorized
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _VisualCategoryCard3D extends StatelessWidget {
  const _VisualCategoryCard3D({
    required this.category,
    required this.totalCount,
    required this.memorizedCount,
    required this.onTap,
  });

  final DuaCategory category;
  final int totalCount;
  final int memorizedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ratio = totalCount <= 0
        ? 0.0
        : (memorizedCount / totalCount).clamp(0.0, 1.0);

    return BouncyTapWrapper(
      semanticLabel: 'Kategori ${category.label} ($totalCount Doa)',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: category.color.withValues(alpha: 0.32),
            width: 1.7,
          ),
          boxShadow: [
            BoxShadow(
              color: category.color.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    category.category3dAsset,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 64,
                      height: 64,
                      color: category.color.withValues(alpha: 0.14),
                      child: Icon(
                        category.icon,
                        color: category.color,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: category.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$totalCount Doa',
                      softWrap: true,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: category.color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              category.label,
              softWrap: true,
              style: textTheme.titleLarge?.copyWith(
                fontSize: 15.5,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              category.shortSubtitle,
              softWrap: true,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppColors.background,
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Hafal $memorizedCount/$totalCount',
              softWrap: true,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11,
                color: memorizedCount > 0
                    ? AppColors.primaryDark
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
