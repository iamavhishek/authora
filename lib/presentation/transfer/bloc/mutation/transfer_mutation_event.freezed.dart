// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_mutation_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferMutationEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMutationEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $TransferMutationEventCopyWith<$Res>  {
$TransferMutationEventCopyWith(TransferMutationEvent _, $Res Function(TransferMutationEvent) __);
}


/// Adds pattern-matching-related methods to [TransferMutationEvent].
extension TransferMutationEventPatterns on TransferMutationEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TransferMutationExport value)?  export,TResult Function( TransferMutationConfirmImport value)?  confirmImport,TResult Function( TransferMutationReset value)?  reset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TransferMutationExport() when export != null:
return export(_that);case TransferMutationConfirmImport() when confirmImport != null:
return confirmImport(_that);case TransferMutationReset() when reset != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TransferMutationExport value)  export,required TResult Function( TransferMutationConfirmImport value)  confirmImport,required TResult Function( TransferMutationReset value)  reset,}){
final _that = this;
switch (_that) {
case TransferMutationExport():
return export(_that);case TransferMutationConfirmImport():
return confirmImport(_that);case TransferMutationReset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TransferMutationExport value)?  export,TResult? Function( TransferMutationConfirmImport value)?  confirmImport,TResult? Function( TransferMutationReset value)?  reset,}){
final _that = this;
switch (_that) {
case TransferMutationExport() when export != null:
return export(_that);case TransferMutationConfirmImport() when confirmImport != null:
return confirmImport(_that);case TransferMutationReset() when reset != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TransferFormat format,  bool demo,  Future<String?> Function()? requestPassword)?  export,TResult Function()?  confirmImport,TResult Function()?  reset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TransferMutationExport() when export != null:
return export(_that.format,_that.demo,_that.requestPassword);case TransferMutationConfirmImport() when confirmImport != null:
return confirmImport();case TransferMutationReset() when reset != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TransferFormat format,  bool demo,  Future<String?> Function()? requestPassword)  export,required TResult Function()  confirmImport,required TResult Function()  reset,}) {final _that = this;
switch (_that) {
case TransferMutationExport():
return export(_that.format,_that.demo,_that.requestPassword);case TransferMutationConfirmImport():
return confirmImport();case TransferMutationReset():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TransferFormat format,  bool demo,  Future<String?> Function()? requestPassword)?  export,TResult? Function()?  confirmImport,TResult? Function()?  reset,}) {final _that = this;
switch (_that) {
case TransferMutationExport() when export != null:
return export(_that.format,_that.demo,_that.requestPassword);case TransferMutationConfirmImport() when confirmImport != null:
return confirmImport();case TransferMutationReset() when reset != null:
return reset();case _:
  return null;

}
}

}

/// @nodoc


class TransferMutationExport implements TransferMutationEvent {
  const TransferMutationExport(this.format, {this.demo = false, this.requestPassword});
  

 final  TransferFormat format;
@JsonKey() final  bool demo;
 final  Future<String?> Function()? requestPassword;

/// Create a copy of TransferMutationEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferMutationExportCopyWith<TransferMutationExport> get copyWith => _$TransferMutationExportCopyWithImpl<TransferMutationExport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMutationExport&&(identical(other.format, format) || other.format == format)&&(identical(other.demo, demo) || other.demo == demo)&&(identical(other.requestPassword, requestPassword) || other.requestPassword == requestPassword));
}


@override
int get hashCode {
    return Object.hash(runtimeType,format,demo,requestPassword);
}



}

/// @nodoc
abstract mixin class $TransferMutationExportCopyWith<$Res> implements $TransferMutationEventCopyWith<$Res> {
  factory $TransferMutationExportCopyWith(TransferMutationExport value, $Res Function(TransferMutationExport) _then) = _$TransferMutationExportCopyWithImpl;
@useResult
$Res call({
 TransferFormat format, bool demo, Future<String?> Function()? requestPassword
});




}
/// @nodoc
class _$TransferMutationExportCopyWithImpl<$Res>
    implements $TransferMutationExportCopyWith<$Res> {
  _$TransferMutationExportCopyWithImpl(this._self, this._then);

  final TransferMutationExport _self;
  final $Res Function(TransferMutationExport) _then;

/// Create a copy of TransferMutationEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? format = null,Object? demo = null,Object? requestPassword = freezed,}) {
  return _then(TransferMutationExport(
null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as TransferFormat,demo: null == demo ? _self.demo : demo // ignore: cast_nullable_to_non_nullable
as bool,requestPassword: freezed == requestPassword ? _self.requestPassword : requestPassword // ignore: cast_nullable_to_non_nullable
as Future<String?> Function()?,
  ));
}


}

/// @nodoc


class TransferMutationConfirmImport implements TransferMutationEvent {
  const TransferMutationConfirmImport();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMutationConfirmImport);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class TransferMutationReset implements TransferMutationEvent {
  const TransferMutationReset();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMutationReset);
}


@override
int get hashCode => runtimeType.hashCode;



}




// dart format on
