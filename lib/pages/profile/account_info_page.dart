import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:midad_project/core/di/service_locator.dart';
import 'package:midad_project/services/auth_service.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class AccountInfoPage extends StatefulWidget {
  final String fullName;
  final String email;
  final String phone;
  final String memberId;
  final Future<void> Function(String fullName, String email, String phone)?
  onSave;
  final bool isLoading;

  const AccountInfoPage({
    super.key,
    this.fullName = DummyData.userFullName,
    this.email = DummyData.userEmail,
    this.phone = DummyData.userPhone,
    this.memberId = DummyData.userMemberId,
    this.onSave,
    this.isLoading = false,
  });

  @override
  State<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends State<AccountInfoPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _saving = false;
  String? _cachedMemberId;

  @override
  void initState() {
    super.initState();
    final user = sl<AuthService>().getCachedUser();
    _nameController = TextEditingController(
      text: user?.name ?? widget.fullName,
    );
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: user?.phone ?? widget.phone);
    _cachedMemberId = user?.id.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    final onSave = widget.onSave;
    if (onSave == null) {
      MidadSnackBar.showSuccess(context, AppStrings.saveChanges.tr());
      return;
    }

    setState(() => _saving = true);
    try {
      await onSave(name, email, phone);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        child: Column(
          children: [
            MidadPageHeader(
              title: AppStrings.accountInfo.tr(),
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
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.primaryContainer,
                                border: Border.all(
                                  color: colors.primary.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                size: 40,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            PositionedDirectional(
                              bottom: 0,
                              end: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.primary,
                                ),
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 15,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.spacingS),
                      Text(
                        AppStrings.universityMemberId.tr(
                          args: [_cachedMemberId ?? widget.memberId],
                        ),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSizes.spacingL),
                      MidadTextField(
                        controller: _nameController,
                        label: AppStrings.fullName.tr(),
                        hint: AppStrings.fullNameHint.tr(),
                        prefixIcon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.validateRequired,
                      ),
                      const SizedBox(height: AppSizes.spacingM),
                      MidadTextField(
                        controller: _emailController,
                        label: AppStrings.email.tr(),
                        hint: AppStrings.emailHint.tr(),
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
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
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.done,
                        validator: AppValidators.validateSyrianPhone,
                      ),
                      const SizedBox(height: AppSizes.spacingL),
                      MidadButton(
                        label: AppStrings.saveChanges.tr(),
                        isLoading: widget.isLoading || _saving,
                        onPressed: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
