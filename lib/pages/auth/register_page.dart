import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/core/widgets/success_page.dart';

class RegisterPage extends StatefulWidget {
  final bool isLoading;

  const RegisterPage({super.key, this.isLoading = false});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final fullName = _fullNameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    context.read<AuthBloc>().add(
      RegisterRequested(
        name: fullName,
        phone: phone,
        password: password,
        passwordConfirmation: _confirmPasswordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthRegisterSuccess) {
          context.pushNamedAndRemoveUntil(
            AppRoutes.success,
            arguments: SuccessPageArgs(
              title: AppStrings.successRegisterTitle.tr(),
              subtitle: AppStrings.successRegisterSubtitle.tr(),
              buttonLabel: AppStrings.goToLogin.tr(),
              nextRoute: AppRoutes.login,
              clearStack: true,
              autoRedirectAfter: const Duration(seconds: 2),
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
                title: AppStrings.createAccountTitle.tr(),
                subtitle: AppStrings.createAccountSubtitle.tr(),
              ),
              const SizedBox(height: AppSizes.spacingL),
              MidadTextField(
                controller: _fullNameController,
                label: AppStrings.fullName.tr(),
                hint: AppStrings.fullNameHint.tr(),
                prefixIcon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                validator: AppValidators.validateRequired,
              ),
              const SizedBox(height: AppSizes.spacingM),
              MidadTextField(
                controller: _phoneController,
                label: AppStrings.phoneNumber.tr(),
                hint: AppStrings.phoneNumberHint.tr(),
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: AppValidators.validateSyrianPhone,
              ),
              const SizedBox(height: AppSizes.spacingM),
              MidadTextField(
                controller: _passwordController,
                label: AppStrings.password.tr(),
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
                label: AppStrings.register.tr(),
                onPressed: _submit,
                isLoading: widget.isLoading || authState is AuthLoading,
              ),
              const SizedBox(height: AppSizes.spacingXL),
              AuthFooterLink(
                text: AppStrings.haveAccount.tr(),
                actionText: AppStrings.login.tr(),
                onTap: () => context.pushReplacementNamed(AppRoutes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
