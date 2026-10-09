// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_mutation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferMutationState {

 TransferMutationStatus get status; String? get message; bool get didImport; int get added; int get skipped;
/// Create a copy of TransferMutationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferMutationStateCopyWith<TransferMutationState> get copyWith => _$TransferMutationStateCopyWithImpl<TransferMutationState>(this as TransferMutationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferMutationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMutationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.didImport, _this.didImport) || other.didImport == _this.didImport)&&(identical(other.added, _this.added) || other.added == _this.added)&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped));
}


@override
int get hashCode {
  final _this = this as TransferMutationState;
  return Object.hash(runtimeType,_this.status,_this.message,_this.didImport,_this.added,_this.skipped);
}

@override
String toString() {
  final _this = this as TransferMutationState;
  return 'TransferMutationState(status: ${_this.status}, message: ${_this.message}, didImport: ${_this.didImport}, added: ${_this.added}, skipped: ${_this.skipped})';
}


}

/// @nodoc
abstract mixin class $TransferMutationStateCopyWith<$Res>  {
  factory $TransferMutationStateCopyWith(TransferMutationState value, $Res Function(TransferMutationState) _then) = _$TransferMutationStateCopyWithImpl;
@useResult
$Res call({
 TransferMutationStatus status, String? message, bool didImport, int added, int skipped
});




}
/// @nodoc
class _$TransferMutationStateCopyWithImpl<$Res>
    implements $TransferMutationStateCopyWith<$Res> {
  _$TransferMutationStateCopyWithImpl(this._self, this._then);

  final TransferMutationState _self;
  final $Res Function(TransferMutationState) _then;

/// Create a copy of TransferMutationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? message = freezed,Object? didImport = null,Object? added = null,Object? skipped = null,}) {
  return _then(TransferMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransferMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,didImport: null == didImport ? _self.didImport : didImport // ignore: cast_nullable_to_non_nullable
as bool,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferMutationState].
extension TransferMutationStatePatterns on TransferMutationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferMutationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferMutationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferMutationState value)  $default,){
final _that = this;
switch (_that) {
case _TransferMutationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferMutationState value)?  $default,){
final _that = this;
switch (_that) {
case _TransferMutationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferMutationStatus status,  String? message,  bool didImport,  int added,  int skipped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferMutationState() when $default != null:
return $default(_that.status,_that.message,_that.didImport,_that.added,_that.skipped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferMutationStatus status,  String? message,  bool didImport,  int added,  int skipped)  $default,) {final _that = this;
switch (_that) {
case _TransferMutationState():
return $default(_that.status,_that.message,_that.didImport,_that.added,_that.skipped);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferMutationStatus status,  String? message,  bool didImport,  int added,  int skipped)?  $default,) {final _that = this;
switch (_that) {
case _TransferMutationState() when $default != null:
return $default(_that.status,_that.message,_that.didImport,_that.added,_that.skipped);case _:
  return null;

}
}

}

/// @nodoc


class _TransferMutationState implements TransferMutationState {
  const _TransferMutationState({this.status = TransferMutationStatus.idle, this.message, this.didImport = false, this.added = 0, this.skipped = 0});
  

@override@JsonKey() final  TransferMutationStatus status;
@override final  String? message;
@override@JsonKey() final  bool didImport;
@override@JsonKey() final  int added;
@override@JsonKey() final  int skipped;

/// Create a copy of TransferMutationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferMutationStateCopyWith<_TransferMutationState> get copyWith => __$TransferMutationStateCopyWithImpl<_TransferMutationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferMutationState&&(identical(other.status, status) || other.status == status)&&(identical(other.message, message) || other.message == message)&&(identical(other.didImport, didImport) || other.didImport == didImport)&&(identical(other.added, added) || other.added == added)&&(identical(other.skipped, skipped) || other.skipped == skipped));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,message,didImport,added,skipped);
}

@override
String toString() {
    return 'TransferMutationState(status: $status, message: $message, didImport: $didImport, added: $added, skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class _$TransferMutationStateCopyWith<$Res> implements $TransferMutationStateCopyWith<$Res> {
  factory _$TransferMutationStateCopyWith(_TransferMutationState value, $Res Function(_TransferMutationState) _then) = __$TransferMutationStateCopyWithImpl;
@override @useResult
$Res call({
 TransferMutationStatus status, String? message, bool didImport, int added, int skipped
});




}
/// @nodoc
class __$TransferMutationStateCopyWithImpl<$Res>
    implements _$TransferMutationStateCopyWith<$Res> {
  __$TransferMutationStateCopyWithImpl(this._self, this._then);

  final _TransferMutationState _self;
  final $Res Function(_TransferMutationState) _then;

/// Create a copy of TransferMutationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? message = freezed,Object? didImport = null,Object? added = null,Object? skipped = null,}) {
  return _then(_TransferMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransferMutationStatus,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,didImport: null == didImport ? _self.didImport : didImport // ignore: cast_nullable_to_non_nullable
as bool,added: null == added ? _self.added : added // ignore: cast_nullable_to_non_nullable
as int,skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
