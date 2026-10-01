import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:auth_app/domain/models/auth_account.dart';

part 'auth_code.freezed.dart';

@Freezed(toStringOverride: false)
abstract class AuthCode with _$AuthCode {
  const factory AuthCode({
    required AuthAccount account,
    required String code,
    required String nextCode,
  }) = _AuthCode;
}
