import 'package:intl/intl.dart';

class TimeUtils {
  TimeUtils._();

  /// Parses a time string in "HH:mm" format and returns hours + minutes as a Duration
  static Duration parseTime(String time) {
    if (time.isEmpty) return Duration.zero;
    final parts = time.split(':');
    if (parts.length != 2) return Duration.zero;
    try {
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return Duration(hours: hours, minutes: minutes);
    } catch (_) {
      return Duration.zero;
    }
  }

  /// Calculates total hours worked (decimal), handles overnight shifts
  static double calculateHours(String startTime, String endTime) {
    if (startTime.isEmpty || endTime.isEmpty) return 0.0;
    final start = parseTime(startTime);
    var end = parseTime(endTime);

    // Handle overnight shift
    if (end <= start) {
      end += const Duration(hours: 24);
    }

    final diff = end - start;
    return diff.inMinutes / 60.0;
  }

  /// Calculates total salary
  static double calculateSalary(double quantity, double rate) {
    return quantity * rate;
  }

  /// Formats a time string "HH:mm" to "h:mm AM/PM"
  static String formatTimeDisplay(String time) {
    if (time.isEmpty) return '--:--';
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final dt = DateTime(2000, 1, 1, hour, minute);
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  /// Formats a decimal hour value → "5h 30m"
  static String formatHoursDuration(double hours) {
    final totalMinutes = (hours * 60).round();
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// Formats weight value → "2.5 kg"
  static String formatKg(double kg) {
    if (kg % 1 == 0) return '${kg.toInt()} kg';
    return '${kg.toStringAsFixed(1)} kg';
  }

  /// Format currency in INR
  static String formatRupees(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  static String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM').format(date);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }
}
