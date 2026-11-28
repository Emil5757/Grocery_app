/// What Sign Up collected, carried to Number Verification; the account is
/// created only after the code is verified.
class SignUpModel {
  const SignUpModel({required this.fullName, required this.phone, required this.password});

  final String fullName;
  final String phone;
  final String password;
}
