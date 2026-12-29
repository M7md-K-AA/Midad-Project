import 'package:midad_project/core/constants/app_strings.dart';

enum PaymentMethod {
  cashOnDelivery,
  mtn,
  syriatel;

  String get labelKey {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return AppStrings.paymentCash;
      case PaymentMethod.mtn:
        return AppStrings.paymentMtn;
      case PaymentMethod.syriatel:
        return AppStrings.paymentSyriatel;
    }
  }

  bool get requiresWalletPhone =>
      this == PaymentMethod.mtn || this == PaymentMethod.syriatel;

  String get walletHintKey {
    switch (this) {
      case PaymentMethod.mtn:
        return AppStrings.walletNumberHintMtn;
      case PaymentMethod.syriatel:
        return AppStrings.walletNumberHintSyriatel;
      case PaymentMethod.cashOnDelivery:
        return '';
    }
  }

  String get apiValue {
    switch (this) {
      case PaymentMethod.cashOnDelivery:
        return 'cash';
      case PaymentMethod.mtn:
        return 'mtn';
      case PaymentMethod.syriatel:
        return 'syriatel';
    }
  }
}
