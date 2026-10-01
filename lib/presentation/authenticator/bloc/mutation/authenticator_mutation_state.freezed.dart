// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authenticator_mutation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthenticatorMutationState {

 AuthenticatorMutationStatus get status; String? get message;/// One-shot HOTP result with an [operationId] so the UI consumes it
/// exactly once into query state instead of replaying generic success.
 GeneratedCode? get hotpCode; int get operationId;/// Safe review-screen model. Secrets stay in the BLoC's private draft.
 EnrollmentPreview? get preview;/// Set when an import needs explicit weak-key confirmation.
 String? get weakWarning;
/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationStateCopyWith<AuthenticatorMutationState> get copyWith => _$AuthenticatorMutationStateCopyWithImpl<AuthenticatorMutationState>(this as AuthenticatorMutationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthenticatorMutationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.hotpCode, _this.hotpCode) || other.hotpCode == _this.hotpCode)&&(identical(other.operationId, _this.operationId) || other.operationId == _this.operationId)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.weakWarning, _this.weakWarning) || other.weakWarning == _this.weakWarning));
}


@override
int get hashCode {
  final _this = this as AuthenticatorMutationState;
  return Object.hash(runtimeType,_this.status,_this.message,_this.hotpCode,_this.operationId,_this.preview,_this.weakWarning);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationStateCopyWith<$Res>  {
  factory $AuthenticatorMutationStateCopyWith(AuthenticatorMutationState value, $Res Function(AuthenticatorMutationState) _then) = _$AuthenticatorMutationStateCopyWithImpl;
@useResult
$Res call({
 AuthenticatorMutationStatus status, String? message, GeneratedCode? hotpCode, int operationId, EnrollmentPreview? preview, String? weakWarning
});




}
/// @nodoc
class _$AuthenticatorMutationStateCopyWithImpl<$Res>
    implements $AuthenticatorMutationStateCopyWith<$Res> {
  _$AuthenticatorMutationStateCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationState _self;
  final $Res Function(AuthenticatorMutationState) _then;

/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? message = freezed,Object? hotpCode = freezed,Object? operationId = null,Object? preview = freezed,Object? weakWarning = freezed,}) {
  return _then(AuthenticatorMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,hotpCode: freezed == hotpCode ? _self.hotpCode : hotpCode // ignore: cast_nullable_to_non_nullable
as GeneratedCode?,operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as int,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as EnrollmentPreview?,weakWarning: freezed == weakWarning ? _self.weakWarning : weakWarning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthenticatorMutationState].
extension AuthenticatorMutationStatePatterns on AuthenticatorMutationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticatorMutationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticatorMutationState value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticatorMutationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticatorMutationState value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthenticatorMutationStatus status,  String? message,  GeneratedCode? hotpCode,  int operationId,  EnrollmentPreview? preview,  String? weakWarning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
return $default(_that.status,_that.message,_that.hotpCode,_that.operationId,_that.preview,_that.weakWarning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthenticatorMutationStatus status,  String? message,  GeneratedCode? hotpCode,  int operationId,  EnrollmentPreview? preview,  String? weakWarning)  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState():
return $default(_that.status,_that.message,_that.hotpCode,_that.operationId,_that.preview,_that.weakWarning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthenticatorMutationStatus status,  String? message,  GeneratedCode? hotpCode,  int operationId,  EnrollmentPreview? preview,  String? weakWarning)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
return $default(_that.status,_that.message,_that.hotpCode,_that.operationId,_that.preview,_that.weakWarning);case _:
  return null;

}
}

}

/// @nodoc


class _AuthenticatorMutationState implements AuthenticatorMutationState {
  const _AuthenticatorMutationState({this.status = AuthenticatorMutationStatus.idle, this.message, this.hotpCode, this.operationId = 0, this.preview, this.weakWarning});
  

@override@JsonKey() final  AuthenticatorMutationStatus status;
@override final  String? message;
/// One-shot HOTP result with an [operationId] so the UI consumes it
/// exactly once into query state instead of replaying generic success.
@override final  GeneratedCode? hotpCode;
@override@JsonKey() final  int operationId;
/// Safe review-screen model. Secrets stay in the BLoC's private draft.
@override final  EnrollmentPreview? preview;
/// Set when an import needs explicit weak-key confirmation.
@override final  String? weakWarning;

/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticatorMutationStateCopyWith<_AuthenticatorMutationState> get copyWith => __$AuthenticatorMutationStateCopyWithImpl<_AuthenticatorMutationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticatorMutationState&&(identical(other.status, status) || other.status == status)&&(identical(other.message, message) || other.message == message)&&(identical(other.hotpCode, hotpCode) || other.hotpCode == hotpCode)&&(identical(other.operationId, operationId) || other.operationId == operationId)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.weakWarning, weakWarning) || other.weakWarning == weakWarning));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,message,hotpCode,operationId,preview,weakWarning);
}



}

/// @nodoc
abstract mixin class _$AuthenticatorMutationStateCopyWith<$Res> implements $AuthenticatorMutationStateCopyWith<$Res> {
  factory _$AuthenticatorMutationStateCopyWith(_AuthenticatorMutationState value, $Res Function(_AuthenticatorMutationState) _then) = __$AuthenticatorMutationStateCopyWithImpl;
@override @useResult
$Res call({
 AuthenticatorMutationStatus status, String? message, GeneratedCode? hotpCode, int operationId, EnrollmentPreview? preview, String? weakWarning
});




}
/// @nodoc
class __$AuthenticatorMutationStateCopyWithImpl<$Res>
    implements _$AuthenticatorMutationStateCopyWith<$Res> {
  __$AuthenticatorMutationStateCopyWithImpl(this._self, this._then);

  final _AuthenticatorMutationState _self;
  final $Res Function(_AuthenticatorMutationState) _then;

/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? message = freezed,Object? hotpCode = freezed,Object? operationId = null,Object? preview = freezed,Object? weakWarning = freezed,}) {
  return _then(_AuthenticatorMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,hotpCode: freezed == hotpCode ? _self.hotpCode : hotpCode // ignore: cast_nullable_to_non_nullable
as GeneratedCode?,operationId: null == operationId ? _self.operationId : operationId // ignore: cast_nullable_to_non_nullable
as int,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as EnrollmentPreview?,weakWarning: freezed == weakWarning ? _self.weakWarning : weakWarning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
