import '../domain/dua_item.dart';
import 'duas_part1_daily.dart';
import 'duas_part2_worship_manners.dart';
import 'duas_part3_nature_protection.dart';

/// Katalog Lengkap 100 Doa Harian Anak Muslim (100% Offline, Terkelompok 8 Kategori).
abstract final class DailyDuasCatalog {
  static const List<DuaItem> items = [
    ...kDuasPart1Daily,
    ...kDuasPart2WorshipManners,
    ...kDuasPart3NatureProtection,
  ];

  static final Map<String, DuaItem> _byId = {
    for (final item in items) item.id: item,
  };

  static DuaItem? byId(String id) => _byId[id];

  static int indexOfId(String id) => items.indexWhere((d) => d.id == id);

  static DuaItem? adjacentOf(String currentId, int delta) {
    final idx = indexOfId(currentId);
    if (idx < 0) return null;
    final nextIdx = idx + delta;
    if (nextIdx < 0 || nextIdx >= items.length) return null;
    return items[nextIdx];
  }
}
