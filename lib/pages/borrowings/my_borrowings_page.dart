import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/enums/borrowing_status.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/date_formatter.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/midad_status_label.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class MyBorrowingsPage extends StatefulWidget {
  const MyBorrowingsPage({super.key});

  @override
  State<MyBorrowingsPage> createState() => _MyBorrowingsPageState();
}

class _MyBorrowingsPageState extends State<MyBorrowingsPage> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<BorrowingsBloc>().add(const LoadBorrowingsEvent());
  }

  List<_BorrowingEntry> _itemsFor(List<BorrowOrderModel> orders, int tabIndex) {
    return [
      for (final order in orders)
        for (final item in order.items)
          if (_tabFor(order) == tabIndex)
            _BorrowingEntry(order: order, item: item),
    ];
  }

  int _tabFor(BorrowOrderModel order) {
    switch (order.status) {
      case BorrowOrderStatus.preparing:
        return 0;
      case BorrowOrderStatus.shipped:
        return 1;
      case BorrowOrderStatus.received:
        return 2;
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<BorrowingsBloc>();
    final completed = bloc.stream
        .skipWhile((state) => state is! BorrowingsLoading)
        .firstWhere((state) => state is! BorrowingsLoading);
    bloc.add(const LoadBorrowingsEvent());
    await completed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final tabLabels = [
      AppStrings.tabPending.tr(),
      AppStrings.tabActive.tr(),
      AppStrings.tabReturned.tr(),
    ];

    return BlocBuilder<BorrowingsBloc, BorrowingsState>(
      builder: (context, state) {
        final orders = state is BorrowingsLoaded
            ? state.orders
            : const <BorrowOrderModel>[];
        final tabItems = [
          _itemsFor(orders, 0),
          _itemsFor(orders, 1),
          _itemsFor(orders, 2),
        ];
        return ParchmentScaffold(
          body: Column(
            children: [
              MidadPageHeader(
                title: AppStrings.myBorrowings.tr(),
                leading: MidadBackButton(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.pagePadding,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < tabLabels.length; i++)
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(() => _tabIndex = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.spacingS,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: i == _tabIndex
                                      ? colors.primary
                                      : colors.outlineVariant.withValues(
                                          alpha: 0,
                                        ),
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Text(
                              '${tabLabels[i]} (${tabItems[i].length})',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelLarge?.copyWith(
                                color: i == _tabIndex
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: state is BorrowingsLoading
                    ? const MidadLoadingWidget()
                    : state is BorrowingsError
                    ? MidadErrorWidget(
                        message: state.message,
                        onRetry: () => context.read<BorrowingsBloc>().add(
                          const LoadBorrowingsEvent(),
                        ),
                      )
                    : state is BorrowingsLoaded && tabItems[_tabIndex].isEmpty
                    ? MidadEmptyWidget(
                        icon: Icons.library_books_outlined,
                        title: AppStrings.noBorrowings.tr(),
                      )
                    : state is BorrowingsLoaded
                    ? RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            AppSizes.pagePadding,
                            AppSizes.spacingM,
                            AppSizes.pagePadding,
                            AppSizes.spacingL,
                          ),
                          itemCount: tabItems[_tabIndex].length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSizes.spacingS),
                          itemBuilder: (context, index) =>
                              _BorrowingCard(entry: tabItems[_tabIndex][index]),
                        ),
                      )
                    : const MidadLoadingWidget(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BorrowingEntry {
  final BorrowOrderModel order;
  final BorrowOrderItemModel item;

  const _BorrowingEntry({required this.order, required this.item});
}

class _BorrowingCard extends StatelessWidget {
  final _BorrowingEntry entry;

  const _BorrowingCard({required this.entry});

  BorrowingStatus get _status {
    switch (entry.order.status) {
      case BorrowOrderStatus.preparing:
        return BorrowingStatus.pending;
      case BorrowOrderStatus.shipped:
        final dueDate = entry.item.dueDate;
        if (dueDate != null &&
            DateUtils.dateOnly(
              dueDate,
            ).isBefore(DateUtils.dateOnly(DateTime.now()))) {
          return BorrowingStatus.overdue;
        }
        return BorrowingStatus.active;
      case BorrowOrderStatus.received:
        return BorrowingStatus.returned;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final book = entry.item.book;

    return InkWell(
      onTap: book == null
          ? null
          : () => context.pushNamed(AppRoutes.bookDetails, arguments: book),
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.spacingS),
        decoration: AppDecorations.manuscriptCard(context),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 76,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppSizes.radiusXS),
                border: Border.all(
                  color: context.isDark
                      ? colors.outlineVariant
                      : colors.secondary.withValues(alpha: 0.30),
                ),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 24,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: AppSizes.spacingS),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book?.name ?? AppStrings.noData.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  if (book != null) ...[
                    const SizedBox(height: AppSizes.spacingXXS),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppSizes.spacingXS),
                  ..._buildBodyLines(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildBodyLines(BuildContext context) {
    final textTheme = context.textTheme;
    final status = _status;
    final dueDate = entry.item.dueDate;

    if (status == BorrowingStatus.pending) {
      return [
        Text(AppStrings.statusPending.tr(), style: textTheme.bodySmall),
        const SizedBox(height: AppSizes.spacingXS),
        MidadStatusLabel(label: AppStrings.readyForPickupBadge.tr()),
      ];
    }

    if (status == BorrowingStatus.returned) {
      final returnedAt = entry.item.updatedAt ?? entry.order.updatedAt;
      final date = returnedAt == null
          ? AppStrings.statusReturned.tr()
          : AppStrings.returnedOn.tr(
              args: [DateFormatter.formatDisplayDate(context, returnedAt)],
            );
      return [
        Text(date, style: textTheme.bodySmall),
        const SizedBox(height: AppSizes.spacingXS),
        MidadStatusLabel(label: AppStrings.returnedOnTimeBadge.tr()),
      ];
    }

    final dueText = dueDate == null
        ? AppStrings.unavailable.tr()
        : AppStrings.dueOn.tr(
            args: [DateFormatter.formatDisplayDate(context, dueDate)],
          );
    final isOverdue = status == BorrowingStatus.overdue;
    return [
      Text(dueText, style: textTheme.bodySmall),
      const SizedBox(height: AppSizes.spacingXS),
      MidadStatusLabel(
        label: isOverdue
            ? BorrowingStatus.overdue.labelKey.tr()
            : AppStrings.activeLoanBadge.tr(),
        tone: isOverdue ? MidadStatusTone.error : MidadStatusTone.success,
      ),
    ];
  }
}
