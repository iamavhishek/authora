import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_account.freezed.dart';
part 'auth_account.g.dart';

@Freezed(toStringOverride: false)
abstract class AuthAccount with _$AuthAccount {
  const factory AuthAccount({
    required String id,
    required String issuer,
    required String label,
    required String secret,
    @Default(6) int digits,
    @Default(30) int period,
    @Default('SHA1') String algorithm,
    DateTime? deletedAt,
  }) = _AuthAccount;

  factory AuthAccount.fromJson(Map<String, dynamic> json) =>
      _$AuthAccountFromJson(json);
}
