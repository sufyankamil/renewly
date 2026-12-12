// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'subscription_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubscriptionFormState {

 String get currency; DateTime get nextRenewalOn; String? get serviceKey; String get name; String get amountText; BillingCycle get billingCycle; String get cycleDaysText; SubscribedVia get subscribedVia; String get paymentLabel; bool get isTrial; DateTime? get trialEndsOn; int get reminderOffsetDays; String? get cancelUrl;/// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
 bool get sharedWithFamily;/// Whether the user is in a family, so the share switch is shown.
 bool get inFamily;/// The saved subscription being edited, or null for a new one. Fields the form doesn't
/// show (id, status, start date, cancel steps) are kept from it on save.
 Subscription? get original;/// True once the user picked a renewal date; until then it follows the billing cycle.
 bool get renewalDateEdited;/// Errors stay hidden until the first save attempt.
 bool get showErrors;/// The last save: loading while writing, an error if it failed.
 AsyncValue<void> get submission;
/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionFormStateCopyWith<SubscriptionFormState> get copyWith => _$SubscriptionFormStateCopyWithImpl<SubscriptionFormState>(this as SubscriptionFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubscriptionFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionFormState&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.nextRenewalOn, _this.nextRenewalOn) || other.nextRenewalOn == _this.nextRenewalOn)&&(identical(other.serviceKey, _this.serviceKey) || other.serviceKey == _this.serviceKey)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amountText, _this.amountText) || other.amountText == _this.amountText)&&(identical(other.billingCycle, _this.billingCycle) || other.billingCycle == _this.billingCycle)&&(identical(other.cycleDaysText, _this.cycleDaysText) || other.cycleDaysText == _this.cycleDaysText)&&(identical(other.subscribedVia, _this.subscribedVia) || other.subscribedVia == _this.subscribedVia)&&(identical(other.paymentLabel, _this.paymentLabel) || other.paymentLabel == _this.paymentLabel)&&(identical(other.isTrial, _this.isTrial) || other.isTrial == _this.isTrial)&&(identical(other.trialEndsOn, _this.trialEndsOn) || other.trialEndsOn == _this.trialEndsOn)&&(identical(other.reminderOffsetDays, _this.reminderOffsetDays) || other.reminderOffsetDays == _this.reminderOffsetDays)&&(identical(other.cancelUrl, _this.cancelUrl) || other.cancelUrl == _this.cancelUrl)&&(identical(other.sharedWithFamily, _this.sharedWithFamily) || other.sharedWithFamily == _this.sharedWithFamily)&&(identical(other.inFamily, _this.inFamily) || other.inFamily == _this.inFamily)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.renewalDateEdited, _this.renewalDateEdited) || other.renewalDateEdited == _this.renewalDateEdited)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors)&&(identical(other.submission, _this.submission) || other.submission == _this.submission));
}


@override
int get hashCode {
  final _this = this as SubscriptionFormState;
  return Object.hashAll([runtimeType,_this.currency,_this.nextRenewalOn,_this.serviceKey,_this.name,_this.amountText,_this.billingCycle,_this.cycleDaysText,_this.subscribedVia,_this.paymentLabel,_this.isTrial,_this.trialEndsOn,_this.reminderOffsetDays,_this.cancelUrl,_this.sharedWithFamily,_this.inFamily,_this.original,_this.renewalDateEdited,_this.showErrors,_this.submission]);
}

@override
String toString() {
  final _this = this as SubscriptionFormState;
  return 'SubscriptionFormState(currency: ${_this.currency}, nextRenewalOn: ${_this.nextRenewalOn}, serviceKey: ${_this.serviceKey}, name: ${_this.name}, amountText: ${_this.amountText}, billingCycle: ${_this.billingCycle}, cycleDaysText: ${_this.cycleDaysText}, subscribedVia: ${_this.subscribedVia}, paymentLabel: ${_this.paymentLabel}, isTrial: ${_this.isTrial}, trialEndsOn: ${_this.trialEndsOn}, reminderOffsetDays: ${_this.reminderOffsetDays}, cancelUrl: ${_this.cancelUrl}, sharedWithFamily: ${_this.sharedWithFamily}, inFamily: ${_this.inFamily}, original: ${_this.original}, renewalDateEdited: ${_this.renewalDateEdited}, showErrors: ${_this.showErrors}, submission: ${_this.submission})';
}


}

/// @nodoc
abstract mixin class $SubscriptionFormStateCopyWith<$Res>  {
  factory $SubscriptionFormStateCopyWith(SubscriptionFormState value, $Res Function(SubscriptionFormState) _then) = _$SubscriptionFormStateCopyWithImpl;
@useResult
$Res call({
 String currency, DateTime nextRenewalOn, String? serviceKey, String name, String amountText, BillingCycle billingCycle, String cycleDaysText, SubscribedVia subscribedVia, String paymentLabel, bool isTrial, DateTime? trialEndsOn, int reminderOffsetDays, String? cancelUrl, bool sharedWithFamily, bool inFamily, Subscription? original, bool renewalDateEdited, bool showErrors, AsyncValue<void> submission
});


$SubscriptionCopyWith<$Res>? get original;

}
/// @nodoc
class _$SubscriptionFormStateCopyWithImpl<$Res>
    implements $SubscriptionFormStateCopyWith<$Res> {
  _$SubscriptionFormStateCopyWithImpl(this._self, this._then);

  final SubscriptionFormState _self;
  final $Res Function(SubscriptionFormState) _then;

/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? nextRenewalOn = null,Object? serviceKey = freezed,Object? name = null,Object? amountText = null,Object? billingCycle = null,Object? cycleDaysText = null,Object? subscribedVia = null,Object? paymentLabel = null,Object? isTrial = null,Object? trialEndsOn = freezed,Object? reminderOffsetDays = null,Object? cancelUrl = freezed,Object? sharedWithFamily = null,Object? inFamily = null,Object? original = freezed,Object? renewalDateEdited = null,Object? showErrors = null,Object? submission = null,}) {
  return _then(SubscriptionFormState(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,nextRenewalOn: null == nextRenewalOn ? _self.nextRenewalOn : nextRenewalOn // ignore: cast_nullable_to_non_nullable
as DateTime,serviceKey: freezed == serviceKey ? _self.serviceKey : serviceKey // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amountText: null == amountText ? _self.amountText : amountText // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,cycleDaysText: null == cycleDaysText ? _self.cycleDaysText : cycleDaysText // ignore: cast_nullable_to_non_nullable
as String,subscribedVia: null == subscribedVia ? _self.subscribedVia : subscribedVia // ignore: cast_nullable_to_non_nullable
as SubscribedVia,paymentLabel: null == paymentLabel ? _self.paymentLabel : paymentLabel // ignore: cast_nullable_to_non_nullable
as String,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,trialEndsOn: freezed == trialEndsOn ? _self.trialEndsOn : trialEndsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderOffsetDays: null == reminderOffsetDays ? _self.reminderOffsetDays : reminderOffsetDays // ignore: cast_nullable_to_non_nullable
as int,cancelUrl: freezed == cancelUrl ? _self.cancelUrl : cancelUrl // ignore: cast_nullable_to_non_nullable
as String?,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Subscription?,renewalDateEdited: null == renewalDateEdited ? _self.renewalDateEdited : renewalDateEdited // ignore: cast_nullable_to_non_nullable
as bool,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,submission: null == submission ? _self.submission : submission // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,
  ));
}
/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [SubscriptionFormState].
extension SubscriptionFormStatePatterns on SubscriptionFormState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionFormState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionFormState value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionFormState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionFormState value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionFormState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency,  DateTime nextRenewalOn,  String? serviceKey,  String name,  String amountText,  BillingCycle billingCycle,  String cycleDaysText,  SubscribedVia subscribedVia,  String paymentLabel,  bool isTrial,  DateTime? trialEndsOn,  int reminderOffsetDays,  String? cancelUrl,  bool sharedWithFamily,  bool inFamily,  Subscription? original,  bool renewalDateEdited,  bool showErrors,  AsyncValue<void> submission)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionFormState() when $default != null:
return $default(_that.currency,_that.nextRenewalOn,_that.serviceKey,_that.name,_that.amountText,_that.billingCycle,_that.cycleDaysText,_that.subscribedVia,_that.paymentLabel,_that.isTrial,_that.trialEndsOn,_that.reminderOffsetDays,_that.cancelUrl,_that.sharedWithFamily,_that.inFamily,_that.original,_that.renewalDateEdited,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency,  DateTime nextRenewalOn,  String? serviceKey,  String name,  String amountText,  BillingCycle billingCycle,  String cycleDaysText,  SubscribedVia subscribedVia,  String paymentLabel,  bool isTrial,  DateTime? trialEndsOn,  int reminderOffsetDays,  String? cancelUrl,  bool sharedWithFamily,  bool inFamily,  Subscription? original,  bool renewalDateEdited,  bool showErrors,  AsyncValue<void> submission)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionFormState():
return $default(_that.currency,_that.nextRenewalOn,_that.serviceKey,_that.name,_that.amountText,_that.billingCycle,_that.cycleDaysText,_that.subscribedVia,_that.paymentLabel,_that.isTrial,_that.trialEndsOn,_that.reminderOffsetDays,_that.cancelUrl,_that.sharedWithFamily,_that.inFamily,_that.original,_that.renewalDateEdited,_that.showErrors,_that.submission);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency,  DateTime nextRenewalOn,  String? serviceKey,  String name,  String amountText,  BillingCycle billingCycle,  String cycleDaysText,  SubscribedVia subscribedVia,  String paymentLabel,  bool isTrial,  DateTime? trialEndsOn,  int reminderOffsetDays,  String? cancelUrl,  bool sharedWithFamily,  bool inFamily,  Subscription? original,  bool renewalDateEdited,  bool showErrors,  AsyncValue<void> submission)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionFormState() when $default != null:
return $default(_that.currency,_that.nextRenewalOn,_that.serviceKey,_that.name,_that.amountText,_that.billingCycle,_that.cycleDaysText,_that.subscribedVia,_that.paymentLabel,_that.isTrial,_that.trialEndsOn,_that.reminderOffsetDays,_that.cancelUrl,_that.sharedWithFamily,_that.inFamily,_that.original,_that.renewalDateEdited,_that.showErrors,_that.submission);case _:
  return null;

}
}

}

/// @nodoc


class _SubscriptionFormState extends SubscriptionFormState {
  const _SubscriptionFormState({required this.currency, required this.nextRenewalOn, this.serviceKey, this.name = '', this.amountText = '', this.billingCycle = BillingCycle.monthly, this.cycleDaysText = '', this.subscribedVia = SubscribedVia.other, this.paymentLabel = '', this.isTrial = false, this.trialEndsOn, this.reminderOffsetDays = 3, this.cancelUrl, this.sharedWithFamily = false, this.inFamily = false, this.original, this.renewalDateEdited = false, this.showErrors = false, this.submission = const AsyncData<void>(null)}): super._();
  

@override final  String currency;
@override final  DateTime nextRenewalOn;
@override final  String? serviceKey;
@override@JsonKey() final  String name;
@override@JsonKey() final  String amountText;
@override@JsonKey() final  BillingCycle billingCycle;
@override@JsonKey() final  String cycleDaysText;
@override@JsonKey() final  SubscribedVia subscribedVia;
@override@JsonKey() final  String paymentLabel;
@override@JsonKey() final  bool isTrial;
@override final  DateTime? trialEndsOn;
@override@JsonKey() final  int reminderOffsetDays;
@override final  String? cancelUrl;
/// Share with family (ADR 0004): the family sees it, read-only, and gets its reminders.
@override@JsonKey() final  bool sharedWithFamily;
/// Whether the user is in a family, so the share switch is shown.
@override@JsonKey() final  bool inFamily;
/// The saved subscription being edited, or null for a new one. Fields the form doesn't
/// show (id, status, start date, cancel steps) are kept from it on save.
@override final  Subscription? original;
/// True once the user picked a renewal date; until then it follows the billing cycle.
@override@JsonKey() final  bool renewalDateEdited;
/// Errors stay hidden until the first save attempt.
@override@JsonKey() final  bool showErrors;
/// The last save: loading while writing, an error if it failed.
@override@JsonKey() final  AsyncValue<void> submission;

/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionFormStateCopyWith<_SubscriptionFormState> get copyWith => __$SubscriptionFormStateCopyWithImpl<_SubscriptionFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionFormState&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.nextRenewalOn, nextRenewalOn) || other.nextRenewalOn == nextRenewalOn)&&(identical(other.serviceKey, serviceKey) || other.serviceKey == serviceKey)&&(identical(other.name, name) || other.name == name)&&(identical(other.amountText, amountText) || other.amountText == amountText)&&(identical(other.billingCycle, billingCycle) || other.billingCycle == billingCycle)&&(identical(other.cycleDaysText, cycleDaysText) || other.cycleDaysText == cycleDaysText)&&(identical(other.subscribedVia, subscribedVia) || other.subscribedVia == subscribedVia)&&(identical(other.paymentLabel, paymentLabel) || other.paymentLabel == paymentLabel)&&(identical(other.isTrial, isTrial) || other.isTrial == isTrial)&&(identical(other.trialEndsOn, trialEndsOn) || other.trialEndsOn == trialEndsOn)&&(identical(other.reminderOffsetDays, reminderOffsetDays) || other.reminderOffsetDays == reminderOffsetDays)&&(identical(other.cancelUrl, cancelUrl) || other.cancelUrl == cancelUrl)&&(identical(other.sharedWithFamily, sharedWithFamily) || other.sharedWithFamily == sharedWithFamily)&&(identical(other.inFamily, inFamily) || other.inFamily == inFamily)&&(identical(other.original, original) || other.original == original)&&(identical(other.renewalDateEdited, renewalDateEdited) || other.renewalDateEdited == renewalDateEdited)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&(identical(other.submission, submission) || other.submission == submission));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,currency,nextRenewalOn,serviceKey,name,amountText,billingCycle,cycleDaysText,subscribedVia,paymentLabel,isTrial,trialEndsOn,reminderOffsetDays,cancelUrl,sharedWithFamily,inFamily,original,renewalDateEdited,showErrors,submission]);
}

@override
String toString() {
    return 'SubscriptionFormState(currency: $currency, nextRenewalOn: $nextRenewalOn, serviceKey: $serviceKey, name: $name, amountText: $amountText, billingCycle: $billingCycle, cycleDaysText: $cycleDaysText, subscribedVia: $subscribedVia, paymentLabel: $paymentLabel, isTrial: $isTrial, trialEndsOn: $trialEndsOn, reminderOffsetDays: $reminderOffsetDays, cancelUrl: $cancelUrl, sharedWithFamily: $sharedWithFamily, inFamily: $inFamily, original: $original, renewalDateEdited: $renewalDateEdited, showErrors: $showErrors, submission: $submission)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionFormStateCopyWith<$Res> implements $SubscriptionFormStateCopyWith<$Res> {
  factory _$SubscriptionFormStateCopyWith(_SubscriptionFormState value, $Res Function(_SubscriptionFormState) _then) = __$SubscriptionFormStateCopyWithImpl;
@override @useResult
$Res call({
 String currency, DateTime nextRenewalOn, String? serviceKey, String name, String amountText, BillingCycle billingCycle, String cycleDaysText, SubscribedVia subscribedVia, String paymentLabel, bool isTrial, DateTime? trialEndsOn, int reminderOffsetDays, String? cancelUrl, bool sharedWithFamily, bool inFamily, Subscription? original, bool renewalDateEdited, bool showErrors, AsyncValue<void> submission
});


@override $SubscriptionCopyWith<$Res>? get original;

}
/// @nodoc
class __$SubscriptionFormStateCopyWithImpl<$Res>
    implements _$SubscriptionFormStateCopyWith<$Res> {
  __$SubscriptionFormStateCopyWithImpl(this._self, this._then);

  final _SubscriptionFormState _self;
  final $Res Function(_SubscriptionFormState) _then;

/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? nextRenewalOn = null,Object? serviceKey = freezed,Object? name = null,Object? amountText = null,Object? billingCycle = null,Object? cycleDaysText = null,Object? subscribedVia = null,Object? paymentLabel = null,Object? isTrial = null,Object? trialEndsOn = freezed,Object? reminderOffsetDays = null,Object? cancelUrl = freezed,Object? sharedWithFamily = null,Object? inFamily = null,Object? original = freezed,Object? renewalDateEdited = null,Object? showErrors = null,Object? submission = null,}) {
  return _then(_SubscriptionFormState(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,nextRenewalOn: null == nextRenewalOn ? _self.nextRenewalOn : nextRenewalOn // ignore: cast_nullable_to_non_nullable
as DateTime,serviceKey: freezed == serviceKey ? _self.serviceKey : serviceKey // ignore: cast_nullable_to_non_nullable
as String?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amountText: null == amountText ? _self.amountText : amountText // ignore: cast_nullable_to_non_nullable
as String,billingCycle: null == billingCycle ? _self.billingCycle : billingCycle // ignore: cast_nullable_to_non_nullable
as BillingCycle,cycleDaysText: null == cycleDaysText ? _self.cycleDaysText : cycleDaysText // ignore: cast_nullable_to_non_nullable
as String,subscribedVia: null == subscribedVia ? _self.subscribedVia : subscribedVia // ignore: cast_nullable_to_non_nullable
as SubscribedVia,paymentLabel: null == paymentLabel ? _self.paymentLabel : paymentLabel // ignore: cast_nullable_to_non_nullable
as String,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,trialEndsOn: freezed == trialEndsOn ? _self.trialEndsOn : trialEndsOn // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderOffsetDays: null == reminderOffsetDays ? _self.reminderOffsetDays : reminderOffsetDays // ignore: cast_nullable_to_non_nullable
as int,cancelUrl: freezed == cancelUrl ? _self.cancelUrl : cancelUrl // ignore: cast_nullable_to_non_nullable
as String?,sharedWithFamily: null == sharedWithFamily ? _self.sharedWithFamily : sharedWithFamily // ignore: cast_nullable_to_non_nullable
as bool,inFamily: null == inFamily ? _self.inFamily : inFamily // ignore: cast_nullable_to_non_nullable
as bool,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Subscription?,renewalDateEdited: null == renewalDateEdited ? _self.renewalDateEdited : renewalDateEdited // ignore: cast_nullable_to_non_nullable
as bool,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,submission: null == submission ? _self.submission : submission // ignore: cast_nullable_to_non_nullable
as AsyncValue<void>,
  ));
}

/// Create a copy of SubscriptionFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $SubscriptionCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
