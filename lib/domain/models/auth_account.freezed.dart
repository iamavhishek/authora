// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthAccount {

 String get id; String get issuer; String get label; String get secret; int get digits; int get period; String get algorithm; DateTime? get deletedAt;
/// Create a copy of AuthAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthAccountCopyWith<AuthAccount> get copyWith => _$AuthAccountCopyWithImpl<AuthAccount>(this as AuthAccount, _$identity);

  /// Serializes this AuthAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.issuer, _this.issuer) || other.issuer == _this.issuer)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.secret, _this.secret) || other.secret == _this.secret)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.algorithm, _this.algorithm) || other.algorithm == _this.algorithm)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthAccount;
  return Object.hash(runtimeType,_this.id,_this.issuer,_this.label,_this.secret,_this.digits,_this.period,_this.algorithm,_this.deletedAt);
}

@override
String toString() {
  final _this = this as AuthAccount;
  return 'AuthAccount(id: ${_this.id}, issuer: ${_this.issuer}, label: ${_this.label}, secret: ${_this.secret}, digits: ${_this.digits}, period: ${_this.period}, algorithm: ${_this.algorithm}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $AuthAccountCopyWith<$Res>  {
  factory $AuthAccountCopyWith(AuthAccount value, $Res Function(AuthAccount) _then) = _$AuthAccountCopyWithImpl;
@useResult
$Res call({
 String id, String issuer, String label, String secret, int digits, int period, String algorithm, DateTime? deletedAt
});




}
/// @nodoc
class _$AuthAccountCopyWithImpl<$Res>
    implements $AuthAccountCopyWith<$Res> {
  _$AuthAccountCopyWithImpl(this._self, this._then);

  final AuthAccount _self;
  final $Res Function(AuthAccount) _then;

/// Create a copy of AuthAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? issuer = null,Object? label = null,Object? secret = null,Object? digits = null,Object? period = null,Object? algorithm = null,Object? deletedAt = freezed,}) {
  return _then(AuthAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as int,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as String,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthAccount].
extension AuthAccountPatterns on AuthAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthAccount value)  $default,){
final _that = this;
switch (_that) {
case _AuthAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthAccount value)?  $default,){
final _that = this;
switch (_that) {
case _AuthAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String issuer,  String label,  String secret,  int digits,  int period,  String algorithm,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthAccount() when $default != null:
return $default(_that.id,_that.issuer,_that.label,_that.secret,_that.digits,_that.period,_that.algorithm,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String issuer,  String label,  String secret,  int digits,  int period,  String algorithm,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _AuthAccount():
return $default(_that.id,_that.issuer,_that.label,_that.secret,_that.digits,_that.period,_that.algorithm,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String issuer,  String label,  String secret,  int digits,  int period,  String algorithm,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _AuthAccount() when $default != null:
return $default(_that.id,_that.issuer,_that.label,_that.secret,_that.digits,_that.period,_that.algorithm,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthAccount implements AuthAccount {
  const _AuthAccount({required this.id, required this.issuer, required this.label, required this.secret, this.digits = 6, this.period = 30, this.algorithm = 'SHA1', this.deletedAt});
  factory _AuthAccount.fromJson(Map<String, dynamic> json) => _$AuthAccountFromJson(json);

@override final  String id;
@override final  String issuer;
@override final  String label;
@override final  String secret;
@override@JsonKey() final  int digits;
@override@JsonKey() final  int period;
@override@JsonKey() final  String algorithm;
@override final  DateTime? deletedAt;

/// Create a copy of AuthAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthAccountCopyWith<_AuthAccount> get copyWith => __$AuthAccountCopyWithImpl<_AuthAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.period, period) || other.period == period)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,issuer,label,secret,digits,period,algorithm,deletedAt);
}

@override
String toString() {
    return 'AuthAccount(id: $id, issuer: $issuer, label: $label, secret: $secret, digits: $digits, period: $period, algorithm: $algorithm, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$AuthAccountCopyWith<$Res> implements $AuthAccountCopyWith<$Res> {
  factory _$AuthAccountCopyWith(_AuthAccount value, $Res Function(_AuthAccount) _then) = __$AuthAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String issuer, String label, String secret, int digits, int period, String algorithm, DateTime? deletedAt
});




}
/// @nodoc
class __$AuthAccountCopyWithImpl<$Res>
    implements _$AuthAccountCopyWith<$Res> {
  __$AuthAccountCopyWithImpl(this._self, this._then);

  final _AuthAccount _self;
  final $Res Function(_AuthAccount) _then;

/// Create a copy of AuthAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? issuer = null,Object? label = null,Object? secret = null,Object? digits = null,Object? period = null,Object? algorithm = null,Object? deletedAt = freezed,}) {
  return _then(_AuthAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as int,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as String,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
