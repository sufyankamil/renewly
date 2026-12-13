// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsState {

 ReminderTime get reminderTime;/// The currency picked for new subscriptions, or null to follow the device.
 String? get currency;/// The currency for the device's region, used while [currency] is null.
 String get deviceCurrency;/// Whether documents and subscriptions get reminders (#73).
 bool get documentReminders; bool get subscriptionReminders;/// The installed version, or null while it loads (or if the platform can't tell).
 String? get appVersion;/// Whether reminders can reach the user, or null while it loads (or if the platform
/// can't tell).
 NotificationAccess? get notifications;/// The signed-in account, or null when signed out.
 AuthUser? get account;/// Where sync stands for [account].
 SyncStatus get sync;/// Backup to the user's own cloud (#65).
 BackupStatus get backup;/// Whether App lock is on (#76). Kept on this device only.
 bool get appLock;/// The user's family, for the Family sharing row (#93); null when not in one.
 Family? get family;/// Reminders for what the family shares (#94). Kept on this device only.
 bool get sharedReminders;/// Where the user lives, for the document type picker (ADR 0005). Kept on this device only.
 HomeCountry get homeCountry;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&(identical(other.reminderTime, _this.reminderTime) || other.reminderTime == _this.reminderTime)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.deviceCurrency, _this.deviceCurrency) || other.deviceCurrency == _this.deviceCurrency)&&(identical(other.documentReminders, _this.documentReminders) || other.documentReminders == _this.documentReminders)&&(identical(other.subscriptionReminders, _this.subscriptionReminders) || other.subscriptionReminders == _this.subscriptionReminders)&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion)&&(identical(other.notifications, _this.notifications) || other.notifications == _this.notifications)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.sync, _this.sync) || other.sync == _this.sync)&&(identical(other.backup, _this.backup) || other.backup == _this.backup)&&(identical(other.appLock, _this.appLock) || other.appLock == _this.appLock)&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.sharedReminders, _this.sharedReminders) || other.sharedReminders == _this.sharedReminders)&&(identical(other.homeCountry, _this.homeCountry) || other.homeCountry == _this.homeCountry));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hash(runtimeType,_this.reminderTime,_this.currency,_this.deviceCurrency,_this.documentReminders,_this.subscriptionReminders,_this.appVersion,_this.notifications,_this.account,_this.sync,_this.backup,_this.appLock,_this.family,_this.sharedReminders,_this.homeCountry);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(reminderTime: ${_this.reminderTime}, currency: ${_this.currency}, deviceCurrency: ${_this.deviceCurrency}, documentReminders: ${_this.documentReminders}, subscriptionReminders: ${_this.subscriptionReminders}, appVersion: ${_this.appVersion}, notifications: ${_this.notifications}, account: ${_this.account}, sync: ${_this.sync}, backup: ${_this.backup}, appLock: ${_this.appLock}, family: ${_this.family}, sharedReminders: ${_this.sharedReminders}, homeCountry: ${_this.homeCountry})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 ReminderTime reminderTime, String? currency, String deviceCurrency, bool documentReminders, bool subscriptionReminders, String? appVersion, NotificationAccess? notifications, AuthUser? account, SyncStatus sync, BackupStatus backup, bool appLock, Family? family, bool sharedReminders, HomeCountry homeCountry
});


$ReminderTimeCopyWith<$Res> get reminderTime;$BackupStatusCopyWith<$Res> get backup;

}
/// @nodoc
class _$SettingsStateCopyWithImpl<$Res>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._self, this._then);

  final SettingsState _self;
  final $Res Function(SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reminderTime = null,Object? currency = freezed,Object? deviceCurrency = null,Object? documentReminders = null,Object? subscriptionReminders = null,Object? appVersion = freezed,Object? notifications = freezed,Object? account = freezed,Object? sync = null,Object? backup = null,Object? appLock = null,Object? family = freezed,Object? sharedReminders = null,Object? homeCountry = null,}) {
  return _then(SettingsState(
reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as ReminderTime,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,deviceCurrency: null == deviceCurrency ? _self.deviceCurrency : deviceCurrency // ignore: cast_nullable_to_non_nullable
as String,documentReminders: null == documentReminders ? _self.documentReminders : documentReminders // ignore: cast_nullable_to_non_nullable
as bool,subscriptionReminders: null == subscriptionReminders ? _self.subscriptionReminders : subscriptionReminders // ignore: cast_nullable_to_non_nullable
as bool,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,notifications: freezed == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as NotificationAccess?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthUser?,sync: null == sync ? _self.sync : sync // ignore: cast_nullable_to_non_nullable
as SyncStatus,backup: null == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as BackupStatus,appLock: null == appLock ? _self.appLock : appLock // ignore: cast_nullable_to_non_nullable
as bool,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,sharedReminders: null == sharedReminders ? _self.sharedReminders : sharedReminders // ignore: cast_nullable_to_non_nullable
as bool,homeCountry: null == homeCountry ? _self.homeCountry : homeCountry // ignore: cast_nullable_to_non_nullable
as HomeCountry,
  ));
}
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderTimeCopyWith<$Res> get reminderTime {
  
  return $ReminderTimeCopyWith<$Res>(_self.reminderTime, (value) {
    return _then(_self.copyWith(reminderTime: value));
  });
}/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupStatusCopyWith<$Res> get backup {
  
  return $BackupStatusCopyWith<$Res>(_self.backup, (value) {
    return _then(_self.copyWith(backup: value));
  });
}
}


/// Adds pattern-matching-related methods to [SettingsState].
extension SettingsStatePatterns on SettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettingsState value)  $default,){
final _that = this;
switch (_that) {
case _SettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReminderTime reminderTime,  String? currency,  String deviceCurrency,  bool documentReminders,  bool subscriptionReminders,  String? appVersion,  NotificationAccess? notifications,  AuthUser? account,  SyncStatus sync,  BackupStatus backup,  bool appLock,  Family? family,  bool sharedReminders,  HomeCountry homeCountry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that.reminderTime,_that.currency,_that.deviceCurrency,_that.documentReminders,_that.subscriptionReminders,_that.appVersion,_that.notifications,_that.account,_that.sync,_that.backup,_that.appLock,_that.family,_that.sharedReminders,_that.homeCountry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReminderTime reminderTime,  String? currency,  String deviceCurrency,  bool documentReminders,  bool subscriptionReminders,  String? appVersion,  NotificationAccess? notifications,  AuthUser? account,  SyncStatus sync,  BackupStatus backup,  bool appLock,  Family? family,  bool sharedReminders,  HomeCountry homeCountry)  $default,) {final _that = this;
switch (_that) {
case _SettingsState():
return $default(_that.reminderTime,_that.currency,_that.deviceCurrency,_that.documentReminders,_that.subscriptionReminders,_that.appVersion,_that.notifications,_that.account,_that.sync,_that.backup,_that.appLock,_that.family,_that.sharedReminders,_that.homeCountry);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReminderTime reminderTime,  String? currency,  String deviceCurrency,  bool documentReminders,  bool subscriptionReminders,  String? appVersion,  NotificationAccess? notifications,  AuthUser? account,  SyncStatus sync,  BackupStatus backup,  bool appLock,  Family? family,  bool sharedReminders,  HomeCountry homeCountry)?  $default,) {final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that.reminderTime,_that.currency,_that.deviceCurrency,_that.documentReminders,_that.subscriptionReminders,_that.appVersion,_that.notifications,_that.account,_that.sync,_that.backup,_that.appLock,_that.family,_that.sharedReminders,_that.homeCountry);case _:
  return null;

}
}

}

/// @nodoc


class _SettingsState extends SettingsState {
  const _SettingsState({required this.reminderTime, required this.currency, required this.deviceCurrency, this.documentReminders = true, this.subscriptionReminders = true, this.appVersion, this.notifications, this.account, this.sync = const SyncStatus(SyncPhase.signedOut), this.backup = const BackupStatus(), this.appLock = false, this.family, this.sharedReminders = true, this.homeCountry = HomeCountry.other}): super._();
  

@override final  ReminderTime reminderTime;
/// The currency picked for new subscriptions, or null to follow the device.
@override final  String? currency;
/// The currency for the device's region, used while [currency] is null.
@override final  String deviceCurrency;
/// Whether documents and subscriptions get reminders (#73).
@override@JsonKey() final  bool documentReminders;
@override@JsonKey() final  bool subscriptionReminders;
/// The installed version, or null while it loads (or if the platform can't tell).
@override final  String? appVersion;
/// Whether reminders can reach the user, or null while it loads (or if the platform
/// can't tell).
@override final  NotificationAccess? notifications;
/// The signed-in account, or null when signed out.
@override final  AuthUser? account;
/// Where sync stands for [account].
@override@JsonKey() final  SyncStatus sync;
/// Backup to the user's own cloud (#65).
@override@JsonKey() final  BackupStatus backup;
/// Whether App lock is on (#76). Kept on this device only.
@override@JsonKey() final  bool appLock;
/// The user's family, for the Family sharing row (#93); null when not in one.
@override final  Family? family;
/// Reminders for what the family shares (#94). Kept on this device only.
@override@JsonKey() final  bool sharedReminders;
/// Where the user lives, for the document type picker (ADR 0005). Kept on this device only.
@override@JsonKey() final  HomeCountry homeCountry;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsStateCopyWith<_SettingsState> get copyWith => __$SettingsStateCopyWithImpl<_SettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsState&&(identical(other.reminderTime, reminderTime) || other.reminderTime == reminderTime)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.deviceCurrency, deviceCurrency) || other.deviceCurrency == deviceCurrency)&&(identical(other.documentReminders, documentReminders) || other.documentReminders == documentReminders)&&(identical(other.subscriptionReminders, subscriptionReminders) || other.subscriptionReminders == subscriptionReminders)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.notifications, notifications) || other.notifications == notifications)&&(identical(other.account, account) || other.account == account)&&(identical(other.sync, sync) || other.sync == sync)&&(identical(other.backup, backup) || other.backup == backup)&&(identical(other.appLock, appLock) || other.appLock == appLock)&&(identical(other.family, family) || other.family == family)&&(identical(other.sharedReminders, sharedReminders) || other.sharedReminders == sharedReminders)&&(identical(other.homeCountry, homeCountry) || other.homeCountry == homeCountry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reminderTime,currency,deviceCurrency,documentReminders,subscriptionReminders,appVersion,notifications,account,sync,backup,appLock,family,sharedReminders,homeCountry);
}

@override
String toString() {
    return 'SettingsState(reminderTime: $reminderTime, currency: $currency, deviceCurrency: $deviceCurrency, documentReminders: $documentReminders, subscriptionReminders: $subscriptionReminders, appVersion: $appVersion, notifications: $notifications, account: $account, sync: $sync, backup: $backup, appLock: $appLock, family: $family, sharedReminders: $sharedReminders, homeCountry: $homeCountry)';
}


}

/// @nodoc
abstract mixin class _$SettingsStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory _$SettingsStateCopyWith(_SettingsState value, $Res Function(_SettingsState) _then) = __$SettingsStateCopyWithImpl;
@override @useResult
$Res call({
 ReminderTime reminderTime, String? currency, String deviceCurrency, bool documentReminders, bool subscriptionReminders, String? appVersion, NotificationAccess? notifications, AuthUser? account, SyncStatus sync, BackupStatus backup, bool appLock, Family? family, bool sharedReminders, HomeCountry homeCountry
});


@override $ReminderTimeCopyWith<$Res> get reminderTime;@override $BackupStatusCopyWith<$Res> get backup;

}
/// @nodoc
class __$SettingsStateCopyWithImpl<$Res>
    implements _$SettingsStateCopyWith<$Res> {
  __$SettingsStateCopyWithImpl(this._self, this._then);

  final _SettingsState _self;
  final $Res Function(_SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reminderTime = null,Object? currency = freezed,Object? deviceCurrency = null,Object? documentReminders = null,Object? subscriptionReminders = null,Object? appVersion = freezed,Object? notifications = freezed,Object? account = freezed,Object? sync = null,Object? backup = null,Object? appLock = null,Object? family = freezed,Object? sharedReminders = null,Object? homeCountry = null,}) {
  return _then(_SettingsState(
reminderTime: null == reminderTime ? _self.reminderTime : reminderTime // ignore: cast_nullable_to_non_nullable
as ReminderTime,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,deviceCurrency: null == deviceCurrency ? _self.deviceCurrency : deviceCurrency // ignore: cast_nullable_to_non_nullable
as String,documentReminders: null == documentReminders ? _self.documentReminders : documentReminders // ignore: cast_nullable_to_non_nullable
as bool,subscriptionReminders: null == subscriptionReminders ? _self.subscriptionReminders : subscriptionReminders // ignore: cast_nullable_to_non_nullable
as bool,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,notifications: freezed == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as NotificationAccess?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthUser?,sync: null == sync ? _self.sync : sync // ignore: cast_nullable_to_non_nullable
as SyncStatus,backup: null == backup ? _self.backup : backup // ignore: cast_nullable_to_non_nullable
as BackupStatus,appLock: null == appLock ? _self.appLock : appLock // ignore: cast_nullable_to_non_nullable
as bool,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,sharedReminders: null == sharedReminders ? _self.sharedReminders : sharedReminders // ignore: cast_nullable_to_non_nullable
as bool,homeCountry: null == homeCountry ? _self.homeCountry : homeCountry // ignore: cast_nullable_to_non_nullable
as HomeCountry,
  ));
}

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderTimeCopyWith<$Res> get reminderTime {
  
  return $ReminderTimeCopyWith<$Res>(_self.reminderTime, (value) {
    return _then(_self.copyWith(reminderTime: value));
  });
}/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupStatusCopyWith<$Res> get backup {
  
  return $BackupStatusCopyWith<$Res>(_self.backup, (value) {
    return _then(_self.copyWith(backup: value));
  });
}
}

// dart format on
