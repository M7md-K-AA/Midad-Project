import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class DateFormatter {
  DateFormatter._();

  static const List<String> _arabicMonths = [
    'كانون الثاني',
    'شباط',
    'آذار',
    'نيسان',
    'أيار',
    'حزيران',
    'تموز',
    'آب',
    'أيلول',
    'تشرين الأول',
    'تشرين الثاني',
    'كانون الأول',
  ];

  static const List<String> _englishMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

 
  static String formatDisplayDate(BuildContext context, DateTime date) {
    final isArabic = context.locale.languageCode == 'ar';
    final monthName = isArabic
        ? _arabicMonths[date.month - 1]
        : _englishMonths[date.month - 1];

    final isSameYear = date.year == DateTime.now().year;
    if (isSameYear) {
      return '${date.day} $monthName';
    }
    return '${date.day} $monthName - ${date.year}';
  }

  
  static String toApiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd', 'en').format(date);
  }

  static DateTime? fromApiDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }
}