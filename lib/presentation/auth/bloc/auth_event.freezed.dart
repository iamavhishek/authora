// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $AuthEventCopyWith<$Res>  {
$AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}


/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthLoad value)?  load,TResult Function( AuthRefresh value)?  refresh,TResult Function( AuthLock value)?  lock,TResult Function( AuthResume value)?  resume,TResult Function( AuthUnlock value)?  unlock,TResult Function( AuthCompleteOnboarding value)?  completeOnboarding,TResult Function( AuthResetVault value)?  resetVault,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthLoad() when load != null:
return load(_that);case AuthRefresh() when refresh != null:
return refresh(_that);case AuthLock() when lock != null:
return lock(_that);case AuthResume() when resume != null:
return resume(_that);case AuthUnlock() when unlock != null:
return unlock(_that);case AuthCompleteOnboarding() when completeOnboarding != null:
return completeOnboarding(_that);case AuthResetVault() when resetVault != null:
return resetVault(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthLoad value)  load,required TResult Function( AuthRefresh value)  refresh,required TResult Function( AuthLock value)  lock,required TResult Function( AuthResume value)  resume,required TResult Function( AuthUnlock value)  unlock,required TResult Function( AuthCompleteOnboarding value)  completeOnboarding,required TResult Function( AuthResetVault value)  resetVault,}){
final _that = this;
switch (_that) {
case AuthLoad():
return load(_that);case AuthRefresh():
return refresh(_that);case AuthLock():
return lock(_that);case AuthResume():
return resume(_that);case AuthUnlock():
return unlock(_that);case AuthCompleteOnboarding():
return completeOnboarding(_that);case AuthResetVault():
return resetVault(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthLoad value)?  load,TResult? Function( AuthRefresh value)?  refresh,TResult? Function( AuthLock value)?  lock,TResult? Function( AuthResume value)?  resume,TResult? Function( AuthUnlock value)?  unlock,TResult? Function( AuthCompleteOnboarding value)?  completeOnboarding,TResult? Function( AuthResetVault value)?  resetVault,}){
final _that = this;
switch (_that) {
case AuthLoad() when load != null:
return load(_that);case AuthRefresh() when refresh != null:
return refresh(_that);case AuthLock() when lock != null:
return lock(_that);case AuthResume() when resume != null:
return resume(_that);case AuthUnlock() when unlock != null:
return unlock(_that);case AuthCompleteOnboarding() when completeOnboarding != null:
return completeOnboarding(_that);case AuthResetVault() when resetVault != null:
return resetVault(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  refresh,TResult Function( bool immediate)?  lock,TResult Function()?  resume,TResult Function( Future<String?> Function()? requestPassword,  bool usePin,  bool useVaultPassword)?  unlock,TResult Function( Future<String?> Function() requestPassword)?  completeOnboarding,TResult Function()?  resetVault,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthLoad() when load != null:
return load();case AuthRefresh() when refresh != null:
return refresh();case AuthLock() when lock != null:
return lock(_that.immediate);case AuthResume() when resume != null:
return resume();case AuthUnlock() when unlock != null:
return unlock(_that.requestPassword,_that.usePin,_that.useVaultPassword);case AuthCompleteOnboarding() when completeOnboarding != null:
return completeOnboarding(_that.requestPassword);case AuthResetVault() when resetVault != null:
return resetVault();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  refresh,required TResult Function( bool immediate)  lock,required TResult Function()  resume,required TResult Function( Future<String?> Function()? requestPassword,  bool usePin,  bool useVaultPassword)  unlock,required TResult Function( Future<String?> Function() requestPassword)  completeOnboarding,required TResult Function()  resetVault,}) {final _that = this;
switch (_that) {
case AuthLoad():
return load();case AuthRefresh():
return refresh();case AuthLock():
return lock(_that.immediate);case AuthResume():
return resume();case AuthUnlock():
return unlock(_that.requestPassword,_that.usePin,_that.useVaultPassword);case AuthCompleteOnboarding():
return completeOnboarding(_that.requestPassword);case AuthResetVault():
return resetVault();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  refresh,TResult? Function( bool immediate)?  lock,TResult? Function()?  resume,TResult? Function( Future<String?> Function()? requestPassword,  bool usePin,  bool useVaultPassword)?  unlock,TResult? Function( Future<String?> Function() requestPassword)?  completeOnboarding,TResult? Function()?  resetVault,}) {final _that = this;
switch (_that) {
case AuthLoad() when load != null:
return load();case AuthRefresh() when refresh != null:
return refresh();case AuthLock() when lock != null:
return lock(_that.immediate);case AuthResume() when resume != null:
return resume();case AuthUnlock() when unlock != null:
return unlock(_that.requestPassword,_that.usePin,_that.useVaultPassword);case AuthCompleteOnboarding() when completeOnboarding != null:
return completeOnboarding(_that.requestPassword);case AuthResetVault() when resetVault != null:
return resetVault();case _:
  return null;

}
}

}

/// @nodoc


class AuthLoad implements AuthEvent {
  const AuthLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLoad);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthRefresh implements AuthEvent {
  const AuthRefresh();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthRefresh);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthLock implements AuthEvent {
  const AuthLock({this.immediate = false});
  

@JsonKey() final  bool immediate;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthLockCopyWith<AuthLock> get copyWith => _$AuthLockCopyWithImpl<AuthLock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLock&&(identical(other.immediate, immediate) || other.immediate == immediate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,immediate);
}



}

/// @nodoc
abstract mixin class $AuthLockCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthLockCopyWith(AuthLock value, $Res Function(AuthLock) _then) = _$AuthLockCopyWithImpl;
@useResult
$Res call({
 bool immediate
});




}
/// @nodoc
class _$AuthLockCopyWithImpl<$Res>
    implements $AuthLockCopyWith<$Res> {
  _$AuthLockCopyWithImpl(this._self, this._then);

  final AuthLock _self;
  final $Res Function(AuthLock) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? immediate = null,}) {
  return _then(AuthLock(
immediate: null == immediate ? _self.immediate : immediate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthResume implements AuthEvent {
  const AuthResume();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthResume);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class AuthUnlock implements AuthEvent {
  const AuthUnlock({this.requestPassword, this.usePin = false, this.useVaultPassword = false});
  

 final  Future<String?> Function()? requestPassword;
@JsonKey() final  bool usePin;
@JsonKey() final  bool useVaultPassword;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUnlockCopyWith<AuthUnlock> get copyWith => _$AuthUnlockCopyWithImpl<AuthUnlock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUnlock&&(identical(other.requestPassword, requestPassword) || other.requestPassword == requestPassword)&&(identical(other.usePin, usePin) || other.usePin == usePin)&&(identical(other.useVaultPassword, useVaultPassword) || other.useVaultPassword == useVaultPassword));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestPassword,usePin,useVaultPassword);
}



}

/// @nodoc
abstract mixin class $AuthUnlockCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthUnlockCopyWith(AuthUnlock value, $Res Function(AuthUnlock) _then) = _$AuthUnlockCopyWithImpl;
@useResult
$Res call({
 Future<String?> Function()? requestPassword, bool usePin, bool useVaultPassword
});




}
/// @nodoc
class _$AuthUnlockCopyWithImpl<$Res>
    implements $AuthUnlockCopyWith<$Res> {
  _$AuthUnlockCopyWithImpl(this._self, this._then);

  final AuthUnlock _self;
  final $Res Function(AuthUnlock) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestPassword = freezed,Object? usePin = null,Object? useVaultPassword = null,}) {
  return _then(AuthUnlock(
requestPassword: freezed == requestPassword ? _self.requestPassword : requestPassword // ignore: cast_nullable_to_non_nullable
as Future<String?> Function()?,usePin: null == usePin ? _self.usePin : usePin // ignore: cast_nullable_to_non_nullable
as bool,useVaultPassword: null == useVaultPassword ? _self.useVaultPassword : useVaultPassword // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthCompleteOnboarding implements AuthEvent {
  const AuthCompleteOnboarding({required this.requestPassword});
  

 final  Future<String?> Function() requestPassword;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthCompleteOnboardingCopyWith<AuthCompleteOnboarding> get copyWith => _$AuthCompleteOnboardingCopyWithImpl<AuthCompleteOnboarding>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCompleteOnboarding&&(identical(other.requestPassword, requestPassword) || other.requestPassword == requestPassword));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestPassword);
}



}

/// @nodoc
abstract mixin class $AuthCompleteOnboardingCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthCompleteOnboardingCopyWith(AuthCompleteOnboarding value, $Res Function(AuthCompleteOnboarding) _then) = _$AuthCompleteOnboardingCopyWithImpl;
@useResult
$Res call({
 Future<String?> Function() requestPassword
});




}
/// @nodoc
class _$AuthCompleteOnboardingCopyWithImpl<$Res>
    implements $AuthCompleteOnboardingCopyWith<$Res> {
  _$AuthCompleteOnboardingCopyWithImpl(this._self, this._then);

  final AuthCompleteOnboarding _self;
  final $Res Function(AuthCompleteOnboarding) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestPassword = null,}) {
  return _then(AuthCompleteOnboarding(
requestPassword: null == requestPassword ? _self.requestPassword : requestPassword // ignore: cast_nullable_to_non_nullable
as Future<String?> Function(),
  ));
}


}

/// @nodoc


class AuthResetVault implements AuthEvent {
  const AuthResetVault();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthResetVault);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
