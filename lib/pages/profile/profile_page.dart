import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/auth_bloc/auth_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_dialogs.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/services/auth_service.dart';

class ProfilePage extends StatelessWidget {
  final String fullName;
  final String email;
  final String phone;
  final String memberId;
  final bool isFacultyMember;

  /// When true, the page runs inside [MainShellPage] and skips its own
  /// safe area and paper texture to avoid nesting duplicates.
  final bool embedded;

  const ProfilePage({
    super.key,
    this.fullName = DummyData.userFullName,
    this.email = DummyData.userEmail,
    this.phone = DummyData.userPhone,
    this.memberId = DummyData.userMemberId,
    this.isFacultyMember = true,
    this.embedded = false,
  });

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await MidadDialogs.showConfirmDialog(
      context,
      title: AppStrings.logoutConfirmTitle.tr(),
      message: AppStrings.logoutConfirmMessage.tr(),
      confirmLabel: AppStrings.logout.tr(),
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    context.read<AuthBloc>().add(const LogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthUnauthenticated) {
          context.pushNamedAndRemoveUntil(AppRoutes.login);
        } else if (state is AuthError) {
          MidadSnackBar.showError(context, state.message);
        }
      },
      builder: (context, authState) {
        final user = authState is AuthAuthenticated
            ? authState.user
            : sl<AuthService>().getCachedUser();
        final displayName = user?.name ?? fullName;
        final displayPhone = user?.phone ?? phone;
        final displayMemberId = user?.id.toString() ?? memberId;
        return ParchmentScaffold(
          safeArea: !embedded,
          usePaperTexture: !embedded,
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSizes.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSizes.pagePadding,
                    AppSizes.spacingL,
                    AppSizes.pagePadding,
                    AppSizes.spacingM,
                  ),
                  child: Text(
                    AppStrings.profileTitle.tr(),
                    style: textTheme.headlineMedium,
                  ),
                ),

                // Profile card
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.spacingM),
                    decoration: AppDecorations.manuscriptCard(context),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.primaryContainer,
                            border: Border.all(
                              color: colors.primary.withValues(alpha: 0.45),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _initialsFor(displayName),
                            style: textTheme.titleLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.spacingS),
                        Text(
                          displayName,
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSizes.spacingXXS),
                        Text(
                          displayPhone,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSizes.spacingXXS),
                        Text(
                          isFacultyMember
                              ? '${AppStrings.memberIdLabel.tr(args: [displayMemberId])} '
                                    '\u2022 ${AppStrings.facultyMember.tr()}'
                              : AppStrings.memberIdLabel.tr(
                                  args: [displayMemberId],
                                ),
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.spacingL),

                // Menu
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Container(
                    decoration: AppDecorations.manuscriptCard(context),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _ProfileMenuTile(
                          icon: Icons.badge_outlined,
                          label: AppStrings.accountInfo.tr(),
                          onTap: () => context.pushNamed(AppRoutes.accountInfo),
                        ),
                        _MenuDivider(color: colors.outlineVariant),
                        _ProfileMenuTile(
                          icon: Icons.library_books_outlined,
                          label: AppStrings.myBorrowings.tr(),
                          onTap: () =>
                              context.pushNamed(AppRoutes.myBorrowings),
                        ),
                        _MenuDivider(color: colors.outlineVariant),
                        _ProfileMenuTile(
                          icon: Icons.favorite_border_rounded,
                          label: AppStrings.favorites.tr(),
                          onTap: () => context.pushNamed(AppRoutes.favorites),
                        ),
                        _MenuDivider(color: colors.outlineVariant),
                        _ProfileMenuTile(
                          icon: Icons.settings_outlined,
                          label: AppStrings.settings.tr(),
                          onTap: () => context.pushNamed(AppRoutes.settings),
                        ),
                        _MenuDivider(color: colors.outlineVariant),
                        _ProfileMenuTile(
                          icon: Icons.info_outline_rounded,
                          label: AppStrings.aboutLibrary.tr(),
                          onTap: () =>
                              context.pushNamed(AppRoutes.aboutLibrary),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.spacingM),

                // Logout
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Container(
                    decoration: AppDecorations.manuscriptCard(context),
                    clipBehavior: Clip.antiAlias,
                    child: _ProfileMenuTile(
                      icon: Icons.logout_rounded,
                      label: AppStrings.logout.tr(),
                      iconColor: colors.error,
                      labelColor: colors.error,
                      showChevron: false,
                      onTap: () => _confirmLogout(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MenuDivider extends StatelessWidget {
  final Color color;

  const _MenuDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: color.withValues(alpha: 0.5),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? labelColor;
  final bool showChevron;

  const _ProfileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.labelColor,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spacingM,
          vertical: AppSizes.spacingM,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor ?? colors.onSurfaceVariant),
            const SizedBox(width: AppSizes.spacingS),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(color: labelColor),
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: colors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
