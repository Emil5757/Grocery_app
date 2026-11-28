import 'dart:convert';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/local_storage.dart';
import '../../data/user_data.dart';
import '../../models/account_model.dart';
import '../../models/user_model.dart';

enum LoginResult { ok, noAccount, wrongPassword }

class AuthState {
  const AuthState({required this.accounts, this.currentPhone});

  final List<AccountModel> accounts;

  /// Phone of the signed-in account; `null` = signed out.
  final String? currentPhone;

  AccountModel? get current => find(currentPhone);
  bool get isLoggedIn => current != null;

  AccountModel? find(String? phone) {
    if (phone == null) return null;
    final p = AccountModel.normalizePhone(phone);
    for (final a in accounts) {
      if (a.phone == p) return a;
    }
    return null;
  }
}

/// Local accounts and the current session, saved on the device so a
/// signed-in user stays signed in. The demo account (UserData.demoPhone /
/// demoPassword) is always present. App-wide (provided above MaterialApp).
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(_load());

  static AuthState _load() {
    final saved = [
      for (final raw in LocalStorage.getStringList(LocalStorage.accounts) ?? const <String>[])
        AccountModel.fromJson((jsonDecode(raw) as Map).cast<String, Object?>()),
    ];
    final accounts = [
      if (!saved.any((a) => a.phone == UserData.demoPhone)) UserData.demoAccount,
      ...saved,
    ];
    final state = AuthState(accounts: accounts, currentPhone: LocalStorage.getString(LocalStorage.session));
    // A session for a deleted account is no session.
    return state.isLoggedIn ? state : AuthState(accounts: accounts);
  }

  LoginResult login(String phone, String password) {
    final account = state.find(phone);
    if (account == null) return LoginResult.noAccount;
    if (!account.checkPassword(password)) return LoginResult.wrongPassword;
    _emit(AuthState(accounts: state.accounts, currentPhone: account.phone));
    return LoginResult.ok;
  }

  bool exists(String phone) => state.find(phone) != null;

  /// Creates the account and signs in. `false` if the phone is taken.
  bool register({required String fullName, required String phone, required String password}) {
    if (exists(phone)) return false;
    final p = AccountModel.normalizePhone(phone);
    final id = (1000000 + Random().nextInt(8999999)).toString();
    final account = AccountModel.create(
      phone: p,
      password: password,
      user: UserData.newUser(fullName: fullName, phone: p, id: id),
    );
    _emit(AuthState(accounts: [...state.accounts, account], currentPhone: p));
    return true;
  }

  /// Forget Password -> New Password. `false` if there is no such account.
  bool resetPassword(String phone, String password) {
    final account = state.find(phone);
    if (account == null) return false;
    _replace(account, account.copyWith(passwordHash: AccountModel.hashPassword(password)));
    return true;
  }

  /// Change Password (Setting). `false` if [oldPassword] is wrong.
  bool changePassword(String oldPassword, String newPassword) {
    final account = state.current;
    if (account == null || !account.checkPassword(oldPassword)) return false;
    _replace(account, account.copyWith(passwordHash: AccountModel.hashPassword(newPassword)));
    return true;
  }

  /// Keeps the signed-in account's profile in step with `UserCubit`
  /// (Edit Profile, Change Phone, Profile Photo).
  void saveProfile(UserModel user) {
    final account = state.current;
    if (account == null) return;
    final newPhone = AccountModel.normalizePhone(user.phone);
    // Changing to a number another account owns keeps the old login number.
    final taken = newPhone != account.phone && exists(newPhone);
    _replace(account, account.copyWith(user: user, phone: taken || newPhone.isEmpty ? null : newPhone));
  }

  void logout() => _emit(AuthState(accounts: state.accounts));

  void _replace(AccountModel old, AccountModel updated) {
    final current = state.currentPhone == old.phone ? updated.phone : state.currentPhone;
    _emit(AuthState(
      accounts: [for (final a in state.accounts) identical(a, old) ? updated : a],
      currentPhone: current,
    ));
  }

  void _emit(AuthState next) {
    emit(next);
    LocalStorage.setStringList(LocalStorage.accounts, [for (final a in next.accounts) jsonEncode(a.toJson())]);
    final phone = next.currentPhone;
    phone == null ? LocalStorage.remove(LocalStorage.session) : LocalStorage.setString(LocalStorage.session, phone);
  }
}
