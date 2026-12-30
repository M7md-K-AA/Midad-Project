import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/date_formatter.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsBloc>().add(const LoadNotificationsEvent());
  }

  void _openNotification(NotificationModel item) {
    context.read<NotificationsBloc>().add(MarkNotificationReadEvent(item.id));
    if (item.data.orderId != null) {
      context.pushNamed(AppRoutes.myBorrowings);
      return;
    }
    final bookId = item.data.bookId;
    if (bookId == null) return;
    for (final book in context.read<BooksBloc>().state.books) {
      if (book.id == bookId) {
        context.pushNamed(AppRoutes.bookDetails, arguments: book);
        return;
      }
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<NotificationsBloc>();
    final completed = bloc.stream
        .skipWhile((state) => !state.isLoading)
        .firstWhere((state) => !state.isLoading);
    bloc.add(const LoadNotificationsEvent());
    await completed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsBloc, NotificationsState>(
      listener: (context, state) {
        if (state.errorMessage == null ||
            ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        MidadSnackBar.showError(context, state.errorMessage!);
      },
      builder: (context, state) {
        final items = state.notifications;
        final todayItems = <NotificationModel>[];
        final earlierItems = <NotificationModel>[];
        final now = DateTime.now();
        for (final item in items) {
          final createdAt = item.createdAt;
          if (createdAt != null &&
              createdAt.year == now.year &&
              createdAt.month == now.month &&
              createdAt.day == now.day) {
            todayItems.add(item);
          } else {
            earlierItems.add(item);
          }
        }

        return ParchmentScaffold(
          body: Column(
            children: [
              MidadPageHeader(
                title: AppStrings.notifications.tr(),
                leading: MidadBackButton(),
                trailing: TextButton(
                  onPressed:
                      state.isMarkingAllRead ||
                          state.unreadNotifications.isEmpty
                      ? null
                      : () => context.read<NotificationsBloc>().add(
                          const MarkAllNotificationsReadEvent(),
                        ),
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spacingXS,
                      vertical: AppSizes.spacingXXS,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppStrings.markRead.tr(),
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: state.isLoading && items.isEmpty
                    ? const MidadLoadingWidget()
                    : state.errorMessage != null && items.isEmpty
                    ? MidadErrorWidget(
                        message: state.errorMessage!,
                        onRetry: () => context.read<NotificationsBloc>().add(
                          const LoadNotificationsEvent(),
                        ),
                      )
                    : items.isEmpty
                    ? MidadEmptyWidget(
                        icon: Icons.notifications_none_rounded,
                        title: AppStrings.noNotifications.tr(),
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            AppSizes.pagePadding,
                            AppSizes.spacingXS,
                            AppSizes.pagePadding,
                            AppSizes.spacingL,
                          ),
                          children: [
                            if (todayItems.isNotEmpty) ...[
                              _SectionLabel(label: AppStrings.today.tr()),
                              for (final item in todayItems)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.spacingS,
                                  ),
                                  child: _NotificationCard(
                                    item: item,
                                    onTap: () => _openNotification(item),
                                  ),
                                ),
                            ],
                            if (earlierItems.isNotEmpty) ...[
                              const SizedBox(height: AppSizes.spacingS),
                              _SectionLabel(label: AppStrings.earlier.tr()),
                              for (final item in earlierItems)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.spacingS,
                                  ),
                                  child: _NotificationCard(
                                    item: item,
                                    onTap: () => _openNotification(item),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spacingXS),
      child: Text(label, style: context.textTheme.bodySmall),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel item;
  final VoidCallback onTap;

  const _NotificationCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final isRead = item.isRead;
    final accent = item.isReturnReminder ? colors.primary : colors.secondary;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.spacingM),
          decoration: AppDecorations.manuscriptCard(context),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isRead
                      ? colors.surfaceContainerHigh
                      : accent.withValues(alpha: context.isDark ? 0.18 : 0.12),
                ),
                child: Icon(
                  item.isReturnReminder
                      ? Icons.event_available_outlined
                      : Icons.notifications_outlined,
                  size: 20,
                  color: isRead ? colors.onSurfaceVariant : accent,
                ),
              ),
              const SizedBox(width: AppSizes.spacingS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.data.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spacingXS),
                        Text(_timeLabel(context), style: textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: AppSizes.spacingXXS),
                    Text(item.data.message, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeLabel(BuildContext context) {
    final createdAt = item.createdAt;
    return createdAt == null
        ? ''
        : DateFormatter.formatDisplayDate(context, createdAt);
  }
}
