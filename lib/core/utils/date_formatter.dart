import 'package:intl/intl.dart';

/// **مساعد تنسيق التواريخ والأوقات باللغة العربية (Date Formatter Helper)**
class DateFormatter {
  DateFormatter._();

  /// تنسيق الوقت بنظام 12 ساعة باللغة العربية (مثال: 05:30 ص / 01:15 م)
  static String formatTime(DateTime time) {
    return DateFormat('hh:mm a', 'ar').format(time);
  }

  /// تنسيق التاريخ الميلادي باللغة العربية (مثال: الثلاثاء، 11 أغسطس 2026)
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE، d MMMM yyyy', 'ar').format(date);
  }

  /// تحويل الثواني المتبقية إلى صيغة (ساعة:دقيقة:ثانية) للعداد التنازلي للصلاة
  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (duration.inHours > 0) {
      return '$hours:$minutes:$seconds';
    } else {
      return '$minutes:$seconds';
    }
  }
}
