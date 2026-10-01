// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_code.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthCode {

 AuthAccount get account; String get code; String get nextCode;
/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthCodeCopyWith<AuthCode> get copyWith => _$AuthCodeCopyWithImpl<AuthCode>(this as AuthCode, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCode&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.nextCode, _this.nextCode) || other.nextCode == _this.nextCode));
}


@override
int get hashCode {
  final _this = this as AuthCode;
  return Object.hash(runtimeType,_this.account,_this.code,_this.nextCode);
}

@override
String toString() {
  final _this = this as AuthCode;
  return 'AuthCode(account: ${_this.account}, code: ${_this.code}, nextCode: ${_this.nextCode})';
}


}

/// @nodoc
abstract mixin class $AuthCodeCopyWith<$Res>  {
  factory $AuthCodeCopyWith(AuthCode value, $Res Function(AuthCode) _then) = _$AuthCodeCopyWithImpl;
@useResult
$Res call({
 AuthAccount account, String code, String nextCode
});


$AuthAccountCopyWith<$Res> get account;

}
/// @nodoc
class _$AuthCodeCopyWithImpl<$Res>
    implements $AuthCodeCopyWith<$Res> {
  _$AuthCodeCopyWithImpl(this._self, this._then);

  final AuthCode _self;
  final $Res Function(AuthCode) _then;

/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = null,Object? code = null,Object? nextCode = null,}) {
  return _then(AuthCode(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthAccount,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nextCode: null == nextCode ? _self.nextCode : nextCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthAccountCopyWith<$Res> get account {
  
  return $AuthAccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthCode].
extension AuthCodePatterns on AuthCode {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthCode() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthCode value)  $default,){
final _that = this;
switch (_that) {
case _AuthCode():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthCode value)?  $default,){
final _that = this;
switch (_that) {
case _AuthCode() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthAccount account,  String code,  String nextCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthCode() when $default != null:
return $default(_that.account,_that.code,_that.nextCode);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthAccount account,  String code,  String nextCode)  $default,) {final _that = this;
switch (_that) {
case _AuthCode():
return $default(_that.account,_that.code,_that.nextCode);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthAccount account,  String code,  String nextCode)?  $default,) {final _that = this;
switch (_that) {
case _AuthCode() when $default != null:
return $default(_that.account,_that.code,_that.nextCode);case _:
  return null;

}
}

}

/// @nodoc


class _AuthCode implements AuthCode {
  const _AuthCode({required this.account, required this.code, required this.nextCode});
  

@override final  AuthAccount account;
@override final  String code;
@override final  String nextCode;

/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthCodeCopyWith<_AuthCode> get copyWith => __$AuthCodeCopyWithImpl<_AuthCode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthCode&&(identical(other.account, account) || other.account == account)&&(identical(other.code, code) || other.code == code)&&(identical(other.nextCode, nextCode) || other.nextCode == nextCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account,code,nextCode);
}

@override
String toString() {
    return 'AuthCode(account: $account, code: $code, nextCode: $nextCode)';
}


}

/// @nodoc
abstract mixin class _$AuthCodeCopyWith<$Res> implements $AuthCodeCopyWith<$Res> {
  factory _$AuthCodeCopyWith(_AuthCode value, $Res Function(_AuthCode) _then) = __$AuthCodeCopyWithImpl;
@override @useResult
$Res call({
 AuthAccount account, String code, String nextCode
});


@override $AuthAccountCopyWith<$Res> get account;

}
/// @nodoc
class __$AuthCodeCopyWithImpl<$Res>
    implements _$AuthCodeCopyWith<$Res> {
  __$AuthCodeCopyWithImpl(this._self, this._then);

  final _AuthCode _self;
  final $Res Function(_AuthCode) _then;

/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = null,Object? code = null,Object? nextCode = null,}) {
  return _then(_AuthCode(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthAccount,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nextCode: null == nextCode ? _self.nextCode : nextCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of AuthCode
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthAccountCopyWith<$Res> get account {
  
  return $AuthAccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

// dart format on
