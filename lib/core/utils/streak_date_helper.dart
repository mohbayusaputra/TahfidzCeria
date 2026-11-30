/// Helper perhitungan tanggal harian untuk Daily Streak & sapaan waktu anak.
abstract final class StreakDateHelper {
  /// Menghasilkan sapaan waktu hangat dalam Bahasa Indonesia ramah anak.
  static String greetingForHour(int hour) {
    if (hour >= 4 && hour < 11) {
      return 'Semangat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Semangat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  /// Format tanggal lokal `YYYY-MM-DD`.
  static String toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? tryParseIsoDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Selisih hari kalender murni (`to - from`).
  static int calendarDayDiff(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }

  /// Mengecek apakah dua waktu jatuh pada tanggal kalender lokal yang sama.
  static bool isSameDay(DateTime a, DateTime b) => calendarDayDiff(a, b) == 0;

  /// Mengecek apakah `previous` adalah tepat 1 hari sebelum `current`.
  static bool isYesterday(DateTime previous, DateTime current) =>
      calendarDayDiff(previous, current) == 1;
}
