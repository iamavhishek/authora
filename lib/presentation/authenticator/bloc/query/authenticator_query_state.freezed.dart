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

 AuthenticatorQueryStatus get status; List<GeneratedCode> get codes; String get query; String? get selectedTag; String? get errorMessage;
/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticatorQueryStateCopyWith<AuthenticatorQueryState> get copyWith => _$AuthenticatorQueryStateCopyWithImpl<AuthenticatorQueryState>(this as AuthenticatorQueryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthenticatorQueryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticatorQueryState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.codes, _this.codes)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.selectedTag, _this.selectedTag) || other.selectedTag == _this.selectedTag)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as AuthenticatorQueryState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.codes),_this.query,_this.selectedTag,_this.errorMessage);
}

@override
String toString() {
  final _this = this as AuthenticatorQueryState;
  return 'AuthenticatorQueryState(status: ${_this.status}, codes: ${_this.codes}, query: ${_this.query}, selectedTag: ${_this.selectedTag}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $AuthenticatorQueryStateCopyWith<$Res>  {
  factory $AuthenticatorQueryStateCopyWith(AuthenticatorQueryState value, $Res Function(AuthenticatorQueryState) _then) = _$AuthenticatorQueryStateCopyWithImpl;
@useResult
$Res call({
 AuthenticatorQueryStatus status, List<GeneratedCode> codes, String query, String? selectedTag, String? errorMessage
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? codes = null,Object? query = null,Object? selectedTag = freezed,Object? errorMessage = freezed,}) {
  return _then(AuthenticatorQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorQueryStatus,codes: null == codes ? _self.codes : codes // ignore: cast_nullable_to_non_nullable
as List<GeneratedCode>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthenticatorQueryStatus status,  List<GeneratedCode> codes,  String query,  String? selectedTag,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
return $default(_that.status,_that.codes,_that.query,_that.selectedTag,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthenticatorQueryStatus status,  List<GeneratedCode> codes,  String query,  String? selectedTag,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState():
return $default(_that.status,_that.codes,_that.query,_that.selectedTag,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthenticatorQueryStatus status,  List<GeneratedCode> codes,  String query,  String? selectedTag,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticatorQueryState() when $default != null:
return $default(_that.status,_that.codes,_that.query,_that.selectedTag,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _AuthenticatorQueryState implements AuthenticatorQueryState {
  const _AuthenticatorQueryState({this.status = AuthenticatorQueryStatus.initial,  List<GeneratedCode> codes = const [], this.query = '', this.selectedTag, this.errorMessage}): _codes = codes;
  

@override@JsonKey() final  AuthenticatorQueryStatus status;
 final  List<GeneratedCode> _codes;
@override@JsonKey() List<GeneratedCode> get codes {
  if (_codes is EqualUnmodifiableListView) return _codes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_codes);
}

@override@JsonKey() final  String query;
@override final  String? selectedTag;
@override final  String? errorMessage;

/// Create a copy of AuthenticatorQueryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticatorQueryStateCopyWith<_AuthenticatorQueryState> get copyWith => __$AuthenticatorQueryStateCopyWithImpl<_AuthenticatorQueryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticatorQueryState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.codes, _codes)&&(identical(other.query, query) || other.query == query)&&(identical(other.selectedTag, selectedTag) || other.selectedTag == selectedTag)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_codes),query,selectedTag,errorMessage);
}

@override
String toString() {
    return 'AuthenticatorQueryState(status: $status, codes: $codes, query: $query, selectedTag: $selectedTag, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$AuthenticatorQueryStateCopyWith<$Res> implements $AuthenticatorQueryStateCopyWith<$Res> {
  factory _$AuthenticatorQueryStateCopyWith(_AuthenticatorQueryState value, $Res Function(_AuthenticatorQueryState) _then) = __$AuthenticatorQueryStateCopyWithImpl;
@override @useResult
$Res call({
 AuthenticatorQueryStatus status, List<GeneratedCode> codes, String query, String? selectedTag, String? errorMessage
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? codes = null,Object? query = null,Object? selectedTag = freezed,Object? errorMessage = freezed,}) {
  return _then(_AuthenticatorQueryState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuthenticatorQueryStatus,codes: null == codes ? _self._codes : codes // ignore: cast_nullable_to_non_nullable
as List<GeneratedCode>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,selectedTag: freezed == selectedTag ? _self.selectedTag : selectedTag // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
