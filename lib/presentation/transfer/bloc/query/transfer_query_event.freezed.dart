// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_query_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferQueryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferQueryEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $TransferQueryEventCopyWith<$Res>  {
$TransferQueryEventCopyWith(TransferQueryEvent _, $Res Function(TransferQueryEvent) __);
}


/// Adds pattern-matching-related methods to [TransferQueryEvent].
extension TransferQueryEventPatterns on TransferQueryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TransferQueryPreview value)?  preview,TResult Function( TransferQueryClear value)?  clear,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TransferQueryPreview() when preview != null:
return preview(_that);case TransferQueryClear() when clear != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TransferQueryPreview value)  preview,required TResult Function( TransferQueryClear value)  clear,}){
final _that = this;
switch (_that) {
case TransferQueryPreview():
return preview(_that);case TransferQueryClear():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TransferQueryPreview value)?  preview,TResult? Function( TransferQueryClear value)?  clear,}){
final _that = this;
switch (_that) {
case TransferQueryPreview() when preview != null:
return preview(_that);case TransferQueryClear() when clear != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Future<String?> Function()? requestPassword)?  preview,TResult Function()?  clear,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TransferQueryPreview() when preview != null:
return preview(_that.requestPassword);case TransferQueryClear() when clear != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Future<String?> Function()? requestPassword)  preview,required TResult Function()  clear,}) {final _that = this;
switch (_that) {
case TransferQueryPreview():
return preview(_that.requestPassword);case TransferQueryClear():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Future<String?> Function()? requestPassword)?  preview,TResult? Function()?  clear,}) {final _that = this;
switch (_that) {
case TransferQueryPreview() when preview != null:
return preview(_that.requestPassword);case TransferQueryClear() when clear != null:
return clear();case _:
  return null;

}
}

}

/// @nodoc


class TransferQueryPreview implements TransferQueryEvent {
  const TransferQueryPreview({this.requestPassword});
  

 final  Future<String?> Function()? requestPassword;

/// Create a copy of TransferQueryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferQueryPreviewCopyWith<TransferQueryPreview> get copyWith => _$TransferQueryPreviewCopyWithImpl<TransferQueryPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferQueryPreview&&(identical(other.requestPassword, requestPassword) || other.requestPassword == requestPassword));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestPassword);
}



}

/// @nodoc
abstract mixin class $TransferQueryPreviewCopyWith<$Res> implements $TransferQueryEventCopyWith<$Res> {
  factory $TransferQueryPreviewCopyWith(TransferQueryPreview value, $Res Function(TransferQueryPreview) _then) = _$TransferQueryPreviewCopyWithImpl;
@useResult
$Res call({
 Future<String?> Function()? requestPassword
});




}
/// @nodoc
class _$TransferQueryPreviewCopyWithImpl<$Res>
    implements $TransferQueryPreviewCopyWith<$Res> {
  _$TransferQueryPreviewCopyWithImpl(this._self, this._then);

  final TransferQueryPreview _self;
  final $Res Function(TransferQueryPreview) _then;

/// Create a copy of TransferQueryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestPassword = freezed,}) {
  return _then(TransferQueryPreview(
requestPassword: freezed == requestPassword ? _self.requestPassword : requestPassword // ignore: cast_nullable_to_non_nullable
as Future<String?> Function()?,
  ));
}


}

/// @nodoc


class TransferQueryClear implements TransferQueryEvent {
  const TransferQueryClear();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferQueryClear);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
