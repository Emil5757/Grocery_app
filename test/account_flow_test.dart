import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_app/common/cubits/address/address_cubit.dart';
import 'package:grocery_app/common/cubits/auth/auth_cubit.dart';
import 'package:grocery_app/common/cubits/cart/cart_cubit.dart';
import 'package:grocery_app/common/cubits/favorites/favorites_cubit.dart';
import 'package:grocery_app/common/cubits/review/review_cubit.dart';
import 'package:grocery_app/common/cubits/search_history/search_history_cubit.dart';
import 'package:grocery_app/common/cubits/user/user_cubit.dart';
import 'package:grocery_app/common/data/product_data.dart';
import 'package:grocery_app/common/data/user_data.dart';
import 'package:grocery_app/core/constants/app_durations.dart';
import 'package:grocery_app/core/constants/app_themes.dart';
import 'package:grocery_app/core/navigation/pager.dart';
import 'package:grocery_app/core/utils/local_storage.dart';
import 'package:grocery_app/features/auth/data/models/sign_up_model.dart';
import 'package:grocery_app/features/main/pages/main_page.dart';
import 'package:grocery_app/features/onboarding/pages/onboarding_page.dart';
import 'package:grocery_app/features/auth/pages/welcome_page.dart';
import 'package:grocery_app/features/support/data/models/support_content_model.dart';

class _App {
  _App() : auth = AuthCubit() {
    user = UserCubit(auth.state.current?.user);
  }

  final AuthCubit auth;
  late final UserCubit user;
  final favorites = FavoritesCubit();
}

Future<_App> _pump(WidgetTester tester, Widget page, [_App? app]) async {
  final a = app ?? _App();
  tester.view
    ..physicalSize = const Size(1242, 2688)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(414, 896),
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: a.auth),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => AddressCubit()),
          BlocProvider.value(value: a.user),
          BlocProvider.value(value: a.favorites),
          BlocProvider(create: (_) => ReviewCubit()),
          BlocProvider(create: (_) => SearchHistoryCubit()),
        ],
        child: MaterialApp(theme: AppThemes.light, home: page),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return a;
}

void main() {
  setUp(LocalStorage.resetMemory);

  group('onboarding is shown once', () {
    testWidgets('first start: splash -> onboarding; finishing it remembers', (tester) async {
      await _pump(tester, Pager.splash);
      await tester.pump(AppDurations.splash);
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPage), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byType(InkWell).last);
        await tester.pumpAndSettle();
      }
      expect(find.byType(WelcomePage), findsOneWidget);
      expect(LocalStorage.getBool(LocalStorage.onboardingSeen), isTrue);
    });

    testWidgets('later starts skip it: Welcome when signed out', (tester) async {
      await LocalStorage.setBool(LocalStorage.onboardingSeen, true);
      await _pump(tester, Pager.splash);
      await tester.pump(AppDurations.splash);
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPage), findsNothing);
      expect(find.byType(WelcomePage), findsOneWidget);
    });

    testWidgets('later starts skip it: Main when signed in', (tester) async {
      await LocalStorage.setBool(LocalStorage.onboardingSeen, true);
      AuthCubit().login(UserData.demoPhone, UserData.demoPassword);
      await _pump(tester, Pager.splash);
      await tester.pump(AppDurations.splash);
      await tester.pumpAndSettle();
      expect(find.byType(MainPage), findsOneWidget);
    });
  });

  group('AuthCubit', () {
    test('demo account logs in; wrong password and unknown phone do not', () {
      final auth = AuthCubit();
      expect(auth.login('505005050', 'nope1234'), LoginResult.wrongPassword);
      expect(auth.login('111222333', '12345678'), LoginResult.noAccount);
      expect(auth.login('505 005 050', '12345678'), LoginResult.ok);
      expect(auth.state.current!.user.fullName, UserData.demo.fullName);
    });

    test('accounts and the session survive a restart; no plain passwords stored', () {
      final auth = AuthCubit()..register(fullName: 'Jonny Albas', phone: '700100200', password: 'secret12');
      final restarted = AuthCubit();
      expect(restarted.state.current!.phone, '700100200');
      expect(restarted.state.current!.user.fullName, 'Jonny Albas');
      expect(restarted.login('700100200', 'secret12'), LoginResult.ok);
      final saved = LocalStorage.getStringList(LocalStorage.accounts)!.join();
      expect(saved.contains('secret12'), isFalse);
      expect(saved.contains('12345678'), isFalse);
      auth.logout();
      expect(AuthCubit().state.isLoggedIn, isFalse);
    });

    test('register refuses a taken phone; reset and change password work', () {
      final auth = AuthCubit();
      expect(auth.register(fullName: 'X Y', phone: UserData.demoPhone, password: 'abcdef'), isFalse);
      expect(auth.resetPassword(UserData.demoPhone, 'newpass1'), isTrue);
      expect(auth.login(UserData.demoPhone, '12345678'), LoginResult.wrongPassword);
      expect(auth.login(UserData.demoPhone, 'newpass1'), LoginResult.ok);
      expect(auth.changePassword('wrong', 'other123'), isFalse);
      expect(auth.changePassword('newpass1', 'other123'), isTrue);
    });
  });

  testWidgets('Log In with the demo account opens Main with its profile', (tester) async {
    final app = await _pump(tester, Pager.login);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '505005050');
    await tester.enterText(fields.at(1), '1234');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(app.auth.state.isLoggedIn, isFalse, reason: 'too short: validation stops it');

    await tester.enterText(fields.at(1), '00000000');
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Wrong password. Try again.'), findsOneWidget);

    await tester.enterText(fields.at(0), '999888777');
    await tester.enterText(fields.at(1), '12345678');
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('No account with this number. Please sign up first.'), findsOneWidget);

    await tester.enterText(fields.at(0), '505005050');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.byType(MainPage), findsOneWidget);
    expect(app.user.state.phone, '505005050');
  });

  testWidgets('Sign Up -> Verify creates the account and Profile shows it', (tester) async {
    final app = await _pump(
      tester,
      Pager.numberVerification(
        signUp: const SignUpModel(fullName: 'Jonny Albas', phone: '700100200', password: 'secret12'),
      ),
    );
    final digits = find.byType(EditableText);
    for (var i = 0; i < 4; i++) {
      await tester.enterText(digits.at(i), '1');
    }
    await tester.pump();
    await tester.ensureVisible(find.text('Verify'));
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(app.auth.state.current!.phone, '700100200');

    await _pump(tester, Pager.profile(), app);
    expect(find.text('Jonny Albas'), findsOneWidget);
    expect(find.text('Phone: 700100200'), findsOneWidget);
  });

  testWidgets('profile edits are saved to the signed-in account', (tester) async {
    final app = _App()..auth.login(UserData.demoPhone, UserData.demoPassword);
    // main.dart forwards UserCubit changes to AuthCubit; do the same here.
    final sub = app.user.stream.listen(app.auth.saveProfile);
    addTearDown(sub.cancel);
    app.user.updateInfo(firstName: 'Shakib', lastName: 'Hasan', gender: 'Male', birthday: '01.01.1990');
    await tester.pump();
    expect(AuthCubit().state.current!.user.fullName, 'Shakib Hasan');
  });

  testWidgets('heart on Product Details adds to and removes from Favorites', (tester) async {
    final app = await _pump(tester, Pager.productDetails(ProductData.kettlebell));
    expect(app.favorites.isFavorite(ProductData.kettlebell), isFalse);
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(app.favorites.state.first, ProductData.kettlebell);
    expect(LocalStorage.getStringList(LocalStorage.favorites)!.first, 'kettlebell');

    await _pump(tester, Pager.favorites(), app);
    expect(find.text('Kettlebell'), findsOneWidget);

    await _pump(tester, Pager.productDetails(ProductData.kettlebell), app);
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pump();
    expect(app.favorites.isFavorite(ProductData.kettlebell), isFalse);
    expect(FavoritesCubit().isFavorite(ProductData.kettlebell), isFalse, reason: 'saved on device');
  });

  testWidgets('Invite Friend opens the share sheet with the invite text', (tester) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await _pump(tester, Pager.menu);
    await tester.tap(find.text('Invite Friend'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls.single.method, 'share');
    expect((calls.single.arguments as Map)['text'], contains('eGrocery'));
    // The mock says "no share sheet here", so the text is copied instead.
    expect(find.text('Invite message copied. Paste it in any chat.'), findsOneWidget);
    expect(copied, contains('eGrocery'));
    expect(tester.takeException(), isNull);
  });

  test('info pages carry real text, no placeholder Latin', () {
    final all = [
      ...AboutContent.paragraphs,
      for (final f in FaqModel.items) ...[f.question, ...f.answer],
      TermsSectionModel.intro,
      for (final t in TermsSectionModel.sections) t.body,
    ].join(' ').toLowerCase();
    for (final word in ['lorem', 'ipsum', 'officia', 'maecenas', 'aliquam', 'dolor']) {
      expect(all.contains(word), isFalse, reason: word);
    }
  });
}
