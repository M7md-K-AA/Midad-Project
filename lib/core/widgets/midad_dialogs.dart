import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/widgets/midad_button.dart';

class MidadDialogs {
  MidadDialogs._();

  /// Reusable M3 Confirmation Dialog (e.g., Logout, Cancel Borrowing).
  static Future<bool?> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel ?? AppStrings.cancel.tr()),
          ),
          const SizedBox(width: AppSizes.spacingXS),
          MidadButton(
            label: confirmLabel ?? AppStrings.confirm.tr(),
            width: 120,
            height: 44,
            variant: isDestructive
                ? MidadButtonVariant.danger
                : MidadButtonVariant.primary,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
  }

  /// Reusable M3 BottomSheet wrapper (e.g., Search FilterBottomSheet).
  static Future<T?> showMidadBottomSheet<T>(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.pagePadding,
          end: AppSizes.pagePadding,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + AppSizes.spacingL,
        ),
        child: child,
      ),
    );
  }
}
