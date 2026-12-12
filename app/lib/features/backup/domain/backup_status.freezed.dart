// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BackupStatus {

/// Someone is signed in and this platform has a cloud to back up to.
 bool get available; BackupPhase get phase;/// Back up by itself about once a day.
 bool get autoBackup;/// When this device last finished a backup, in UTC.
 DateTime? get lastBackupAt;
/// Create a copy of BackupStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupStatusCopyWith<BackupStatus> get copyWith => _$BackupStatusCopyWithImpl<BackupStatus>(this as BackupStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BackupStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupStatus&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.autoBackup, _this.autoBackup) || other.autoBackup == _this.autoBackup)&&(identical(other.lastBackupAt, _this.lastBackupAt) || other.lastBackupAt == _this.lastBackupAt));
}


@override
int get hashCode {
  final _this = this as BackupStatus;
  return Object.hash(runtimeType,_this.available,_this.phase,_this.autoBackup,_this.lastBackupAt);
}

@override
String toString() {
  final _this = this as BackupStatus;
  return 'BackupStatus(available: ${_this.available}, phase: ${_this.phase}, autoBackup: ${_this.autoBackup}, lastBackupAt: ${_this.lastBackupAt})';
}


}

/// @nodoc
abstract mixin class $BackupStatusCopyWith<$Res>  {
  factory $BackupStatusCopyWith(BackupStatus value, $Res Function(BackupStatus) _then) = _$BackupStatusCopyWithImpl;
@useResult
$Res call({
 bool available, BackupPhase phase, bool autoBackup, DateTime? lastBackupAt
});




}
/// @nodoc
class _$BackupStatusCopyWithImpl<$Res>
    implements $BackupStatusCopyWith<$Res> {
  _$BackupStatusCopyWithImpl(this._self, this._then);

  final BackupStatus _self;
  final $Res Function(BackupStatus) _then;

/// Create a copy of BackupStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? phase = null,Object? autoBackup = null,Object? lastBackupAt = freezed,}) {
  return _then(BackupStatus(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as BackupPhase,autoBackup: null == autoBackup ? _self.autoBackup : autoBackup // ignore: cast_nullable_to_non_nullable
as bool,lastBackupAt: freezed == lastBackupAt ? _self.lastBackupAt : lastBackupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupStatus].
extension BackupStatusPatterns on BackupStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupStatus value)  $default,){
final _that = this;
switch (_that) {
case _BackupStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupStatus value)?  $default,){
final _that = this;
switch (_that) {
case _BackupStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  BackupPhase phase,  bool autoBackup,  DateTime? lastBackupAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupStatus() when $default != null:
return $default(_that.available,_that.phase,_that.autoBackup,_that.lastBackupAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  BackupPhase phase,  bool autoBackup,  DateTime? lastBackupAt)  $default,) {final _that = this;
switch (_that) {
case _BackupStatus():
return $default(_that.available,_that.phase,_that.autoBackup,_that.lastBackupAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  BackupPhase phase,  bool autoBackup,  DateTime? lastBackupAt)?  $default,) {final _that = this;
switch (_that) {
case _BackupStatus() when $default != null:
return $default(_that.available,_that.phase,_that.autoBackup,_that.lastBackupAt);case _:
  return null;

}
}

}

/// @nodoc


class _BackupStatus extends BackupStatus {
  const _BackupStatus({this.available = false, this.phase = BackupPhase.idle, this.autoBackup = false, this.lastBackupAt}): super._();
  

/// Someone is signed in and this platform has a cloud to back up to.
@override@JsonKey() final  bool available;
@override@JsonKey() final  BackupPhase phase;
/// Back up by itself about once a day.
@override@JsonKey() final  bool autoBackup;
/// When this device last finished a backup, in UTC.
@override final  DateTime? lastBackupAt;

/// Create a copy of BackupStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupStatusCopyWith<_BackupStatus> get copyWith => __$BackupStatusCopyWithImpl<_BackupStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupStatus&&(identical(other.available, available) || other.available == available)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.autoBackup, autoBackup) || other.autoBackup == autoBackup)&&(identical(other.lastBackupAt, lastBackupAt) || other.lastBackupAt == lastBackupAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,available,phase,autoBackup,lastBackupAt);
}

@override
String toString() {
    return 'BackupStatus(available: $available, phase: $phase, autoBackup: $autoBackup, lastBackupAt: $lastBackupAt)';
}


}

/// @nodoc
abstract mixin class _$BackupStatusCopyWith<$Res> implements $BackupStatusCopyWith<$Res> {
  factory _$BackupStatusCopyWith(_BackupStatus value, $Res Function(_BackupStatus) _then) = __$BackupStatusCopyWithImpl;
@override @useResult
$Res call({
 bool available, BackupPhase phase, bool autoBackup, DateTime? lastBackupAt
});




}
/// @nodoc
class __$BackupStatusCopyWithImpl<$Res>
    implements _$BackupStatusCopyWith<$Res> {
  __$BackupStatusCopyWithImpl(this._self, this._then);

  final _BackupStatus _self;
  final $Res Function(_BackupStatus) _then;

/// Create a copy of BackupStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? phase = null,Object? autoBackup = null,Object? lastBackupAt = freezed,}) {
  return _then(_BackupStatus(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as BackupPhase,autoBackup: null == autoBackup ? _self.autoBackup : autoBackup // ignore: cast_nullable_to_non_nullable
as bool,lastBackupAt: freezed == lastBackupAt ? _self.lastBackupAt : lastBackupAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
