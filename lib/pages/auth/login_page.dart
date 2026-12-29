import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';

class LoginPage extends StatefulWidget {
  /// BLoC-ready hook. When null, the page navigates to [AppRoutes.mainShell].
  final Future<void> Function(String phone, String password)? onLogin;

  /// External loading flag (e.g. from a BLoC state).
  final bool isLoading;

  const LoginPage({
    super.key,
    this.onLogin,
    this.isLoading = false,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final onLogin = widget.onLogin;

    if (onLogin == null) {
      context.pushReplacementNamed(AppRoutes.mainShell);
      return;
    }

    setState(() => _submitting = true);
    try {
      await onLogin(phone, password);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.colors;

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight =
                constraints.maxHeight > 48 ? constraints.maxHeight - 48 : 0.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pageMargin,
                vertical: AppSizes.spacingL,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthHeader(
                          brandLabel: AppStrings.appName.tr(),
                          title: AppStrings.welcomeBack.tr(),
                          subtitle: AppStrings.loginSubtitle.tr(),
                        ),
                        const SizedBox(height: AppSizes.spacingXL),
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              MidadTextField(
                                controller: _phoneController,
                                label: AppStrings.phoneNumber.tr(),
                                hint: AppStrings.phoneNumberHint.tr(),
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: AppValidators.validateSyrianPhone,
                              ),
                              const SizedBox(height: AppSizes.spacingM),
                              MidadTextField(
                                controller: _passwordController,
                                label: AppStrings.password.tr(),
                                hint: AppStrings.passwordHint.tr(),
                                prefixIcon: Icons.lock_outline_rounded,
                                isPassword: true,
                                textInputAction: TextInputAction.done,
                                validator: AppValidators.validatePassword,
                              ),
                              const SizedBox(height: AppSizes.spacingXS),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: () => context.pushNamed(
                                    AppRoutes.forgotPassword,
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.spacingXS,
                                      vertical: AppSizes.spacingXXS,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    AppStrings.forgotPassword.tr(),
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSizes.spacingM),
                              MidadButton(
                                label: AppStrings.login.tr(),
                                onPressed: _submit,
                                isLoading: widget.isLoading || _submitting,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.spacingXL),
                      child: AuthFooterLink(
                        text: AppStrings.noAccount.tr(),
                        actionText: AppStrings.register.tr(),
                        onTap: () => context.pushNamed(AppRoutes.register),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
