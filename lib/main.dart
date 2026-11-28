import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'common/cubits/address/address_cubit.dart';
import 'common/cubits/auth/auth_cubit.dart';
import 'common/cubits/cart/cart_cubit.dart';
import 'common/cubits/favorites/favorites_cubit.dart';
import 'common/cubits/review/review_cubit.dart';
import 'common/cubits/search_history/search_history_cubit.dart';
import 'common/cubits/user/user_cubit.dart';
import 'common/models/user_model.dart';
import 'core/constants/app_sizes.dart';
import 'core/constants/app_texts.dart';
import 'core/constants/app_themes.dart';
import 'core/navigation/pager.dart';
import 'core/utils/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Onboarding flag, accounts, session and favourites are read on start.
  await LocalStorage.init();
  runApp(const GroceryApp());
}

class GroceryApp extends StatelessWidget {
  const GroceryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(AppSizes.designWidth, AppSizes.designHeight),
      minTextAdapt: true,
      splitScreenMode: true,
      // Session, profile, cart, addresses, favourites, reviews and recent
      // searches are read and written from many routes, so they sit above
      // the navigator.
      builder: (_, _) => BlocProvider(
        create: (_) => AuthCubit(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => CartCubit()),
            BlocProvider(create: (_) => AddressCubit()),
            // Start from the signed-in account's profile, if any.
            BlocProvider(create: (c) => UserCubit(c.read<AuthCubit>().state.current?.user)),
            BlocProvider(create: (_) => FavoritesCubit()),
            BlocProvider(create: (_) => ReviewCubit()),
            BlocProvider(create: (_) => SearchHistoryCubit()),
          ],
          child: MaterialApp(
            title: AppTexts.appName,
            debugShowCheckedModeBanner: false,
            theme: AppThemes.light,
            home: Pager.splash,
            onUnknownRoute: (_) => MaterialPageRoute(builder: (_) => Pager.error()),
            builder: (context, child) => BlocListener<UserCubit, UserModel>(
              // Profile edits are saved to the signed-in account.
              listener: (context, user) => context.read<AuthCubit>().saveProfile(user),
              child: GestureDetector(
                // Tapping anywhere outside a text field closes the keyboard.
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
