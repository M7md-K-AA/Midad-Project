import 'package:flutter/material.dart';

class ResponsiveHelper {
  ResponsiveHelper._();

  static bool isSmallPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;

  /// Dynamic grid columns for ViewAllBooksPage & FavoritesPage.
  static int gridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  /// Dynamic aspect ratio for book cards so they never overflow on small phones.
  static double bookGridAspectRatio(BuildContext context) {
    if (isSmallPhone(context)) return 0.56;
    if (isTablet(context)) return 0.65;
    return 0.60;
  }

  /// Constrains auth/booking forms on wide screens & tablets.
  static Widget constrainForm({required Widget child, double maxWidth = 480}) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}