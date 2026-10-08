// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag_mutation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagMutationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagMutationEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $TagMutationEventCopyWith<$Res>  {
$TagMutationEventCopyWith(TagMutationEvent _, $Res Function(TagMutationEvent) __);
}


/// Adds pattern-matching-related methods to [TagMutationEvent].
extension TagMutationEventPatterns on TagMutationEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TagMutationCreate value)?  create,TResult Function( TagMutationAssign value)?  assign,TResult Function( TagMutationReset value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TagMutationCreate() when create != null:
return create(_that);case TagMutationAssign() when assign != null:
return assign(_that);case TagMutationReset() when reset != null:
return reset(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TagMutationCreate value)  create,required TResult Function( TagMutationAssign value)  assign,required TResult Function( TagMutationReset value)  reset,}){
final _that = this;
switch (_that) {
case TagMutationCreate():
return create(_that);case TagMutationAssign():
return assign(_that);case TagMutationReset():
return reset(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TagMutationCreate value)?  create,TResult? Function( TagMutationAssign value)?  assign,TResult? Function( TagMutationReset value)?  reset,}){
final _that = this;
switch (_that) {
case TagMutationCreate() when create != null:
return create(_that);case TagMutationAssign() when assign != null:
return assign(_that);case TagMutationReset() when reset != null:
return reset(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String name)?  create,TResult Function( String accountId,  List<String> tags)?  assign,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TagMutationCreate() when create != null:
return create(_that.name);case TagMutationAssign() when assign != null:
return assign(_that.accountId,_that.tags);case TagMutationReset() when reset != null:
return reset();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String name)  create,required TResult Function( String accountId,  List<String> tags)  assign,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case TagMutationCreate():
return create(_that.name);case TagMutationAssign():
return assign(_that.accountId,_that.tags);case TagMutationReset():
return reset();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String name)?  create,TResult? Function( String accountId,  List<String> tags)?  assign,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case TagMutationCreate() when create != null:
return create(_that.name);case TagMutationAssign() when assign != null:
return assign(_that.accountId,_that.tags);case TagMutationReset() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class TagMutationCreate implements TagMutationEvent {
  const TagMutationCreate(this.name);
  

 final  String name;

/// Create a copy of TagMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagMutationCreateCopyWith<TagMutationCreate> get copyWith => _$TagMutationCreateCopyWithImpl<TagMutationCreate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagMutationCreate&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}



}

/// @nodoc
abstract mixin class $TagMutationCreateCopyWith<$Res> implements $TagMutationEventCopyWith<$Res> {
  factory $TagMutationCreateCopyWith(TagMutationCreate value, $Res Function(TagMutationCreate) _then) = _$TagMutationCreateCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$TagMutationCreateCopyWithImpl<$Res>
    implements $TagMutationCreateCopyWith<$Res> {
  _$TagMutationCreateCopyWithImpl(this._self, this._then);

  final TagMutationCreate _self;
  final $Res Function(TagMutationCreate) _then;

/// Create a copy of TagMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(TagMutationCreate(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TagMutationAssign implements TagMutationEvent {
  const TagMutationAssign({required this.accountId, required  List<String> tags}): _tags = tags;
  

 final  String accountId;
 final  List<String> _tags;
 List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}


/// Create a copy of TagMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TagMutationAssignCopyWith<TagMutationAssign> get copyWith => _$TagMutationAssignCopyWithImpl<TagMutationAssign>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagMutationAssign&&(identical(other.accountId, accountId) || other.accountId == accountId)&&const DeepCollectionEquality().equals(other.tags, _tags));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accountId,const DeepCollectionEquality().hash(_tags));
}



}

/// @nodoc
abstract mixin class $TagMutationAssignCopyWith<$Res> implements $TagMutationEventCopyWith<$Res> {
  factory $TagMutationAssignCopyWith(TagMutationAssign value, $Res Function(TagMutationAssign) _then) = _$TagMutationAssignCopyWithImpl;
@useResult
$Res call({
 String accountId, List<String> tags
});




}
/// @nodoc
class _$TagMutationAssignCopyWithImpl<$Res>
    implements $TagMutationAssignCopyWith<$Res> {
  _$TagMutationAssignCopyWithImpl(this._self, this._then);

  final TagMutationAssign _self;
  final $Res Function(TagMutationAssign) _then;

/// Create a copy of TagMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? tags = null,}) {
  return _then(TagMutationAssign(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class TagMutationReset implements TagMutationEvent {
  const TagMutationReset();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagMutationReset);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
