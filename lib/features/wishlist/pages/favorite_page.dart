import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../common/cubits/cart/cart_extension.dart';
import '../../../common/cubits/favorites/favorites_cubit.dart';
import '../../../common/models/product_model.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../../common/widgets/custom_empty_state.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_texts.dart';
import '../../../core/navigation/go.dart';
import '../../../core/navigation/pager.dart';
import '../widgets/favorite_tile.dart';

/// "My Favorite List" (Save tab): everything liked with the heart on
/// Product / Pack Details, newest first. `onBack` lets the shell switch tabs.
class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<FavoritesCubit>().state;
    return Scaffold(
      appBar: CustomAppBar(
        title: AppTexts.myFavoriteList,
        showBack: onBack != null,
        onBack: onBack,
      ),
      body: items.isEmpty
          ? CustomEmptyState(
              illustration: SvgPicture.asset(AppAssets.emptyCart, width: 160.r),
              title: AppTexts.emptyWishlist,
              subtitle: AppTexts.emptyWishlistSubtitle,
            )
          : ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.pagePadding.w),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final ProductModel p = items[i];
                return FavoriteTile(
                  key: ValueKey(p.id),
                  product: p,
                  onTap: () => Go.to(context, Pager.productDetails(p)),
                  onDelete: () => context.read<FavoritesCubit>().remove(p),
                  onAddToCart: () => context.addToCart(p),
                );
              },
            ),
    );
  }
}
