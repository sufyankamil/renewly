// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_detail_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionDetailState {

 Subscription get subscription;/// The next date that matters: the trial end for a free trial, otherwise the renewal.
 DateTime get dueOn;/// Whole days from today to [dueOn]. Negative once it has passed.
 int get daysLeft;/// Share of the current cycle still to go, from 0 to 1, for the ring.
 double get cycleLeft;/// The price over a year, in minor units of the subscription's currency.
 int get yearlyMinor; CancelGuide get cancel;
/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionDetailStateCopyWith<SubscriptionDetailState> get copyWith => _$SubscriptionDetailStateCopyWithImpl<SubscriptionDetailState>(this as SubscriptionDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionDetailState&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.dueOn, _this.dueOn) || other.dueOn == _this.dueOn)&&(identical(other.daysLeft, _this.daysLeft) || other.daysLeft == _this.daysLeft)&&(identical(other.cycleLeft, _this.cycleLeft) || other.cycleLeft == _this.cycleLeft)&&(identical(other.yearlyMinor, _this.yearlyMinor) || other.yearlyMinor == _this.yearlyMinor)&&(identical(other.cancel, _this.cancel) || other.cancel == _this.cancel));
}


@override
int get hashCode {
  final _this = this as SubscriptionDetailState;
  return Object.hash(runtimeType,_this.subscription,_this.dueOn,_this.daysLeft,_this.cycleLeft,_this.yearlyMinor,_this.cancel);
}

@override
String toString() {
  final _this = this as SubscriptionDetailState;
  return 'SubscriptionDetailState(subscription: ${_this.subscription}, dueOn: ${_this.dueOn}, daysLeft: ${_this.daysLeft}, cycleLeft: ${_this.cycleLeft}, yearlyMinor: ${_this.yearlyMinor}, cancel: ${_this.cancel})';
}


}

/// @nodoc
abstract mixin class $SubscriptionDetailStateCopyWith<$Res>  {
  factory $SubscriptionDetailStateCopyWith(SubscriptionDetailState value, $Res Function(SubscriptionDetailState) _then) = _$SubscriptionDetailStateCopyWithImpl;
@useResult
$Res call({
 Subscription subscription, DateTime dueOn, int daysLeft, double cycleLeft, int yearlyMinor, CancelGuide cancel
});


$SubscriptionCopyWith<$Res> get subscription;

}
/// @nodoc
class _$SubscriptionDetailStateCopyWithImpl<$Res>
    implements $SubscriptionDetailStateCopyWith<$Res> {
  _$SubscriptionDetailStateCopyWithImpl(this._self, this._then);

  final SubscriptionDetailState _self;
  final $Res Function(SubscriptionDetailState) _then;

/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? subscription = null,Object? dueOn = null,Object? daysLeft = null,Object? cycleLeft = null,Object? yearlyMinor = null,Object? cancel = null,}) {
  return _then(SubscriptionDetailState(
subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as Subscription,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,daysLeft: null == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int,cycleLeft: null == cycleLeft ? _self.cycleLeft : cycleLeft // ignore: cast_nullable_to_non_nullable
as double,yearlyMinor: null == yearlyMinor ? _self.yearlyMinor : yearlyMinor // ignore: cast_nullable_to_non_nullable
as int,cancel: null == cancel ? _self.cancel : cancel // ignore: cast_nullable_to_non_nullable
as CancelGuide,
  ));
}
/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res> get subscription {
  
  return $SubscriptionCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}
}


/// Adds pattern-matching-related methods to [SubscriptionDetailState].
extension SubscriptionDetailStatePatterns on SubscriptionDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionDetailState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Subscription subscription,  DateTime dueOn,  int daysLeft,  double cycleLeft,  int yearlyMinor,  CancelGuide cancel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionDetailState() when $default != null:
return $default(_that.subscription,_that.dueOn,_that.daysLeft,_that.cycleLeft,_that.yearlyMinor,_that.cancel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Subscription subscription,  DateTime dueOn,  int daysLeft,  double cycleLeft,  int yearlyMinor,  CancelGuide cancel)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionDetailState():
return $default(_that.subscription,_that.dueOn,_that.daysLeft,_that.cycleLeft,_that.yearlyMinor,_that.cancel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Subscription subscription,  DateTime dueOn,  int daysLeft,  double cycleLeft,  int yearlyMinor,  CancelGuide cancel)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionDetailState() when $default != null:
return $default(_that.subscription,_that.dueOn,_that.daysLeft,_that.cycleLeft,_that.yearlyMinor,_that.cancel);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionDetailState extends SubscriptionDetailState {
  const _SubscriptionDetailState({required this.subscription, required this.dueOn, required this.daysLeft, required this.cycleLeft, required this.yearlyMinor, required this.cancel}): super._();
  

@override final  Subscription subscription;
/// The next date that matters: the trial end for a free trial, otherwise the renewal.
@override final  DateTime dueOn;
/// Whole days from today to [dueOn]. Negative once it has passed.
@override final  int daysLeft;
/// Share of the current cycle still to go, from 0 to 1, for the ring.
@override final  double cycleLeft;
/// The price over a year, in minor units of the subscription's currency.
@override final  int yearlyMinor;
@override final  CancelGuide cancel;

/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionDetailStateCopyWith<_SubscriptionDetailState> get copyWith => __$SubscriptionDetailStateCopyWithImpl<_SubscriptionDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionDetailState&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.daysLeft, daysLeft) || other.daysLeft == daysLeft)&&(identical(other.cycleLeft, cycleLeft) || other.cycleLeft == cycleLeft)&&(identical(other.yearlyMinor, yearlyMinor) || other.yearlyMinor == yearlyMinor)&&(identical(other.cancel, cancel) || other.cancel == cancel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,subscription,dueOn,daysLeft,cycleLeft,yearlyMinor,cancel);
}

@override
String toString() {
    return 'SubscriptionDetailState(subscription: $subscription, dueOn: $dueOn, daysLeft: $daysLeft, cycleLeft: $cycleLeft, yearlyMinor: $yearlyMinor, cancel: $cancel)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionDetailStateCopyWith<$Res> implements $SubscriptionDetailStateCopyWith<$Res> {
  factory _$SubscriptionDetailStateCopyWith(_SubscriptionDetailState value, $Res Function(_SubscriptionDetailState) _then) = __$SubscriptionDetailStateCopyWithImpl;
@override @useResult
$Res call({
 Subscription subscription, DateTime dueOn, int daysLeft, double cycleLeft, int yearlyMinor, CancelGuide cancel
});


@override $SubscriptionCopyWith<$Res> get subscription;

}
/// @nodoc
class __$SubscriptionDetailStateCopyWithImpl<$Res>
    implements _$SubscriptionDetailStateCopyWith<$Res> {
  __$SubscriptionDetailStateCopyWithImpl(this._self, this._then);

  final _SubscriptionDetailState _self;
  final $Res Function(_SubscriptionDetailState) _then;

/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? subscription = null,Object? dueOn = null,Object? daysLeft = null,Object? cycleLeft = null,Object? yearlyMinor = null,Object? cancel = null,}) {
  return _then(_SubscriptionDetailState(
subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as Subscription,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as DateTime,daysLeft: null == daysLeft ? _self.daysLeft : daysLeft // ignore: cast_nullable_to_non_nullable
as int,cycleLeft: null == cycleLeft ? _self.cycleLeft : cycleLeft // ignore: cast_nullable_to_non_nullable
as double,yearlyMinor: null == yearlyMinor ? _self.yearlyMinor : yearlyMinor // ignore: cast_nullable_to_non_nullable
as int,cancel: null == cancel ? _self.cancel : cancel // ignore: cast_nullable_to_non_nullable
as CancelGuide,
  ));
}

/// Create a copy of SubscriptionDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res> get subscription {
  
  return $SubscriptionCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}
}

// dart format on
