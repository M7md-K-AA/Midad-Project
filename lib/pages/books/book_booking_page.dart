import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/enums/payment_method.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/app_validators.dart';
import 'package:midad_project/core/helpers/date_formatter.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/manuscript_ornaments.dart';
import 'package:midad_project/core/widgets/midad_button.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_text_field.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/core/widgets/success_page.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class BookBookingPage extends StatefulWidget {
  final List<BookModel>? books;
  final DateTime? pickupDate;

  const BookBookingPage({super.key, this.books, this.pickupDate});

  @override
  State<BookBookingPage> createState() => _BookBookingPageState();
}

class _BookBookingPageState extends State<BookBookingPage> {
  final _walletController = TextEditingController();
  final _walletFormKey = GlobalKey<FormState>();

  late DateTime _pickupDate;
  DateTime? _returnDate;
  PaymentMethod? _paymentMethod;
  String? _submitError;
  bool _submitting = false;

  List<BookModel> get _books =>
      widget.books ?? context.read<CartBloc>().state.items;

  @override
  void initState() {
    super.initState();
    _pickupDate = widget.pickupDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _walletController.dispose();
    super.dispose();
  }

  Future<void> _pickReturnDate() async {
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
    final initialDate = _returnDate != null && _returnDate!.isAfter(firstDate)
        ? _returnDate!
        : firstDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _returnDate = picked;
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
    final error = AppValidators.validateBookingSubmission(
      returnDate: _returnDate,
      paymentMethod: _paymentMethod,
      pickupDate: _pickupDate,
      walletPhone: _walletController.text.trim(),
    );

    if (error != null) {
      final method = _paymentMethod;
      final isWalletError =
          method != null && method.requiresWalletPhone && _returnDate != null;
      setState(() => _submitError = error);
      if (isWalletError) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _walletFormKey.currentState?.validate();
        });
      }
      MidadSnackBar.showError(context, error);
      return;
    }

    if (_books.isEmpty) {
      MidadSnackBar.showError(context, AppStrings.cartEmpty.tr());
      return;
    }

    setState(() => _submitting = true);
    final paymentMethod = _paymentMethod!;
    final walletPhone = _walletController.text.trim();
    context.read<BorrowingsBloc>().add(
      CreateBorrowOrderEvent(
        CreateBorrowOrderRequestModel(
          location: AppStrings.pickupLocationValue.tr(),
          paymentInfo: paymentMethod.requiresWalletPhone
              ? '${paymentMethod.apiValue}:$walletPhone'
              : paymentMethod.apiValue,
          items: [
            for (final book in _books)
              CreateBorrowOrderItemRequestModel(
                bookId: book.id,
                dueDate: _returnDate!,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final books = _books;

    return BlocConsumer<BorrowingsBloc, BorrowingsState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state is BorrowingsCreateSuccess) {
          _submitting = false;
          context.read<CartBloc>().add(const ClearCart());
          context.pushNamedAndRemoveUntil(
            AppRoutes.success,
            arguments: SuccessPageArgs(
              title: AppStrings.successBookingTitle.tr(),
              subtitle: AppStrings.successBookingSubtitle.tr(),
              buttonLabel: AppStrings.goToBorrowings.tr(),
              nextRoute: AppRoutes.myBorrowings,
              icon: Icons.event_available_rounded,
            ),
          );
        } else if (state is BorrowingsError) {
          setState(() {
            _submitError = state.message;
            _submitting = false;
          });
          MidadSnackBar.showError(context, state.message);
        }
      },
      builder: (context, state) => ParchmentScaffold(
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
                            decoration: AppDecorations.manuscriptCard(context),
                            child: Row(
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
                                        book.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${book.author} \u2022 '
                                        '${book.category?.name ?? AppStrings.noData.tr()}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSizes.spacingM),

                      // Pickup & return dates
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
                      Row(
                        children: [
                          Expanded(
                            child: _DateTile(
                              label: AppStrings.pickupDate.tr(),
                              value: DateFormatter.formatDisplayDate(
                                context,
                                _pickupDate,
                              ),
                              icon: Icons.calendar_today_rounded,
                            ),
                          ),
                          const SizedBox(width: AppSizes.spacingS),
                          Expanded(
                            child: _DateTile(
                              label: AppStrings.returnDate.tr(),
                              value: _returnDate == null
                                  ? AppStrings.selectReturnDate.tr()
                                  : DateFormatter.formatDisplayDate(
                                      context,
                                      _returnDate!,
                                    ),
                              icon: Icons.event_rounded,
                              isPlaceholder: _returnDate == null,
                              isRequired: true,
                              hasError:
                                  _submitError != null && _returnDate == null,
                              onTap: _pickReturnDate,
                            ),
                          ),
                        ],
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

                      // Pickup location summary card
                      Container(
                        padding: const EdgeInsets.all(AppSizes.spacingM),
                        decoration: AppDecorations.manuscriptCard(context),
                        child: Stack(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 22,
                                  color: colors.secondary,
                                ),
                                const SizedBox(width: AppSizes.spacingS),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.pickupLocationValue.tr(),
                                        style: textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppStrings.pickupHoursValue.tr(),
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            PositionedDirectional(
                              top: 0,
                              end: 0,
                              child: IgnorePointer(
                                child: ManuscriptOrnament(
                                  size: 20,
                                  opacity: 0.28,
                                ),
                              ),
                            ),
                          ],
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
                  isLoading: state is BorrowingsCreating || _submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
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
      decoration:
          AppDecorations.elevatedSurface(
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
