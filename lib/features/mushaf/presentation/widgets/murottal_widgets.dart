import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../providers/murottal_provider.dart';
import '../../providers/mushaf_providers.dart';

/// Membuka pemilih Mode Murottal (1 Halaman, Rentang Ayat, 1 Surah, 1 Juz).
Future<void> showMurottalSheet(
  BuildContext context, {
  required bool followMushaf,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MurottalSheet(followMushaf: followMushaf),
  );
}

/// Tombol kecil akses cepat Mode Murottal.
class MurottalEntryButton extends ConsumerWidget {
  const MurottalEntryButton({super.key, required this.followMushaf});

  final bool followMushaf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(999),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => showMurottalSheet(context, followMushaf: followMushaf),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.headphones_rounded, color: Colors.white, size: 20),
              SizedBox(width: 6),
              Text(
                'Mode Murottal',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MurottalSheet extends ConsumerStatefulWidget {
  const _MurottalSheet({required this.followMushaf});

  final bool followMushaf;

  @override
  ConsumerState<_MurottalSheet> createState() => _MurottalSheetState();
}

class _MurottalSheetState extends ConsumerState<_MurottalSheet> {
  MurottalScope _scope = MurottalScope.page;
  late final TextEditingController _pageCtrl;
  int _surah = 1;
  int _startAyah = 1;
  int _endAyah = 7;
  int _juz = 30;
  int _repeat = 1;
  bool _loop = false;
  double _speed = 1.0;

  @override
  void initState() {
    super.initState();
    final session = ref.read(mushafSessionProvider);
    final m = ref.read(murottalProvider);
    _pageCtrl = TextEditingController(text: '${session.currentPage}');
    _surah = session.selectedHotspot?.surahNumber ?? 1;
    _endAyah = MushafRepository.surahVerseCounts[_surah - 1];
    _juz = MushafRepository.juzForPage(session.currentPage);
    _repeat = m.repeat;
    _loop = m.loopAll;
    _speed = m.speed;
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  int get _verseCount => MushafRepository.surahVerseCounts[_surah - 1];

  void _setSurah(int s) {
    setState(() {
      _surah = s;
      _startAyah = 1;
      _endAyah = _verseCount;
    });
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 320,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _surahDropdown(List<dynamic> surahs) {
    return _dropdown<int>(
      label: 'Surah',
      value: _surah,
      items: [
        for (var i = 1; i <= 114; i++)
          DropdownMenuItem(
            value: i,
            child: Text(
              '$i. ${surahs.length >= i ? surahs[i - 1].latin : 'Surah $i'}',
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) _setSurah(v);
      },
    );
  }

  Widget _scopeFields() {
    final surahs = ref.read(mushafRepositoryProvider).surahs;
    switch (_scope) {
      case MurottalScope.page:
        return TextField(
          controller: _pageCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Nomor halaman (1–604)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      case MurottalScope.surah:
        return _surahDropdown(surahs);
      case MurottalScope.juz:
        return _dropdown<int>(
          label: 'Juz (1–30)',
          value: _juz,
          items: [
            for (var j = 1; j <= 30; j++)
              DropdownMenuItem(value: j, child: Text('Juz $j')),
          ],
          onChanged: (v) => setState(() => _juz = v ?? _juz),
        );
      case MurottalScope.ayahRange:
        return Column(
          children: [
            _surahDropdown(surahs),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _dropdown<int>(
                    label: 'Ayat mulai',
                    value: _startAyah,
                    items: [
                      for (var a = 1; a <= _verseCount; a++)
                        DropdownMenuItem(value: a, child: Text('$a')),
                    ],
                    onChanged: (v) => setState(() {
                      _startAyah = v ?? _startAyah;
                      if (_endAyah < _startAyah) _endAyah = _startAyah;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _dropdown<int>(
                    label: 'Ayat akhir',
                    value: _endAyah,
                    items: [
                      for (var a = _startAyah; a <= _verseCount; a++)
                        DropdownMenuItem(value: a, child: Text('$a')),
                    ],
                    onChanged: (v) =>
                        setState(() => _endAyah = v ?? _endAyah),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  void _submit() {
    final page = int.tryParse(_pageCtrl.text.trim()) ?? 1;
    Navigator.of(context).pop();
    ref
        .read(murottalProvider.notifier)
        .start(
          scope: _scope,
          page: page.clamp(1, 604),
          surah: _surah,
          startAyah: _startAyah,
          endAyah: _endAyah,
          juz: _juz,
          repeat: _repeat,
          loopAll: _loop,
          speed: _speed,
          followMushaf: widget.followMushaf,
        );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: CurvedSafePadding.horizontalMin,
          right: CurvedSafePadding.horizontalMin,
          top: 16,
          bottom: 12 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Mode Murottal 🎧', style: textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                'Dengarkan Syaikh As-Sudais. Ayat yang sudah diputar online '
                'akan tersimpan agar bisa didengar tanpa internet.',
                style: textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in MurottalScope.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _scope == s,
                      onSelected: (_) => setState(() => _scope = s),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _scopeFields(),
              const SizedBox(height: 14),
              Text('Ulang per ayat', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in const [1, 3, 5])
                    ChoiceChip(
                      label: Text('${r}x'),
                      selected: _repeat == r,
                      onSelected: (_) => setState(() => _repeat = r),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Kecepatan', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final sp in const [0.75, 1.0, 1.25])
                    ChoiceChip(
                      label: Text('${sp}x'),
                      selected: _speed == sp,
                      onSelected: (_) => setState(() => _speed = sp),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ulangi seluruh daftar putar (Loop)'),
                value: _loop,
                onChanged: (v) => setState(() => _loop = v),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Putar Murottal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mini-player Mode Murottal (tampil hanya saat murottal aktif).
class MurottalMiniPlayer extends ConsumerWidget {
  const MurottalMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<int>(murottalProvider.select((s) => s.noticeSerial), (
      prev,
      next,
    ) {
      if (prev == next || !context.mounted) return;
      final msg = ref.read(murottalProvider).notice;
      if (msg == null || msg.isEmpty) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.textPrimary,
            duration: const Duration(seconds: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Text(msg),
          ),
        );
    });

    final s = ref.watch(murottalProvider);
    if (s.loading && !s.active) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: Center(child: LinearProgressIndicator()),
      );
    }
    final item = s.current;
    if (!s.active || item == null) return const SizedBox.shrink();
    final n = ref.read(murottalProvider.notifier);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${item.surahName} • Ayat ${item.ayah}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
                Text(
                  '${s.title} • ${s.index + 1}/${s.items.length} • Hal. ${item.page}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ayat sebelumnya',
            onPressed: n.previous,
            icon: const Icon(Icons.skip_previous_rounded),
          ),
          IconButton(
            tooltip: s.playing ? 'Jeda' : 'Putar',
            onPressed: n.togglePlayPause,
            icon: Icon(
              s.playing
                  ? Icons.pause_circle_filled_rounded
                  : Icons.play_circle_fill_rounded,
              size: 34,
              color: AppColors.primary,
            ),
          ),
          IconButton(
            tooltip: 'Ayat berikutnya',
            onPressed: n.next,
            icon: const Icon(Icons.skip_next_rounded),
          ),
          IconButton(
            tooltip: 'Berhenti',
            onPressed: n.stop,
            icon: const Icon(Icons.stop_circle_rounded),
          ),
        ],
      ),
    );
  }
}
