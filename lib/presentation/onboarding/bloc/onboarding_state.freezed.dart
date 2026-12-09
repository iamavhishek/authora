// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingState {

 int get page; bool get isFinishing; bool get securityBusy; String? get securityMessage;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.isFinishing, _this.isFinishing) || other.isFinishing == _this.isFinishing)&&(identical(other.securityBusy, _this.securityBusy) || other.securityBusy == _this.securityBusy)&&(identical(other.securityMessage, _this.securityMessage) || other.securityMessage == _this.securityMessage));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,_this.page,_this.isFinishing,_this.securityBusy,_this.securityMessage);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(page: ${_this.page}, isFinishing: ${_this.isFinishing}, securityBusy: ${_this.securityBusy}, securityMessage: ${_this.securityMessage})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 int page, bool isFinishing, bool securityBusy, String? securityMessage
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? isFinishing = null,Object? securityBusy = null,Object? securityMessage = freezed,}) {
  return _then(OnboardingState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,isFinishing: null == isFinishing ? _self.isFinishing : isFinishing // ignore: cast_nullable_to_non_nullable
as bool,securityBusy: null == securityBusy ? _self.securityBusy : securityBusy // ignore: cast_nullable_to_non_nullable
as bool,securityMessage: freezed == securityMessage ? _self.securityMessage : securityMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingState].
extension OnboardingStatePatterns on OnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int page,  bool isFinishing,  bool securityBusy,  String? securityMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.page,_that.isFinishing,_that.securityBusy,_that.securityMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int page,  bool isFinishing,  bool securityBusy,  String? securityMessage)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.page,_that.isFinishing,_that.securityBusy,_that.securityMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int page,  bool isFinishing,  bool securityBusy,  String? securityMessage)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.page,_that.isFinishing,_that.securityBusy,_that.securityMessage);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState extends OnboardingState {
  const _OnboardingState({this.page = 0, this.isFinishing = false, this.securityBusy = false, this.securityMessage}): super._();
  

@override@JsonKey() final  int page;
@override@JsonKey() final  bool isFinishing;
@override@JsonKey() final  bool securityBusy;
@override final  String? securityMessage;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.page, page) || other.page == page)&&(identical(other.isFinishing, isFinishing) || other.isFinishing == isFinishing)&&(identical(other.securityBusy, securityBusy) || other.securityBusy == securityBusy)&&(identical(other.securityMessage, securityMessage) || other.securityMessage == securityMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,page,isFinishing,securityBusy,securityMessage);
}

@override
String toString() {
    return 'OnboardingState(page: $page, isFinishing: $isFinishing, securityBusy: $securityBusy, securityMessage: $securityMessage)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 int page, bool isFinishing, bool securityBusy, String? securityMessage
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? isFinishing = null,Object? securityBusy = null,Object? securityMessage = freezed,}) {
  return _then(_OnboardingState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,isFinishing: null == isFinishing ? _self.isFinishing : isFinishing // ignore: cast_nullable_to_non_nullable
as bool,securityBusy: null == securityBusy ? _self.securityBusy : securityBusy // ignore: cast_nullable_to_non_nullable
as bool,securityMessage: freezed == securityMessage ? _self.securityMessage : securityMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
