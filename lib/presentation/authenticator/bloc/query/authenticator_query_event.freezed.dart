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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthenticatorQueryLoad value)?  load,TResult Function( AuthenticatorQueryRefresh value)?  refresh,TResult Function( AuthenticatorQueryClear value)?  clear,TResult Function( AuthenticatorQueryTick value)?  tick,TResult Function( AuthenticatorQuerySearch value)?  search,TResult Function( AuthenticatorQuerySetSort value)?  setSort,TResult Function( AuthenticatorQueryFilterTag value)?  filterTag,TResult Function( AuthenticatorQuerySubmitPin value)?  submitPin,TResult Function( AuthenticatorQueryClearPin value)?  clearPin,TResult Function( AuthenticatorQueryHotpRevealed value)?  hotpRevealed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load(_that);case AuthenticatorQueryRefresh() when refresh != null:
return refresh(_that);case AuthenticatorQueryClear() when clear != null:
return clear(_that);case AuthenticatorQueryTick() when tick != null:
return tick(_that);case AuthenticatorQuerySearch() when search != null:
return search(_that);case AuthenticatorQuerySetSort() when setSort != null:
return setSort(_that);case AuthenticatorQueryFilterTag() when filterTag != null:
return filterTag(_that);case AuthenticatorQuerySubmitPin() when submitPin != null:
return submitPin(_that);case AuthenticatorQueryClearPin() when clearPin != null:
return clearPin(_that);case AuthenticatorQueryHotpRevealed() when hotpRevealed != null:
return hotpRevealed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthenticatorQueryLoad value)  load,required TResult Function( AuthenticatorQueryRefresh value)  refresh,required TResult Function( AuthenticatorQueryClear value)  clear,required TResult Function( AuthenticatorQueryTick value)  tick,required TResult Function( AuthenticatorQuerySearch value)  search,required TResult Function( AuthenticatorQuerySetSort value)  setSort,required TResult Function( AuthenticatorQueryFilterTag value)  filterTag,required TResult Function( AuthenticatorQuerySubmitPin value)  submitPin,required TResult Function( AuthenticatorQueryClearPin value)  clearPin,required TResult Function( AuthenticatorQueryHotpRevealed value)  hotpRevealed,}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad():
return load(_that);case AuthenticatorQueryRefresh():
return refresh(_that);case AuthenticatorQueryClear():
return clear(_that);case AuthenticatorQueryTick():
return tick(_that);case AuthenticatorQuerySearch():
return search(_that);case AuthenticatorQuerySetSort():
return setSort(_that);case AuthenticatorQueryFilterTag():
return filterTag(_that);case AuthenticatorQuerySubmitPin():
return submitPin(_that);case AuthenticatorQueryClearPin():
return clearPin(_that);case AuthenticatorQueryHotpRevealed():
return hotpRevealed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthenticatorQueryLoad value)?  load,TResult? Function( AuthenticatorQueryRefresh value)?  refresh,TResult? Function( AuthenticatorQueryClear value)?  clear,TResult? Function( AuthenticatorQueryTick value)?  tick,TResult? Function( AuthenticatorQuerySearch value)?  search,TResult? Function( AuthenticatorQuerySetSort value)?  setSort,TResult? Function( AuthenticatorQueryFilterTag value)?  filterTag,TResult? Function( AuthenticatorQuerySubmitPin value)?  submitPin,TResult? Function( AuthenticatorQueryClearPin value)?  clearPin,TResult? Function( AuthenticatorQueryHotpRevealed value)?  hotpRevealed,}){
final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load(_that);case AuthenticatorQueryRefresh() when refresh != null:
return refresh(_that);case AuthenticatorQueryClear() when clear != null:
return clear(_that);case AuthenticatorQueryTick() when tick != null:
return tick(_that);case AuthenticatorQuerySearch() when search != null:
return search(_that);case AuthenticatorQuerySetSort() when setSort != null:
return setSort(_that);case AuthenticatorQueryFilterTag() when filterTag != null:
return filterTag(_that);case AuthenticatorQuerySubmitPin() when submitPin != null:
return submitPin(_that);case AuthenticatorQueryClearPin() when clearPin != null:
return clearPin(_that);case AuthenticatorQueryHotpRevealed() when hotpRevealed != null:
return hotpRevealed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  refresh,TResult Function()?  clear,TResult Function( DateTime now)?  tick,TResult Function( String query)?  search,TResult Function( String sort)?  setSort,TResult Function( String? tag)?  filterTag,TResult Function( String accountId,  String pin)?  submitPin,TResult Function( String accountId)?  clearPin,TResult Function( GeneratedCode code)?  hotpRevealed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load();case AuthenticatorQueryRefresh() when refresh != null:
return refresh();case AuthenticatorQueryClear() when clear != null:
return clear();case AuthenticatorQueryTick() when tick != null:
return tick(_that.now);case AuthenticatorQuerySearch() when search != null:
return search(_that.query);case AuthenticatorQuerySetSort() when setSort != null:
return setSort(_that.sort);case AuthenticatorQueryFilterTag() when filterTag != null:
return filterTag(_that.tag);case AuthenticatorQuerySubmitPin() when submitPin != null:
return submitPin(_that.accountId,_that.pin);case AuthenticatorQueryClearPin() when clearPin != null:
return clearPin(_that.accountId);case AuthenticatorQueryHotpRevealed() when hotpRevealed != null:
return hotpRevealed(_that.code);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  refresh,required TResult Function()  clear,required TResult Function( DateTime now)  tick,required TResult Function( String query)  search,required TResult Function( String sort)  setSort,required TResult Function( String? tag)  filterTag,required TResult Function( String accountId,  String pin)  submitPin,required TResult Function( String accountId)  clearPin,required TResult Function( GeneratedCode code)  hotpRevealed,}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad():
return load();case AuthenticatorQueryRefresh():
return refresh();case AuthenticatorQueryClear():
return clear();case AuthenticatorQueryTick():
return tick(_that.now);case AuthenticatorQuerySearch():
return search(_that.query);case AuthenticatorQuerySetSort():
return setSort(_that.sort);case AuthenticatorQueryFilterTag():
return filterTag(_that.tag);case AuthenticatorQuerySubmitPin():
return submitPin(_that.accountId,_that.pin);case AuthenticatorQueryClearPin():
return clearPin(_that.accountId);case AuthenticatorQueryHotpRevealed():
return hotpRevealed(_that.code);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  refresh,TResult? Function()?  clear,TResult? Function( DateTime now)?  tick,TResult? Function( String query)?  search,TResult? Function( String sort)?  setSort,TResult? Function( String? tag)?  filterTag,TResult? Function( String accountId,  String pin)?  submitPin,TResult? Function( String accountId)?  clearPin,TResult? Function( GeneratedCode code)?  hotpRevealed,}) {final _that = this;
switch (_that) {
case AuthenticatorQueryLoad() when load != null:
return load();case AuthenticatorQueryRefresh() when refresh != null:
return refresh();case AuthenticatorQueryClear() when clear != null:
return clear();case AuthenticatorQueryTick() when tick != null:
return tick(_that.now);case AuthenticatorQuerySearch() when search != null:
return search(_that.query);case AuthenticatorQuerySetSort() when setSort != null:
return setSort(_that.sort);case AuthenticatorQueryFilterTag() when filterTag != null:
return filterTag(_that.tag);case AuthenticatorQuerySubmitPin() when submitPin != null:
return submitPin(_that.accountId,_that.pin);case AuthenticatorQueryClearPin() when clearPin != null:
return clearPin(_that.accountId);case AuthenticatorQueryHotpRevealed() when hotpRevealed != null:
return hotpRevealed(_that.code);case _:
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

/// @nodoc


class AuthenticatorQuerySetSort implements AuthenticatorQueryEvent {
  const AuthenticatorQuerySetSort(this.sort);
  

 final  String sort;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQuerySetSortCopyWith<AuthenticatorQuerySetSort> get copyWith => _$AuthenticatorQuerySetSortCopyWithImpl<AuthenticatorQuerySetSort>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQuerySetSort&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sort);
}



}

/// @nodoc
abstract mixin class $AuthenticatorQuerySetSortCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQuerySetSortCopyWith(AuthenticatorQuerySetSort value, $Res Function(AuthenticatorQuerySetSort) _then) = _$AuthenticatorQuerySetSortCopyWithImpl;
@useResult
$Res call({
 String sort
});




}
/// @nodoc
class _$AuthenticatorQuerySetSortCopyWithImpl<$Res>
    implements $AuthenticatorQuerySetSortCopyWith<$Res> {
  _$AuthenticatorQuerySetSortCopyWithImpl(this._self, this._then);

  final AuthenticatorQuerySetSort _self;
  final $Res Function(AuthenticatorQuerySetSort) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sort = null,}) {
  return _then(AuthenticatorQuerySetSort(
null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorQueryFilterTag implements AuthenticatorQueryEvent {
  const AuthenticatorQueryFilterTag(this.tag);
  

 final  String? tag;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryFilterTagCopyWith<AuthenticatorQueryFilterTag> get copyWith => _$AuthenticatorQueryFilterTagCopyWithImpl<AuthenticatorQueryFilterTag>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryFilterTag&&(identical(other.tag, tag) || other.tag == tag));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tag);
}



}

/// @nodoc
abstract mixin class $AuthenticatorQueryFilterTagCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQueryFilterTagCopyWith(AuthenticatorQueryFilterTag value, $Res Function(AuthenticatorQueryFilterTag) _then) = _$AuthenticatorQueryFilterTagCopyWithImpl;
@useResult
$Res call({
 String? tag
});




}
/// @nodoc
class _$AuthenticatorQueryFilterTagCopyWithImpl<$Res>
    implements $AuthenticatorQueryFilterTagCopyWith<$Res> {
  _$AuthenticatorQueryFilterTagCopyWithImpl(this._self, this._then);

  final AuthenticatorQueryFilterTag _self;
  final $Res Function(AuthenticatorQueryFilterTag) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tag = freezed,}) {
  return _then(AuthenticatorQueryFilterTag(
freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthenticatorQuerySubmitPin implements AuthenticatorQueryEvent {
  const AuthenticatorQuerySubmitPin({required this.accountId, required this.pin});
  

 final  String accountId;
 final  String pin;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQuerySubmitPinCopyWith<AuthenticatorQuerySubmitPin> get copyWith => _$AuthenticatorQuerySubmitPinCopyWithImpl<AuthenticatorQuerySubmitPin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQuerySubmitPin&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.pin, pin) || other.pin == pin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accountId,pin);
}



}

/// @nodoc
abstract mixin class $AuthenticatorQuerySubmitPinCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQuerySubmitPinCopyWith(AuthenticatorQuerySubmitPin value, $Res Function(AuthenticatorQuerySubmitPin) _then) = _$AuthenticatorQuerySubmitPinCopyWithImpl;
@useResult
$Res call({
 String accountId, String pin
});




}
/// @nodoc
class _$AuthenticatorQuerySubmitPinCopyWithImpl<$Res>
    implements $AuthenticatorQuerySubmitPinCopyWith<$Res> {
  _$AuthenticatorQuerySubmitPinCopyWithImpl(this._self, this._then);

  final AuthenticatorQuerySubmitPin _self;
  final $Res Function(AuthenticatorQuerySubmitPin) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accountId = null,Object? pin = null,}) {
  return _then(AuthenticatorQuerySubmitPin(
accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorQueryClearPin implements AuthenticatorQueryEvent {
  const AuthenticatorQueryClearPin(this.accountId);
  

 final  String accountId;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryClearPinCopyWith<AuthenticatorQueryClearPin> get copyWith => _$AuthenticatorQueryClearPinCopyWithImpl<AuthenticatorQueryClearPin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryClearPin&&(identical(other.accountId, accountId) || other.accountId == accountId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accountId);
}



}

/// @nodoc
abstract mixin class $AuthenticatorQueryClearPinCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQueryClearPinCopyWith(AuthenticatorQueryClearPin value, $Res Function(AuthenticatorQueryClearPin) _then) = _$AuthenticatorQueryClearPinCopyWithImpl;
@useResult
$Res call({
 String accountId
});




}
/// @nodoc
class _$AuthenticatorQueryClearPinCopyWithImpl<$Res>
    implements $AuthenticatorQueryClearPinCopyWith<$Res> {
  _$AuthenticatorQueryClearPinCopyWithImpl(this._self, this._then);

  final AuthenticatorQueryClearPin _self;
  final $Res Function(AuthenticatorQueryClearPin) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? accountId = null,}) {
  return _then(AuthenticatorQueryClearPin(
null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorQueryHotpRevealed implements AuthenticatorQueryEvent {
  const AuthenticatorQueryHotpRevealed(this.code);
  

 final  GeneratedCode code;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryHotpRevealedCopyWith<AuthenticatorQueryHotpRevealed> get copyWith => _$AuthenticatorQueryHotpRevealedCopyWithImpl<AuthenticatorQueryHotpRevealed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryHotpRevealed&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}



}

/// @nodoc
abstract mixin class $AuthenticatorQueryHotpRevealedCopyWith<$Res> implements $AuthenticatorQueryEventCopyWith<$Res> {
  factory $AuthenticatorQueryHotpRevealedCopyWith(AuthenticatorQueryHotpRevealed value, $Res Function(AuthenticatorQueryHotpRevealed) _then) = _$AuthenticatorQueryHotpRevealedCopyWithImpl;
@useResult
$Res call({
 GeneratedCode code
});




}
/// @nodoc
class _$AuthenticatorQueryHotpRevealedCopyWithImpl<$Res>
    implements $AuthenticatorQueryHotpRevealedCopyWith<$Res> {
  _$AuthenticatorQueryHotpRevealedCopyWithImpl(this._self, this._then);

  final AuthenticatorQueryHotpRevealed _self;
  final $Res Function(AuthenticatorQueryHotpRevealed) _then;

/// Create a copy of AuthenticatorQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AuthenticatorQueryHotpRevealed(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as GeneratedCode,
  ));
}


}

// dart format on
