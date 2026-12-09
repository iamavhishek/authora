// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_mutation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityMutationState {

 SecurityMutationStatus get status; SecurityMutationOperation? get operation; String? get message;
/// Create a copy of SecurityMutationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityMutationStateCopyWith<SecurityMutationState> get copyWith => _$SecurityMutationStateCopyWithImpl<SecurityMutationState>(this as SecurityMutationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SecurityMutationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityMutationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.operation, _this.operation) || other.operation == _this.operation)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as SecurityMutationState;
  return Object.hash(runtimeType,_this.status,_this.operation,_this.message);
}

@override
String toString() {
  final _this = this as SecurityMutationState;
  return 'SecurityMutationState(status: ${_this.status}, operation: ${_this.operation}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SecurityMutationStateCopyWith<$Res>  {
  factory $SecurityMutationStateCopyWith(SecurityMutationState value, $Res Function(SecurityMutationState) _then) = _$SecurityMutationStateCopyWithImpl;
@useResult
$Res call({
 SecurityMutationStatus status, SecurityMutationOperation? operation, String? message
});




}
/// @nodoc
class _$SecurityMutationStateCopyWithImpl<$Res>
    implements $SecurityMutationStateCopyWith<$Res> {
  _$SecurityMutationStateCopyWithImpl(this._self, this._then);

  final SecurityMutationState _self;
  final $Res Function(SecurityMutationState) _then;

/// Create a copy of SecurityMutationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? operation = freezed,Object? message = freezed,}) {
  return _then(SecurityMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SecurityMutationStatus,operation: freezed == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as SecurityMutationOperation?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SecurityMutationState].
extension SecurityMutationStatePatterns on SecurityMutationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SecurityMutationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SecurityMutationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SecurityMutationState value)  $default,){
final _that = this;
switch (_that) {
case _SecurityMutationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SecurityMutationState value)?  $default,){
final _that = this;
switch (_that) {
case _SecurityMutationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SecurityMutationStatus status,  SecurityMutationOperation? operation,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SecurityMutationState() when $default != null:
return $default(_that.status,_that.operation,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SecurityMutationStatus status,  SecurityMutationOperation? operation,  String? message)  $default,) {final _that = this;
switch (_that) {
case _SecurityMutationState():
return $default(_that.status,_that.operation,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SecurityMutationStatus status,  SecurityMutationOperation? operation,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _SecurityMutationState() when $default != null:
return $default(_that.status,_that.operation,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _SecurityMutationState implements SecurityMutationState {
  const _SecurityMutationState({this.status = SecurityMutationStatus.idle, this.operation, this.message});
  

@override@JsonKey() final  SecurityMutationStatus status;
@override final  SecurityMutationOperation? operation;
@override final  String? message;

/// Create a copy of SecurityMutationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SecurityMutationStateCopyWith<_SecurityMutationState> get copyWith => __$SecurityMutationStateCopyWithImpl<_SecurityMutationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SecurityMutationState&&(identical(other.status, status) || other.status == status)&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,operation,message);
}

@override
String toString() {
    return 'SecurityMutationState(status: $status, operation: $operation, message: $message)';
}


}

/// @nodoc
abstract mixin class _$SecurityMutationStateCopyWith<$Res> implements $SecurityMutationStateCopyWith<$Res> {
  factory _$SecurityMutationStateCopyWith(_SecurityMutationState value, $Res Function(_SecurityMutationState) _then) = __$SecurityMutationStateCopyWithImpl;
@override @useResult
$Res call({
 SecurityMutationStatus status, SecurityMutationOperation? operation, String? message
});




}
/// @nodoc
class __$SecurityMutationStateCopyWithImpl<$Res>
    implements _$SecurityMutationStateCopyWith<$Res> {
  __$SecurityMutationStateCopyWithImpl(this._self, this._then);

  final _SecurityMutationState _self;
  final $Res Function(_SecurityMutationState) _then;

/// Create a copy of SecurityMutationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? operation = freezed,Object? message = freezed,}) {
  return _then(_SecurityMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SecurityMutationStatus,operation: freezed == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as SecurityMutationOperation?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
