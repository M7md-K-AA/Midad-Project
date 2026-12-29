import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midad_project/core/constants/app_assets.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';

/// Manuscript corner ornament, tinted with theme brass.
/// Light mode: Antique Brass. Dark mode: Warm Bronze.
class ManuscriptOrnament extends StatelessWidget {
  final double size;
  final double opacity;
  final bool flipX;
  final bool flipY;

  const ManuscriptOrnament({
    super.key,
    this.size = 28,
    this.opacity = 0.32,
    this.flipX = false,
    this.flipY = false,
  });

  /// Ornament tint color for the current theme.
  static Color tint(BuildContext context, [double opacity = 1]) {
    final base =
        context.isDark ? context.colors.primary : context.colors.secondary;
    return base.withValues(alpha: opacity);
  }

  @override
  Widget build(BuildContext context) {
    return Transform.flip(
      flipX: flipX,
      flipY: flipY,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(
          tint(context, opacity),
          BlendMode.srcIn,
        ),
        child: SvgPicture.asset(
          AppAssets.cornerOrnament,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Wraps a focal container with four subtle corner ornaments.
/// The source SVG is drawn for the top-right corner; the other corners
/// are mirrored copies.
class ManuscriptCornerFrame extends StatelessWidget {
  final Widget child;
  final double size;
  final double opacity;
  final double inset;

  const ManuscriptCornerFrame({
    super.key,
    required this.child,
    this.size = 26,
    this.opacity = 0.32,
    this.inset = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        // Top-right
        Positioned(
          top: inset,
          right: inset,
          child: IgnorePointer(
            child: ManuscriptOrnament(size: size, opacity: opacity),
          ),
        ),
        // Top-left
        Positioned(
          top: inset,
          left: inset,
          child: IgnorePointer(
            child: ManuscriptOrnament(
              size: size,
              opacity: opacity,
              flipX: true,
            ),
          ),
        ),
        // Bottom-right
        Positioned(
          bottom: inset,
          right: inset,
          child: IgnorePointer(
            child: ManuscriptOrnament(
              size: size,
              opacity: opacity,
              flipY: true,
            ),
          ),
        ),
        // Bottom-left
        Positioned(
          bottom: inset,
          left: inset,
          child: IgnorePointer(
            child: ManuscriptOrnament(
              size: size,
              opacity: opacity,
              flipX: true,
              flipY: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Hairline manuscript divider rendered from the SVG ornament.
class ManuscriptDivider extends StatelessWidget {
  final double height;
  final double opacity;

  const ManuscriptDivider({
    super.key,
    this.height = 14,
    this.opacity = 0.42,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(
            ManuscriptOrnament.tint(context, opacity),
            BlendMode.srcIn,
          ),
          child: SvgPicture.asset(
            AppAssets.manuscriptDivider,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
