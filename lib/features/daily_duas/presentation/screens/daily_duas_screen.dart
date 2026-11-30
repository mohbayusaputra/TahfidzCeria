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

/// Halaman Daftar 100 Doa Harian Anak Offline (Fase 5B):
/// - Ilustrasi 3D Anak Muslim Berdoa + Progress Bar Hafalan (`X / 100 Doa`)
/// - Filter 8 Kategori + Filter Status Hafal (`Semua`, `Belum Hafal`, `Sudah Hafal ✓`)
/// - Pencarian cepat berdasarkan nomor, judul, latin, atau arti
/// - Tombol ceklis cepat `'Sudah Hafal'` di setiap kartu judul + ketuk kartu ke Detail!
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

    final filteredDuas = DailyDuasCatalog.items.where((dua) {
      final matchesCat =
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
          // 1. Header Kembali + Judul
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali ke Beranda',
                onTap: () {
                  notifier.stopAudio();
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
                      '100 Doa Harian Anak',
                      style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Terkelompok 8 Kategori • 100% Offline',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
            padding: const EdgeInsets.all(14),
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
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/illus_doa_anak.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 68,
                      height: 68,
                      color: AppColors.accentSoft,
                      child: const Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.accentDark,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Progres Hafalan Doamu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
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
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 10,
                          backgroundColor: Colors.white,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Centang doa yang sudah hafal untuk meraih +5 ⭐!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Pencarian cepat judul / arti doa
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
          const SizedBox(height: 8),

          // 4. Filter Status Hafalan + 8 Kategori
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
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
                Container(
                  width: 1.5,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  color: AppColors.cardBorder,
                ),
                ...DuaCategory.values.map((cat) {
                  final isSelected = state.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(
                        cat.icon,
                        size: 15,
                        color: isSelected ? Colors.white : cat.color,
                      ),
                      label: Text(cat.label),
                      selected: isSelected,
                      selectedColor: cat.color,
                      labelStyle: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                      onSelected: (_) => notifier.setCategory(cat),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 5. Daftar Kartu Judul Doa + Tombol Ceklis Cepat 'Sudah Hafal'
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
                      final isMemorized = state.memorizedDuaIds.contains(
                        dua.id,
                      );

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
                          boxShadow: [
                            BoxShadow(
                              color: dua.category.color.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: BouncyTapWrapper(
                                semanticLabel: 'Buka ${dua.title}',
                                onTap: () =>
                                    context.push('/daily-duas/${dua.id}'),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: dua.category.color.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Icon(
                                            dua.category.icon,
                                            color: dua.category.color,
                                            size: 24,
                                          ),
                                          Positioned(
                                            top: 3,
                                            left: 5,
                                            child: Text(
                                              '${dua.number}',
                                              style: TextStyle(
                                                fontFamily: 'Fredoka',
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: dua.category.color,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dua.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.titleLarge
                                                ?.copyWith(
                                                  fontSize: 15.5,
                                                  height: 1.2,
                                                ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${dua.category.label} • ${dua.sourceNote}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.bodyMedium
                                                ?.copyWith(fontSize: 11.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Tombol Ceklis Cepat 'Sudah Hafal'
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
                                        milliseconds: 1500,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      content: Text(
                                        added
                                            ? 'Alhamdulillah! "${dua.title}" ditandai Sudah Hafal (+5 ⭐)'
                                            : 'Tanda hafal "${dua.title}" dibatalkan.',
                                      ),
                                    ),
                                  );
                              },
                              child: Tooltip(
                                message: isMemorized
                                    ? 'Sudah Hafal'
                                    : 'Tandai Sudah Hafal',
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
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
