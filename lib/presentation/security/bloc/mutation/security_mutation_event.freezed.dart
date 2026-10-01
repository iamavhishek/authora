// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'security_mutation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SecurityMutationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityMutationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SecurityMutationEvent()';
}


}

/// @nodoc
class $SecurityMutationEventCopyWith<$Res>  {
$SecurityMutationEventCopyWith(SecurityMutationEvent _, $Res Function(SecurityMutationEvent) __);
}


/// Adds pattern-matching-related methods to [SecurityMutationEvent].
extension SecurityMutationEventPatterns on SecurityMutationEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SecurityMutationSetAppLock value)?  setAppLock,TResult Function( SecurityMutationSetScreenPrivacy value)?  setScreenPrivacy,TResult Function( SecurityMutationReset value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SecurityMutationSetAppLock() when setAppLock != null:
return setAppLock(_that);case SecurityMutationSetScreenPrivacy() when setScreenPrivacy != null:
return setScreenPrivacy(_that);case SecurityMutationReset() when reset != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SecurityMutationSetAppLock value)  setAppLock,required TResult Function( SecurityMutationSetScreenPrivacy value)  setScreenPrivacy,required TResult Function( SecurityMutationReset value)  reset,}){
final _that = this;
switch (_that) {
case SecurityMutationSetAppLock():
return setAppLock(_that);case SecurityMutationSetScreenPrivacy():
return setScreenPrivacy(_that);case SecurityMutationReset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SecurityMutationSetAppLock value)?  setAppLock,TResult? Function( SecurityMutationSetScreenPrivacy value)?  setScreenPrivacy,TResult? Function( SecurityMutationReset value)?  reset,}){
final _that = this;
switch (_that) {
case SecurityMutationSetAppLock() when setAppLock != null:
return setAppLock(_that);case SecurityMutationSetScreenPrivacy() when setScreenPrivacy != null:
return setScreenPrivacy(_that);case SecurityMutationReset() when reset != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( bool enabled)?  setAppLock,TResult Function( bool enabled)?  setScreenPrivacy,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SecurityMutationSetAppLock() when setAppLock != null:
return setAppLock(_that.enabled);case SecurityMutationSetScreenPrivacy() when setScreenPrivacy != null:
return setScreenPrivacy(_that.enabled);case SecurityMutationReset() when reset != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( bool enabled)  setAppLock,required TResult Function( bool enabled)  setScreenPrivacy,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case SecurityMutationSetAppLock():
return setAppLock(_that.enabled);case SecurityMutationSetScreenPrivacy():
return setScreenPrivacy(_that.enabled);case SecurityMutationReset():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( bool enabled)?  setAppLock,TResult? Function( bool enabled)?  setScreenPrivacy,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case SecurityMutationSetAppLock() when setAppLock != null:
return setAppLock(_that.enabled);case SecurityMutationSetScreenPrivacy() when setScreenPrivacy != null:
return setScreenPrivacy(_that.enabled);case SecurityMutationReset() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class SecurityMutationSetAppLock implements SecurityMutationEvent {
  const SecurityMutationSetAppLock(this.enabled);
  

 final  bool enabled;

/// Create a copy of SecurityMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityMutationSetAppLockCopyWith<SecurityMutationSetAppLock> get copyWith => _$SecurityMutationSetAppLockCopyWithImpl<SecurityMutationSetAppLock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityMutationSetAppLock&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled);
}

@override
String toString() {
    return 'SecurityMutationEvent.setAppLock(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $SecurityMutationSetAppLockCopyWith<$Res> implements $SecurityMutationEventCopyWith<$Res> {
  factory $SecurityMutationSetAppLockCopyWith(SecurityMutationSetAppLock value, $Res Function(SecurityMutationSetAppLock) _then) = _$SecurityMutationSetAppLockCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$SecurityMutationSetAppLockCopyWithImpl<$Res>
    implements $SecurityMutationSetAppLockCopyWith<$Res> {
  _$SecurityMutationSetAppLockCopyWithImpl(this._self, this._then);

  final SecurityMutationSetAppLock _self;
  final $Res Function(SecurityMutationSetAppLock) _then;

/// Create a copy of SecurityMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(SecurityMutationSetAppLock(
null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SecurityMutationSetScreenPrivacy implements SecurityMutationEvent {
  const SecurityMutationSetScreenPrivacy(this.enabled);
  

 final  bool enabled;

/// Create a copy of SecurityMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SecurityMutationSetScreenPrivacyCopyWith<SecurityMutationSetScreenPrivacy> get copyWith => _$SecurityMutationSetScreenPrivacyCopyWithImpl<SecurityMutationSetScreenPrivacy>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityMutationSetScreenPrivacy&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled);
}

@override
String toString() {
    return 'SecurityMutationEvent.setScreenPrivacy(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $SecurityMutationSetScreenPrivacyCopyWith<$Res> implements $SecurityMutationEventCopyWith<$Res> {
  factory $SecurityMutationSetScreenPrivacyCopyWith(SecurityMutationSetScreenPrivacy value, $Res Function(SecurityMutationSetScreenPrivacy) _then) = _$SecurityMutationSetScreenPrivacyCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$SecurityMutationSetScreenPrivacyCopyWithImpl<$Res>
    implements $SecurityMutationSetScreenPrivacyCopyWith<$Res> {
  _$SecurityMutationSetScreenPrivacyCopyWithImpl(this._self, this._then);

  final SecurityMutationSetScreenPrivacy _self;
  final $Res Function(SecurityMutationSetScreenPrivacy) _then;

/// Create a copy of SecurityMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(SecurityMutationSetScreenPrivacy(
null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class SecurityMutationReset implements SecurityMutationEvent {
  const SecurityMutationReset();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SecurityMutationReset);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SecurityMutationEvent.reset()';
}


}




// dart format on
