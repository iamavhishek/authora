import 'auth_account.dart';

class AuthCode {
  const AuthCode({required this.account, required this.code});
  final AuthAccount account;
  final String code;
}
