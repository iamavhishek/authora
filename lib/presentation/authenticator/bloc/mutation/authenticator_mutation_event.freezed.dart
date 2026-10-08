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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthenticatorMutationAddFromUri value)?  addFromUri,TResult Function( AuthenticatorMutationAddManualTotp value)?  addManualTotp,TResult Function( AuthenticatorMutationAddManual value)?  addManual,TResult Function( AuthenticatorMutationAddManualHotp value)?  addManualHotp,TResult Function( AuthenticatorMutationAddManualSteam value)?  addManualSteam,TResult Function( AuthenticatorMutationAddManualMotp value)?  addManualMotp,TResult Function( AuthenticatorMutationAdvanceHotp value)?  advanceHotp,TResult Function( AuthenticatorMutationUpdateHotpCounter value)?  updateHotpCounter,TResult Function( AuthenticatorMutationReplaceCredential value)?  replaceCredential,TResult Function( AuthenticatorMutationSetStoredPin value)?  setStoredPin,TResult Function( AuthenticatorMutationClearStoredPin value)?  clearStoredPin,TResult Function( AuthenticatorMutationRemove value)?  remove,TResult Function( AuthenticatorMutationRestore value)?  restore,TResult Function( AuthenticatorMutationPermanentlyDelete value)?  permanentlyDelete,TResult Function( AuthenticatorMutationUpdateDetails value)?  updateDetails,TResult Function( AuthenticatorMutationPreviewEnrollment value)?  previewEnrollment,TResult Function( AuthenticatorMutationConfirmPreview value)?  confirmPreview,TResult Function( AuthenticatorMutationDismissPreview value)?  dismissPreview,TResult Function( AuthenticatorMutationReset value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that);case AuthenticatorMutationAddManualTotp() when addManualTotp != null:
return addManualTotp(_that);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that);case AuthenticatorMutationAddManualHotp() when addManualHotp != null:
return addManualHotp(_that);case AuthenticatorMutationAddManualSteam() when addManualSteam != null:
return addManualSteam(_that);case AuthenticatorMutationAddManualMotp() when addManualMotp != null:
return addManualMotp(_that);case AuthenticatorMutationAdvanceHotp() when advanceHotp != null:
return advanceHotp(_that);case AuthenticatorMutationUpdateHotpCounter() when updateHotpCounter != null:
return updateHotpCounter(_that);case AuthenticatorMutationReplaceCredential() when replaceCredential != null:
return replaceCredential(_that);case AuthenticatorMutationSetStoredPin() when setStoredPin != null:
return setStoredPin(_that);case AuthenticatorMutationClearStoredPin() when clearStoredPin != null:
return clearStoredPin(_that);case AuthenticatorMutationRemove() when remove != null:
return remove(_that);case AuthenticatorMutationRestore() when restore != null:
return restore(_that);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that);case AuthenticatorMutationUpdateDetails() when updateDetails != null:
return updateDetails(_that);case AuthenticatorMutationPreviewEnrollment() when previewEnrollment != null:
return previewEnrollment(_that);case AuthenticatorMutationConfirmPreview() when confirmPreview != null:
return confirmPreview(_that);case AuthenticatorMutationDismissPreview() when dismissPreview != null:
return dismissPreview(_that);case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthenticatorMutationAddFromUri value)  addFromUri,required TResult Function( AuthenticatorMutationAddManualTotp value)  addManualTotp,required TResult Function( AuthenticatorMutationAddManual value)  addManual,required TResult Function( AuthenticatorMutationAddManualHotp value)  addManualHotp,required TResult Function( AuthenticatorMutationAddManualSteam value)  addManualSteam,required TResult Function( AuthenticatorMutationAddManualMotp value)  addManualMotp,required TResult Function( AuthenticatorMutationAdvanceHotp value)  advanceHotp,required TResult Function( AuthenticatorMutationUpdateHotpCounter value)  updateHotpCounter,required TResult Function( AuthenticatorMutationReplaceCredential value)  replaceCredential,required TResult Function( AuthenticatorMutationSetStoredPin value)  setStoredPin,required TResult Function( AuthenticatorMutationClearStoredPin value)  clearStoredPin,required TResult Function( AuthenticatorMutationRemove value)  remove,required TResult Function( AuthenticatorMutationRestore value)  restore,required TResult Function( AuthenticatorMutationPermanentlyDelete value)  permanentlyDelete,required TResult Function( AuthenticatorMutationUpdateDetails value)  updateDetails,required TResult Function( AuthenticatorMutationPreviewEnrollment value)  previewEnrollment,required TResult Function( AuthenticatorMutationConfirmPreview value)  confirmPreview,required TResult Function( AuthenticatorMutationDismissPreview value)  dismissPreview,required TResult Function( AuthenticatorMutationReset value)  reset,}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri():
return addFromUri(_that);case AuthenticatorMutationAddManualTotp():
return addManualTotp(_that);case AuthenticatorMutationAddManual():
return addManual(_that);case AuthenticatorMutationAddManualHotp():
return addManualHotp(_that);case AuthenticatorMutationAddManualSteam():
return addManualSteam(_that);case AuthenticatorMutationAddManualMotp():
return addManualMotp(_that);case AuthenticatorMutationAdvanceHotp():
return advanceHotp(_that);case AuthenticatorMutationUpdateHotpCounter():
return updateHotpCounter(_that);case AuthenticatorMutationReplaceCredential():
return replaceCredential(_that);case AuthenticatorMutationSetStoredPin():
return setStoredPin(_that);case AuthenticatorMutationClearStoredPin():
return clearStoredPin(_that);case AuthenticatorMutationRemove():
return remove(_that);case AuthenticatorMutationRestore():
return restore(_that);case AuthenticatorMutationPermanentlyDelete():
return permanentlyDelete(_that);case AuthenticatorMutationUpdateDetails():
return updateDetails(_that);case AuthenticatorMutationPreviewEnrollment():
return previewEnrollment(_that);case AuthenticatorMutationConfirmPreview():
return confirmPreview(_that);case AuthenticatorMutationDismissPreview():
return dismissPreview(_that);case AuthenticatorMutationReset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthenticatorMutationAddFromUri value)?  addFromUri,TResult? Function( AuthenticatorMutationAddManualTotp value)?  addManualTotp,TResult? Function( AuthenticatorMutationAddManual value)?  addManual,TResult? Function( AuthenticatorMutationAddManualHotp value)?  addManualHotp,TResult? Function( AuthenticatorMutationAddManualSteam value)?  addManualSteam,TResult? Function( AuthenticatorMutationAddManualMotp value)?  addManualMotp,TResult? Function( AuthenticatorMutationAdvanceHotp value)?  advanceHotp,TResult? Function( AuthenticatorMutationUpdateHotpCounter value)?  updateHotpCounter,TResult? Function( AuthenticatorMutationReplaceCredential value)?  replaceCredential,TResult? Function( AuthenticatorMutationSetStoredPin value)?  setStoredPin,TResult? Function( AuthenticatorMutationClearStoredPin value)?  clearStoredPin,TResult? Function( AuthenticatorMutationRemove value)?  remove,TResult? Function( AuthenticatorMutationRestore value)?  restore,TResult? Function( AuthenticatorMutationPermanentlyDelete value)?  permanentlyDelete,TResult? Function( AuthenticatorMutationUpdateDetails value)?  updateDetails,TResult? Function( AuthenticatorMutationPreviewEnrollment value)?  previewEnrollment,TResult? Function( AuthenticatorMutationConfirmPreview value)?  confirmPreview,TResult? Function( AuthenticatorMutationDismissPreview value)?  dismissPreview,TResult? Function( AuthenticatorMutationReset value)?  reset,}){
final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that);case AuthenticatorMutationAddManualTotp() when addManualTotp != null:
return addManualTotp(_that);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that);case AuthenticatorMutationAddManualHotp() when addManualHotp != null:
return addManualHotp(_that);case AuthenticatorMutationAddManualSteam() when addManualSteam != null:
return addManualSteam(_that);case AuthenticatorMutationAddManualMotp() when addManualMotp != null:
return addManualMotp(_that);case AuthenticatorMutationAdvanceHotp() when advanceHotp != null:
return advanceHotp(_that);case AuthenticatorMutationUpdateHotpCounter() when updateHotpCounter != null:
return updateHotpCounter(_that);case AuthenticatorMutationReplaceCredential() when replaceCredential != null:
return replaceCredential(_that);case AuthenticatorMutationSetStoredPin() when setStoredPin != null:
return setStoredPin(_that);case AuthenticatorMutationClearStoredPin() when clearStoredPin != null:
return clearStoredPin(_that);case AuthenticatorMutationRemove() when remove != null:
return remove(_that);case AuthenticatorMutationRestore() when restore != null:
return restore(_that);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that);case AuthenticatorMutationUpdateDetails() when updateDetails != null:
return updateDetails(_that);case AuthenticatorMutationPreviewEnrollment() when previewEnrollment != null:
return previewEnrollment(_that);case AuthenticatorMutationConfirmPreview() when confirmPreview != null:
return confirmPreview(_that);case AuthenticatorMutationDismissPreview() when dismissPreview != null:
return dismissPreview(_that);case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String uri,  bool confirmWeak)?  addFromUri,TResult Function( String issuer,  String label,  String secret,  HashAlgorithm algorithm,  int digits,  int periodSeconds,  bool confirmWeak)?  addManualTotp,TResult Function( String issuer,  String label,  String secret)?  addManual,TResult Function( String issuer,  String label,  String secret,  int counter,  HashAlgorithm algorithm,  int digits,  bool confirmWeak)?  addManualHotp,TResult Function( String issuer,  String label,  String sharedSecret)?  addManualSteam,TResult Function( String issuer,  String label,  String initSecret,  String? pin)?  addManualMotp,TResult Function( String id)?  advanceHotp,TResult Function( String id,  int counter,  bool allowBackward)?  updateHotpCounter,TResult Function( String id,  String? secret,  AuthenticatorConfig? config)?  replaceCredential,TResult Function( String id,  String pin)?  setStoredPin,TResult Function( String id)?  clearStoredPin,TResult Function( String id)?  remove,TResult Function( String id)?  restore,TResult Function( String id)?  permanentlyDelete,TResult Function( String id,  String? issuer,  String? label,  List<String>? tags,  String? notes,  String? iconSlug)?  updateDetails,TResult Function( String uri,  List<String> tags,  String notes)?  previewEnrollment,TResult Function( bool confirmWeak)?  confirmPreview,TResult Function()?  dismissPreview,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that.uri,_that.confirmWeak);case AuthenticatorMutationAddManualTotp() when addManualTotp != null:
return addManualTotp(_that.issuer,_that.label,_that.secret,_that.algorithm,_that.digits,_that.periodSeconds,_that.confirmWeak);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationAddManualHotp() when addManualHotp != null:
return addManualHotp(_that.issuer,_that.label,_that.secret,_that.counter,_that.algorithm,_that.digits,_that.confirmWeak);case AuthenticatorMutationAddManualSteam() when addManualSteam != null:
return addManualSteam(_that.issuer,_that.label,_that.sharedSecret);case AuthenticatorMutationAddManualMotp() when addManualMotp != null:
return addManualMotp(_that.issuer,_that.label,_that.initSecret,_that.pin);case AuthenticatorMutationAdvanceHotp() when advanceHotp != null:
return advanceHotp(_that.id);case AuthenticatorMutationUpdateHotpCounter() when updateHotpCounter != null:
return updateHotpCounter(_that.id,_that.counter,_that.allowBackward);case AuthenticatorMutationReplaceCredential() when replaceCredential != null:
return replaceCredential(_that.id,_that.secret,_that.config);case AuthenticatorMutationSetStoredPin() when setStoredPin != null:
return setStoredPin(_that.id,_that.pin);case AuthenticatorMutationClearStoredPin() when clearStoredPin != null:
return clearStoredPin(_that.id);case AuthenticatorMutationRemove() when remove != null:
return remove(_that.id);case AuthenticatorMutationRestore() when restore != null:
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that.id);case AuthenticatorMutationUpdateDetails() when updateDetails != null:
return updateDetails(_that.id,_that.issuer,_that.label,_that.tags,_that.notes,_that.iconSlug);case AuthenticatorMutationPreviewEnrollment() when previewEnrollment != null:
return previewEnrollment(_that.uri,_that.tags,_that.notes);case AuthenticatorMutationConfirmPreview() when confirmPreview != null:
return confirmPreview(_that.confirmWeak);case AuthenticatorMutationDismissPreview() when dismissPreview != null:
return dismissPreview();case AuthenticatorMutationReset() when reset != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String uri,  bool confirmWeak)  addFromUri,required TResult Function( String issuer,  String label,  String secret,  HashAlgorithm algorithm,  int digits,  int periodSeconds,  bool confirmWeak)  addManualTotp,required TResult Function( String issuer,  String label,  String secret)  addManual,required TResult Function( String issuer,  String label,  String secret,  int counter,  HashAlgorithm algorithm,  int digits,  bool confirmWeak)  addManualHotp,required TResult Function( String issuer,  String label,  String sharedSecret)  addManualSteam,required TResult Function( String issuer,  String label,  String initSecret,  String? pin)  addManualMotp,required TResult Function( String id)  advanceHotp,required TResult Function( String id,  int counter,  bool allowBackward)  updateHotpCounter,required TResult Function( String id,  String? secret,  AuthenticatorConfig? config)  replaceCredential,required TResult Function( String id,  String pin)  setStoredPin,required TResult Function( String id)  clearStoredPin,required TResult Function( String id)  remove,required TResult Function( String id)  restore,required TResult Function( String id)  permanentlyDelete,required TResult Function( String id,  String? issuer,  String? label,  List<String>? tags,  String? notes,  String? iconSlug)  updateDetails,required TResult Function( String uri,  List<String> tags,  String notes)  previewEnrollment,required TResult Function( bool confirmWeak)  confirmPreview,required TResult Function()  dismissPreview,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri():
return addFromUri(_that.uri,_that.confirmWeak);case AuthenticatorMutationAddManualTotp():
return addManualTotp(_that.issuer,_that.label,_that.secret,_that.algorithm,_that.digits,_that.periodSeconds,_that.confirmWeak);case AuthenticatorMutationAddManual():
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationAddManualHotp():
return addManualHotp(_that.issuer,_that.label,_that.secret,_that.counter,_that.algorithm,_that.digits,_that.confirmWeak);case AuthenticatorMutationAddManualSteam():
return addManualSteam(_that.issuer,_that.label,_that.sharedSecret);case AuthenticatorMutationAddManualMotp():
return addManualMotp(_that.issuer,_that.label,_that.initSecret,_that.pin);case AuthenticatorMutationAdvanceHotp():
return advanceHotp(_that.id);case AuthenticatorMutationUpdateHotpCounter():
return updateHotpCounter(_that.id,_that.counter,_that.allowBackward);case AuthenticatorMutationReplaceCredential():
return replaceCredential(_that.id,_that.secret,_that.config);case AuthenticatorMutationSetStoredPin():
return setStoredPin(_that.id,_that.pin);case AuthenticatorMutationClearStoredPin():
return clearStoredPin(_that.id);case AuthenticatorMutationRemove():
return remove(_that.id);case AuthenticatorMutationRestore():
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete():
return permanentlyDelete(_that.id);case AuthenticatorMutationUpdateDetails():
return updateDetails(_that.id,_that.issuer,_that.label,_that.tags,_that.notes,_that.iconSlug);case AuthenticatorMutationPreviewEnrollment():
return previewEnrollment(_that.uri,_that.tags,_that.notes);case AuthenticatorMutationConfirmPreview():
return confirmPreview(_that.confirmWeak);case AuthenticatorMutationDismissPreview():
return dismissPreview();case AuthenticatorMutationReset():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String uri,  bool confirmWeak)?  addFromUri,TResult? Function( String issuer,  String label,  String secret,  HashAlgorithm algorithm,  int digits,  int periodSeconds,  bool confirmWeak)?  addManualTotp,TResult? Function( String issuer,  String label,  String secret)?  addManual,TResult? Function( String issuer,  String label,  String secret,  int counter,  HashAlgorithm algorithm,  int digits,  bool confirmWeak)?  addManualHotp,TResult? Function( String issuer,  String label,  String sharedSecret)?  addManualSteam,TResult? Function( String issuer,  String label,  String initSecret,  String? pin)?  addManualMotp,TResult? Function( String id)?  advanceHotp,TResult? Function( String id,  int counter,  bool allowBackward)?  updateHotpCounter,TResult? Function( String id,  String? secret,  AuthenticatorConfig? config)?  replaceCredential,TResult? Function( String id,  String pin)?  setStoredPin,TResult? Function( String id)?  clearStoredPin,TResult? Function( String id)?  remove,TResult? Function( String id)?  restore,TResult? Function( String id)?  permanentlyDelete,TResult? Function( String id,  String? issuer,  String? label,  List<String>? tags,  String? notes,  String? iconSlug)?  updateDetails,TResult? Function( String uri,  List<String> tags,  String notes)?  previewEnrollment,TResult? Function( bool confirmWeak)?  confirmPreview,TResult? Function()?  dismissPreview,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case AuthenticatorMutationAddFromUri() when addFromUri != null:
return addFromUri(_that.uri,_that.confirmWeak);case AuthenticatorMutationAddManualTotp() when addManualTotp != null:
return addManualTotp(_that.issuer,_that.label,_that.secret,_that.algorithm,_that.digits,_that.periodSeconds,_that.confirmWeak);case AuthenticatorMutationAddManual() when addManual != null:
return addManual(_that.issuer,_that.label,_that.secret);case AuthenticatorMutationAddManualHotp() when addManualHotp != null:
return addManualHotp(_that.issuer,_that.label,_that.secret,_that.counter,_that.algorithm,_that.digits,_that.confirmWeak);case AuthenticatorMutationAddManualSteam() when addManualSteam != null:
return addManualSteam(_that.issuer,_that.label,_that.sharedSecret);case AuthenticatorMutationAddManualMotp() when addManualMotp != null:
return addManualMotp(_that.issuer,_that.label,_that.initSecret,_that.pin);case AuthenticatorMutationAdvanceHotp() when advanceHotp != null:
return advanceHotp(_that.id);case AuthenticatorMutationUpdateHotpCounter() when updateHotpCounter != null:
return updateHotpCounter(_that.id,_that.counter,_that.allowBackward);case AuthenticatorMutationReplaceCredential() when replaceCredential != null:
return replaceCredential(_that.id,_that.secret,_that.config);case AuthenticatorMutationSetStoredPin() when setStoredPin != null:
return setStoredPin(_that.id,_that.pin);case AuthenticatorMutationClearStoredPin() when clearStoredPin != null:
return clearStoredPin(_that.id);case AuthenticatorMutationRemove() when remove != null:
return remove(_that.id);case AuthenticatorMutationRestore() when restore != null:
return restore(_that.id);case AuthenticatorMutationPermanentlyDelete() when permanentlyDelete != null:
return permanentlyDelete(_that.id);case AuthenticatorMutationUpdateDetails() when updateDetails != null:
return updateDetails(_that.id,_that.issuer,_that.label,_that.tags,_that.notes,_that.iconSlug);case AuthenticatorMutationPreviewEnrollment() when previewEnrollment != null:
return previewEnrollment(_that.uri,_that.tags,_that.notes);case AuthenticatorMutationConfirmPreview() when confirmPreview != null:
return confirmPreview(_that.confirmWeak);case AuthenticatorMutationDismissPreview() when dismissPreview != null:
return dismissPreview();case AuthenticatorMutationReset() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class AuthenticatorMutationAddFromUri implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddFromUri(this.uri, {this.confirmWeak = false});
  

 final  String uri;
@JsonKey() final  bool confirmWeak;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddFromUriCopyWith<AuthenticatorMutationAddFromUri> get copyWith => _$AuthenticatorMutationAddFromUriCopyWithImpl<AuthenticatorMutationAddFromUri>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddFromUri&&(identical(other.uri, uri) || other.uri == uri)&&(identical(other.confirmWeak, confirmWeak) || other.confirmWeak == confirmWeak));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri,confirmWeak);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddFromUriCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddFromUriCopyWith(AuthenticatorMutationAddFromUri value, $Res Function(AuthenticatorMutationAddFromUri) _then) = _$AuthenticatorMutationAddFromUriCopyWithImpl;
@useResult
$Res call({
 String uri, bool confirmWeak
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
@pragma('vm:prefer-inline') $Res call({Object? uri = null,Object? confirmWeak = null,}) {
  return _then(AuthenticatorMutationAddFromUri(
null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,confirmWeak: null == confirmWeak ? _self.confirmWeak : confirmWeak // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthenticatorMutationAddManualTotp implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddManualTotp({required this.issuer, required this.label, required this.secret, this.algorithm = HashAlgorithm.sha1, this.digits = 6, this.periodSeconds = 30, this.confirmWeak = false});
  

 final  String issuer;
 final  String label;
 final  String secret;
@JsonKey() final  HashAlgorithm algorithm;
@JsonKey() final  int digits;
@JsonKey() final  int periodSeconds;
@JsonKey() final  bool confirmWeak;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddManualTotpCopyWith<AuthenticatorMutationAddManualTotp> get copyWith => _$AuthenticatorMutationAddManualTotpCopyWithImpl<AuthenticatorMutationAddManualTotp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddManualTotp&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.periodSeconds, periodSeconds) || other.periodSeconds == periodSeconds)&&(identical(other.confirmWeak, confirmWeak) || other.confirmWeak == confirmWeak));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,label,secret,algorithm,digits,periodSeconds,confirmWeak);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddManualTotpCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddManualTotpCopyWith(AuthenticatorMutationAddManualTotp value, $Res Function(AuthenticatorMutationAddManualTotp) _then) = _$AuthenticatorMutationAddManualTotpCopyWithImpl;
@useResult
$Res call({
 String issuer, String label, String secret, HashAlgorithm algorithm, int digits, int periodSeconds, bool confirmWeak
});




}
/// @nodoc
class _$AuthenticatorMutationAddManualTotpCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddManualTotpCopyWith<$Res> {
  _$AuthenticatorMutationAddManualTotpCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddManualTotp _self;
  final $Res Function(AuthenticatorMutationAddManualTotp) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? label = null,Object? secret = null,Object? algorithm = null,Object? digits = null,Object? periodSeconds = null,Object? confirmWeak = null,}) {
  return _then(AuthenticatorMutationAddManualTotp(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as HashAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,periodSeconds: null == periodSeconds ? _self.periodSeconds : periodSeconds // ignore: cast_nullable_to_non_nullable
as int,confirmWeak: null == confirmWeak ? _self.confirmWeak : confirmWeak // ignore: cast_nullable_to_non_nullable
as bool,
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


class AuthenticatorMutationAddManualHotp implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddManualHotp({required this.issuer, required this.label, required this.secret, required this.counter, this.algorithm = HashAlgorithm.sha1, this.digits = 6, this.confirmWeak = false});
  

 final  String issuer;
 final  String label;
 final  String secret;
 final  int counter;
@JsonKey() final  HashAlgorithm algorithm;
@JsonKey() final  int digits;
@JsonKey() final  bool confirmWeak;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddManualHotpCopyWith<AuthenticatorMutationAddManualHotp> get copyWith => _$AuthenticatorMutationAddManualHotpCopyWithImpl<AuthenticatorMutationAddManualHotp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddManualHotp&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.counter, counter) || other.counter == counter)&&(identical(other.algorithm, algorithm) || other.algorithm == algorithm)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.confirmWeak, confirmWeak) || other.confirmWeak == confirmWeak));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,label,secret,counter,algorithm,digits,confirmWeak);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddManualHotpCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddManualHotpCopyWith(AuthenticatorMutationAddManualHotp value, $Res Function(AuthenticatorMutationAddManualHotp) _then) = _$AuthenticatorMutationAddManualHotpCopyWithImpl;
@useResult
$Res call({
 String issuer, String label, String secret, int counter, HashAlgorithm algorithm, int digits, bool confirmWeak
});




}
/// @nodoc
class _$AuthenticatorMutationAddManualHotpCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddManualHotpCopyWith<$Res> {
  _$AuthenticatorMutationAddManualHotpCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddManualHotp _self;
  final $Res Function(AuthenticatorMutationAddManualHotp) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? label = null,Object? secret = null,Object? counter = null,Object? algorithm = null,Object? digits = null,Object? confirmWeak = null,}) {
  return _then(AuthenticatorMutationAddManualHotp(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,algorithm: null == algorithm ? _self.algorithm : algorithm // ignore: cast_nullable_to_non_nullable
as HashAlgorithm,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,confirmWeak: null == confirmWeak ? _self.confirmWeak : confirmWeak // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthenticatorMutationAddManualSteam implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddManualSteam({required this.issuer, required this.label, required this.sharedSecret});
  

 final  String issuer;
 final  String label;
 final  String sharedSecret;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddManualSteamCopyWith<AuthenticatorMutationAddManualSteam> get copyWith => _$AuthenticatorMutationAddManualSteamCopyWithImpl<AuthenticatorMutationAddManualSteam>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddManualSteam&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.sharedSecret, sharedSecret) || other.sharedSecret == sharedSecret));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,label,sharedSecret);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddManualSteamCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddManualSteamCopyWith(AuthenticatorMutationAddManualSteam value, $Res Function(AuthenticatorMutationAddManualSteam) _then) = _$AuthenticatorMutationAddManualSteamCopyWithImpl;
@useResult
$Res call({
 String issuer, String label, String sharedSecret
});




}
/// @nodoc
class _$AuthenticatorMutationAddManualSteamCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddManualSteamCopyWith<$Res> {
  _$AuthenticatorMutationAddManualSteamCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddManualSteam _self;
  final $Res Function(AuthenticatorMutationAddManualSteam) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? label = null,Object? sharedSecret = null,}) {
  return _then(AuthenticatorMutationAddManualSteam(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,sharedSecret: null == sharedSecret ? _self.sharedSecret : sharedSecret // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationAddManualMotp implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAddManualMotp({required this.issuer, required this.label, required this.initSecret, this.pin});
  

 final  String issuer;
 final  String label;
 final  String initSecret;
 final  String? pin;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAddManualMotpCopyWith<AuthenticatorMutationAddManualMotp> get copyWith => _$AuthenticatorMutationAddManualMotpCopyWithImpl<AuthenticatorMutationAddManualMotp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAddManualMotp&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&(identical(other.initSecret, initSecret) || other.initSecret == initSecret)&&(identical(other.pin, pin) || other.pin == pin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issuer,label,initSecret,pin);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAddManualMotpCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAddManualMotpCopyWith(AuthenticatorMutationAddManualMotp value, $Res Function(AuthenticatorMutationAddManualMotp) _then) = _$AuthenticatorMutationAddManualMotpCopyWithImpl;
@useResult
$Res call({
 String issuer, String label, String initSecret, String? pin
});




}
/// @nodoc
class _$AuthenticatorMutationAddManualMotpCopyWithImpl<$Res>
    implements $AuthenticatorMutationAddManualMotpCopyWith<$Res> {
  _$AuthenticatorMutationAddManualMotpCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAddManualMotp _self;
  final $Res Function(AuthenticatorMutationAddManualMotp) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issuer = null,Object? label = null,Object? initSecret = null,Object? pin = freezed,}) {
  return _then(AuthenticatorMutationAddManualMotp(
issuer: null == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,initSecret: null == initSecret ? _self.initSecret : initSecret // ignore: cast_nullable_to_non_nullable
as String,pin: freezed == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthenticatorMutationAdvanceHotp implements AuthenticatorMutationEvent {
  const AuthenticatorMutationAdvanceHotp(this.id);
  

 final  String id;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationAdvanceHotpCopyWith<AuthenticatorMutationAdvanceHotp> get copyWith => _$AuthenticatorMutationAdvanceHotpCopyWithImpl<AuthenticatorMutationAdvanceHotp>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationAdvanceHotp&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationAdvanceHotpCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationAdvanceHotpCopyWith(AuthenticatorMutationAdvanceHotp value, $Res Function(AuthenticatorMutationAdvanceHotp) _then) = _$AuthenticatorMutationAdvanceHotpCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AuthenticatorMutationAdvanceHotpCopyWithImpl<$Res>
    implements $AuthenticatorMutationAdvanceHotpCopyWith<$Res> {
  _$AuthenticatorMutationAdvanceHotpCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationAdvanceHotp _self;
  final $Res Function(AuthenticatorMutationAdvanceHotp) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(AuthenticatorMutationAdvanceHotp(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationUpdateHotpCounter implements AuthenticatorMutationEvent {
  const AuthenticatorMutationUpdateHotpCounter({required this.id, required this.counter, this.allowBackward = false});
  

 final  String id;
 final  int counter;
@JsonKey() final  bool allowBackward;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationUpdateHotpCounterCopyWith<AuthenticatorMutationUpdateHotpCounter> get copyWith => _$AuthenticatorMutationUpdateHotpCounterCopyWithImpl<AuthenticatorMutationUpdateHotpCounter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationUpdateHotpCounter&&(identical(other.id, id) || other.id == id)&&(identical(other.counter, counter) || other.counter == counter)&&(identical(other.allowBackward, allowBackward) || other.allowBackward == allowBackward));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,counter,allowBackward);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationUpdateHotpCounterCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationUpdateHotpCounterCopyWith(AuthenticatorMutationUpdateHotpCounter value, $Res Function(AuthenticatorMutationUpdateHotpCounter) _then) = _$AuthenticatorMutationUpdateHotpCounterCopyWithImpl;
@useResult
$Res call({
 String id, int counter, bool allowBackward
});




}
/// @nodoc
class _$AuthenticatorMutationUpdateHotpCounterCopyWithImpl<$Res>
    implements $AuthenticatorMutationUpdateHotpCounterCopyWith<$Res> {
  _$AuthenticatorMutationUpdateHotpCounterCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationUpdateHotpCounter _self;
  final $Res Function(AuthenticatorMutationUpdateHotpCounter) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? counter = null,Object? allowBackward = null,}) {
  return _then(AuthenticatorMutationUpdateHotpCounter(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,counter: null == counter ? _self.counter : counter // ignore: cast_nullable_to_non_nullable
as int,allowBackward: null == allowBackward ? _self.allowBackward : allowBackward // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthenticatorMutationReplaceCredential implements AuthenticatorMutationEvent {
  const AuthenticatorMutationReplaceCredential({required this.id, this.secret, this.config});
  

 final  String id;
 final  String? secret;
 final  AuthenticatorConfig? config;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationReplaceCredentialCopyWith<AuthenticatorMutationReplaceCredential> get copyWith => _$AuthenticatorMutationReplaceCredentialCopyWithImpl<AuthenticatorMutationReplaceCredential>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationReplaceCredential&&(identical(other.id, id) || other.id == id)&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.config, config) || other.config == config));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,secret,config);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationReplaceCredentialCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationReplaceCredentialCopyWith(AuthenticatorMutationReplaceCredential value, $Res Function(AuthenticatorMutationReplaceCredential) _then) = _$AuthenticatorMutationReplaceCredentialCopyWithImpl;
@useResult
$Res call({
 String id, String? secret, AuthenticatorConfig? config
});




}
/// @nodoc
class _$AuthenticatorMutationReplaceCredentialCopyWithImpl<$Res>
    implements $AuthenticatorMutationReplaceCredentialCopyWith<$Res> {
  _$AuthenticatorMutationReplaceCredentialCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationReplaceCredential _self;
  final $Res Function(AuthenticatorMutationReplaceCredential) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? secret = freezed,Object? config = freezed,}) {
  return _then(AuthenticatorMutationReplaceCredential(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,secret: freezed == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String?,config: freezed == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AuthenticatorConfig?,
  ));
}


}

/// @nodoc


class AuthenticatorMutationSetStoredPin implements AuthenticatorMutationEvent {
  const AuthenticatorMutationSetStoredPin({required this.id, required this.pin});
  

 final  String id;
 final  String pin;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationSetStoredPinCopyWith<AuthenticatorMutationSetStoredPin> get copyWith => _$AuthenticatorMutationSetStoredPinCopyWithImpl<AuthenticatorMutationSetStoredPin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationSetStoredPin&&(identical(other.id, id) || other.id == id)&&(identical(other.pin, pin) || other.pin == pin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,pin);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationSetStoredPinCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationSetStoredPinCopyWith(AuthenticatorMutationSetStoredPin value, $Res Function(AuthenticatorMutationSetStoredPin) _then) = _$AuthenticatorMutationSetStoredPinCopyWithImpl;
@useResult
$Res call({
 String id, String pin
});




}
/// @nodoc
class _$AuthenticatorMutationSetStoredPinCopyWithImpl<$Res>
    implements $AuthenticatorMutationSetStoredPinCopyWith<$Res> {
  _$AuthenticatorMutationSetStoredPinCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationSetStoredPin _self;
  final $Res Function(AuthenticatorMutationSetStoredPin) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pin = null,}) {
  return _then(AuthenticatorMutationSetStoredPin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pin: null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationClearStoredPin implements AuthenticatorMutationEvent {
  const AuthenticatorMutationClearStoredPin(this.id);
  

 final  String id;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationClearStoredPinCopyWith<AuthenticatorMutationClearStoredPin> get copyWith => _$AuthenticatorMutationClearStoredPinCopyWithImpl<AuthenticatorMutationClearStoredPin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationClearStoredPin&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationClearStoredPinCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationClearStoredPinCopyWith(AuthenticatorMutationClearStoredPin value, $Res Function(AuthenticatorMutationClearStoredPin) _then) = _$AuthenticatorMutationClearStoredPinCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$AuthenticatorMutationClearStoredPinCopyWithImpl<$Res>
    implements $AuthenticatorMutationClearStoredPinCopyWith<$Res> {
  _$AuthenticatorMutationClearStoredPinCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationClearStoredPin _self;
  final $Res Function(AuthenticatorMutationClearStoredPin) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(AuthenticatorMutationClearStoredPin(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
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


class AuthenticatorMutationUpdateDetails implements AuthenticatorMutationEvent {
  const AuthenticatorMutationUpdateDetails({required this.id, this.issuer, this.label,  List<String>? tags, this.notes, this.iconSlug}): _tags = tags;
  

 final  String id;
 final  String? issuer;
 final  String? label;
 final  List<String>? _tags;
 List<String>? get tags {
  final value = _tags;
  if (value == null) return null;
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  String? notes;
 final  String? iconSlug;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationUpdateDetailsCopyWith<AuthenticatorMutationUpdateDetails> get copyWith => _$AuthenticatorMutationUpdateDetailsCopyWithImpl<AuthenticatorMutationUpdateDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationUpdateDetails&&(identical(other.id, id) || other.id == id)&&(identical(other.issuer, issuer) || other.issuer == issuer)&&(identical(other.label, label) || other.label == label)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.iconSlug, iconSlug) || other.iconSlug == iconSlug));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,issuer,label,const DeepCollectionEquality().hash(_tags),notes,iconSlug);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationUpdateDetailsCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationUpdateDetailsCopyWith(AuthenticatorMutationUpdateDetails value, $Res Function(AuthenticatorMutationUpdateDetails) _then) = _$AuthenticatorMutationUpdateDetailsCopyWithImpl;
@useResult
$Res call({
 String id, String? issuer, String? label, List<String>? tags, String? notes, String? iconSlug
});




}
/// @nodoc
class _$AuthenticatorMutationUpdateDetailsCopyWithImpl<$Res>
    implements $AuthenticatorMutationUpdateDetailsCopyWith<$Res> {
  _$AuthenticatorMutationUpdateDetailsCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationUpdateDetails _self;
  final $Res Function(AuthenticatorMutationUpdateDetails) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? issuer = freezed,Object? label = freezed,Object? tags = freezed,Object? notes = freezed,Object? iconSlug = freezed,}) {
  return _then(AuthenticatorMutationUpdateDetails(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,issuer: freezed == issuer ? _self.issuer : issuer // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,tags: freezed == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,iconSlug: freezed == iconSlug ? _self.iconSlug : iconSlug // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthenticatorMutationPreviewEnrollment implements AuthenticatorMutationEvent {
  const AuthenticatorMutationPreviewEnrollment(this.uri, { List<String> tags = const [], this.notes = ''}): _tags = tags;
  

 final  String uri;
 final  List<String> _tags;
@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@JsonKey() final  String notes;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationPreviewEnrollmentCopyWith<AuthenticatorMutationPreviewEnrollment> get copyWith => _$AuthenticatorMutationPreviewEnrollmentCopyWithImpl<AuthenticatorMutationPreviewEnrollment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationPreviewEnrollment&&(identical(other.uri, uri) || other.uri == uri)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri,const DeepCollectionEquality().hash(_tags),notes);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationPreviewEnrollmentCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationPreviewEnrollmentCopyWith(AuthenticatorMutationPreviewEnrollment value, $Res Function(AuthenticatorMutationPreviewEnrollment) _then) = _$AuthenticatorMutationPreviewEnrollmentCopyWithImpl;
@useResult
$Res call({
 String uri, List<String> tags, String notes
});




}
/// @nodoc
class _$AuthenticatorMutationPreviewEnrollmentCopyWithImpl<$Res>
    implements $AuthenticatorMutationPreviewEnrollmentCopyWith<$Res> {
  _$AuthenticatorMutationPreviewEnrollmentCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationPreviewEnrollment _self;
  final $Res Function(AuthenticatorMutationPreviewEnrollment) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uri = null,Object? tags = null,Object? notes = null,}) {
  return _then(AuthenticatorMutationPreviewEnrollment(
null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthenticatorMutationConfirmPreview implements AuthenticatorMutationEvent {
  const AuthenticatorMutationConfirmPreview({this.confirmWeak = false});
  

@JsonKey() final  bool confirmWeak;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorMutationConfirmPreviewCopyWith<AuthenticatorMutationConfirmPreview> get copyWith => _$AuthenticatorMutationConfirmPreviewCopyWithImpl<AuthenticatorMutationConfirmPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationConfirmPreview&&(identical(other.confirmWeak, confirmWeak) || other.confirmWeak == confirmWeak));
}


@override
int get hashCode {
    return Object.hash(runtimeType,confirmWeak);
}



}

/// @nodoc
abstract mixin class $AuthenticatorMutationConfirmPreviewCopyWith<$Res> implements $AuthenticatorMutationEventCopyWith<$Res> {
  factory $AuthenticatorMutationConfirmPreviewCopyWith(AuthenticatorMutationConfirmPreview value, $Res Function(AuthenticatorMutationConfirmPreview) _then) = _$AuthenticatorMutationConfirmPreviewCopyWithImpl;
@useResult
$Res call({
 bool confirmWeak
});




}
/// @nodoc
class _$AuthenticatorMutationConfirmPreviewCopyWithImpl<$Res>
    implements $AuthenticatorMutationConfirmPreviewCopyWith<$Res> {
  _$AuthenticatorMutationConfirmPreviewCopyWithImpl(this._self, this._then);

  final AuthenticatorMutationConfirmPreview _self;
  final $Res Function(AuthenticatorMutationConfirmPreview) _then;

/// Create a copy of AuthenticatorMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? confirmWeak = null,}) {
  return _then(AuthenticatorMutationConfirmPreview(
confirmWeak: null == confirmWeak ? _self.confirmWeak : confirmWeak // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class AuthenticatorMutationDismissPreview implements AuthenticatorMutationEvent {
  const AuthenticatorMutationDismissPreview();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorMutationDismissPreview);
}


@override
int get hashCode => runtimeType.hashCode;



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



}




// dart format on
