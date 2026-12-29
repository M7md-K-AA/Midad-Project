import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/auth/widgets/otp_input.dart';

/// The flow that opened the OTP screen.
enum OtpPurpose { register, forgotPassword }

/// Arguments for [AppRoutes.otp].
class OtpPageArgs {
  final String? phone;
  final OtpPurpose purpose;

  const OtpPageArgs({
    this.phone,
    this.purpose = OtpPurpose.forgotPassword,
  });
}

class OtpPage extends StatefulWidget {
  /// Phone number that received the code (shown masked when provided).
  final String? phone;

  /// Which flow opened this screen. Controls the post-verify navigation.
  final OtpPurpose purpose;

  /// BLoC-ready hook. Return `true` on success, `false` on invalid code.
  /// When null, a valid code navigates to [AppRoutes.resetPassword].
  final Future<bool> Function(String code)? onVerify;

  /// BLoC-ready hook for resending the code.
  final VoidCallback? onResend;

  /// External loading flag (e.g. from a BLoC state).
  final bool isLoading;

  const OtpPage({
    super.key,
    this.phone,
    this.purpose = OtpPurpose.forgotPassword,
    this.onVerify,
    this.onResend,
    this.isLoading = false,
  });

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  static const int _resendSeconds = 60;

  String _code = '';
  String? _errorText;
  bool _submitting = false;
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _maskedPhone {
    final phone = widget.phone?.trim() ?? '';
    if (phone.length < 7) return phone;
    return '${phone.substring(0, 4)} *** ${phone.substring(phone.length - 3)}';
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    final validationError = AppValidators.validateOtp(
      _code,
      length: AppSizes.otpLength,
    );
    if (validationError != null) {
      setState(() => _errorText = validationError);
      return;
    }

    final onVerify = widget.onVerify;
    if (onVerify == null) {
      _goNext();
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      final success = await onVerify(_code);
      if (!mounted) return;
      if (success) {
        _goNext();
      } else {
        setState(() => _errorText = AppStrings.wrongOtp.tr());
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _goNext() {
    if (widget.purpose == OtpPurpose.register) {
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
    } else {
      context.pushNamed(AppRoutes.resetPassword);
    }
  }

  void _resend() {
    if (_secondsLeft > 0) return;
    setState(() {
      _code = '';
      _errorText = null;
    });
    widget.onResend?.call();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.colors;
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.pageMargin,
            vertical: AppSizes.spacingL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                showBackButton: true,
                title: AppStrings.otpTitle.tr(),
                subtitle: AppStrings.otpSubtitle.tr(),
              ),
              if (_maskedPhone.isNotEmpty) ...[
                const SizedBox(height: AppSizes.spacingXS),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _maskedPhone,
                    textDirection: ui.TextDirection.ltr,
                    textAlign: TextAlign.start,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.spacingL),
              OtpInput(
                length: AppSizes.otpLength,
                hasError: _errorText != null,
                onChanged: (value) {
                  _code = value;
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              const SizedBox(height: AppSizes.spacingM),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppStrings.resendIn.tr()} $minutes:$seconds',
                      style: textTheme.bodySmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _secondsLeft == 0 ? _resend : null,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                      disabledForegroundColor:
                          colors.onSurfaceVariant.withValues(alpha: 0.5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spacingXS,
                        vertical: AppSizes.spacingXXS,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      AppStrings.resendCode.tr(),
                      style: textTheme.labelLarge?.copyWith(
                        color: _secondsLeft == 0
                            ? colors.primary
                            : colors.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spacingM),
              MidadButton(
                label: AppStrings.verifyCode.tr(),
                onPressed: _verify,
                isLoading: widget.isLoading || _submitting,
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSizes.spacingL),
                _OtpErrorBanner(
                  message: _errorText!,
                  onDismiss: () => setState(() => _errorText = null),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _OtpErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.spacingM,
        AppSizes.spacingS,
        AppSizes.spacingXS,
        AppSizes.spacingS,
      ),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: colors.error, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 20, color: colors.error),
          const SizedBox(width: AppSizes.spacingS),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onDismiss,
            style: TextButton.styleFrom(
              foregroundColor: colors.onErrorContainer,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spacingXS,
                vertical: AppSizes.spacingXXS,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              AppStrings.close.tr(),
              style: textTheme.labelLarge?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
