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
}
