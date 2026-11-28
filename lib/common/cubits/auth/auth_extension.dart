import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cart/cart_cubit.dart';
import '../user/user_cubit.dart';
import 'auth_cubit.dart';

/// Sign-in / sign-out touch several app-wide Cubits; pages call these so
/// they all stay in step.
extension AuthContext on BuildContext {
  /// Log In. On success the profile switches to that account.
  LoginResult signIn(String phone, String password) {
    final auth = read<AuthCubit>();
    final result = auth.login(phone, password);
    if (result == LoginResult.ok) read<UserCubit>().setUser(auth.state.current!.user);
    return result;
  }

  /// Sign Up finished (after number verification). `false` = phone taken.
  bool signUp({required String fullName, required String phone, required String password}) {
    final auth = read<AuthCubit>();
    if (!auth.register(fullName: fullName, phone: phone, password: password)) return false;
    read<UserCubit>().setUser(auth.state.current!.user);
    return true;
  }

  void signOut() {
    read<AuthCubit>().logout();
    read<CartCubit>().clear();
    read<UserCubit>().reset();
  }
}
