// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authenticator_mutation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthenticatorMutationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorMutationEvent()';
}


}

/// @nodoc
class $AuthenticatorMutationEventCopyWith<$Res>  {
$AuthenticatorMutationEventCopyWith(AuthenticatorMutationEvent _, $Res Function(AuthenticatorMutationEvent) __);
}


/// Adds pattern-matching-related methods to [AuthenticatorMutationEvent].
extension AuthenticatorMutationEventPatterns on AuthenticatorMutationEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthenticatorMutationAddFromUri value)?  addFromUri,TResult Function( AuthenticatorMutationAddManual value)?  addManual,TResult Function( AuthenticatorMutationRemove value)?  remove,TResult Function( AuthenticatorMutationRestore value)?  restore,TResult Function( AuthenticatorMutationPermanentlyDelete value)?  permanentlyDelete,TResult Function( AuthenticatorMutationReset value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that);case AuthenticatorMutationRemove() when remove != null:
return remove(_that);case AuthenticatorMutationRestore() when restore != null:
return restore(_that);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that);case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthenticatorMutationAddFromUri value)  addFromUri,required TResult Function( AuthenticatorMutationAddManual value)  addManual,required TResult Function( AuthenticatorMutationRemove value)  remove,required TResult Function( AuthenticatorMutationRestore value)  restore,required TResult Function( AuthenticatorMutationPermanentlyDelete value)  permanentlyDelete,required TResult Function( AuthenticatorMutationReset value)  reset,}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri():
return addFromUri(_that);case AuthenticatorMutationAddManual():
return addManual(_that);case AuthenticatorMutationRemove():
return remove(_that);case AuthenticatorMutationRestore():
return restore(_that);case AuthenticatorMutationPermanentlyDelete():
return permanentlyDelete(_that);case AuthenticatorMutationReset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthenticatorMutationAddFromUri value)?  addFromUri,TResult? Function( AuthenticatorMutationAddManual value)?  addManual,TResult? Function( AuthenticatorMutationRemove value)?  remove,TResult? Function( AuthenticatorMutationRestore value)?  restore,TResult? Function( AuthenticatorMutationPermanentlyDelete value)?  permanentlyDelete,TResult? Function( AuthenticatorMutationReset value)?  reset,}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that);case AuthenticatorMutationRemove() when remove != null:
return remove(_that);case AuthenticatorMutationRestore() when restore != null:
return restore(_that);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that);case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String uri)?  addFromUri,TResult Function( String issuer,  String label,  String secret)?  addManual,TResult Function( String id)?  remove,TResult Function( String id)?  restore,TResult Function( String id)?  permanentlyDelete,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that.uri);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationRemove() when remove != null:
return remove(_that.id);case AuthenticatorMutationRestore() when restore != null:
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that.id);case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String uri)  addFromUri,required TResult Function( String issuer,  String label,  String secret)  addManual,required TResult Function( String id)  remove,required TResult Function( String id)  restore,required TResult Function( String id)  permanentlyDelete,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri():
return addFromUri(_that.uri);case AuthenticatorMutationAddManual():
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationRemove():
return remove(_that.id);case AuthenticatorMutationRestore():
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete():
return permanentlyDelete(_that.id);case AuthenticatorMutationReset():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String uri)?  addFromUri,TResult? Function( String issuer,  String label,  String secret)?  addManual,TResult? Function( String id)?  remove,TResult? Function( String id)?  restore,TResult? Function( String id)?  permanentlyDelete,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that.uri);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationRemove() when remove != null:
return remove(_that.id);case AuthenticatorMutationRestore() when restore != null:
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that.id);case AuthenticatorMutationReset() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class AuthenticatorMutationAddFromUri implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddFromUri(this.uri);
  

 final  String uri;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddFromUriCopyWith<AuthenticatorMutationAddFromUri> get copyWith => _$AuthenticatorMutationAddFromUriCopyWithImpl<AuthenticatorMutationAddFromUri>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddFromUri&&(identical(other.uri, uri) || other.uri == uri));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri);
}

@override
String toString() {
    return 'AuthenticatorMutationEvent.addFromUri(uri: $uri)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddFromUriCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddFromUriCopyWith(AuthenticatorMutationAddFromUri value, $Res Function(AuthenticatorMutationAddFromUri) _then) = _$AuthenticatorMutationAddFromUriCopyWithImpl;
@useResult
$Res call({
 String uri
});




}
/// @nodoc
class _$AuthenticatorMutationAddFromUriCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddFromUriCopyWith<$Res> {
  _$AuthenticatorMutationAddFromUriCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddFromUri _self;
  final $Res Function(AuthenticatorMutationAddFromUri) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uri = null,}) {
  return _then(AuthenticatorMutationAddFromUri(
null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationAddManual implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddManual({required this.issuer, required this.label, required this.secret});
  

 final  String issuer;
 final  String label;
 final  String secret;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddManualCopyWith<AuthenticatorMutationAddManual> get copyWith => _$AuthenticatorMutationAddManualCopyWithImpl<AuthenticatorMutationAddManual>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddManual&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.secret, secret) || other.secret == secret));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,label,secret);
}

@override
String toString() {
    return 'AuthenticatorMutationEvent.addManual(issuer: $issuer, label: $label, secret: $secret)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddManualCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddManualCopyWith(AuthenticatorMutationAddManual value, $Res Function(AuthenticatorMutationAddManual) _then) = _$AuthenticatorMutationAddManualCopyWithImpl;
@useResult
$Res call({
 String issuer, String label, String secret
});




}
/// @nodoc
class _$AuthenticatorMutationAddManualCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddManualCopyWith<$Res> {
  _$AuthenticatorMutationAddManualCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddManual _self;
  final $Res Function(AuthenticatorMutationAddManual) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? label = null,Object? secret = null,}) {
  return _then(AuthenticatorMutationAddManual(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationRemove implements AuthenticatorMutationEvent {
  const AuthenticatorMutationRemove(this.id);
  

 final  String id;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationRemoveCopyWith<AuthenticatorMutationRemove> get copyWith => _$AuthenticatorMutationRemoveCopyWithImpl<AuthenticatorMutationRemove>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationRemove&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'AuthenticatorMutationEvent.remove(id: $id)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationRemoveCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationRemoveCopyWith(AuthenticatorMutationRemove value, $Res Function(AuthenticatorMutationRemove) _then) = _$AuthenticatorMutationRemoveCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AuthenticatorMutationRemoveCopyWithImpl<$Res>
    implements $AuthenticatorMutationRemoveCopyWith<$Res> {
  _$AuthenticatorMutationRemoveCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationRemove _self;
  final $Res Function(AuthenticatorMutationRemove) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(AuthenticatorMutationRemove(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationRestore implements AuthenticatorMutationEvent {
  const AuthenticatorMutationRestore(this.id);
  

 final  String id;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationRestoreCopyWith<AuthenticatorMutationRestore> get copyWith => _$AuthenticatorMutationRestoreCopyWithImpl<AuthenticatorMutationRestore>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationRestore&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'AuthenticatorMutationEvent.restore(id: $id)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationRestoreCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationRestoreCopyWith(AuthenticatorMutationRestore value, $Res Function(AuthenticatorMutationRestore) _then) = _$AuthenticatorMutationRestoreCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AuthenticatorMutationRestoreCopyWithImpl<$Res>
    implements $AuthenticatorMutationRestoreCopyWith<$Res> {
  _$AuthenticatorMutationRestoreCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationRestore _self;
  final $Res Function(AuthenticatorMutationRestore) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(AuthenticatorMutationRestore(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationPermanentlyDelete implements AuthenticatorMutationEvent {
  const AuthenticatorMutationPermanentlyDelete(this.id);
  

 final  String id;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationPermanentlyDeleteCopyWith<AuthenticatorMutationPermanentlyDelete> get copyWith => _$AuthenticatorMutationPermanentlyDeleteCopyWithImpl<AuthenticatorMutationPermanentlyDelete>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationPermanentlyDelete&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}

@override
String toString() {
    return 'AuthenticatorMutationEvent.permanentlyDelete(id: $id)';
}


}

/// @nodoc
abstract mixin class $AuthenticatorMutationPermanentlyDeleteCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationPermanentlyDeleteCopyWith(AuthenticatorMutationPermanentlyDelete value, $Res Function(AuthenticatorMutationPermanentlyDelete) _then) = _$AuthenticatorMutationPermanentlyDeleteCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AuthenticatorMutationPermanentlyDeleteCopyWithImpl<$Res>
    implements $AuthenticatorMutationPermanentlyDeleteCopyWith<$Res> {
  _$AuthenticatorMutationPermanentlyDeleteCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationPermanentlyDelete _self;
  final $Res Function(AuthenticatorMutationPermanentlyDelete) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(AuthenticatorMutationPermanentlyDelete(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationReset implements AuthenticatorMutationEvent {
  const AuthenticatorMutationReset();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationReset);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticatorMutationEvent.reset()';
}


}




// dart format on
