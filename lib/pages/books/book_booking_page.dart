import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/enums/payment_method.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/date_formatter.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/models/book_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

/// Booking payload passed to the BLoC-ready [onConfirm] hook.
class BookingRequest {
  final List<Book> books;
  final DateTime pickupDate;
  final String location;
  final Map<String, DateTime> returnDatesByBookId;
  final PaymentMethod paymentMethod;
  final String? walletPhone;

  const BookingRequest({
    required this.books,
    required this.pickupDate,
    required this.location,
    required this.returnDatesByBookId,
    required this.paymentMethod,
    this.walletPhone,
  });
}

class BookBookingPage extends StatefulWidget {
  final List<Book>? books;
  final DateTime? pickupDate;
  final Future<void> Function(BookingRequest request)? onConfirm;
  final bool isLoading;

  const BookBookingPage({
    super.key,
    this.books,
    this.pickupDate,
    this.onConfirm,
    this.isLoading = false,
  });

  @override
  State<BookBookingPage> createState() => _BookBookingPageState();
}

class _BookBookingPageState extends State<BookBookingPage> {
  final _walletController = TextEditingController();
  final _walletFormKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _locationFormKey = GlobalKey<FormState>();

  late DateTime _pickupDate;
  final Map<String, DateTime> _returnDates = {};
  PaymentMethod? _paymentMethod;
  String? _submitError;
  bool _submitting = false;

  List<Book> get _books => widget.books ?? DummyData.cartBooks;

  @override
  void initState() {
    super.initState();
    _pickupDate = widget.pickupDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _walletController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickReturnDate(Book book) async {
    final firstDate = DateTime(
      _pickupDate.year,
      _pickupDate.month,
      _pickupDate.day + 1,
    );
    final lastDate = DateTime(
      _pickupDate.year,
      _pickupDate.month,
      _pickupDate.day + 90,
    );
    final current = _returnDates[book.id];
    final initialDate = current != null && current.isAfter(firstDate)
        ? current
        : firstDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _returnDates[book.id] = picked;
      _submitError = null;
    });
  }

  void _selectPaymentMethod(PaymentMethod method) {
    setState(() {
      _paymentMethod = method;
      _submitError = null;
      if (!method.requiresWalletPhone) {
        _walletController.clear();
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final books = _books;
    final error = AppValidators.validateBookingSubmission(
      location: _locationController.text.trim(),
      returnDates: [for (final book in books) _returnDates[book.id]],
      paymentMethod: _paymentMethod,
      pickupDate: _pickupDate,
      walletPhone: _walletController.text.trim(),
    );

    if (error != null) {
      final method = _paymentMethod;
      final hasAllReturnDates = books.isNotEmpty &&
          books.every((book) =>
              _returnDates[book.id] != null &&
              AppValidators.validateReturnDate(
                    _returnDates[book.id],
                    pickupDate: _pickupDate,
                  ) ==
                  null);
      final isWalletError = method != null &&
          method.requiresWalletPhone &&
          hasAllReturnDates &&
          _locationController.text.trim().isNotEmpty;
      final isLocationError =
          AppValidators.validateRequired(_locationController.text) != null;
      setState(() => _submitError = error);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (isLocationError) _locationFormKey.currentState?.validate();
        if (isWalletError) _walletFormKey.currentState?.validate();
      });
      MidadSnackBar.showError(context, error);
      return;
    }

    final request = BookingRequest(
      books: books,
      pickupDate: _pickupDate,
      location: _locationController.text.trim(),
      returnDatesByBookId: Map<String, DateTime>.unmodifiable(_returnDates),
      paymentMethod: _paymentMethod!,
      walletPhone: _paymentMethod!.requiresWalletPhone
          ? _walletController.text.trim()
          : null,
    );

    final onConfirm = widget.onConfirm;
    if (onConfirm == null) {
      context.pushNamedAndRemoveUntil(
        AppRoutes.success,
        arguments: SuccessPageArgs(
          title: AppStrings.successBookingTitle.tr(),
          subtitle: AppStrings.successBookingSubtitle.tr(),
          buttonLabel: AppStrings.goToHome.tr(),
          nextRoute: AppRoutes.mainShell,
          icon: Icons.event_available_rounded,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await onConfirm(request);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final books = _books;

    return ParchmentScaffold(
      body: ResponsiveHelper.constrainForm(
        maxWidth: 560,
        child: Column(
          children: [
            MidadPageHeader(
              title: AppStrings.bookingTitle.tr(),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Selected volumes
                    SectionHeader(
                      title: AppStrings.selectedVolumes.tr(
                        args: ['${books.length}'],
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacingXS),
                    for (final book in books)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.spacingXS,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(AppSizes.spacingS),
                          decoration:
                              AppDecorations.manuscriptCard(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusXS / 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      size: 18,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: AppSizes.spacingS),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${book.author} \u2022 '
                                          '${AppStrings.shelf.tr()} ${book.shelf}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.spacingXS),
                              _DateTile(
                                label: AppStrings.returnDate.tr(),
                                value: _returnDates[book.id] == null
                                    ? AppStrings.selectReturnDate.tr()
                                    : DateFormatter.formatDisplayDate(
                                        context,
                                        _returnDates[book.id]!,
                                      ),
                                icon: Icons.event_rounded,
                                isPlaceholder: _returnDates[book.id] == null,
                                isRequired: true,
                                hasError: _submitError != null &&
                                    AppValidators.validateReturnDate(
                                          _returnDates[book.id],
                                          pickupDate: _pickupDate,
                                        ) !=
                                        null,
                                onTap: () => _pickReturnDate(book),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSizes.spacingM),

                    // Pickup date
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.pickupDetails.tr(),
                            style: textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          AppStrings.requiredField.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spacingXS),
                    _DateTile(
                      label: AppStrings.pickupDate.tr(),
                      value: DateFormatter.formatDisplayDate(
                        context,
                        _pickupDate,
                      ),
                      icon: Icons.calendar_today_rounded,
                    ),
                    const SizedBox(height: AppSizes.spacingL),

                    // Payment method
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.paymentMethod.tr(),
                            style: textTheme.titleLarge,
                          ),
                        ),
                        Icon(
                          Icons.payments_outlined,
                          size: 20,
                          color: colors.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spacingXS),
                    for (final method in PaymentMethod.values)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.spacingXS,
                        ),
                        child: _PaymentOption(
                          method: method,
                          selected: _paymentMethod == method,
                          onTap: () => _selectPaymentMethod(method),
                        ),
                      ),

                    if (_paymentMethod != null &&
                        _paymentMethod!.requiresWalletPhone) ...[
                      const SizedBox(height: AppSizes.spacingXS),
                      Form(
                        key: _walletFormKey,
                        child: MidadTextField(
                          controller: _walletController,
                          label: AppStrings.walletNumber.tr(),
                          hint: _paymentMethod!.walletHintKey.tr(),
                          prefixIcon: Icons.account_balance_wallet_outlined,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (value) => _paymentMethod == null
                              ? null
                              : AppValidators.validateWalletPhone(
                                  value,
                                  _paymentMethod!,
                                ),
                          onChanged: (_) {
                            if (_submitError != null) {
                              setState(() => _submitError = null);
                              _walletFormKey.currentState?.validate();
                            }
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSizes.spacingM),

                    // Delivery / pickup location
                    Form(
                      key: _locationFormKey,
                      child: MidadTextField(
                        controller: _locationController,
                        label: AppStrings.location.tr(),
                        hint: AppStrings.locationHint.tr(),
                        prefixIcon: Icons.location_on_outlined,
                        validator: AppValidators.validateRequired,
                        onChanged: (_) {
                          if (_submitError != null) {
                            setState(() => _submitError = null);
                            _locationFormKey.currentState?.validate();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSizes.pagePadding,
                AppSizes.spacingXS,
                AppSizes.pagePadding,
                AppSizes.spacingM,
              ),
              child: MidadButton(
                label: AppStrings.confirmBooking.tr(),
                icon: Icons.check_circle_outline_rounded,
                isLoading: widget.isLoading || _submitting,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;
  final bool isRequired;
  final bool hasError;
  final VoidCallback? onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.icon,
    this.isPlaceholder = false,
    this.isRequired = false,
    this.hasError = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    final tile = Container(
      padding: const EdgeInsets.all(AppSizes.spacingS),
      decoration: AppDecorations.elevatedSurface(
        context,
        radius: AppSizes.radiusS,
      ).copyWith(
        border: Border.all(
          color: hasError
              ? colors.error
              : context.isDark
                  ? colors.outlineVariant
                  : colors.secondary.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRequired ? '$label *' : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: isRequired ? colors.error : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSizes.spacingXXS),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: isPlaceholder ? colors.onSurfaceVariant : null,
                    fontWeight: isPlaceholder ? FontWeight.w400 : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spacingXXS),
              Icon(icon, size: 18, color: colors.secondary),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return tile;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: tile,
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  IconData get _icon => method == PaymentMethod.cashOnDelivery
      ? Icons.payments_outlined
      : Icons.account_balance_wallet_outlined;

  String get _subtitleKey => method == PaymentMethod.cashOnDelivery
      ? AppStrings.paymentCashSubtitle
      : AppStrings.paymentWalletSubtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;

    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        side: BorderSide(
          color: selected
              ? colors.primary
              : context.isDark
                  ? colors.outlineVariant
                  : colors.secondary.withValues(alpha: 0.40),
          width: selected ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spacingS),
          child: Row(
            children: [
              Icon(
                _icon,
                size: 22,
                color: selected ? colors.primary : colors.secondary,
              ),
              const SizedBox(width: AppSizes.spacingS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.labelKey.tr(),
                      style: textTheme.titleSmall?.copyWith(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitleKey.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.spacingXS),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colors.primary : null,
                  border: Border.all(
                    color: selected ? colors.primary : colors.outline,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: colors.onPrimary,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
