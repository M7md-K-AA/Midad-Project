import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/auth_bloc/auth_bloc.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';

class ResetPasswordPage extends StatefulWidget {
  final String phone;
  final String resetToken;

  final bool isLoading;

  const ResetPasswordPage({
    super.key,
    this.phone = '',
    this.resetToken = '',
    this.isLoading = false,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final newPassword = _passwordController.text;
    context.read<AuthBloc>().add(
      ResetPasswordRequested(
        phone: widget.phone,
        resetToken: widget.resetToken,
        password: newPassword,
        passwordConfirmation: _confirmPasswordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthPasswordResetSuccess) {
          context.pushNamedAndRemoveUntil(
            AppRoutes.success,
            arguments: SuccessPageArgs(
              title: AppStrings.successResetTitle.tr(),
              subtitle: AppStrings.successResetSubtitle.tr(),
              buttonLabel: AppStrings.goToLogin.tr(),
              nextRoute: AppRoutes.login,
              clearStack: true,
            ),
          );
        } else if (state is AuthError) {
          MidadSnackBar.showError(context, state.message);
        }
      },
      builder: (context, authState) =>
          ParchmentScaffold(body: _buildForm(context, authState)),
    );
  }

  Widget _buildForm(BuildContext context, AuthState authState) {
    return ResponsiveHelper.constrainForm(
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
                isLoading: widget.isLoading || authState is AuthLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
