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
 int? get daysLeft;/// Scanned page images on this device, in order. Empty for a document added by hand, or
/// one scanned on another device.
 List<String> get pages;/// Whether the user is in a family: the owner then sees the Share with family switch.
 bool get inFamily;/// For a document another member shared: their name, or '' while it isn't known.
 String? get sharedBy;
/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemDetailStateCopyWith<ItemDetailState> get copyWith => _$ItemDetailStateCopyWithImpl<ItemDetailState>(this as ItemDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetailState&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.daysLeft, _this.daysLeft) || other.daysLeft == _this.daysLeft)&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.inFamily, _this.inFamily) || other.inFamily == _this.inFamily)&&(identical(other.sharedBy, _this.sharedBy) || other.sharedBy == _this.sharedBy));
}


@override
int get hashCode {
  final _this = this as ItemDetailState;
  return Object.hash(runtimeType,_this.item,_this.daysLeft,const DeepCollectionEquality().hash(_this.pages),_this.inFamily,_this.sharedBy);
}

@override
String toString() {
  final _this = this as ItemDetailState;
  return 'ItemDetailState(item: ${_this.item}, daysLeft: ${_this.daysLeft}, pages: ${_this.pages}, inFamily: ${_this.inFamily}, sharedBy: ${_this.sharedBy})';
}


}

/// @nodoc
abstract mixin class $ItemDetailStateCopyWith<$Res>  {
  factory $ItemDetailStateCopyWith(ItemDetailState value, $Res Function(ItemDetailState) _then) = _$ItemDetailStateCopyWithImpl;
@useResult
$Res call({
 Item item, int? daysLeft, List<String> pages, bool inFamily, String? sharedBy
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
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? daysLeft = freezed,Object? pages = null,Object? inFamily = null,Object? sharedBy = freezed,}) {
  return _then(ItemDetailState(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as Item,daysLeft: freezed == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int?,pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,sharedBy: freezed == sharedBy ? _self.sharedBy : sharedBy // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Item item,  int? daysLeft,  List<String> pages,  bool inFamily,  String? sharedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
return $default(_that.item,_that.daysLeft,_that.pages,_that.inFamily,_that.sharedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Item item,  int? daysLeft,  List<String> pages,  bool inFamily,  String? sharedBy)  $default,) {final _that = this;
switch (_that) {
case _ItemDetailState():
return $default(_that.item,_that.daysLeft,_that.pages,_that.inFamily,_that.sharedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Item item,  int? daysLeft,  List<String> pages,  bool inFamily,  String? sharedBy)?  $default,) {final _that = this;
switch (_that) {
case _ItemDetailState() when $default != null:
return $default(_that.item,_that.daysLeft,_that.pages,_that.inFamily,_that.sharedBy);case _:
  return null;

}
}

}

/// @nodoc


class _ItemDetailState extends ItemDetailState {
  const _ItemDetailState({required this.item, this.daysLeft,  List<String> pages = const [], this.inFamily = false, this.sharedBy}): _pages = pages,super._();
  

@override final  Item item;
/// Whole days from today to the expiry date: negative once it has passed, null when the
/// document doesn't expire.
@override final  int? daysLeft;
/// Scanned page images on this device, in order. Empty for a document added by hand, or
/// one scanned on another device.
 final  List<String> _pages;
/// Scanned page images on this device, in order. Empty for a document added by hand, or
/// one scanned on another device.
@override@JsonKey() List<String> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

/// Whether the user is in a family: the owner then sees the Share with family switch.
@override@JsonKey() final  bool inFamily;
/// For a document another member shared: their name, or '' while it isn't known.
@override final  String? sharedBy;

/// Create a copy of ItemDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemDetailStateCopyWith<_ItemDetailState> get copyWith => __$ItemDetailStateCopyWithImpl<_ItemDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemDetailState&&(identical(other.item, item) || other.item == item)&&(identical(other.daysLeft, daysLeft) || other.daysLeft == daysLeft)&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.inFamily, inFamily) || other.inFamily == inFamily)&&(identical(other.sharedBy, sharedBy) || other.sharedBy == sharedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item,daysLeft,const DeepCollectionEquality().hash(_pages),inFamily,sharedBy);
}

@override
String toString() {
    return 'ItemDetailState(item: $item, daysLeft: $daysLeft, pages: $pages, inFamily: $inFamily, sharedBy: $sharedBy)';
}


}

/// @nodoc
abstract mixin class _$ItemDetailStateCopyWith<$Res> implements $ItemDetailStateCopyWith<$Res> {
  factory _$ItemDetailStateCopyWith(_ItemDetailState value, $Res Function(_ItemDetailState) _then) = __$ItemDetailStateCopyWithImpl;
@override @useResult
$Res call({
 Item item, int? daysLeft, List<String> pages, bool inFamily, String? sharedBy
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
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? daysLeft = freezed,Object? pages = null,Object? inFamily = null,Object? sharedBy = freezed,}) {
  return _then(_ItemDetailState(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as Item,daysLeft: freezed == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int?,pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<String>,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,sharedBy: freezed == sharedBy ? _self.sharedBy : sharedBy // ignore: cast_nullable_to_non_nullable
as String?,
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
