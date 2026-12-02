// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthState {

 AuthStatus get status; bool get appLockEnabled; bool get vaultPasswordEnabled; bool get biometricUnlockEnabled; bool get appPinEnabled; bool get onboardingComplete; bool get isLocked; bool get secretsAccessible; bool get nativeSuspended; bool get covered; bool get vaultMissing; String? get errorMessage;
/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthStateCopyWith<AuthState> get copyWith => _$AuthStateCopyWithImpl<AuthState>(this as AuthState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.appLockEnabled, _this.appLockEnabled) || other.appLockEnabled == _this.appLockEnabled)&&(identical(other.vaultPasswordEnabled, _this.vaultPasswordEnabled) || other.vaultPasswordEnabled == _this.vaultPasswordEnabled)&&(identical(other.biometricUnlockEnabled, _this.biometricUnlockEnabled) || other.biometricUnlockEnabled == _this.biometricUnlockEnabled)&&(identical(other.appPinEnabled, _this.appPinEnabled) || other.appPinEnabled == _this.appPinEnabled)&&(identical(other.onboardingComplete, _this.onboardingComplete) || other.onboardingComplete == _this.onboardingComplete)&&(identical(other.isLocked, _this.isLocked) || other.isLocked == _this.isLocked)&&(identical(other.secretsAccessible, _this.secretsAccessible) || other.secretsAccessible == _this.secretsAccessible)&&(identical(other.nativeSuspended, _this.nativeSuspended) || other.nativeSuspended == _this.nativeSuspended)&&(identical(other.covered, _this.covered) || other.covered == _this.covered)&&(identical(other.vaultMissing, _this.vaultMissing) || other.vaultMissing == _this.vaultMissing)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as AuthState;
  return Object.hash(runtimeType,_this.status,_this.appLockEnabled,_this.vaultPasswordEnabled,_this.biometricUnlockEnabled,_this.appPinEnabled,_this.onboardingComplete,_this.isLocked,_this.secretsAccessible,_this.nativeSuspended,_this.covered,_this.vaultMissing,_this.errorMessage);
}

@override
String toString() {
  final _this = this as AuthState;
  return 'AuthState(status: ${_this.status}, appLockEnabled: ${_this.appLockEnabled}, vaultPasswordEnabled: ${_this.vaultPasswordEnabled}, biometricUnlockEnabled: ${_this.biometricUnlockEnabled}, appPinEnabled: ${_this.appPinEnabled}, onboardingComplete: ${_this.onboardingComplete}, isLocked: ${_this.isLocked}, secretsAccessible: ${_this.secretsAccessible}, nativeSuspended: ${_this.nativeSuspended}, covered: ${_this.covered}, vaultMissing: ${_this.vaultMissing}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $AuthStateCopyWith<$Res>  {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) _then) = _$AuthStateCopyWithImpl;
@useResult
$Res call({
 AuthStatus status, bool appLockEnabled, bool vaultPasswordEnabled, bool biometricUnlockEnabled, bool appPinEnabled, bool onboardingComplete, bool isLocked, bool secretsAccessible, bool nativeSuspended, bool covered, bool vaultMissing, String? errorMessage
});




}
/// @nodoc
class _$AuthStateCopyWithImpl<$Res>
    implements $AuthStateCopyWith<$Res> {
  _$AuthStateCopyWithImpl(this._self, this._then);

  final AuthState _self;
  final $Res Function(AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? appLockEnabled = null,Object? vaultPasswordEnabled = null,Object? biometricUnlockEnabled = null,Object? appPinEnabled = null,Object? onboardingComplete = null,Object? isLocked = null,Object? secretsAccessible = null,Object? nativeSuspended = null,Object? covered = null,Object? vaultMissing = null,Object? errorMessage = freezed,}) {
  return _then(AuthState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthStatus,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,vaultPasswordEnabled: null == vaultPasswordEnabled ? _self.vaultPasswordEnabled : vaultPasswordEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricUnlockEnabled: null == biometricUnlockEnabled ? _self.biometricUnlockEnabled : biometricUnlockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appPinEnabled: null == appPinEnabled ? _self.appPinEnabled : appPinEnabled // ignore: cast_nullable_to_non_nullable
as bool,onboardingComplete: null == onboardingComplete ? _self.onboardingComplete : onboardingComplete // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,secretsAccessible: null == secretsAccessible ? _self.secretsAccessible : secretsAccessible // ignore: cast_nullable_to_non_nullable
as bool,nativeSuspended: null == nativeSuspended ? _self.nativeSuspended : nativeSuspended // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,vaultMissing: null == vaultMissing ? _self.vaultMissing : vaultMissing // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthState value)  $default,){
final _that = this;
switch (_that) {
case _AuthState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthState value)?  $default,){
final _that = this;
switch (_that) {
case _AuthState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthStatus status,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool appPinEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.status,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.appPinEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthStatus status,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool appPinEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _AuthState():
return $default(_that.status,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.appPinEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthStatus status,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool appPinEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.status,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.appPinEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _AuthState implements AuthState {
  const _AuthState({this.status = AuthStatus.initial, this.appLockEnabled = false, this.vaultPasswordEnabled = false, this.biometricUnlockEnabled = false, this.appPinEnabled = false, this.onboardingComplete = false, this.isLocked = false, this.secretsAccessible = false, this.nativeSuspended = false, this.covered = false, this.vaultMissing = false, this.errorMessage});
  

@override@JsonKey() final  AuthStatus status;
@override@JsonKey() final  bool appLockEnabled;
@override@JsonKey() final  bool vaultPasswordEnabled;
@override@JsonKey() final  bool biometricUnlockEnabled;
@override@JsonKey() final  bool appPinEnabled;
@override@JsonKey() final  bool onboardingComplete;
@override@JsonKey() final  bool isLocked;
@override@JsonKey() final  bool secretsAccessible;
@override@JsonKey() final  bool nativeSuspended;
@override@JsonKey() final  bool covered;
@override@JsonKey() final  bool vaultMissing;
@override final  String? errorMessage;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthStateCopyWith<_AuthState> get copyWith => __$AuthStateCopyWithImpl<_AuthState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthState&&(identical(other.status, status) || other.status == status)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.vaultPasswordEnabled, vaultPasswordEnabled) || other.vaultPasswordEnabled == vaultPasswordEnabled)&&(identical(other.biometricUnlockEnabled, biometricUnlockEnabled) || other.biometricUnlockEnabled == biometricUnlockEnabled)&&(identical(other.appPinEnabled, appPinEnabled) || other.appPinEnabled == appPinEnabled)&&(identical(other.onboardingComplete, onboardingComplete) || other.onboardingComplete == onboardingComplete)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.secretsAccessible, secretsAccessible) || other.secretsAccessible == secretsAccessible)&&(identical(other.nativeSuspended, nativeSuspended) || other.nativeSuspended == nativeSuspended)&&(identical(other.covered, covered) || other.covered == covered)&&(identical(other.vaultMissing, vaultMissing) || other.vaultMissing == vaultMissing)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,appLockEnabled,vaultPasswordEnabled,biometricUnlockEnabled,appPinEnabled,onboardingComplete,isLocked,secretsAccessible,nativeSuspended,covered,vaultMissing,errorMessage);
}

@override
String toString() {
    return 'AuthState(status: $status, appLockEnabled: $appLockEnabled, vaultPasswordEnabled: $vaultPasswordEnabled, biometricUnlockEnabled: $biometricUnlockEnabled, appPinEnabled: $appPinEnabled, onboardingComplete: $onboardingComplete, isLocked: $isLocked, secretsAccessible: $secretsAccessible, nativeSuspended: $nativeSuspended, covered: $covered, vaultMissing: $vaultMissing, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$AuthStateCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AuthStateCopyWith(_AuthState value, $Res Function(_AuthState) _then) = __$AuthStateCopyWithImpl;
@override @useResult
$Res call({
 AuthStatus status, bool appLockEnabled, bool vaultPasswordEnabled, bool biometricUnlockEnabled, bool appPinEnabled, bool onboardingComplete, bool isLocked, bool secretsAccessible, bool nativeSuspended, bool covered, bool vaultMissing, String? errorMessage
});




}
/// @nodoc
class __$AuthStateCopyWithImpl<$Res>
    implements _$AuthStateCopyWith<$Res> {
  __$AuthStateCopyWithImpl(this._self, this._then);

  final _AuthState _self;
  final $Res Function(_AuthState) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? appLockEnabled = null,Object? vaultPasswordEnabled = null,Object? biometricUnlockEnabled = null,Object? appPinEnabled = null,Object? onboardingComplete = null,Object? isLocked = null,Object? secretsAccessible = null,Object? nativeSuspended = null,Object? covered = null,Object? vaultMissing = null,Object? errorMessage = freezed,}) {
  return _then(_AuthState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthStatus,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,vaultPasswordEnabled: null == vaultPasswordEnabled ? _self.vaultPasswordEnabled : vaultPasswordEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricUnlockEnabled: null == biometricUnlockEnabled ? _self.biometricUnlockEnabled : biometricUnlockEnabled // ignore: cast_nullable_to_non_nullable
as bool,appPinEnabled: null == appPinEnabled ? _self.appPinEnabled : appPinEnabled // ignore: cast_nullable_to_non_nullable
as bool,onboardingComplete: null == onboardingComplete ? _self.onboardingComplete : onboardingComplete // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,secretsAccessible: null == secretsAccessible ? _self.secretsAccessible : secretsAccessible // ignore: cast_nullable_to_non_nullable
as bool,nativeSuspended: null == nativeSuspended ? _self.nativeSuspended : nativeSuspended // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,vaultMissing: null == vaultMissing ? _self.vaultMissing : vaultMissing // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
