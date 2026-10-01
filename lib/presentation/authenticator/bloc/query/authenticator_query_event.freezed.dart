// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authenticator_query_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthenticatorQueryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorQueryEvent()';
}


}

/// @nodoc
class $AuthenticatorQueryEventCopyWith<$Res>  {
$AuthenticatorQueryEventCopyWith(AuthenticatorQueryEvent _, $Res Function(AuthenticatorQueryEvent) __);
}


/// Adds pattern-matching-related methods to [AuthenticatorQueryEvent].
extension AuthenticatorQueryEventPatterns on AuthenticatorQueryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthenticatorQueryLoad value)?  load,TResult Function( AuthenticatorQueryRefresh value)?  refresh,TResult Function( AuthenticatorQueryClear value)?  clear,TResult Function( AuthenticatorQueryTick value)?  tick,TResult Function( AuthenticatorQuerySearch value)?  search,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load(_that);case AuthenticatorQueryRefresh() when refresh != null:
return refresh(_that);case AuthenticatorQueryClear() when clear != null:
return clear(_that);case AuthenticatorQueryTick() when tick != null:
return tick(_that);case AuthenticatorQuerySearch() when search != null:
return search(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthenticatorQueryLoad value)  load,required TResult Function( AuthenticatorQueryRefresh value)  refresh,required TResult Function( AuthenticatorQueryClear value)  clear,required TResult Function( AuthenticatorQueryTick value)  tick,required TResult Function( AuthenticatorQuerySearch value)  search,}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad():
return load(_that);case AuthenticatorQueryRefresh():
return refresh(_that);case AuthenticatorQueryClear():
return clear(_that);case AuthenticatorQueryTick():
return tick(_that);case AuthenticatorQuerySearch():
return search(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthenticatorQueryLoad value)?  load,TResult? Function( AuthenticatorQueryRefresh value)?  refresh,TResult? Function( AuthenticatorQueryClear value)?  clear,TResult? Function( AuthenticatorQueryTick value)?  tick,TResult? Function( AuthenticatorQuerySearch value)?  search,}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load(_that);case AuthenticatorQueryRefresh() when refresh != null:
return refresh(_that);case AuthenticatorQueryClear() when clear != null:
return clear(_that);case AuthenticatorQueryTick() when tick != null:
return tick(_that);case AuthenticatorQuerySearch() when search != null:
return search(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  refresh,TResult Function()?  clear,TResult Function( DateTime now)?  tick,TResult Function( String query)?  search,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load();case AuthenticatorQueryRefresh() when refresh != null:
return refresh();case AuthenticatorQueryClear() when clear != null:
return clear();case AuthenticatorQueryTick() when tick != null:
return tick(_that.now);case AuthenticatorQuerySearch() when search != null:
return search(_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  refresh,required TResult Function()  clear,required TResult Function( DateTime now)  tick,required TResult Function( String query)  search,}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad():
return load();case AuthenticatorQueryRefresh():
return refresh();case AuthenticatorQueryClear():
return clear();case AuthenticatorQueryTick():
return tick(_that.now);case AuthenticatorQuerySearch():
return search(_that.query);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  refresh,TResult? Function()?  clear,TResult? Function( DateTime now)?  tick,TResult? Function( String query)?  search,}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load();case AuthenticatorQueryRefresh() when refresh != null:
return refresh();case AuthenticatorQueryClear() when clear != null:
return clear();case AuthenticatorQueryTick() when tick != null:
return tick(_that.now);case AuthenticatorQuerySearch() when search != null:
return search(_that.query);case _:
  return null;

}
}

}

/// @nodoc


class AuthenticatorQueryLoad implements AuthenticatorQueryEvent {
  const AuthenticatorQueryLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryLoad);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorQueryEvent.load()';
}


}




/// @nodoc


class AuthenticatorQueryRefresh implements AuthenticatorQueryEvent {
  const AuthenticatorQueryRefresh();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryRefresh);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorQueryEvent.refresh()';
}


}




/// @nodoc


class AuthenticatorQueryClear implements AuthenticatorQueryEvent {
  const AuthenticatorQueryClear();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryClear);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorQueryEvent.clear()';
}


}




/// @nodoc


class AuthenticatorQueryTick implements AuthenticatorQueryEvent {
  const AuthenticatorQueryTick(this.now);
  

 final  DateTime now;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryTickCopyWith<AuthenticatorQueryTick> get copyWith => _$AuthenticatorQueryTickCopyWithImpl<AuthenticatorQueryTick>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryTick&&(identical(other.now, now) || other.now == now));
}


@override
int get hashCode {
    return Object.hash(runtimeType,now);
}

@override
String toString() {
    return 'AuthenticatorQueryEvent.tick(now: $now)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorQueryTickCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQueryTickCopyWith(AuthenticatorQueryTick value, $Res Function(AuthenticatorQueryTick) _then) = _$AuthenticatorQueryTickCopyWithImpl;
@useResult
$Res call({
 DateTime now
});




}
/// @nodoc
class _$AuthenticatorQueryTickCopyWithImpl<$Res>
    implements $AuthenticatorQueryTickCopyWith<$Res> {
  _$AuthenticatorQueryTickCopyWithImpl(this._self, this._then);

  final AuthenticatorQueryTick _self;
  final $Res Function(AuthenticatorQueryTick) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? now = null,}) {
  return _then(AuthenticatorQueryTick(
null == now ? _self.now : now // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc


class AuthenticatorQuerySearch implements AuthenticatorQueryEvent {
  const AuthenticatorQuerySearch(this.query);
  

 final  String query;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQuerySearchCopyWith<AuthenticatorQuerySearch> get copyWith => _$AuthenticatorQuerySearchCopyWithImpl<AuthenticatorQuerySearch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQuerySearch&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'AuthenticatorQueryEvent.search(query: $query)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorQuerySearchCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQuerySearchCopyWith(AuthenticatorQuerySearch value, $Res Function(AuthenticatorQuerySearch) _then) = _$AuthenticatorQuerySearchCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$AuthenticatorQuerySearchCopyWithImpl<$Res>
    implements $AuthenticatorQuerySearchCopyWith<$Res> {
  _$AuthenticatorQuerySearchCopyWithImpl(this._self, this._then);

  final AuthenticatorQuerySearch _self;
  final $Res Function(AuthenticatorQuerySearch) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(AuthenticatorQuerySearch(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
