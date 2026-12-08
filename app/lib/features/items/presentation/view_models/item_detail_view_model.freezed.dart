// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_detail_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemDetailState {

 Item get item;/// Whole days from today to the expiry date: negative once it has passed, null when the
/// document doesn't expire.
 int? get daysLeft;
/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemDetailStateCopyWith<ItemDetailState> get copyWith => _$ItemDetailStateCopyWithImpl<ItemDetailState>(this as ItemDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailState&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.daysLeft, _this.daysLeft) || other.daysLeft == _this.daysLeft));
}


@override
int get hashCode {
  final _this = this as ItemDetailState;
  return Object.hash(runtimeType,_this.item,_this.daysLeft);
}

@override
String toString() {
  final _this = this as ItemDetailState;
  return 'ItemDetailState(item: ${_this.item}, daysLeft: ${_this.daysLeft})';
}


}

/// @nodoc
abstract mixin class $ItemDetailStateCopyWith<$Res>  {
  factory $ItemDetailStateCopyWith(ItemDetailState value, $Res Function(ItemDetailState) _then) = _$ItemDetailStateCopyWithImpl;
@useResult
$Res call({
 Item item, int? daysLeft
});


$ItemCopyWith<$Res> get item;

}
/// @nodoc
class _$ItemDetailStateCopyWithImpl<$Res>
    implements $ItemDetailStateCopyWith<$Res> {
  _$ItemDetailStateCopyWithImpl(this._self, this._then);

  final ItemDetailState _self;
  final $Res Function(ItemDetailState) _then;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? daysLeft = freezed,}) {
  return _then(ItemDetailState(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as Item,daysLeft: freezed == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemCopyWith<$Res> get item {
  
  return $ItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemDetailState].
extension ItemDetailStatePatterns on ItemDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemDetailState value)  $default,){
final _that = this;
switch (_that) {
case _ItemDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Item item,  int? daysLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
return $default(_that.item,_that.daysLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Item item,  int? daysLeft)  $default,) {final _that = this;
switch (_that) {
case _ItemDetailState():
return $default(_that.item,_that.daysLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Item item,  int? daysLeft)?  $default,) {final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
return $default(_that.item,_that.daysLeft);case _:
  return null;

}
}

}

/// @nodoc


class _ItemDetailState implements ItemDetailState {
  const _ItemDetailState({required this.item, this.daysLeft});
  

@override final  Item item;
/// Whole days from today to the expiry date: negative once it has passed, null when the
/// document doesn't expire.
@override final  int? daysLeft;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemDetailStateCopyWith<_ItemDetailState> get copyWith => __$ItemDetailStateCopyWithImpl<_ItemDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemDetailState&&(identical(other.item, item) || other.item == item)&&(identical(other.daysLeft, daysLeft) || other.daysLeft == daysLeft));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,daysLeft);
}

@override
String toString() {
    return 'ItemDetailState(item: $item, daysLeft: $daysLeft)';
}


}

/// @nodoc
abstract mixin class _$ItemDetailStateCopyWith<$Res> implements $ItemDetailStateCopyWith<$Res> {
  factory _$ItemDetailStateCopyWith(_ItemDetailState value, $Res Function(_ItemDetailState) _then) = __$ItemDetailStateCopyWithImpl;
@override @useResult
$Res call({
 Item item, int? daysLeft
});


@override $ItemCopyWith<$Res> get item;

}
/// @nodoc
class __$ItemDetailStateCopyWithImpl<$Res>
    implements _$ItemDetailStateCopyWith<$Res> {
  __$ItemDetailStateCopyWithImpl(this._self, this._then);

  final _ItemDetailState _self;
  final $Res Function(_ItemDetailState) _then;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? daysLeft = freezed,}) {
  return _then(_ItemDetailState(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as Item,daysLeft: freezed == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ItemCopyWith<$Res> get item {
  
  return $ItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

// dart format on
