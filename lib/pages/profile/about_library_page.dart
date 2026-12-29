import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_assets.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class AboutLibraryPage extends StatelessWidget {
  const AboutLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        maxWidth: 520,
        child: Column(
          children: [
            MidadPageHeader(
              title: AppStrings.aboutLibrary.tr(),
              leading: MidadBackButton(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSizes.pagePadding,
                  AppSizes.spacingL,
                  AppSizes.pagePadding,
                  AppSizes.spacingL,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ManuscriptCornerFrame(
                        size: 24,
                        opacity: 0.30,
                        inset: AppSizes.spacingXS,
                        child: Container(
                          width: 112,
                          height: 112,
                          padding: const EdgeInsets.all(AppSizes.spacingM),
                          decoration: AppDecorations.manuscriptHeroFrame(
                            context,
                            radius: AppSizes.radiusM,
                          ),
                          child: Image.asset(
                            AppAssets.logo,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingL),
                    Text(
                      AppStrings.appName.tr(),
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSizes.spacingXS),
                    Text(
                      AppStrings.appTagline.tr(),
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSizes.spacingL),
                    Container(
                      padding: const EdgeInsets.all(AppSizes.spacingM),
                      decoration: AppDecorations.manuscriptCard(context),
                      child: Text(
                        AppStrings.aboutLibraryDesc.tr(),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingL),
                    const ManuscriptDivider(),
                    const SizedBox(height: AppSizes.spacingM),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spacingM,
                        vertical: AppSizes.spacingS,
                      ),
                      decoration: AppDecorations.elevatedSurface(
                        context,
                        radius: AppSizes.radiusS,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: colors.secondary,
                          ),
                          const SizedBox(width: AppSizes.spacingXS),
                          Flexible(
                            child: Text(
                              AppStrings.appVersion.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
