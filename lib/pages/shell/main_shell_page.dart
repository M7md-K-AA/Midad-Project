import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/pages/cart/cart_page.dart';
import 'package:midad_project/pages/home/home_page.dart';
import 'package:midad_project/pages/profile/profile_page.dart';
import 'package:midad_project/pages/search/search_page.dart';

class MainShellPage extends StatefulWidget {
  final int initialIndex;

  const MainShellPage({super.key, this.initialIndex = 0});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
    context.read<BooksBloc>().add(const LoadHomeCatalogEvent());
    context.read<FavoritesBloc>().add(const LoadFavoritesEvent());
    context.read<NotificationsBloc>().add(const LoadNotificationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderColor = context.isDark
        ? colors.outlineVariant
        : colors.secondary.withValues(alpha: 0.40);

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) => ParchmentScaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            HomePage(
              embedded: true,
              onSearchTap: () => setState(() => _currentIndex = 1),
            ),
            const SearchPage(embedded: true),
            const CartPage(embedded: true),
            const ProfilePage(embedded: true),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            border: Border(top: BorderSide(color: borderColor, width: 1)),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentIndex = index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: AppStrings.navHome.tr(),
              ),
              NavigationDestination(
                icon: const Icon(Icons.search_rounded),
                selectedIcon: const Icon(Icons.search_rounded),
                label: AppStrings.navSearch.tr(),
              ),
              NavigationDestination(
                icon: _CartIcon(
                  count: cartState.count,
                  icon: Icons.shopping_bag_outlined,
                ),
                selectedIcon: _CartIcon(
                  count: cartState.count,
                  icon: Icons.shopping_bag_rounded,
                ),
                label: AppStrings.navCart.tr(),
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: AppStrings.navProfile.tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartIcon extends StatelessWidget {
  final int count;
  final IconData icon;

  const _CartIcon({required this.count, required this.icon});

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon);
    if (count <= 0) return iconWidget;

    final colors = context.colors;
    return Badge(
      label: Text(
        '$count',
        style: context.textTheme.bodySmall?.copyWith(
          color: colors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: colors.primary,
      child: iconWidget,
    );
  }
}
