// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag_query_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagQueryState {

 TagQueryStatus get status; List<String> get tags;
/// Create a copy of TagQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagQueryStateCopyWith<TagQueryState> get copyWith => _$TagQueryStateCopyWithImpl<TagQueryState>(this as TagQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TagQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TagQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as TagQueryState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as TagQueryState;
  return 'TagQueryState(status: ${_this.status}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $TagQueryStateCopyWith<$Res>  {
  factory $TagQueryStateCopyWith(TagQueryState value, $Res Function(TagQueryState) _then) = _$TagQueryStateCopyWithImpl;
@useResult
$Res call({
 TagQueryStatus status, List<String> tags
});




}
/// @nodoc
class _$TagQueryStateCopyWithImpl<$Res>
    implements $TagQueryStateCopyWith<$Res> {
  _$TagQueryStateCopyWithImpl(this._self, this._then);

  final TagQueryState _self;
  final $Res Function(TagQueryState) _then;

/// Create a copy of TagQueryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? tags = null,}) {
  return _then(TagQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TagQueryStatus,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [TagQueryState].
extension TagQueryStatePatterns on TagQueryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TagQueryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TagQueryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TagQueryState value)  $default,){
final _that = this;
switch (_that) {
case _TagQueryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TagQueryState value)?  $default,){
final _that = this;
switch (_that) {
case _TagQueryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TagQueryStatus status,  List<String> tags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TagQueryState() when $default != null:
return $default(_that.status,_that.tags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TagQueryStatus status,  List<String> tags)  $default,) {final _that = this;
switch (_that) {
case _TagQueryState():
return $default(_that.status,_that.tags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TagQueryStatus status,  List<String> tags)?  $default,) {final _that = this;
switch (_that) {
case _TagQueryState() when $default != null:
return $default(_that.status,_that.tags);case _:
  return null;

}
}

}

/// @nodoc


class _TagQueryState implements TagQueryState {
  const _TagQueryState({this.status = TagQueryStatus.initial,  List<String> tags = const []}): _tags = tags;
  

@override@JsonKey() final  TagQueryStatus status;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of TagQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TagQueryStateCopyWith<_TagQueryState> get copyWith => __$TagQueryStateCopyWithImpl<_TagQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TagQueryState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_tags));
}

@override
String toString() {
    return 'TagQueryState(status: $status, tags: $tags)';
}


}

/// @nodoc
abstract mixin class _$TagQueryStateCopyWith<$Res> implements $TagQueryStateCopyWith<$Res> {
  factory _$TagQueryStateCopyWith(_TagQueryState value, $Res Function(_TagQueryState) _then) = __$TagQueryStateCopyWithImpl;
@override @useResult
$Res call({
 TagQueryStatus status, List<String> tags
});




}
/// @nodoc
class __$TagQueryStateCopyWithImpl<$Res>
    implements _$TagQueryStateCopyWith<$Res> {
  __$TagQueryStateCopyWithImpl(this._self, this._then);

  final _TagQueryState _self;
  final $Res Function(_TagQueryState) _then;

/// Create a copy of TagQueryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? tags = null,}) {
  return _then(_TagQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TagQueryStatus,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
