// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debug_switches.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebugSwitchesState {

/// The next GET fails once, then the switch turns itself off.
 bool get failNextLoad;/// The next POST fails once, then the switch turns itself off.
 bool get failNextSave;/// GET returns `notices: []` until turned off. Replaces the brief's
/// "comment out the mock response" so the Empty state needs no code edit.
 bool get forceEmpty;
/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebugSwitchesStateCopyWith<DebugSwitchesState> get copyWith => _$DebugSwitchesStateCopyWithImpl<DebugSwitchesState>(this as DebugSwitchesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DebugSwitchesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebugSwitchesState&&(identical(other.failNextLoad, _this.failNextLoad) || other.failNextLoad == _this.failNextLoad)&&(identical(other.failNextSave, _this.failNextSave) || other.failNextSave == _this.failNextSave)&&(identical(other.forceEmpty, _this.forceEmpty) || other.forceEmpty == _this.forceEmpty));
}


@override
int get hashCode {
  final _this = this as DebugSwitchesState;
  return Object.hash(runtimeType,_this.failNextLoad,_this.failNextSave,_this.forceEmpty);
}

@override
String toString() {
  final _this = this as DebugSwitchesState;
  return 'DebugSwitchesState(failNextLoad: ${_this.failNextLoad}, failNextSave: ${_this.failNextSave}, forceEmpty: ${_this.forceEmpty})';
}


}

/// @nodoc
abstract mixin class $DebugSwitchesStateCopyWith<$Res>  {
  factory $DebugSwitchesStateCopyWith(DebugSwitchesState value, $Res Function(DebugSwitchesState) _then) = _$DebugSwitchesStateCopyWithImpl;
@useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool forceEmpty
});




}
/// @nodoc
class _$DebugSwitchesStateCopyWithImpl<$Res>
    implements $DebugSwitchesStateCopyWith<$Res> {
  _$DebugSwitchesStateCopyWithImpl(this._self, this._then);

  final DebugSwitchesState _self;
  final $Res Function(DebugSwitchesState) _then;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? forceEmpty = null,}) {
  return _then(DebugSwitchesState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,forceEmpty: null == forceEmpty ? _self.forceEmpty : forceEmpty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DebugSwitchesState].
extension DebugSwitchesStatePatterns on DebugSwitchesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebugSwitchesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebugSwitchesState value)  $default,){
final _that = this;
switch (_that) {
case _DebugSwitchesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebugSwitchesState value)?  $default,){
final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool forceEmpty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.forceEmpty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failNextLoad,  bool failNextSave,  bool forceEmpty)  $default,) {final _that = this;
switch (_that) {
case _DebugSwitchesState():
return $default(_that.failNextLoad,_that.failNextSave,_that.forceEmpty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failNextLoad,  bool failNextSave,  bool forceEmpty)?  $default,) {final _that = this;
switch (_that) {
case _DebugSwitchesState() when $default != null:
return $default(_that.failNextLoad,_that.failNextSave,_that.forceEmpty);case _:
  return null;

}
}

}

/// @nodoc


class _DebugSwitchesState implements DebugSwitchesState {
  const _DebugSwitchesState({this.failNextLoad = false, this.failNextSave = false, this.forceEmpty = false});
  

/// The next GET fails once, then the switch turns itself off.
@override@JsonKey() final  bool failNextLoad;
/// The next POST fails once, then the switch turns itself off.
@override@JsonKey() final  bool failNextSave;
/// GET returns `notices: []` until turned off. Replaces the brief's
/// "comment out the mock response" so the Empty state needs no code edit.
@override@JsonKey() final  bool forceEmpty;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebugSwitchesStateCopyWith<_DebugSwitchesState> get copyWith => __$DebugSwitchesStateCopyWithImpl<_DebugSwitchesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebugSwitchesState&&(identical(other.failNextLoad, failNextLoad) || other.failNextLoad == failNextLoad)&&(identical(other.failNextSave, failNextSave) || other.failNextSave == failNextSave)&&(identical(other.forceEmpty, forceEmpty) || other.forceEmpty == forceEmpty));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failNextLoad,failNextSave,forceEmpty);
}

@override
String toString() {
    return 'DebugSwitchesState(failNextLoad: $failNextLoad, failNextSave: $failNextSave, forceEmpty: $forceEmpty)';
}


}

/// @nodoc
abstract mixin class _$DebugSwitchesStateCopyWith<$Res> implements $DebugSwitchesStateCopyWith<$Res> {
  factory _$DebugSwitchesStateCopyWith(_DebugSwitchesState value, $Res Function(_DebugSwitchesState) _then) = __$DebugSwitchesStateCopyWithImpl;
@override @useResult
$Res call({
 bool failNextLoad, bool failNextSave, bool forceEmpty
});




}
/// @nodoc
class __$DebugSwitchesStateCopyWithImpl<$Res>
    implements _$DebugSwitchesStateCopyWith<$Res> {
  __$DebugSwitchesStateCopyWithImpl(this._self, this._then);

  final _DebugSwitchesState _self;
  final $Res Function(_DebugSwitchesState) _then;

/// Create a copy of DebugSwitchesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failNextLoad = null,Object? failNextSave = null,Object? forceEmpty = null,}) {
  return _then(_DebugSwitchesState(
failNextLoad: null == failNextLoad ? _self.failNextLoad : failNextLoad // ignore: cast_nullable_to_non_nullable
as bool,failNextSave: null == failNextSave ? _self.failNextSave : failNextSave // ignore: cast_nullable_to_non_nullable
as bool,forceEmpty: null == forceEmpty ? _self.forceEmpty : forceEmpty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
