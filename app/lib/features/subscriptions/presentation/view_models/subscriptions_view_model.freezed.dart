// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscriptions_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionsState {

/// Active subscriptions, in [sort] order.
 List<SubscriptionListItem> get active;/// Cancelled subscriptions, A to Z.
 List<SubscriptionListItem> get archived;/// What the user's own active, paid subscriptions cost, one entry per currency, the main
/// one first (the default currency, else the one with the most subscriptions). What the
/// family shares is listed but not counted: someone else pays for it.
 List<CurrencyTotal> get totals;/// True when an active subscription is in a free trial, which [totals] leave out.
 bool get hasTrials; SubscriptionSort get sort;
/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionsStateCopyWith<SubscriptionsState> get copyWith => _$SubscriptionsStateCopyWithImpl<SubscriptionsState>(this as SubscriptionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionsState&&const DeepCollectionEquality().equals(other.active, _this.active)&&const DeepCollectionEquality().equals(other.archived, _this.archived)&&const DeepCollectionEquality().equals(other.totals, _this.totals)&&(identical(other.hasTrials, _this.hasTrials) || other.hasTrials == _this.hasTrials)&&(identical(other.sort, _this.sort) || other.sort == _this.sort));
}


@override
int get hashCode {
  final _this = this as SubscriptionsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.active),const DeepCollectionEquality().hash(_this.archived),const DeepCollectionEquality().hash(_this.totals),_this.hasTrials,_this.sort);
}

@override
String toString() {
  final _this = this as SubscriptionsState;
  return 'SubscriptionsState(active: ${_this.active}, archived: ${_this.archived}, totals: ${_this.totals}, hasTrials: ${_this.hasTrials}, sort: ${_this.sort})';
}


}

/// @nodoc
abstract mixin class $SubscriptionsStateCopyWith<$Res>  {
  factory $SubscriptionsStateCopyWith(SubscriptionsState value, $Res Function(SubscriptionsState) _then) = _$SubscriptionsStateCopyWithImpl;
@useResult
$Res call({
 List<SubscriptionListItem> active, List<SubscriptionListItem> archived, List<CurrencyTotal> totals, bool hasTrials, SubscriptionSort sort
});




}
/// @nodoc
class _$SubscriptionsStateCopyWithImpl<$Res>
    implements $SubscriptionsStateCopyWith<$Res> {
  _$SubscriptionsStateCopyWithImpl(this._self, this._then);

  final SubscriptionsState _self;
  final $Res Function(SubscriptionsState) _then;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = null,Object? archived = null,Object? totals = null,Object? hasTrials = null,Object? sort = null,}) {
  return _then(SubscriptionsState(
active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as List<SubscriptionListItem>,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as List<SubscriptionListItem>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as List<CurrencyTotal>,hasTrials: null == hasTrials ? _self.hasTrials : hasTrials // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SubscriptionSort,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionsState].
extension SubscriptionsStatePatterns on SubscriptionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionsState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionsState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SubscriptionListItem> active,  List<SubscriptionListItem> archived,  List<CurrencyTotal> totals,  bool hasTrials,  SubscriptionSort sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
return $default(_that.active,_that.archived,_that.totals,_that.hasTrials,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SubscriptionListItem> active,  List<SubscriptionListItem> archived,  List<CurrencyTotal> totals,  bool hasTrials,  SubscriptionSort sort)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionsState():
return $default(_that.active,_that.archived,_that.totals,_that.hasTrials,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SubscriptionListItem> active,  List<SubscriptionListItem> archived,  List<CurrencyTotal> totals,  bool hasTrials,  SubscriptionSort sort)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionsState() when $default != null:
return $default(_that.active,_that.archived,_that.totals,_that.hasTrials,_that.sort);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionsState extends SubscriptionsState {
  const _SubscriptionsState({required  List<SubscriptionListItem> active, required  List<SubscriptionListItem> archived, required  List<CurrencyTotal> totals, required this.hasTrials, this.sort = SubscriptionSort.nextRenewal}): _active = active,_archived = archived,_totals = totals,super._();
  

/// Active subscriptions, in [sort] order.
 final  List<SubscriptionListItem> _active;
/// Active subscriptions, in [sort] order.
@override List<SubscriptionListItem> get active {
  if (_active is EqualUnmodifiableListView) return _active;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_active);
}

/// Cancelled subscriptions, A to Z.
 final  List<SubscriptionListItem> _archived;
/// Cancelled subscriptions, A to Z.
@override List<SubscriptionListItem> get archived {
  if (_archived is EqualUnmodifiableListView) return _archived;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_archived);
}

/// What the user's own active, paid subscriptions cost, one entry per currency, the main
/// one first (the default currency, else the one with the most subscriptions). What the
/// family shares is listed but not counted: someone else pays for it.
 final  List<CurrencyTotal> _totals;
/// What the user's own active, paid subscriptions cost, one entry per currency, the main
/// one first (the default currency, else the one with the most subscriptions). What the
/// family shares is listed but not counted: someone else pays for it.
@override List<CurrencyTotal> get totals {
  if (_totals is EqualUnmodifiableListView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totals);
}

/// True when an active subscription is in a free trial, which [totals] leave out.
@override final  bool hasTrials;
@override@JsonKey() final  SubscriptionSort sort;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionsStateCopyWith<_SubscriptionsState> get copyWith => __$SubscriptionsStateCopyWithImpl<_SubscriptionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionsState&&const DeepCollectionEquality().equals(other.active, _active)&&const DeepCollectionEquality().equals(other.archived, _archived)&&const DeepCollectionEquality().equals(other.totals, _totals)&&(identical(other.hasTrials, hasTrials) || other.hasTrials == hasTrials)&&(identical(other.sort, sort) || other.sort == sort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_active),const DeepCollectionEquality().hash(_archived),const DeepCollectionEquality().hash(_totals),hasTrials,sort);
}

@override
String toString() {
    return 'SubscriptionsState(active: $active, archived: $archived, totals: $totals, hasTrials: $hasTrials, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionsStateCopyWith<$Res> implements $SubscriptionsStateCopyWith<$Res> {
  factory _$SubscriptionsStateCopyWith(_SubscriptionsState value, $Res Function(_SubscriptionsState) _then) = __$SubscriptionsStateCopyWithImpl;
@override @useResult
$Res call({
 List<SubscriptionListItem> active, List<SubscriptionListItem> archived, List<CurrencyTotal> totals, bool hasTrials, SubscriptionSort sort
});




}
/// @nodoc
class __$SubscriptionsStateCopyWithImpl<$Res>
    implements _$SubscriptionsStateCopyWith<$Res> {
  __$SubscriptionsStateCopyWithImpl(this._self, this._then);

  final _SubscriptionsState _self;
  final $Res Function(_SubscriptionsState) _then;

/// Create a copy of SubscriptionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = null,Object? archived = null,Object? totals = null,Object? hasTrials = null,Object? sort = null,}) {
  return _then(_SubscriptionsState(
active: null == active ? _self._active : active // ignore: cast_nullable_to_non_nullable
as List<SubscriptionListItem>,archived: null == archived ? _self._archived : archived // ignore: cast_nullable_to_non_nullable
as List<SubscriptionListItem>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as List<CurrencyTotal>,hasTrials: null == hasTrials ? _self.hasTrials : hasTrials // ignore: cast_nullable_to_non_nullable
as bool,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as SubscriptionSort,
  ));
}


}

// dart format on
