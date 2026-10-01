// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_query_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityQueryState {

 SecurityQueryStatus get status; bool get appLockEnabled; bool get screenPrivacyEnabled; bool get isLocked; String? get errorMessage;
/// Create a copy of SecurityQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityQueryStateCopyWith<SecurityQueryState> get copyWith => _$SecurityQueryStateCopyWithImpl<SecurityQueryState>(this as SecurityQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecurityQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.appLockEnabled, _this.appLockEnabled) || other.appLockEnabled == _this.appLockEnabled)&&(identical(other.screenPrivacyEnabled, _this.screenPrivacyEnabled) || other.screenPrivacyEnabled == _this.screenPrivacyEnabled)&&(identical(other.isLocked, _this.isLocked) || other.isLocked == _this.isLocked)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as SecurityQueryState;
  return Object.hash(runtimeType,_this.status,_this.appLockEnabled,_this.screenPrivacyEnabled,_this.isLocked,_this.errorMessage);
}

@override
String toString() {
  final _this = this as SecurityQueryState;
  return 'SecurityQueryState(status: ${_this.status}, appLockEnabled: ${_this.appLockEnabled}, screenPrivacyEnabled: ${_this.screenPrivacyEnabled}, isLocked: ${_this.isLocked}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $SecurityQueryStateCopyWith<$Res>  {
  factory $SecurityQueryStateCopyWith(SecurityQueryState value, $Res Function(SecurityQueryState) _then) = _$SecurityQueryStateCopyWithImpl;
@useResult
$Res call({
 SecurityQueryStatus status, bool appLockEnabled, bool screenPrivacyEnabled, bool isLocked, String? errorMessage
});




}
/// @nodoc
class _$SecurityQueryStateCopyWithImpl<$Res>
    implements $SecurityQueryStateCopyWith<$Res> {
  _$SecurityQueryStateCopyWithImpl(this._self, this._then);

  final SecurityQueryState _self;
  final $Res Function(SecurityQueryState) _then;

/// Create a copy of SecurityQueryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? appLockEnabled = null,Object? screenPrivacyEnabled = null,Object? isLocked = null,Object? errorMessage = freezed,}) {
  return _then(SecurityQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SecurityQueryStatus,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,screenPrivacyEnabled: null == screenPrivacyEnabled ? _self.screenPrivacyEnabled : screenPrivacyEnabled // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SecurityQueryState].
extension SecurityQueryStatePatterns on SecurityQueryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecurityQueryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecurityQueryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecurityQueryState value)  $default,){
final _that = this;
switch (_that) {
case _SecurityQueryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecurityQueryState value)?  $default,){
final _that = this;
switch (_that) {
case _SecurityQueryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SecurityQueryStatus status,  bool appLockEnabled,  bool screenPrivacyEnabled,  bool isLocked,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecurityQueryState() when $default != null:
return $default(_that.status,_that.appLockEnabled,_that.screenPrivacyEnabled,_that.isLocked,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SecurityQueryStatus status,  bool appLockEnabled,  bool screenPrivacyEnabled,  bool isLocked,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _SecurityQueryState():
return $default(_that.status,_that.appLockEnabled,_that.screenPrivacyEnabled,_that.isLocked,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SecurityQueryStatus status,  bool appLockEnabled,  bool screenPrivacyEnabled,  bool isLocked,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _SecurityQueryState() when $default != null:
return $default(_that.status,_that.appLockEnabled,_that.screenPrivacyEnabled,_that.isLocked,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _SecurityQueryState implements SecurityQueryState {
  const _SecurityQueryState({this.status = SecurityQueryStatus.initial, this.appLockEnabled = false, this.screenPrivacyEnabled = true, this.isLocked = false, this.errorMessage});
  

@override@JsonKey() final  SecurityQueryStatus status;
@override@JsonKey() final  bool appLockEnabled;
@override@JsonKey() final  bool screenPrivacyEnabled;
@override@JsonKey() final  bool isLocked;
@override final  String? errorMessage;

/// Create a copy of SecurityQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecurityQueryStateCopyWith<_SecurityQueryState> get copyWith => __$SecurityQueryStateCopyWithImpl<_SecurityQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecurityQueryState&&(identical(other.status, status) || other.status == status)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.screenPrivacyEnabled, screenPrivacyEnabled) || other.screenPrivacyEnabled == screenPrivacyEnabled)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,appLockEnabled,screenPrivacyEnabled,isLocked,errorMessage);
}

@override
String toString() {
    return 'SecurityQueryState(status: $status, appLockEnabled: $appLockEnabled, screenPrivacyEnabled: $screenPrivacyEnabled, isLocked: $isLocked, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$SecurityQueryStateCopyWith<$Res> implements $SecurityQueryStateCopyWith<$Res> {
  factory _$SecurityQueryStateCopyWith(_SecurityQueryState value, $Res Function(_SecurityQueryState) _then) = __$SecurityQueryStateCopyWithImpl;
@override @useResult
$Res call({
 SecurityQueryStatus status, bool appLockEnabled, bool screenPrivacyEnabled, bool isLocked, String? errorMessage
});




}
/// @nodoc
class __$SecurityQueryStateCopyWithImpl<$Res>
    implements _$SecurityQueryStateCopyWith<$Res> {
  __$SecurityQueryStateCopyWithImpl(this._self, this._then);

  final _SecurityQueryState _self;
  final $Res Function(_SecurityQueryState) _then;

/// Create a copy of SecurityQueryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? appLockEnabled = null,Object? screenPrivacyEnabled = null,Object? isLocked = null,Object? errorMessage = freezed,}) {
  return _then(_SecurityQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SecurityQueryStatus,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,screenPrivacyEnabled: null == screenPrivacyEnabled ? _self.screenPrivacyEnabled : screenPrivacyEnabled // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
