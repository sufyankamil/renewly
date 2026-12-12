// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Subscription {

 String get id; String get name; int get amountMinor; String get currency; DateTime get nextRenewalOn; BillingCycle get billingCycle; int? get cycleDays;/// Day of the month (1 to 31) a monthly or yearly subscription renews on, kept when a
/// shorter month clamps [nextRenewalOn] (issue #30). Null for weekly and custom cycles,
/// and for rows saved before it existed (the day of [nextRenewalOn] is used then).
 int? get billingDay; SubscribedVia get subscribedVia;/// A label such as "Visa ending 4821". Never a card number (see [SubscriptionRules]).
 String? get paymentLabel; String? get serviceKey; bool get isTrial; DateTime? get trialEndsOn; String? get cancelUrl; String? get cancelSteps; int get reminderOffsetDays; SubscriptionStatus get status; DateTime? get startedOn;/// The family can see it, read-only (ADR 0004). Set by the owner.
 bool get sharedWithFamily;/// Null when it's the user's own. Otherwise the family member who shared it: a read-only
/// copy that can't be saved or deleted here.
 String? get ownerId;
/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<Subscription> get copyWith => _$SubscriptionCopyWithImpl<Subscription>(this as Subscription, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Subscription;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Subscription&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.nextRenewalOn, _this.nextRenewalOn) || other.nextRenewalOn == _this.nextRenewalOn)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.cycleDays, _this.cycleDays) || other.cycleDays == _this.cycleDays)&&(identical(other.billingDay, _this.billingDay) || other.billingDay == _this.billingDay)&&(identical(other.subscribedVia, _this.subscribedVia) || other.subscribedVia == _this.subscribedVia)&&(identical(other.paymentLabel, _this.paymentLabel) || other.paymentLabel == _this.paymentLabel)&&(identical(other.serviceKey, _this.serviceKey) || other.serviceKey == _this.serviceKey)&&(identical(other.isTrial, _this.isTrial) || other.isTrial == _this.isTrial)&&(identical(other.trialEndsOn, _this.trialEndsOn) || other.trialEndsOn == _this.trialEndsOn)&&(identical(other.cancelUrl, _this.cancelUrl) || other.cancelUrl == _this.cancelUrl)&&(identical(other.cancelSteps, _this.cancelSteps) || other.cancelSteps == _this.cancelSteps)&&(identical(other.reminderOffsetDays, _this.reminderOffsetDays) || other.reminderOffsetDays == _this.reminderOffsetDays)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startedOn, _this.startedOn) || other.startedOn == _this.startedOn)&&(identical(other.sharedWithFamily, _this.sharedWithFamily) || other.sharedWithFamily == _this.sharedWithFamily)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId));
}


@override
int get hashCode {
  final _this = this as Subscription;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.amountMinor,_this.currency,_this.nextRenewalOn,_this.billingCycle,_this.cycleDays,_this.billingDay,_this.subscribedVia,_this.paymentLabel,_this.serviceKey,_this.isTrial,_this.trialEndsOn,_this.cancelUrl,_this.cancelSteps,_this.reminderOffsetDays,_this.status,_this.startedOn,_this.sharedWithFamily,_this.ownerId]);
}

@override
String toString() {
  final _this = this as Subscription;
  return 'Subscription(id: ${_this.id}, name: ${_this.name}, amountMinor: ${_this.amountMinor}, currency: ${_this.currency}, nextRenewalOn: ${_this.nextRenewalOn}, billingCycle: ${_this.billingCycle}, cycleDays: ${_this.cycleDays}, billingDay: ${_this.billingDay}, subscribedVia: ${_this.subscribedVia}, paymentLabel: ${_this.paymentLabel}, serviceKey: ${_this.serviceKey}, isTrial: ${_this.isTrial}, trialEndsOn: ${_this.trialEndsOn}, cancelUrl: ${_this.cancelUrl}, cancelSteps: ${_this.cancelSteps}, reminderOffsetDays: ${_this.reminderOffsetDays}, status: ${_this.status}, startedOn: ${_this.startedOn}, sharedWithFamily: ${_this.sharedWithFamily}, ownerId: ${_this.ownerId})';
}


}

/// @nodoc
abstract mixin class $SubscriptionCopyWith<$Res>  {
  factory $SubscriptionCopyWith(Subscription value, $Res Function(Subscription) _then) = _$SubscriptionCopyWithImpl;
@useResult
$Res call({
 String id, String name, int amountMinor, String currency, DateTime nextRenewalOn, BillingCycle billingCycle, int? cycleDays, int? billingDay, SubscribedVia subscribedVia, String? paymentLabel, String? serviceKey, bool isTrial, DateTime? trialEndsOn, String? cancelUrl, String? cancelSteps, int reminderOffsetDays, SubscriptionStatus status, DateTime? startedOn, bool sharedWithFamily, String? ownerId
});




}
/// @nodoc
class _$SubscriptionCopyWithImpl<$Res>
    implements $SubscriptionCopyWith<$Res> {
  _$SubscriptionCopyWithImpl(this._self, this._then);

  final Subscription _self;
  final $Res Function(Subscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? amountMinor = null,Object? currency = null,Object? nextRenewalOn = null,Object? billingCycle = null,Object? cycleDays = freezed,Object? billingDay = freezed,Object? subscribedVia = null,Object? paymentLabel = freezed,Object? serviceKey = freezed,Object? isTrial = null,Object? trialEndsOn = freezed,Object? cancelUrl = freezed,Object? cancelSteps = freezed,Object? reminderOffsetDays = null,Object? status = null,Object? startedOn = freezed,Object? sharedWithFamily = null,Object? ownerId = freezed,}) {
  return _then(Subscription(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,nextRenewalOn: null == nextRenewalOn ? _self.nextRenewalOn : nextRenewalOn // ignore: cast_nullable_to_non_nullable
as DateTime,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,cycleDays: freezed == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int?,billingDay: freezed == billingDay ? _self.billingDay : billingDay // ignore: cast_nullable_to_non_nullable
as int?,subscribedVia: null == subscribedVia ? _self.subscribedVia : subscribedVia // ignore: cast_nullable_to_non_nullable
as SubscribedVia,paymentLabel: freezed == paymentLabel ? _self.paymentLabel : paymentLabel // ignore: cast_nullable_to_non_nullable
as String?,serviceKey: freezed == serviceKey ? _self.serviceKey : serviceKey // ignore: cast_nullable_to_non_nullable
as String?,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,trialEndsOn: freezed == trialEndsOn ? _self.trialEndsOn : trialEndsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelUrl: freezed == cancelUrl ? _self.cancelUrl : cancelUrl // ignore: cast_nullable_to_non_nullable
as String?,cancelSteps: freezed == cancelSteps ? _self.cancelSteps : cancelSteps // ignore: cast_nullable_to_non_nullable
as String?,reminderOffsetDays: null == reminderOffsetDays ? _self.reminderOffsetDays : reminderOffsetDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,startedOn: freezed == startedOn ? _self.startedOn : startedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Subscription].
extension SubscriptionPatterns on Subscription {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Subscription value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Subscription() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Subscription value)  $default,){
final _that = this;
switch (_that) {
case _Subscription():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Subscription value)?  $default,){
final _that = this;
switch (_that) {
case _Subscription() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int amountMinor,  String currency,  DateTime nextRenewalOn,  BillingCycle billingCycle,  int? cycleDays,  int? billingDay,  SubscribedVia subscribedVia,  String? paymentLabel,  String? serviceKey,  bool isTrial,  DateTime? trialEndsOn,  String? cancelUrl,  String? cancelSteps,  int reminderOffsetDays,  SubscriptionStatus status,  DateTime? startedOn,  bool sharedWithFamily,  String? ownerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Subscription() when $default != null:
return $default(_that.id,_that.name,_that.amountMinor,_that.currency,_that.nextRenewalOn,_that.billingCycle,_that.cycleDays,_that.billingDay,_that.subscribedVia,_that.paymentLabel,_that.serviceKey,_that.isTrial,_that.trialEndsOn,_that.cancelUrl,_that.cancelSteps,_that.reminderOffsetDays,_that.status,_that.startedOn,_that.sharedWithFamily,_that.ownerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int amountMinor,  String currency,  DateTime nextRenewalOn,  BillingCycle billingCycle,  int? cycleDays,  int? billingDay,  SubscribedVia subscribedVia,  String? paymentLabel,  String? serviceKey,  bool isTrial,  DateTime? trialEndsOn,  String? cancelUrl,  String? cancelSteps,  int reminderOffsetDays,  SubscriptionStatus status,  DateTime? startedOn,  bool sharedWithFamily,  String? ownerId)  $default,) {final _that = this;
switch (_that) {
case _Subscription():
return $default(_that.id,_that.name,_that.amountMinor,_that.currency,_that.nextRenewalOn,_that.billingCycle,_that.cycleDays,_that.billingDay,_that.subscribedVia,_that.paymentLabel,_that.serviceKey,_that.isTrial,_that.trialEndsOn,_that.cancelUrl,_that.cancelSteps,_that.reminderOffsetDays,_that.status,_that.startedOn,_that.sharedWithFamily,_that.ownerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int amountMinor,  String currency,  DateTime nextRenewalOn,  BillingCycle billingCycle,  int? cycleDays,  int? billingDay,  SubscribedVia subscribedVia,  String? paymentLabel,  String? serviceKey,  bool isTrial,  DateTime? trialEndsOn,  String? cancelUrl,  String? cancelSteps,  int reminderOffsetDays,  SubscriptionStatus status,  DateTime? startedOn,  bool sharedWithFamily,  String? ownerId)?  $default,) {final _that = this;
switch (_that) {
case _Subscription() when $default != null:
return $default(_that.id,_that.name,_that.amountMinor,_that.currency,_that.nextRenewalOn,_that.billingCycle,_that.cycleDays,_that.billingDay,_that.subscribedVia,_that.paymentLabel,_that.serviceKey,_that.isTrial,_that.trialEndsOn,_that.cancelUrl,_that.cancelSteps,_that.reminderOffsetDays,_that.status,_that.startedOn,_that.sharedWithFamily,_that.ownerId);case _:
  return null;

}
}

}

/// @nodoc


class _Subscription implements Subscription {
  const _Subscription({required this.id, required this.name, required this.amountMinor, required this.currency, required this.nextRenewalOn, this.billingCycle = BillingCycle.monthly, this.cycleDays, this.billingDay, this.subscribedVia = SubscribedVia.other, this.paymentLabel, this.serviceKey, this.isTrial = false, this.trialEndsOn, this.cancelUrl, this.cancelSteps, this.reminderOffsetDays = 3, this.status = SubscriptionStatus.active, this.startedOn, this.sharedWithFamily = false, this.ownerId});
  

@override final  String id;
@override final  String name;
@override final  int amountMinor;
@override final  String currency;
@override final  DateTime nextRenewalOn;
@override@JsonKey() final  BillingCycle billingCycle;
@override final  int? cycleDays;
/// Day of the month (1 to 31) a monthly or yearly subscription renews on, kept when a
/// shorter month clamps [nextRenewalOn] (issue #30). Null for weekly and custom cycles,
/// and for rows saved before it existed (the day of [nextRenewalOn] is used then).
@override final  int? billingDay;
@override@JsonKey() final  SubscribedVia subscribedVia;
/// A label such as "Visa ending 4821". Never a card number (see [SubscriptionRules]).
@override final  String? paymentLabel;
@override final  String? serviceKey;
@override@JsonKey() final  bool isTrial;
@override final  DateTime? trialEndsOn;
@override final  String? cancelUrl;
@override final  String? cancelSteps;
@override@JsonKey() final  int reminderOffsetDays;
@override@JsonKey() final  SubscriptionStatus status;
@override final  DateTime? startedOn;
/// The family can see it, read-only (ADR 0004). Set by the owner.
@override@JsonKey() final  bool sharedWithFamily;
/// Null when it's the user's own. Otherwise the family member who shared it: a read-only
/// copy that can't be saved or deleted here.
@override final  String? ownerId;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionCopyWith<_Subscription> get copyWith => __$SubscriptionCopyWithImpl<_Subscription>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Subscription&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.nextRenewalOn, nextRenewalOn) || other.nextRenewalOn == nextRenewalOn)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.cycleDays, cycleDays) || other.cycleDays == cycleDays)&&(identical(other.billingDay, billingDay) || other.billingDay == billingDay)&&(identical(other.subscribedVia, subscribedVia) || other.subscribedVia == subscribedVia)&&(identical(other.paymentLabel, paymentLabel) || other.paymentLabel == paymentLabel)&&(identical(other.serviceKey, serviceKey) || other.serviceKey == serviceKey)&&(identical(other.isTrial, isTrial) || other.isTrial == isTrial)&&(identical(other.trialEndsOn, trialEndsOn) || other.trialEndsOn == trialEndsOn)&&(identical(other.cancelUrl, cancelUrl) || other.cancelUrl == cancelUrl)&&(identical(other.cancelSteps, cancelSteps) || other.cancelSteps == cancelSteps)&&(identical(other.reminderOffsetDays, reminderOffsetDays) || other.reminderOffsetDays == reminderOffsetDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.startedOn, startedOn) || other.startedOn == startedOn)&&(identical(other.sharedWithFamily, sharedWithFamily) || other.sharedWithFamily == sharedWithFamily)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,amountMinor,currency,nextRenewalOn,billingCycle,cycleDays,billingDay,subscribedVia,paymentLabel,serviceKey,isTrial,trialEndsOn,cancelUrl,cancelSteps,reminderOffsetDays,status,startedOn,sharedWithFamily,ownerId]);
}

@override
String toString() {
    return 'Subscription(id: $id, name: $name, amountMinor: $amountMinor, currency: $currency, nextRenewalOn: $nextRenewalOn, billingCycle: $billingCycle, cycleDays: $cycleDays, billingDay: $billingDay, subscribedVia: $subscribedVia, paymentLabel: $paymentLabel, serviceKey: $serviceKey, isTrial: $isTrial, trialEndsOn: $trialEndsOn, cancelUrl: $cancelUrl, cancelSteps: $cancelSteps, reminderOffsetDays: $reminderOffsetDays, status: $status, startedOn: $startedOn, sharedWithFamily: $sharedWithFamily, ownerId: $ownerId)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionCopyWith<$Res> implements $SubscriptionCopyWith<$Res> {
  factory _$SubscriptionCopyWith(_Subscription value, $Res Function(_Subscription) _then) = __$SubscriptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int amountMinor, String currency, DateTime nextRenewalOn, BillingCycle billingCycle, int? cycleDays, int? billingDay, SubscribedVia subscribedVia, String? paymentLabel, String? serviceKey, bool isTrial, DateTime? trialEndsOn, String? cancelUrl, String? cancelSteps, int reminderOffsetDays, SubscriptionStatus status, DateTime? startedOn, bool sharedWithFamily, String? ownerId
});




}
/// @nodoc
class __$SubscriptionCopyWithImpl<$Res>
    implements _$SubscriptionCopyWith<$Res> {
  __$SubscriptionCopyWithImpl(this._self, this._then);

  final _Subscription _self;
  final $Res Function(_Subscription) _then;

/// Create a copy of Subscription
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? amountMinor = null,Object? currency = null,Object? nextRenewalOn = null,Object? billingCycle = null,Object? cycleDays = freezed,Object? billingDay = freezed,Object? subscribedVia = null,Object? paymentLabel = freezed,Object? serviceKey = freezed,Object? isTrial = null,Object? trialEndsOn = freezed,Object? cancelUrl = freezed,Object? cancelSteps = freezed,Object? reminderOffsetDays = null,Object? status = null,Object? startedOn = freezed,Object? sharedWithFamily = null,Object? ownerId = freezed,}) {
  return _then(_Subscription(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,nextRenewalOn: null == nextRenewalOn ? _self.nextRenewalOn : nextRenewalOn // ignore: cast_nullable_to_non_nullable
as DateTime,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,cycleDays: freezed == cycleDays ? _self.cycleDays : cycleDays // ignore: cast_nullable_to_non_nullable
as int?,billingDay: freezed == billingDay ? _self.billingDay : billingDay // ignore: cast_nullable_to_non_nullable
as int?,subscribedVia: null == subscribedVia ? _self.subscribedVia : subscribedVia // ignore: cast_nullable_to_non_nullable
as SubscribedVia,paymentLabel: freezed == paymentLabel ? _self.paymentLabel : paymentLabel // ignore: cast_nullable_to_non_nullable
as String?,serviceKey: freezed == serviceKey ? _self.serviceKey : serviceKey // ignore: cast_nullable_to_non_nullable
as String?,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,trialEndsOn: freezed == trialEndsOn ? _self.trialEndsOn : trialEndsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelUrl: freezed == cancelUrl ? _self.cancelUrl : cancelUrl // ignore: cast_nullable_to_non_nullable
as String?,cancelSteps: freezed == cancelSteps ? _self.cancelSteps : cancelSteps // ignore: cast_nullable_to_non_nullable
as String?,reminderOffsetDays: null == reminderOffsetDays ? _self.reminderOffsetDays : reminderOffsetDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SubscriptionStatus,startedOn: freezed == startedOn ? _self.startedOn : startedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
