import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midad_project/blocs/blocs.dart';
import 'package:midad_project/core/constants/app_strings.dart';
import 'package:midad_project/core/extensions/context_extensions.dart';
import 'package:midad_project/core/helpers/responsive_helper.dart';
import 'package:midad_project/core/resources/app_sizes.dart';
import 'package:midad_project/core/routing/app_routes.dart';
import 'package:midad_project/core/widgets/book_card.dart';
import 'package:midad_project/core/widgets/midad_states.dart';
import 'package:midad_project/core/widgets/parchment_scaffold.dart';
import 'package:midad_project/models/models.dart';
import 'package:midad_project/pages/auth/widgets/auth_header.dart';
import 'package:midad_project/pages/common/widgets/section_header.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    context.read<FavoritesBloc>().add(const LoadFavoritesEvent());
  }

  void _toggleFavorite(BookModel book) {
    context.read<FavoritesBloc>().add(ToggleFavoriteEvent(book));
  }

  void _openBook(BookModel book) {
    context.pushNamed(AppRoutes.bookDetails, arguments: book);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FavoritesBloc, FavoritesState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.errorMessage != null) {
          MidadSnackBar.showError(context, state.errorMessage!);
        } else if (state.feedbackMessage != null) {
          MidadSnackBar.showSuccess(context, state.feedbackMessage!);
        }
      },
      builder: (context, state) => ParchmentScaffold(
        body: Column(
          children: [
            MidadPageHeader(
              title: AppStrings.favorites.tr(),
              leading: MidadBackButton(),
            ),
            Expanded(
              child: state.isLoading && state.favorites.isEmpty
                  ? const MidadLoadingWidget()
                  : state.errorMessage != null && state.favorites.isEmpty
                  ? MidadErrorWidget(
                      message: state.errorMessage!,
                      onRetry: () => context.read<FavoritesBloc>().add(
                        const LoadFavoritesEvent(),
                      ),
                    )
                  : state.favorites.isEmpty
                  ? MidadEmptyWidget(
                      icon: Icons.favorite_border_rounded,
                      title: AppStrings.noFavorites.tr(),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSizes.pagePadding,
                        AppSizes.spacingXS,
                        AppSizes.pagePadding,
                        AppSizes.spacingL,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.favorites.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: ResponsiveHelper.gridCrossAxisCount(
                            context,
                          ),
                          crossAxisSpacing: AppSizes.spacingM,
                          mainAxisSpacing: AppSizes.spacingM,
                          childAspectRatio:
                              ResponsiveHelper.bookGridAspectRatio(context),
                        ),
                        itemBuilder: (context, index) {
                          final book = state.favorites[index];
                          return FittedBox(
                            fit: BoxFit.contain,
                            child: BookCard(
                              title: book.name,
                              author: book.author,
                              coverUrl: null,
                              rating: null,
                              isAvailable: book.isAvailable,
                              isFavorite: state.favoriteIds.contains(book.id),
                              onTap: () => _openBook(book),
                              onFavoriteTap: () => _toggleFavorite(book),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
