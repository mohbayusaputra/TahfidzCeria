import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../domain/mushaf_session_state.dart';

/// Panel bawah Mushaf: terjemahan Indonesia ayat aktif + ceklis murajaah
/// untuk 3 blok halaman (awal, tengah, akhir). Bisa di-toggle dari toolbar.
class MushafTranslationPanel extends StatelessWidget {
  const MushafTranslationPanel({
    super.key,
    required this.pageData,
    required this.selectedHotspot,
    required this.paperTheme,
    required this.murajaahChecks,
    required this.isLandscape,
    required this.onToggleCheck,
    required this.onClose,
  });

  final MushafPageData pageData;
  final AyahHotspot? selectedHotspot;
  final MushafPaperTheme paperTheme;
  final Set<String> murajaahChecks;
  final bool isLandscape;
  final void Function(int page, int block) onToggleCheck;
  final VoidCallback onClose;

  static const _blockLabels = ['Awal (baris 1–5)', 'Tengah (6–10)', 'Akhir (11–15)'];

  @override
  Widget build(BuildContext context) {
    final isDark = paperTheme.isDark;
    final fg = isDark ? Colors.white : AppColors.textPrimary;
    final sub = isDark ? Colors.white70 : AppColors.textSecondary;
    final blocks = [
      const Color(0xFFBFE8D2),
      const Color(0xFFFFE6A8),
      const Color(0xFFF2C6E0),
    ];

    final translations = pageData.quran?.translations ?? const {};
    final sel = selectedHotspot;
    final key = sel?.ayahKey;
    String? text = key == null ? null : translations[key];
    String title;
    if (sel != null && text != null) {
      title = 'QS. ${sel.surahNameLatin}: ${sel.ayahNumber}';
    } else if (pageData.hotspots.isNotEmpty) {
      final h = pageData.hotspots.first;
      text = translations[h.ayahKey];
      title = 'QS. ${h.surahNameLatin}: ${h.ayahNumber}';
    } else {
      title = 'Terjemahan';
    }

    final page = pageData.pageNumber;
    return Container(
      constraints: BoxConstraints(maxHeight: isLandscape ? 96 : 190),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF282B3A) : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3F54) : AppColors.cardBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.translate_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
              InkWell(
                onTap: onClose,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(Icons.keyboard_arrow_down_rounded, color: sub),
                ),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Text(
                text ?? 'Ketuk sebuah ayat untuk melihat terjemahannya.',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  height: 1.35,
                  color: sub,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Murajaah:',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 11.5,
                  color: fg,
                ),
              ),
              const SizedBox(width: 4),
              for (var b = 1; b <= 3; b++)
                Expanded(
                  child: _CheckChip(
                    label: isLandscape ? 'Blok $b' : _blockLabels[b - 1],
                    color: blocks[b - 1],
                    checked: murajaahChecks.contains('$page:$b'),
                    onTap: () => onToggleCheck(page, b),
                    isDark: isDark,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip({
    required this.label,
    required this.color,
    required this.checked,
    required this.onTap,
    required this.isDark,
  });

  final String label;
  final Color color;
  final bool checked;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: checked ? color : color.withValues(alpha: isDark ? 0.18 : 0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: checked ? AppColors.success : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                checked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                size: 18,
                color: checked
                    ? AppColors.primaryDark
                    : (isDark ? Colors.white70 : AppColors.textSecondary),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
