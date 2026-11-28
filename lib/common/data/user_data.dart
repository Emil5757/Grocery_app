import '../../core/constants/app_assets.dart';
import '../models/account_model.dart';
import '../models/user_model.dart';

/// Mock users (no backend yet). The demo account always exists, so you can
/// log in with phone 505005050 and password 12345678; any other number
/// needs Sign Up first.
abstract final class UserData {
  static const String demoPhone = '505005050';
  static const String demoPassword = '12345678';

  static const UserModel demo = UserModel(
    firstName: 'Shakibul',
    lastName: 'Islam',
    id: '1540580',
    phone: demoPhone,
    gender: 'Male',
    birthday: '05.09.1990',
    avatar: AppAssets.avatarRonti,
  );

  static AccountModel get demoAccount =>
      AccountModel.create(phone: demoPhone, password: demoPassword, user: demo);

  /// Profile for a new sign-up: "Jonny Albas" -> first + last name, no
  /// portrait (the avatar shows a person icon until a photo is picked).
  static UserModel newUser({required String fullName, required String phone, required String id}) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return UserModel(
      firstName: parts.first,
      lastName: parts.skip(1).join(' '),
      id: id,
      phone: phone,
      gender: '',
      birthday: '',
      avatar: '',
    );
  }
}
