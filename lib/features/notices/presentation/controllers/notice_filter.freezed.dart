// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeFilterState {

 ReadFilter get readFilter;/// Null means every category.
 NoticeCategory? get category;/// Notices read while the Unread filter is on. They stay in the list
/// until the filter changes or the list refreshes, so a card doesn't
/// vanish under your finger while you read it (docs/PLAN.md A10).
 Set<String> get keptVisibleIds;
/// Create a copy of NoticeFilterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFilterStateCopyWith<NoticeFilterState> get copyWith => _$NoticeFilterStateCopyWithImpl<NoticeFilterState>(this as NoticeFilterState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeFilterState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilterState&&(identical(other.readFilter, _this.readFilter) || other.readFilter == _this.readFilter)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.keptVisibleIds, _this.keptVisibleIds));
}


@override
int get hashCode {
  final _this = this as NoticeFilterState;
  return Object.hash(runtimeType,_this.readFilter,_this.category,const DeepCollectionEquality().hash(_this.keptVisibleIds));
}

@override
String toString() {
  final _this = this as NoticeFilterState;
  return 'NoticeFilterState(readFilter: ${_this.readFilter}, category: ${_this.category}, keptVisibleIds: ${_this.keptVisibleIds})';
}


}

/// @nodoc
abstract mixin class $NoticeFilterStateCopyWith<$Res>  {
  factory $NoticeFilterStateCopyWith(NoticeFilterState value, $Res Function(NoticeFilterState) _then) = _$NoticeFilterStateCopyWithImpl;
@useResult
$Res call({
 ReadFilter readFilter, NoticeCategory? category, Set<String> keptVisibleIds
});




}
/// @nodoc
class _$NoticeFilterStateCopyWithImpl<$Res>
    implements $NoticeFilterStateCopyWith<$Res> {
  _$NoticeFilterStateCopyWithImpl(this._self, this._then);

  final NoticeFilterState _self;
  final $Res Function(NoticeFilterState) _then;

/// Create a copy of NoticeFilterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readFilter = null,Object? category = freezed,Object? keptVisibleIds = null,}) {
  return _then(NoticeFilterState(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,keptVisibleIds: null == keptVisibleIds ? _self.keptVisibleIds : keptVisibleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeFilterState].
extension NoticeFilterStatePatterns on NoticeFilterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeFilterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeFilterState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeFilterState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeFilterState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeFilterState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeFilterState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReadFilter readFilter,  NoticeCategory? category,  Set<String> keptVisibleIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeFilterState() when $default != null:
return $default(_that.readFilter,_that.category,_that.keptVisibleIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReadFilter readFilter,  NoticeCategory? category,  Set<String> keptVisibleIds)  $default,) {final _that = this;
switch (_that) {
case _NoticeFilterState():
return $default(_that.readFilter,_that.category,_that.keptVisibleIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReadFilter readFilter,  NoticeCategory? category,  Set<String> keptVisibleIds)?  $default,) {final _that = this;
switch (_that) {
case _NoticeFilterState() when $default != null:
return $default(_that.readFilter,_that.category,_that.keptVisibleIds);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeFilterState implements NoticeFilterState {
  const _NoticeFilterState({this.readFilter = ReadFilter.all, this.category,  Set<String> keptVisibleIds = const <String>{}}): _keptVisibleIds = keptVisibleIds;
  

@override@JsonKey() final  ReadFilter readFilter;
/// Null means every category.
@override final  NoticeCategory? category;
/// Notices read while the Unread filter is on. They stay in the list
/// until the filter changes or the list refreshes, so a card doesn't
/// vanish under your finger while you read it (docs/PLAN.md A10).
 final  Set<String> _keptVisibleIds;
/// Notices read while the Unread filter is on. They stay in the list
/// until the filter changes or the list refreshes, so a card doesn't
/// vanish under your finger while you read it (docs/PLAN.md A10).
@override@JsonKey() Set<String> get keptVisibleIds {
  if (_keptVisibleIds is EqualUnmodifiableSetView) return _keptVisibleIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_keptVisibleIds);
}


/// Create a copy of NoticeFilterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeFilterStateCopyWith<_NoticeFilterState> get copyWith => __$NoticeFilterStateCopyWithImpl<_NoticeFilterState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeFilterState&&(identical(other.readFilter, readFilter) || other.readFilter == readFilter)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.keptVisibleIds, _keptVisibleIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readFilter,category,const DeepCollectionEquality().hash(_keptVisibleIds));
}

@override
String toString() {
    return 'NoticeFilterState(readFilter: $readFilter, category: $category, keptVisibleIds: $keptVisibleIds)';
}


}

/// @nodoc
abstract mixin class _$NoticeFilterStateCopyWith<$Res> implements $NoticeFilterStateCopyWith<$Res> {
  factory _$NoticeFilterStateCopyWith(_NoticeFilterState value, $Res Function(_NoticeFilterState) _then) = __$NoticeFilterStateCopyWithImpl;
@override @useResult
$Res call({
 ReadFilter readFilter, NoticeCategory? category, Set<String> keptVisibleIds
});




}
/// @nodoc
class __$NoticeFilterStateCopyWithImpl<$Res>
    implements _$NoticeFilterStateCopyWith<$Res> {
  __$NoticeFilterStateCopyWithImpl(this._self, this._then);

  final _NoticeFilterState _self;
  final $Res Function(_NoticeFilterState) _then;

/// Create a copy of NoticeFilterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readFilter = null,Object? category = freezed,Object? keptVisibleIds = null,}) {
  return _then(_NoticeFilterState(
readFilter: null == readFilter ? _self.readFilter : readFilter // ignore: cast_nullable_to_non_nullable
as ReadFilter,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory?,keptVisibleIds: null == keptVisibleIds ? _self._keptVisibleIds : keptVisibleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
