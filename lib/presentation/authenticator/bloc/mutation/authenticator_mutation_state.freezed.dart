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

 AuthenticatorMutationStatus get status; String? get message;
/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationStateCopyWith<AuthenticatorMutationState> get copyWith => _$AuthenticatorMutationStateCopyWithImpl<AuthenticatorMutationState>(this as AuthenticatorMutationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthenticatorMutationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as AuthenticatorMutationState;
  return Object.hash(runtimeType,_this.status,_this.message);
}

@override
String toString() {
  final _this = this as AuthenticatorMutationState;
  return 'AuthenticatorMutationState(status: ${_this.status}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationStateCopyWith<$Res>  {
  factory $AuthenticatorMutationStateCopyWith(AuthenticatorMutationState value, $Res Function(AuthenticatorMutationState) _then) = _$AuthenticatorMutationStateCopyWithImpl;
@useResult
$Res call({
 AuthenticatorMutationStatus status, String? message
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? message = freezed,}) {
  return _then(AuthenticatorMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthenticatorMutationStatus status,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
return $default(_that.status,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthenticatorMutationStatus status,  String? message)  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState():
return $default(_that.status,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthenticatorMutationStatus status,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorMutationState() when $default != null:
return $default(_that.status,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _AuthenticatorMutationState implements AuthenticatorMutationState {
  const _AuthenticatorMutationState({this.status = AuthenticatorMutationStatus.idle, this.message});
  

@override@JsonKey() final  AuthenticatorMutationStatus status;
@override final  String? message;

/// Create a copy of AuthenticatorMutationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticatorMutationStateCopyWith<_AuthenticatorMutationState> get copyWith => __$AuthenticatorMutationStateCopyWithImpl<_AuthenticatorMutationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticatorMutationState&&(identical(other.status, status) || other.status == status)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,message);
}

@override
String toString() {
    return 'AuthenticatorMutationState(status: $status, message: $message)';
}


}

/// @nodoc
abstract mixin class _$AuthenticatorMutationStateCopyWith<$Res> implements $AuthenticatorMutationStateCopyWith<$Res> {
  factory _$AuthenticatorMutationStateCopyWith(_AuthenticatorMutationState value, $Res Function(_AuthenticatorMutationState) _then) = __$AuthenticatorMutationStateCopyWithImpl;
@override @useResult
$Res call({
 AuthenticatorMutationStatus status, String? message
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? message = freezed,}) {
  return _then(_AuthenticatorMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
