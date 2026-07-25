// lib/core/utils/timezone_helper.dart
import 'package:intl/intl.dart';

class TimezoneHelper {
  /// Convert UTC time string to local time
  static String utcToLocal(String? utcTime, {String format = 'hh:mm a'}) {
    if (utcTime == null || utcTime.isEmpty || utcTime == '--') return '--:--';
    
    try {
      // Parse the time (assuming it's in UTC)
      DateTime utcDateTime = DateTime.parse(utcTime).toUtc();
      
      // Convert to local timezone
      DateTime localDateTime = utcDateTime.toLocal();
      
      // Format and return
      return DateFormat(format).format(localDateTime);
    } catch (e) {
      return utcTime;
    }
  }
  
  /// Format current local time
  static String getCurrentTime({String format = 'hh:mm a'}) {
    return DateFormat(format).format(DateTime.now());
  }
  
  /// Format local datetime
  static String formatLocal(DateTime time, {String format = 'hh:mm a'}) {
    return DateFormat(format).format(time);
  }
}