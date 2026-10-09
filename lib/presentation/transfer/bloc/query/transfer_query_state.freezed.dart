// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_query_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferQueryState {

 TransferQueryStatus get status; List<AccountSummary> get preview; String? get errorMessage;
/// Create a copy of TransferQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferQueryStateCopyWith<TransferQueryState> get copyWith => _$TransferQueryStateCopyWithImpl<TransferQueryState>(this as TransferQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.preview, _this.preview)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as TransferQueryState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.preview),_this.errorMessage);
}

@override
String toString() {
  final _this = this as TransferQueryState;
  return 'TransferQueryState(status: ${_this.status}, preview: ${_this.preview}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $TransferQueryStateCopyWith<$Res>  {
  factory $TransferQueryStateCopyWith(TransferQueryState value, $Res Function(TransferQueryState) _then) = _$TransferQueryStateCopyWithImpl;
@useResult
$Res call({
 TransferQueryStatus status, List<AccountSummary> preview, String? errorMessage
});




}
/// @nodoc
class _$TransferQueryStateCopyWithImpl<$Res>
    implements $TransferQueryStateCopyWith<$Res> {
  _$TransferQueryStateCopyWithImpl(this._self, this._then);

  final TransferQueryState _self;
  final $Res Function(TransferQueryState) _then;

/// Create a copy of TransferQueryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? preview = null,Object? errorMessage = freezed,}) {
  return _then(TransferQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransferQueryStatus,preview: null == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as List<AccountSummary>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferQueryState].
extension TransferQueryStatePatterns on TransferQueryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferQueryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferQueryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferQueryState value)  $default,){
final _that = this;
switch (_that) {
case _TransferQueryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferQueryState value)?  $default,){
final _that = this;
switch (_that) {
case _TransferQueryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferQueryStatus status,  List<AccountSummary> preview,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferQueryState() when $default != null:
return $default(_that.status,_that.preview,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferQueryStatus status,  List<AccountSummary> preview,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _TransferQueryState():
return $default(_that.status,_that.preview,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferQueryStatus status,  List<AccountSummary> preview,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _TransferQueryState() when $default != null:
return $default(_that.status,_that.preview,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _TransferQueryState implements TransferQueryState {
  const _TransferQueryState({this.status = TransferQueryStatus.initial,  List<AccountSummary> preview = const [], this.errorMessage}): _preview = preview;
  

@override@JsonKey() final  TransferQueryStatus status;
 final  List<AccountSummary> _preview;
@override@JsonKey() List<AccountSummary> get preview {
  if (_preview is EqualUnmodifiableListView) return _preview;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_preview);
}

@override final  String? errorMessage;

/// Create a copy of TransferQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferQueryStateCopyWith<_TransferQueryState> get copyWith => __$TransferQueryStateCopyWithImpl<_TransferQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferQueryState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.preview, _preview)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_preview),errorMessage);
}

@override
String toString() {
    return 'TransferQueryState(status: $status, preview: $preview, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$TransferQueryStateCopyWith<$Res> implements $TransferQueryStateCopyWith<$Res> {
  factory _$TransferQueryStateCopyWith(_TransferQueryState value, $Res Function(_TransferQueryState) _then) = __$TransferQueryStateCopyWithImpl;
@override @useResult
$Res call({
 TransferQueryStatus status, List<AccountSummary> preview, String? errorMessage
});




}
/// @nodoc
class __$TransferQueryStateCopyWithImpl<$Res>
    implements _$TransferQueryStateCopyWith<$Res> {
  __$TransferQueryStateCopyWithImpl(this._self, this._then);

  final _TransferQueryState _self;
  final $Res Function(_TransferQueryState) _then;

/// Create a copy of TransferQueryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? preview = null,Object? errorMessage = freezed,}) {
  return _then(_TransferQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransferQueryStatus,preview: null == preview ? _self._preview : preview // ignore: cast_nullable_to_non_nullable
as List<AccountSummary>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
