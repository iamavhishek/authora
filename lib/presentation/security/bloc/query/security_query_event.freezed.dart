// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_query_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityQueryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $SecurityQueryEventCopyWith<$Res>  {
$SecurityQueryEventCopyWith(SecurityQueryEvent _, $Res Function(SecurityQueryEvent) __);
}


/// Adds pattern-matching-related methods to [SecurityQueryEvent].
extension SecurityQueryEventPatterns on SecurityQueryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SecurityQueryLoad value)?  load,TResult Function( SecurityQueryRefresh value)?  refresh,TResult Function( SecurityQueryLock value)?  lock,TResult Function( SecurityQueryResume value)?  resume,TResult Function( SecurityQueryUnlock value)?  unlock,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SecurityQueryLoad() when load != null:
return load(_that);case SecurityQueryRefresh() when refresh != null:
return refresh(_that);case SecurityQueryLock() when lock != null:
return lock(_that);case SecurityQueryResume() when resume != null:
return resume(_that);case SecurityQueryUnlock() when unlock != null:
return unlock(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SecurityQueryLoad value)  load,required TResult Function( SecurityQueryRefresh value)  refresh,required TResult Function( SecurityQueryLock value)  lock,required TResult Function( SecurityQueryResume value)  resume,required TResult Function( SecurityQueryUnlock value)  unlock,}){
final _that = this;
switch (_that) {
case SecurityQueryLoad():
return load(_that);case SecurityQueryRefresh():
return refresh(_that);case SecurityQueryLock():
return lock(_that);case SecurityQueryResume():
return resume(_that);case SecurityQueryUnlock():
return unlock(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SecurityQueryLoad value)?  load,TResult? Function( SecurityQueryRefresh value)?  refresh,TResult? Function( SecurityQueryLock value)?  lock,TResult? Function( SecurityQueryResume value)?  resume,TResult? Function( SecurityQueryUnlock value)?  unlock,}){
final _that = this;
switch (_that) {
case SecurityQueryLoad() when load != null:
return load(_that);case SecurityQueryRefresh() when refresh != null:
return refresh(_that);case SecurityQueryLock() when lock != null:
return lock(_that);case SecurityQueryResume() when resume != null:
return resume(_that);case SecurityQueryUnlock() when unlock != null:
return unlock(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  refresh,TResult Function()?  lock,TResult Function()?  resume,TResult Function( Future<String?> Function()? requestPassword)?  unlock,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SecurityQueryLoad() when load != null:
return load();case SecurityQueryRefresh() when refresh != null:
return refresh();case SecurityQueryLock() when lock != null:
return lock();case SecurityQueryResume() when resume != null:
return resume();case SecurityQueryUnlock() when unlock != null:
return unlock(_that.requestPassword);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  refresh,required TResult Function()  lock,required TResult Function()  resume,required TResult Function( Future<String?> Function()? requestPassword)  unlock,}) {final _that = this;
switch (_that) {
case SecurityQueryLoad():
return load();case SecurityQueryRefresh():
return refresh();case SecurityQueryLock():
return lock();case SecurityQueryResume():
return resume();case SecurityQueryUnlock():
return unlock(_that.requestPassword);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  refresh,TResult? Function()?  lock,TResult? Function()?  resume,TResult? Function( Future<String?> Function()? requestPassword)?  unlock,}) {final _that = this;
switch (_that) {
case SecurityQueryLoad() when load != null:
return load();case SecurityQueryRefresh() when refresh != null:
return refresh();case SecurityQueryLock() when lock != null:
return lock();case SecurityQueryResume() when resume != null:
return resume();case SecurityQueryUnlock() when unlock != null:
return unlock(_that.requestPassword);case _:
  return null;

}
}

}

/// @nodoc


class SecurityQueryLoad implements SecurityQueryEvent {
  const SecurityQueryLoad();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryLoad);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SecurityQueryRefresh implements SecurityQueryEvent {
  const SecurityQueryRefresh();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryRefresh);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SecurityQueryLock implements SecurityQueryEvent {
  const SecurityQueryLock();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryLock);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SecurityQueryResume implements SecurityQueryEvent {
  const SecurityQueryResume();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryResume);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class SecurityQueryUnlock implements SecurityQueryEvent {
  const SecurityQueryUnlock({this.requestPassword});
  

 final  Future<String?> Function()? requestPassword;

/// Create a copy of SecurityQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityQueryUnlockCopyWith<SecurityQueryUnlock> get copyWith => _$SecurityQueryUnlockCopyWithImpl<SecurityQueryUnlock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityQueryUnlock&&(identical(other.requestPassword, requestPassword) || other.requestPassword == requestPassword));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestPassword);
}



}

/// @nodoc
abstract mixin class $SecurityQueryUnlockCopyWith<$Res> implements $SecurityQueryEventCopyWith<$Res> {
  factory $SecurityQueryUnlockCopyWith(SecurityQueryUnlock value, $Res Function(SecurityQueryUnlock) _then) = _$SecurityQueryUnlockCopyWithImpl;
@useResult
$Res call({
 Future<String?> Function()? requestPassword
});




}
/// @nodoc
class _$SecurityQueryUnlockCopyWithImpl<$Res>
    implements $SecurityQueryUnlockCopyWith<$Res> {
  _$SecurityQueryUnlockCopyWithImpl(this._self, this._then);

  final SecurityQueryUnlock _self;
  final $Res Function(SecurityQueryUnlock) _then;

/// Create a copy of SecurityQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestPassword = freezed,}) {
  return _then(SecurityQueryUnlock(
requestPassword: freezed == requestPassword ? _self.requestPassword : requestPassword // ignore: cast_nullable_to_non_nullable
as Future<String?> Function()?,
  ));
}


}

// dart format on
