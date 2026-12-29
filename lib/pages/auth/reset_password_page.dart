import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';

class ResetPasswordPage extends StatefulWidget {
  /// BLoC-ready hook. When null, the page shows the success screen.
  final Future<void> Function(String newPassword)? onResetPassword;

  /// External loading flag (e.g. from a BLoC state).
  final bool isLoading;

  const ResetPasswordPage({
    super.key,
    this.onResetPassword,
    this.isLoading = false,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final newPassword = _passwordController.text;
    final onResetPassword = widget.onResetPassword;

    if (onResetPassword != null) {
      setState(() => _submitting = true);
      try {
        await onResetPassword(newPassword);
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    context.pushNamedAndRemoveUntil(
      AppRoutes.success,
      arguments: SuccessPageArgs(
        title: AppStrings.successResetTitle.tr(),
        subtitle: AppStrings.successResetSubtitle.tr(),
        buttonLabel: AppStrings.goToLogin.tr(),
        nextRoute: AppRoutes.login,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.pageMargin,
            vertical: AppSizes.spacingL,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  showBackButton: true,
                  title: AppStrings.resetPasswordTitle.tr(),
                  subtitle: AppStrings.resetPasswordSubtitle.tr(),
                ),
                const SizedBox(height: AppSizes.spacingL),
                MidadTextField(
                  controller: _passwordController,
                  label: AppStrings.newPassword.tr(),
                  hint: AppStrings.passwordHint.tr(),
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  validator: AppValidators.validatePassword,
                ),
                const SizedBox(height: AppSizes.spacingM),
                MidadTextField(
                  controller: _confirmPasswordController,
                  label: AppStrings.confirmPassword.tr(),
                  hint: AppStrings.confirmPasswordHint.tr(),
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) => AppValidators.validateConfirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
                const SizedBox(height: AppSizes.spacingL),
                MidadButton(
                  label: AppStrings.saveChanges.tr(),
                  onPressed: _submit,
                  isLoading: widget.isLoading || _submitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
