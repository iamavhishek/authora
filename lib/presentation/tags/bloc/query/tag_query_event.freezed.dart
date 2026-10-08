// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tag_query_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TagQueryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagQueryEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $TagQueryEventCopyWith<$Res>  {
$TagQueryEventCopyWith(TagQueryEvent _, $Res Function(TagQueryEvent) __);
}


/// Adds pattern-matching-related methods to [TagQueryEvent].
extension TagQueryEventPatterns on TagQueryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TagQueryLoad value)?  load,TResult Function( TagQueryRefresh value)?  refresh,TResult Function( TagQueryClear value)?  clear,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TagQueryLoad() when load != null:
return load(_that);case TagQueryRefresh() when refresh != null:
return refresh(_that);case TagQueryClear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TagQueryLoad value)  load,required TResult Function( TagQueryRefresh value)  refresh,required TResult Function( TagQueryClear value)  clear,}){
final _that = this;
switch (_that) {
case TagQueryLoad():
return load(_that);case TagQueryRefresh():
return refresh(_that);case TagQueryClear():
return clear(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TagQueryLoad value)?  load,TResult? Function( TagQueryRefresh value)?  refresh,TResult? Function( TagQueryClear value)?  clear,}){
final _that = this;
switch (_that) {
case TagQueryLoad() when load != null:
return load(_that);case TagQueryRefresh() when refresh != null:
return refresh(_that);case TagQueryClear() when clear != null:
return clear(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  refresh,TResult Function()?  clear,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TagQueryLoad() when load != null:
return load();case TagQueryRefresh() when refresh != null:
return refresh();case TagQueryClear() when clear != null:
return clear();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  refresh,required TResult Function()  clear,}) {final _that = this;
switch (_that) {
case TagQueryLoad():
return load();case TagQueryRefresh():
return refresh();case TagQueryClear():
return clear();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  refresh,TResult? Function()?  clear,}) {final _that = this;
switch (_that) {
case TagQueryLoad() when load != null:
return load();case TagQueryRefresh() when refresh != null:
return refresh();case TagQueryClear() when clear != null:
return clear();case _:
  return null;

}
}

}

/// @nodoc


class TagQueryLoad implements TagQueryEvent {
  const TagQueryLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagQueryLoad);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class TagQueryRefresh implements TagQueryEvent {
  const TagQueryRefresh();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagQueryRefresh);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class TagQueryClear implements TagQueryEvent {
  const TagQueryClear();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TagQueryClear);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
