import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_assets.dart';
import 'package:midad_project/core/resources/app_colors.dart';

/// Unified Scaffold wrapper for all Midad Library screens.
/// Light Mode: Antique Parchment gradient + optional subtle organic paper texture.
/// Dark Mode: Warm Espresso Charcoal (#151311) without glare.
class ParchmentScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool usePaperTexture;
  final bool extendBodyBehindAppBar;
  final bool safeArea;

  const ParchmentScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.usePaperTexture = true,
    this.extendBodyBehindAppBar = false,
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        gradient: isDark
            ? null
            : const RadialGradient(
                center: Alignment.center,
                radius: 1.15,
                colors: [
                  Color(0xFFFBF4E9),
                  AppColors.lightBackground,
                  Color(0xFFEDE0CC),
                ],
              ),
        image: (!isDark && usePaperTexture)
            ? const DecorationImage(
                image: ResizeImage(
                  AssetImage(AppAssets.parchmentTexture),
                  width: 720,
                ),
                fit: BoxFit.cover,
                opacity: 0.14,
              )
            : null,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        appBar: appBar,
        body: safeArea ? SafeArea(child: body) : body,
        bottomNavigationBar: bottomNavigationBar,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
