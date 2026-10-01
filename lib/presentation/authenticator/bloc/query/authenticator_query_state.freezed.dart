// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authenticator_query_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthenticatorQueryState {

 AuthenticatorQueryStatus get status; List<AuthCode> get codes; int get secondsRemaining; double get progress; String get query; String? get errorMessage;
/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryStateCopyWith<AuthenticatorQueryState> get copyWith => _$AuthenticatorQueryStateCopyWithImpl<AuthenticatorQueryState>(this as AuthenticatorQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthenticatorQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.codes, _this.codes)&&(identical(other.secondsRemaining, _this.secondsRemaining) || other.secondsRemaining == _this.secondsRemaining)&&(identical(other.progress, _this.progress) || other.progress == _this.progress)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as AuthenticatorQueryState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.codes),_this.secondsRemaining,_this.progress,_this.query,_this.errorMessage);
}

@override
String toString() {
  final _this = this as AuthenticatorQueryState;
  return 'AuthenticatorQueryState(status: ${_this.status}, codes: ${_this.codes}, secondsRemaining: ${_this.secondsRemaining}, progress: ${_this.progress}, query: ${_this.query}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $AuthenticatorQueryStateCopyWith<$Res>  {
  factory $AuthenticatorQueryStateCopyWith(AuthenticatorQueryState value, $Res Function(AuthenticatorQueryState) _then) = _$AuthenticatorQueryStateCopyWithImpl;
@useResult
$Res call({
 AuthenticatorQueryStatus status, List<AuthCode> codes, int secondsRemaining, double progress, String query, String? errorMessage
});




}
/// @nodoc
class _$AuthenticatorQueryStateCopyWithImpl<$Res>
    implements $AuthenticatorQueryStateCopyWith<$Res> {
  _$AuthenticatorQueryStateCopyWithImpl(this._self, this._then);

  final AuthenticatorQueryState _self;
  final $Res Function(AuthenticatorQueryState) _then;

/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? codes = null,Object? secondsRemaining = null,Object? progress = null,Object? query = null,Object? errorMessage = freezed,}) {
  return _then(AuthenticatorQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorQueryStatus,codes: null == codes ? _self.codes : codes // ignore: cast_nullable_to_non_nullable
as List<AuthCode>,secondsRemaining: null == secondsRemaining ? _self.secondsRemaining : secondsRemaining // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthenticatorQueryState].
extension AuthenticatorQueryStatePatterns on AuthenticatorQueryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticatorQueryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticatorQueryState value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticatorQueryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticatorQueryState value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthenticatorQueryStatus status,  List<AuthCode> codes,  int secondsRemaining,  double progress,  String query,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
return $default(_that.status,_that.codes,_that.secondsRemaining,_that.progress,_that.query,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthenticatorQueryStatus status,  List<AuthCode> codes,  int secondsRemaining,  double progress,  String query,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState():
return $default(_that.status,_that.codes,_that.secondsRemaining,_that.progress,_that.query,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthenticatorQueryStatus status,  List<AuthCode> codes,  int secondsRemaining,  double progress,  String query,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
return $default(_that.status,_that.codes,_that.secondsRemaining,_that.progress,_that.query,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _AuthenticatorQueryState implements AuthenticatorQueryState {
  const _AuthenticatorQueryState({this.status = AuthenticatorQueryStatus.initial,  List<AuthCode> codes = const [], this.secondsRemaining = 30, this.progress = 1, this.query = '', this.errorMessage}): _codes = codes;
  

@override@JsonKey() final  AuthenticatorQueryStatus status;
 final  List<AuthCode> _codes;
@override@JsonKey() List<AuthCode> get codes {
  if (_codes is EqualUnmodifiableListView) return _codes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_codes);
}

@override@JsonKey() final  int secondsRemaining;
@override@JsonKey() final  double progress;
@override@JsonKey() final  String query;
@override final  String? errorMessage;

/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticatorQueryStateCopyWith<_AuthenticatorQueryState> get copyWith => __$AuthenticatorQueryStateCopyWithImpl<_AuthenticatorQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticatorQueryState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.codes, _codes)&&(identical(other.secondsRemaining, secondsRemaining) || other.secondsRemaining == secondsRemaining)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.query, query) || other.query == query)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_codes),secondsRemaining,progress,query,errorMessage);
}

@override
String toString() {
    return 'AuthenticatorQueryState(status: $status, codes: $codes, secondsRemaining: $secondsRemaining, progress: $progress, query: $query, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$AuthenticatorQueryStateCopyWith<$Res> implements $AuthenticatorQueryStateCopyWith<$Res> {
  factory _$AuthenticatorQueryStateCopyWith(_AuthenticatorQueryState value, $Res Function(_AuthenticatorQueryState) _then) = __$AuthenticatorQueryStateCopyWithImpl;
@override @useResult
$Res call({
 AuthenticatorQueryStatus status, List<AuthCode> codes, int secondsRemaining, double progress, String query, String? errorMessage
});




}
/// @nodoc
class __$AuthenticatorQueryStateCopyWithImpl<$Res>
    implements _$AuthenticatorQueryStateCopyWith<$Res> {
  __$AuthenticatorQueryStateCopyWithImpl(this._self, this._then);

  final _AuthenticatorQueryState _self;
  final $Res Function(_AuthenticatorQueryState) _then;

/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? codes = null,Object? secondsRemaining = null,Object? progress = null,Object? query = null,Object? errorMessage = freezed,}) {
  return _then(_AuthenticatorQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorQueryStatus,codes: null == codes ? _self._codes : codes // ignore: cast_nullable_to_non_nullable
as List<AuthCode>,secondsRemaining: null == secondsRemaining ? _self.secondsRemaining : secondsRemaining // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
