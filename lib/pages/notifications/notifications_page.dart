import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/date_formatter.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/theme/app_decorations.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/app_notification_model.dart';
import 'package:midad_project/models/dummy_data.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class NotificationsPage extends StatefulWidget {
  final List<AppNotification> notifications;
  final VoidCallback? onMarkAllRead;

  const NotificationsPage({
    super.key,
    List<AppNotification>? notifications,
    this.onMarkAllRead,
  }) : notifications = notifications ?? const [],
      _useDummy = notifications == null;

  final bool _useDummy;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final Set<int> _readIndexes = {};

  List<AppNotification> get _items {
    // Keep the list from DummyData when none is passed.
    return widget._useDummy ? DummyData.notifications() : widget.notifications;
  }

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _readIndexes.add(i);
      }
    });
    widget.onMarkAllRead?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final items = _items;
    final todayItems = <int>[];
    final earlierItems = <int>[];
    for (var i = 0; i < items.length; i++) {
      if (items[i].isToday) {
        todayItems.add(i);
      } else {
        earlierItems.add(i);
      }
    }

    return ParchmentScaffold(
      body: Column(
        children: [
          MidadPageHeader(
            title: AppStrings.notifications.tr(),
            leading: MidadBackButton(),
            trailing: TextButton(
              onPressed: _markAllRead,
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spacingXS,
                  vertical: AppSizes.spacingXXS,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                AppStrings.markRead.tr(),
                style: textTheme.labelLarge?.copyWith(color: colors.primary),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? MidadEmptyWidget(
                    icon: Icons.notifications_none_rounded,
                    title: AppStrings.noNotifications.tr(),
                  )
                : ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSizes.pagePadding,
                      AppSizes.spacingXS,
                      AppSizes.pagePadding,
                      AppSizes.spacingL,
                    ),
                    children: [
                      if (todayItems.isNotEmpty) ...[
                        _SectionLabel(label: AppStrings.today.tr()),
                        for (final index in todayItems)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSizes.spacingS,
                            ),
                            child: _NotificationCard(
                              item: items[index],
                              isRead: _readIndexes.contains(index),
                            ),
                          ),
                      ],
                      if (earlierItems.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.spacingS),
                        _SectionLabel(label: AppStrings.earlier.tr()),
                        for (final index in earlierItems)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSizes.spacingS,
                            ),
                            child: _NotificationCard(
                              item: items[index],
                              isRead: _readIndexes.contains(index),
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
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
  final AppNotification item;
  final bool isRead;

  const _NotificationCard({required this.item, required this.isRead});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final accent = item.isToday ? colors.primary : colors.secondary;

    return Container(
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
              item.icon,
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
                        item.titleKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSizes.spacingXS),
                    Text(
                      _timeLabel(context),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.spacingXXS),
                Text(
                  item.bodyKey.tr(),
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeLabel(BuildContext context) {
    if (item.timeKey != null) return item.timeKey!.tr();
    if (item.date != null) {
      return DateFormatter.formatDisplayDate(context, item.date!);
    }
    return '';
  }
}
