import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'user_model.dart';

/// A local (mock) account: phone + password, and the profile it opens.
/// Only a salted SHA-256 of the password is kept, never the password.
/// (Mock only: a real app checks passwords on its server.)
class AccountModel {
  const AccountModel({required this.phone, required this.passwordHash, required this.user});

  /// Create from a plain password (sign up, demo seed, password reset).
  factory AccountModel.create({required String phone, required String password, required UserModel user}) {
    return AccountModel(phone: normalizePhone(phone), passwordHash: hashPassword(password), user: user);
  }

  /// Digits only, so "+505 005 050" and "505005050" are the same account.
  final String phone;
  final String passwordHash;
  final UserModel user;

  static String normalizePhone(String phone) => phone.replaceAll(RegExp(r'[^0-9]'), '');

  static const String _salt = 'egrocery-local-v1';

  static String hashPassword(String password) => sha256.convert(utf8.encode('$_salt:$password')).toString();

  bool checkPassword(String password) => hashPassword(password) == passwordHash;

  AccountModel copyWith({String? phone, String? passwordHash, UserModel? user}) => AccountModel(
        phone: phone == null ? this.phone : normalizePhone(phone),
        passwordHash: passwordHash ?? this.passwordHash,
        user: user ?? this.user,
      );

  Map<String, Object?> toJson() => {'phone': phone, 'passwordHash': passwordHash, 'user': user.toJson()};

  factory AccountModel.fromJson(Map<String, Object?> json) => AccountModel(
        phone: json['phone']! as String,
        passwordHash: json['passwordHash']! as String,
        user: UserModel.fromJson((json['user']! as Map).cast<String, Object?>()),
      );
}
