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

 AuthLifecycle get lifecycle; AuthActivity get activity; bool get appLockEnabled; bool get vaultPasswordEnabled; bool get biometricUnlockEnabled; bool get onboardingComplete; bool get isLocked; bool get secretsAccessible; bool get nativeSuspended; bool get covered; bool get vaultMissing; AuthError? get error;
/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthStateCopyWith<AuthState> get copyWith => _$AuthStateCopyWithImpl<AuthState>(this as AuthState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState&&(identical(other.lifecycle, _this.lifecycle) || other.lifecycle == _this.lifecycle)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.appLockEnabled, _this.appLockEnabled) || other.appLockEnabled == _this.appLockEnabled)&&(identical(other.vaultPasswordEnabled, _this.vaultPasswordEnabled) || other.vaultPasswordEnabled == _this.vaultPasswordEnabled)&&(identical(other.biometricUnlockEnabled, _this.biometricUnlockEnabled) || other.biometricUnlockEnabled == _this.biometricUnlockEnabled)&&(identical(other.onboardingComplete, _this.onboardingComplete) || other.onboardingComplete == _this.onboardingComplete)&&(identical(other.isLocked, _this.isLocked) || other.isLocked == _this.isLocked)&&(identical(other.secretsAccessible, _this.secretsAccessible) || other.secretsAccessible == _this.secretsAccessible)&&(identical(other.nativeSuspended, _this.nativeSuspended) || other.nativeSuspended == _this.nativeSuspended)&&(identical(other.covered, _this.covered) || other.covered == _this.covered)&&(identical(other.vaultMissing, _this.vaultMissing) || other.vaultMissing == _this.vaultMissing)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as AuthState;
  return Object.hash(runtimeType,_this.lifecycle,_this.activity,_this.appLockEnabled,_this.vaultPasswordEnabled,_this.biometricUnlockEnabled,_this.onboardingComplete,_this.isLocked,_this.secretsAccessible,_this.nativeSuspended,_this.covered,_this.vaultMissing,_this.error);
}

@override
String toString() {
  final _this = this as AuthState;
  return 'AuthState(lifecycle: ${_this.lifecycle}, activity: ${_this.activity}, appLockEnabled: ${_this.appLockEnabled}, vaultPasswordEnabled: ${_this.vaultPasswordEnabled}, biometricUnlockEnabled: ${_this.biometricUnlockEnabled}, onboardingComplete: ${_this.onboardingComplete}, isLocked: ${_this.isLocked}, secretsAccessible: ${_this.secretsAccessible}, nativeSuspended: ${_this.nativeSuspended}, covered: ${_this.covered}, vaultMissing: ${_this.vaultMissing}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $AuthStateCopyWith<$Res>  {
  factory $AuthStateCopyWith(AuthState value, $Res Function(AuthState) _then) = _$AuthStateCopyWithImpl;
@useResult
$Res call({
 AuthLifecycle lifecycle, AuthActivity activity, bool appLockEnabled, bool vaultPasswordEnabled, bool biometricUnlockEnabled, bool onboardingComplete, bool isLocked, bool secretsAccessible, bool nativeSuspended, bool covered, bool vaultMissing, AuthError? error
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
@pragma('vm:prefer-inline') @override $Res call({Object? lifecycle = null,Object? activity = null,Object? appLockEnabled = null,Object? vaultPasswordEnabled = null,Object? biometricUnlockEnabled = null,Object? onboardingComplete = null,Object? isLocked = null,Object? secretsAccessible = null,Object? nativeSuspended = null,Object? covered = null,Object? vaultMissing = null,Object? error = freezed,}) {
  return _then(AuthState(
lifecycle: null == lifecycle ? _self.lifecycle : lifecycle // ignore: cast_nullable_to_non_nullable
as AuthLifecycle,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as AuthActivity,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,vaultPasswordEnabled: null == vaultPasswordEnabled ? _self.vaultPasswordEnabled : vaultPasswordEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricUnlockEnabled: null == biometricUnlockEnabled ? _self.biometricUnlockEnabled : biometricUnlockEnabled // ignore: cast_nullable_to_non_nullable
as bool,onboardingComplete: null == onboardingComplete ? _self.onboardingComplete : onboardingComplete // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,secretsAccessible: null == secretsAccessible ? _self.secretsAccessible : secretsAccessible // ignore: cast_nullable_to_non_nullable
as bool,nativeSuspended: null == nativeSuspended ? _self.nativeSuspended : nativeSuspended // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,vaultMissing: null == vaultMissing ? _self.vaultMissing : vaultMissing // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AuthError?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthLifecycle lifecycle,  AuthActivity activity,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  AuthError? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.lifecycle,_that.activity,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthLifecycle lifecycle,  AuthActivity activity,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  AuthError? error)  $default,) {final _that = this;
switch (_that) {
case _AuthState():
return $default(_that.lifecycle,_that.activity,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthLifecycle lifecycle,  AuthActivity activity,  bool appLockEnabled,  bool vaultPasswordEnabled,  bool biometricUnlockEnabled,  bool onboardingComplete,  bool isLocked,  bool secretsAccessible,  bool nativeSuspended,  bool covered,  bool vaultMissing,  AuthError? error)?  $default,) {final _that = this;
switch (_that) {
case _AuthState() when $default != null:
return $default(_that.lifecycle,_that.activity,_that.appLockEnabled,_that.vaultPasswordEnabled,_that.biometricUnlockEnabled,_that.onboardingComplete,_that.isLocked,_that.secretsAccessible,_that.nativeSuspended,_that.covered,_that.vaultMissing,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _AuthState extends AuthState {
  const _AuthState({this.lifecycle = AuthLifecycle.initial, this.activity = AuthActivity.idle, this.appLockEnabled = false, this.vaultPasswordEnabled = false, this.biometricUnlockEnabled = false, this.onboardingComplete = false, this.isLocked = false, this.secretsAccessible = false, this.nativeSuspended = false, this.covered = false, this.vaultMissing = false, this.error}): super._();
  

@override@JsonKey() final  AuthLifecycle lifecycle;
@override@JsonKey() final  AuthActivity activity;
@override@JsonKey() final  bool appLockEnabled;
@override@JsonKey() final  bool vaultPasswordEnabled;
@override@JsonKey() final  bool biometricUnlockEnabled;
@override@JsonKey() final  bool onboardingComplete;
@override@JsonKey() final  bool isLocked;
@override@JsonKey() final  bool secretsAccessible;
@override@JsonKey() final  bool nativeSuspended;
@override@JsonKey() final  bool covered;
@override@JsonKey() final  bool vaultMissing;
@override final  AuthError? error;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthStateCopyWith<_AuthState> get copyWith => __$AuthStateCopyWithImpl<_AuthState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthState&&(identical(other.lifecycle, lifecycle) || other.lifecycle == lifecycle)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.vaultPasswordEnabled, vaultPasswordEnabled) || other.vaultPasswordEnabled == vaultPasswordEnabled)&&(identical(other.biometricUnlockEnabled, biometricUnlockEnabled) || other.biometricUnlockEnabled == biometricUnlockEnabled)&&(identical(other.onboardingComplete, onboardingComplete) || other.onboardingComplete == onboardingComplete)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.secretsAccessible, secretsAccessible) || other.secretsAccessible == secretsAccessible)&&(identical(other.nativeSuspended, nativeSuspended) || other.nativeSuspended == nativeSuspended)&&(identical(other.covered, covered) || other.covered == covered)&&(identical(other.vaultMissing, vaultMissing) || other.vaultMissing == vaultMissing)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lifecycle,activity,appLockEnabled,vaultPasswordEnabled,biometricUnlockEnabled,onboardingComplete,isLocked,secretsAccessible,nativeSuspended,covered,vaultMissing,error);
}

@override
String toString() {
    return 'AuthState(lifecycle: $lifecycle, activity: $activity, appLockEnabled: $appLockEnabled, vaultPasswordEnabled: $vaultPasswordEnabled, biometricUnlockEnabled: $biometricUnlockEnabled, onboardingComplete: $onboardingComplete, isLocked: $isLocked, secretsAccessible: $secretsAccessible, nativeSuspended: $nativeSuspended, covered: $covered, vaultMissing: $vaultMissing, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AuthStateCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory _$AuthStateCopyWith(_AuthState value, $Res Function(_AuthState) _then) = __$AuthStateCopyWithImpl;
@override @useResult
$Res call({
 AuthLifecycle lifecycle, AuthActivity activity, bool appLockEnabled, bool vaultPasswordEnabled, bool biometricUnlockEnabled, bool onboardingComplete, bool isLocked, bool secretsAccessible, bool nativeSuspended, bool covered, bool vaultMissing, AuthError? error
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
@override @pragma('vm:prefer-inline') $Res call({Object? lifecycle = null,Object? activity = null,Object? appLockEnabled = null,Object? vaultPasswordEnabled = null,Object? biometricUnlockEnabled = null,Object? onboardingComplete = null,Object? isLocked = null,Object? secretsAccessible = null,Object? nativeSuspended = null,Object? covered = null,Object? vaultMissing = null,Object? error = freezed,}) {
  return _then(_AuthState(
lifecycle: null == lifecycle ? _self.lifecycle : lifecycle // ignore: cast_nullable_to_non_nullable
as AuthLifecycle,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as AuthActivity,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,vaultPasswordEnabled: null == vaultPasswordEnabled ? _self.vaultPasswordEnabled : vaultPasswordEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricUnlockEnabled: null == biometricUnlockEnabled ? _self.biometricUnlockEnabled : biometricUnlockEnabled // ignore: cast_nullable_to_non_nullable
as bool,onboardingComplete: null == onboardingComplete ? _self.onboardingComplete : onboardingComplete // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,secretsAccessible: null == secretsAccessible ? _self.secretsAccessible : secretsAccessible // ignore: cast_nullable_to_non_nullable
as bool,nativeSuspended: null == nativeSuspended ? _self.nativeSuspended : nativeSuspended // ignore: cast_nullable_to_non_nullable
as bool,covered: null == covered ? _self.covered : covered // ignore: cast_nullable_to_non_nullable
as bool,vaultMissing: null == vaultMissing ? _self.vaultMissing : vaultMissing // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AuthError?,
  ));
}


}

// dart format on
