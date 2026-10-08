// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag_mutation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagMutationState {

 TagMutationStatus get status; String? get createdTag; String? get accountId;
/// Create a copy of TagMutationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagMutationStateCopyWith<TagMutationState> get copyWith => _$TagMutationStateCopyWithImpl<TagMutationState>(this as TagMutationState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagMutationState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagMutationState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdTag, _this.createdTag) || other.createdTag == _this.createdTag)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId));
}


@override
int get hashCode {
  final _this = this as TagMutationState;
  return Object.hash(runtimeType,_this.status,_this.createdTag,_this.accountId);
}

@override
String toString() {
  final _this = this as TagMutationState;
  return 'TagMutationState(status: ${_this.status}, createdTag: ${_this.createdTag}, accountId: ${_this.accountId})';
}


}

/// @nodoc
abstract mixin class $TagMutationStateCopyWith<$Res>  {
  factory $TagMutationStateCopyWith(TagMutationState value, $Res Function(TagMutationState) _then) = _$TagMutationStateCopyWithImpl;
@useResult
$Res call({
 TagMutationStatus status, String? createdTag, String? accountId
});




}
/// @nodoc
class _$TagMutationStateCopyWithImpl<$Res>
    implements $TagMutationStateCopyWith<$Res> {
  _$TagMutationStateCopyWithImpl(this._self, this._then);

  final TagMutationState _self;
  final $Res Function(TagMutationState) _then;

/// Create a copy of TagMutationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? createdTag = freezed,Object? accountId = freezed,}) {
  return _then(TagMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TagMutationStatus,createdTag: freezed == createdTag ? _self.createdTag : createdTag // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TagMutationState].
extension TagMutationStatePatterns on TagMutationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagMutationState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagMutationState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagMutationState value)  $default,){
final _that = this;
switch (_that) {
case _TagMutationState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagMutationState value)?  $default,){
final _that = this;
switch (_that) {
case _TagMutationState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TagMutationStatus status,  String? createdTag,  String? accountId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagMutationState() when $default != null:
return $default(_that.status,_that.createdTag,_that.accountId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TagMutationStatus status,  String? createdTag,  String? accountId)  $default,) {final _that = this;
switch (_that) {
case _TagMutationState():
return $default(_that.status,_that.createdTag,_that.accountId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TagMutationStatus status,  String? createdTag,  String? accountId)?  $default,) {final _that = this;
switch (_that) {
case _TagMutationState() when $default != null:
return $default(_that.status,_that.createdTag,_that.accountId);case _:
  return null;

}
}

}

/// @nodoc


class _TagMutationState implements TagMutationState {
  const _TagMutationState({this.status = TagMutationStatus.initial, this.createdTag, this.accountId});
  

@override@JsonKey() final  TagMutationStatus status;
@override final  String? createdTag;
@override final  String? accountId;

/// Create a copy of TagMutationState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagMutationStateCopyWith<_TagMutationState> get copyWith => __$TagMutationStateCopyWithImpl<_TagMutationState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagMutationState&&(identical(other.status, status) || other.status == status)&&(identical(other.createdTag, createdTag) || other.createdTag == createdTag)&&(identical(other.accountId, accountId) || other.accountId == accountId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,createdTag,accountId);
}

@override
String toString() {
    return 'TagMutationState(status: $status, createdTag: $createdTag, accountId: $accountId)';
}


}

/// @nodoc
abstract mixin class _$TagMutationStateCopyWith<$Res> implements $TagMutationStateCopyWith<$Res> {
  factory _$TagMutationStateCopyWith(_TagMutationState value, $Res Function(_TagMutationState) _then) = __$TagMutationStateCopyWithImpl;
@override @useResult
$Res call({
 TagMutationStatus status, String? createdTag, String? accountId
});




}
/// @nodoc
class __$TagMutationStateCopyWithImpl<$Res>
    implements _$TagMutationStateCopyWith<$Res> {
  __$TagMutationStateCopyWithImpl(this._self, this._then);

  final _TagMutationState _self;
  final $Res Function(_TagMutationState) _then;

/// Create a copy of TagMutationState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? createdTag = freezed,Object? accountId = freezed,}) {
  return _then(_TagMutationState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TagMutationStatus,createdTag: freezed == createdTag ? _self.createdTag : createdTag // ignore: cast_nullable_to_non_nullable
as String?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
