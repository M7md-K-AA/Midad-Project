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
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class ChangePasswordPage extends StatefulWidget {
  final bool isLoading;

  const ChangePasswordPage({super.key, this.isLoading = false});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final current = _currentController.text;
    final next = _newController.text;
    context.read<AuthBloc>().add(
      ChangePasswordRequested(
        currentPassword: current,
        password: next,
        passwordConfirmation: _confirmController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is AuthPasswordChangedSuccess) {
          MidadSnackBar.showSuccess(context, state.message);
          context.pushNamedAndRemoveUntil(AppRoutes.login);
        } else if (state is AuthError) {
          MidadSnackBar.showError(context, state.message);
        }
      },
      builder: (context, authState) => ParchmentScaffold(
        body: ResponsiveHelper.constrainForm(
          child: Column(
            children: [
              MidadPageHeader(
                title: AppStrings.changePassword.tr(),
                leading: MidadBackButton(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSizes.pagePadding,
                    AppSizes.spacingXS,
                    AppSizes.pagePadding,
                    AppSizes.spacingL,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MidadTextField(
                          controller: _currentController,
                          label: AppStrings.currentPassword.tr(),
                          hint: AppStrings.passwordHint.tr(),
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          validator: AppValidators.validateRequired,
                        ),
                        const SizedBox(height: AppSizes.spacingM),
                        MidadTextField(
                          controller: _newController,
                          label: AppStrings.newPassword.tr(),
                          hint: AppStrings.passwordHint.tr(),
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          validator: AppValidators.validatePassword,
                        ),
                        const SizedBox(height: AppSizes.spacingM),
                        MidadTextField(
                          controller: _confirmController,
                          label: AppStrings.confirmPassword.tr(),
                          hint: AppStrings.confirmPasswordHint.tr(),
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (value) =>
                              AppValidators.validateConfirmPassword(
                                value,
                                _newController.text,
                              ),
                        ),
                        const SizedBox(height: AppSizes.spacingL),
                        MidadButton(
                          label: AppStrings.updatePassword.tr(),
                          isLoading:
                              widget.isLoading || authState is AuthLoading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
