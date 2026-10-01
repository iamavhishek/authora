// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trash_query_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TrashQueryState {

 TrashQueryStatus get status; List<AccountSummary> get accounts; String? get errorMessage;
/// Create a copy of TrashQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrashQueryStateCopyWith<TrashQueryState> get copyWith => _$TrashQueryStateCopyWithImpl<TrashQueryState>(this as TrashQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrashQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrashQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.accounts, _this.accounts)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as TrashQueryState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.accounts),_this.errorMessage);
}

@override
String toString() {
  final _this = this as TrashQueryState;
  return 'TrashQueryState(status: ${_this.status}, accounts: ${_this.accounts}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $TrashQueryStateCopyWith<$Res>  {
  factory $TrashQueryStateCopyWith(TrashQueryState value, $Res Function(TrashQueryState) _then) = _$TrashQueryStateCopyWithImpl;
@useResult
$Res call({
 TrashQueryStatus status, List<AccountSummary> accounts, String? errorMessage
});




}
/// @nodoc
class _$TrashQueryStateCopyWithImpl<$Res>
    implements $TrashQueryStateCopyWith<$Res> {
  _$TrashQueryStateCopyWithImpl(this._self, this._then);

  final TrashQueryState _self;
  final $Res Function(TrashQueryState) _then;

/// Create a copy of TrashQueryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? accounts = null,Object? errorMessage = freezed,}) {
  return _then(TrashQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TrashQueryStatus,accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<AccountSummary>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TrashQueryState].
extension TrashQueryStatePatterns on TrashQueryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrashQueryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrashQueryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrashQueryState value)  $default,){
final _that = this;
switch (_that) {
case _TrashQueryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrashQueryState value)?  $default,){
final _that = this;
switch (_that) {
case _TrashQueryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TrashQueryStatus status,  List<AccountSummary> accounts,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrashQueryState() when $default != null:
return $default(_that.status,_that.accounts,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TrashQueryStatus status,  List<AccountSummary> accounts,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _TrashQueryState():
return $default(_that.status,_that.accounts,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TrashQueryStatus status,  List<AccountSummary> accounts,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _TrashQueryState() when $default != null:
return $default(_that.status,_that.accounts,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _TrashQueryState implements TrashQueryState {
  const _TrashQueryState({this.status = TrashQueryStatus.initial,  List<AccountSummary> accounts = const [], this.errorMessage}): _accounts = accounts;
  

@override@JsonKey() final  TrashQueryStatus status;
 final  List<AccountSummary> _accounts;
@override@JsonKey() List<AccountSummary> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}

@override final  String? errorMessage;

/// Create a copy of TrashQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrashQueryStateCopyWith<_TrashQueryState> get copyWith => __$TrashQueryStateCopyWithImpl<_TrashQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrashQueryState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.accounts, _accounts)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_accounts),errorMessage);
}

@override
String toString() {
    return 'TrashQueryState(status: $status, accounts: $accounts, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$TrashQueryStateCopyWith<$Res> implements $TrashQueryStateCopyWith<$Res> {
  factory _$TrashQueryStateCopyWith(_TrashQueryState value, $Res Function(_TrashQueryState) _then) = __$TrashQueryStateCopyWithImpl;
@override @useResult
$Res call({
 TrashQueryStatus status, List<AccountSummary> accounts, String? errorMessage
});




}
/// @nodoc
class __$TrashQueryStateCopyWithImpl<$Res>
    implements _$TrashQueryStateCopyWith<$Res> {
  __$TrashQueryStateCopyWithImpl(this._self, this._then);

  final _TrashQueryState _self;
  final $Res Function(_TrashQueryState) _then;

/// Create a copy of TrashQueryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? accounts = null,Object? errorMessage = freezed,}) {
  return _then(_TrashQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TrashQueryStatus,accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<AccountSummary>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
