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

class ForgotPasswordPage extends StatefulWidget {
  /// BLoC-ready hook. When null, the page navigates to [AppRoutes.otp]
  /// with the entered phone number as argument.
  final Future<void> Function(String phone)? onSendCode;

  /// External loading flag (e.g. from a BLoC state).
  final bool isLoading;

  const ForgotPasswordPage({
    super.key,
    this.onSendCode,
    this.isLoading = false,
  });

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phone = _phoneController.text.trim();
    final onSendCode = widget.onSendCode;

    if (onSendCode == null) {
      context.pushNamed(AppRoutes.otp, arguments: phone);
      return;
    }

    setState(() => _submitting = true);
    try {
      await onSendCode(phone);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
                  icon: Icons.lock_reset_rounded,
                  title: AppStrings.forgotPasswordTitle.tr(),
                  subtitle: AppStrings.forgotPasswordSubtitle.tr(),
                ),
                const SizedBox(height: AppSizes.spacingL),
                MidadTextField(
                  controller: _phoneController,
                  label: AppStrings.phoneNumber.tr(),
                  hint: AppStrings.phoneNumberHint.tr(),
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.validateSyrianPhone,
                ),
                const SizedBox(height: AppSizes.spacingL),
                MidadButton(
                  label: AppStrings.sendCode.tr(),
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
