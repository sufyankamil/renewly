// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'due_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DueItem {

 String get id; String get title; DueItemKind get kind; DateTime get dueOn; String? get subtitle;/// Shared by another family member (ADR 0004): read-only, marked on the row.
 bool get shared;
/// Create a copy of DueItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DueItemCopyWith<DueItem> get copyWith => _$DueItemCopyWithImpl<DueItem>(this as DueItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DueItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DueItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.dueOn, _this.dueOn) || other.dueOn == _this.dueOn)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.shared, _this.shared) || other.shared == _this.shared));
}


@override
int get hashCode {
  final _this = this as DueItem;
  return Object.hash(runtimeType,_this.id,_this.title,_this.kind,_this.dueOn,_this.subtitle,_this.shared);
}

@override
String toString() {
  final _this = this as DueItem;
  return 'DueItem(id: ${_this.id}, title: ${_this.title}, kind: ${_this.kind}, dueOn: ${_this.dueOn}, subtitle: ${_this.subtitle}, shared: ${_this.shared})';
}


}

/// @nodoc
abstract mixin class $DueItemCopyWith<$Res>  {
  factory $DueItemCopyWith(DueItem value, $Res Function(DueItem) _then) = _$DueItemCopyWithImpl;
@useResult
$Res call({
 String id, String title, DueItemKind kind, DateTime dueOn, String? subtitle, bool shared
});




}
/// @nodoc
class _$DueItemCopyWithImpl<$Res>
    implements $DueItemCopyWith<$Res> {
  _$DueItemCopyWithImpl(this._self, this._then);

  final DueItem _self;
  final $Res Function(DueItem) _then;

/// Create a copy of DueItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? dueOn = null,Object? subtitle = freezed,Object? shared = null,}) {
  return _then(DueItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DueItemKind,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DueItem].
extension DueItemPatterns on DueItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DueItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DueItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DueItem value)  $default,){
final _that = this;
switch (_that) {
case _DueItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DueItem value)?  $default,){
final _that = this;
switch (_that) {
case _DueItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  DueItemKind kind,  DateTime dueOn,  String? subtitle,  bool shared)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DueItem() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.dueOn,_that.subtitle,_that.shared);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  DueItemKind kind,  DateTime dueOn,  String? subtitle,  bool shared)  $default,) {final _that = this;
switch (_that) {
case _DueItem():
return $default(_that.id,_that.title,_that.kind,_that.dueOn,_that.subtitle,_that.shared);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  DueItemKind kind,  DateTime dueOn,  String? subtitle,  bool shared)?  $default,) {final _that = this;
switch (_that) {
case _DueItem() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.dueOn,_that.subtitle,_that.shared);case _:
  return null;

}
}

}

/// @nodoc


class _DueItem implements DueItem {
  const _DueItem({required this.id, required this.title, required this.kind, required this.dueOn, this.subtitle, this.shared = false});
  

@override final  String id;
@override final  String title;
@override final  DueItemKind kind;
@override final  DateTime dueOn;
@override final  String? subtitle;
/// Shared by another family member (ADR 0004): read-only, marked on the row.
@override@JsonKey() final  bool shared;

/// Create a copy of DueItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DueItemCopyWith<_DueItem> get copyWith => __$DueItemCopyWithImpl<_DueItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DueItem&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.shared, shared) || other.shared == shared));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,kind,dueOn,subtitle,shared);
}

@override
String toString() {
    return 'DueItem(id: $id, title: $title, kind: $kind, dueOn: $dueOn, subtitle: $subtitle, shared: $shared)';
}


}

/// @nodoc
abstract mixin class _$DueItemCopyWith<$Res> implements $DueItemCopyWith<$Res> {
  factory _$DueItemCopyWith(_DueItem value, $Res Function(_DueItem) _then) = __$DueItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, DueItemKind kind, DateTime dueOn, String? subtitle, bool shared
});




}
/// @nodoc
class __$DueItemCopyWithImpl<$Res>
    implements _$DueItemCopyWith<$Res> {
  __$DueItemCopyWithImpl(this._self, this._then);

  final _DueItem _self;
  final $Res Function(_DueItem) _then;

/// Create a copy of DueItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? dueOn = null,Object? subtitle = freezed,Object? shared = null,}) {
  return _then(_DueItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DueItemKind,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
