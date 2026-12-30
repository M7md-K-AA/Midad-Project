import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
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
import 'package:midad_project/models/borrowing_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class MyBorrowingsPage extends StatefulWidget {
  final List<Borrowing>? borrowings;

  const MyBorrowingsPage({super.key, this.borrowings});

  @override
  State<MyBorrowingsPage> createState() => _MyBorrowingsPageState();
}

class _MyBorrowingsPageState extends State<MyBorrowingsPage> {
  int _tabIndex = 0;

  List<Borrowing> get _all => widget.borrowings ?? DummyData.borrowings();

  List<Borrowing> _itemsFor(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return _all
            .where((item) => item.status == BorrowingStatus.preparing)
            .toList();
      case 1:
        return _all
            .where((item) => item.status == BorrowingStatus.shipped)
            .toList();
      default:
        return _all
            .where((item) => item.status == BorrowingStatus.received)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final items = _itemsFor(_tabIndex);
    final tabLabels = [
      AppStrings.tabPreparing.tr(),
      AppStrings.tabShipped.tr(),
      AppStrings.tabReceived.tr(),
    ];

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.myBorrowings.tr(),
            leading: MidadBackButton(),
          ),
          // Tab bar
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
                                  : colors.outlineVariant.withValues(alpha: 0),
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          '${tabLabels[i]} (${_itemsFor(i).length})',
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
            child: items.isEmpty
                ? MidadEmptyWidget(
                    icon: Icons.library_books_outlined,
                    title: AppStrings.noBorrowings.tr(),
                  )
                : ListView.separated(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSizes.pagePadding,
                      AppSizes.spacingM,
                      AppSizes.pagePadding,
                      AppSizes.spacingL,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSizes.spacingS),
                    itemBuilder: (context, index) =>
                        _BorrowingCard(borrowing: items[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BorrowingCard extends StatelessWidget {
  final Borrowing borrowing;

  const _BorrowingCard({required this.borrowing});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final book = borrowing.book;

    return InkWell(
      onTap: () =>
          context.pushNamed(AppRoutes.bookDetails, arguments: book),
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
              clipBehavior: Clip.antiAlias,
              child: book.coverUrl != null && book.coverUrl!.isNotEmpty
                  ? Image.network(
                      book.coverUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.menu_book_rounded,
                        size: 24,
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  : Icon(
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
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSizes.spacingXXS),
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
    final status = borrowing.status;

    String? info;
    if (status == BorrowingStatus.received && borrowing.returnedDate != null) {
      info = AppStrings.returnedOn.tr(
        args: [
          DateFormatter.formatDisplayDate(context, borrowing.returnedDate!),
        ],
      );
    } else if (borrowing.dueDate != null) {
      info = AppStrings.dueOn.tr(
        args: [
          DateFormatter.formatDisplayDate(context, borrowing.dueDate!),
        ],
      );
    }

    return [
      if (info != null) ...[
        Text(info, style: textTheme.bodySmall),
        const SizedBox(height: AppSizes.spacingXS),
      ],
      MidadStatusLabel(
        label: status.labelKey.tr(),
        tone: status == BorrowingStatus.preparing
            ? MidadStatusTone.warning
            : MidadStatusTone.success,
      ),
    ];
  }
}
