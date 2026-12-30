import 'package:easy_localization/easy_localization.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/enums/payment_method.dart';

class AppValidators {
  AppValidators._();

  /// Syrian mobile number: 10 digits starting with 093, 094, 095, 096, 098, or 099.
  static final RegExp _syrianPhoneRegex = RegExp(r'^09[345689]\d{7}$');

  /// MTN Syria wallet number: 10 digits starting with 094, 095, or 096.
  static final RegExp _mtnPhoneRegex = RegExp(r'^09[456]\d{7}$');

  /// Syriatel wallet number: 10 digits starting with 093, 098, or 099.
  static final RegExp _syriatelPhoneRegex = RegExp(r'^09[389]\d{7}$');

  static String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.valRequired.tr();
    }
    return null;
  }

  static String? validateSyrianPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.valRequired.tr();
    }
    final cleaned = value.trim();
    if (!_syrianPhoneRegex.hasMatch(cleaned)) {
      return AppStrings.valSyrianPhone.tr();
    }
    return null;
  }

  /// Validates wallet phone number strictly according to the selected company.
  static String? validateWalletPhone(String? value, PaymentMethod method) {
    if (!method.requiresWalletPhone) return null;

    if (value == null || value.trim().isEmpty) {
      return AppStrings.valRequired.tr();
    }
    final cleaned = value.trim();

    if (method == PaymentMethod.mtn && !_mtnPhoneRegex.hasMatch(cleaned)) {
      return AppStrings.valMtnPhone.tr();
    }
    if (method == PaymentMethod.syriatel &&
        !_syriatelPhoneRegex.hasMatch(cleaned)) {
      return AppStrings.valSyriatelPhone.tr();
    }
    return null;
  }

  /// Matches Laravel backend rule: `min:8`.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.valRequired.tr();
    }
    if (value.length < 8) {
      return AppStrings.valPasswordShort.tr();
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return AppStrings.valRequired.tr();
    }
    if (value != original) {
      return AppStrings.valPasswordMismatch.tr();
    }
    return null;
  }

  static String? validateOtp(String? value, {int length = 6}) {
    if (value == null || value.trim().length != length) {
      return AppStrings.valOtpInvalid.tr();
    }
    return null;
  }

  static String? validateReturnDate(
    DateTime? returnDate, {
    DateTime? pickupDate,
  }) {
    if (returnDate == null) {
      return AppStrings.valReturnDateRequired.tr();
    }
    final reference = pickupDate ?? DateTime.now();
    final refDay = DateTime(reference.year, reference.month, reference.day);
    final retDay = DateTime(returnDate.year, returnDate.month, returnDate.day);
    if (!retDay.isAfter(refDay)) {
      return AppStrings.valReturnDateInvalid.tr();
    }
    return null;
  }

  /// Master guard for BookBookingPage before allowing a borrow request submission.
  /// Returns null if valid, or a localized error message otherwise.
  static String? validateBookingSubmission({
    required String? location,
    required List<DateTime?> returnDates,
    required PaymentMethod? paymentMethod,
    DateTime? pickupDate,
    String? walletPhone,
  }) {
    final locationError = validateRequired(location);
    if (locationError != null) return locationError;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pickupDay = pickupDate == null
        ? today
        : DateTime(pickupDate.year, pickupDate.month, pickupDate.day);
    final reference = pickupDay.isAfter(today) ? pickupDay : today;

    if (returnDates.isEmpty) {
      return AppStrings.valReturnDateRequired.tr();
    }
    for (final returnDate in returnDates) {
      final dateError = validateReturnDate(returnDate, pickupDate: reference);
      if (dateError != null) return dateError;
    }

    if (paymentMethod == null) {
      return AppStrings.valPaymentMethodRequired.tr();
    }

    if (paymentMethod.requiresWalletPhone) {
      return validateWalletPhone(walletPhone, paymentMethod);
    }

    return null;
  }
}