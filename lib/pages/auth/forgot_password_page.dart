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
import 'package:midad_project/pages/auth/otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  final bool isLoading;

  const ForgotPasswordPage({super.key, this.isLoading = false});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phone = _phoneController.text.trim();
    context.read<AuthBloc>().add(
      ForgotPasswordRequested(phone: phone, isResend: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthForgotPasswordSent) {
          context.pushNamed(
            AppRoutes.otp,
            arguments: OtpPageArgs(
              phone: state.phone,
              purpose: OtpPurpose.forgotPassword,
            ),
          );
        } else if (state is AuthError) {
          MidadSnackBar.showError(context, state.message);
        }
      },
      builder: (context, authState) => ParchmentScaffold(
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
                    isLoading: widget.isLoading || authState is AuthLoading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
