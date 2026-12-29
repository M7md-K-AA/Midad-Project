import 'package:flutter/material.dart';

/// Temporary UI placeholder model — to be replaced with backend DTOs.
///
/// Lightweight UI model for a notification item.
class AppNotification {
  final String titleKey;
  final String bodyKey;
  final IconData icon;
  final String? timeKey;
  final DateTime? date;
  final bool isToday;

  const AppNotification({
    required this.titleKey,
    required this.bodyKey,
    required this.icon,
    this.timeKey,
    this.date,
    this.isToday = false,
  });
}
