import 'dart:async';

import 'package:flutter/material.dart';
import 'package:midad_project/core/resources/app_colors.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';

class SuccessPageArgs {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final String nextRoute;
  final bool clearStack;
  final IconData icon;

  /// When set, the page navigates automatically after this delay,
  /// using the same navigation as the primary button.
  final Duration? autoRedirectAfter;

  const SuccessPageArgs({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.nextRoute,
    this.clearStack = true,
    this.icon = Icons.check_circle_outline_rounded,
    this.autoRedirectAfter,
  });
}

/// Reusable Success screen used across:
/// 1. Registration -> Home
/// 2. Password Reset -> Login
/// 3. Booking Confirmation -> MyBorrowings / Home
class SuccessPage extends StatefulWidget {
  final SuccessPageArgs args;

  const SuccessPage({super.key, required this.args});

  @override
  State<SuccessPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage> {
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();
    final delay = widget.args.autoRedirectAfter;
    if (delay != null) {
      _redirectTimer = Timer(delay, () {
        if (!mounted) return;
        _goNext();
      });
    }
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    super.dispose();
  }

  void _goNext() {
    final args = widget.args;
    if (args.clearStack) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        args.nextRoute,
        (route) => false,
      );
    } else {
      Navigator.of(context).pushReplacementNamed(args.nextRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor = isDark ? AppColors.darkSuccess : AppColors.lightSuccess;
    final textTheme = Theme.of(context).textTheme;

    return ParchmentScaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.spacingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(AppSizes.spacingL),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: successColor.withValues(alpha: 0.14),
                border: Border.all(
                  color: successColor.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Icon(args.icon, size: 64, color: successColor),
            ),
            const SizedBox(height: AppSizes.spacingL),
            Text(
              args.title,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSizes.spacingS),
            Text(
              args.subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            const Spacer(),
            MidadButton(
              label: args.buttonLabel,
              onPressed: _goNext,
            ),
          ],
        ),
      ),
    );
  }
}
