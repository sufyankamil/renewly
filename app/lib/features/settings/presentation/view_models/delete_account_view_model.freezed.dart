// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {

/// The signed-in account, or null once it's gone.
 AuthUser? get account;/// The user's own documents and subscriptions on this phone, which sync to the account.
 int get documents; int get subscriptions;/// The family the user would leave, or null when they aren't in one.
 Family? get family;
/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountStateCopyWith<DeleteAccountState> get copyWith => _$DeleteAccountStateCopyWithImpl<DeleteAccountState>(this as DeleteAccountState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeleteAccountState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.documents, _this.documents) || other.documents == _this.documents)&&(identical(other.subscriptions, _this.subscriptions) || other.subscriptions == _this.subscriptions)&&(identical(other.family, _this.family) || other.family == _this.family));
}


@override
int get hashCode {
  final _this = this as DeleteAccountState;
  return Object.hash(runtimeType,_this.account,_this.documents,_this.subscriptions,_this.family);
}

@override
String toString() {
  final _this = this as DeleteAccountState;
  return 'DeleteAccountState(account: ${_this.account}, documents: ${_this.documents}, subscriptions: ${_this.subscriptions}, family: ${_this.family})';
}


}

/// @nodoc
abstract mixin class $DeleteAccountStateCopyWith<$Res>  {
  factory $DeleteAccountStateCopyWith(DeleteAccountState value, $Res Function(DeleteAccountState) _then) = _$DeleteAccountStateCopyWithImpl;
@useResult
$Res call({
 AuthUser? account, int documents, int subscriptions, Family? family
});




}
/// @nodoc
class _$DeleteAccountStateCopyWithImpl<$Res>
    implements $DeleteAccountStateCopyWith<$Res> {
  _$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final DeleteAccountState _self;
  final $Res Function(DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = freezed,Object? documents = null,Object? subscriptions = null,Object? family = freezed,}) {
  return _then(DeleteAccountState(
account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthUser?,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int,subscriptions: null == subscriptions ? _self.subscriptions : subscriptions // ignore: cast_nullable_to_non_nullable
as int,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeleteAccountState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeleteAccountState value)  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeleteAccountState value)?  $default,){
final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuthUser? account,  int documents,  int subscriptions,  Family? family)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.account,_that.documents,_that.subscriptions,_that.family);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuthUser? account,  int documents,  int subscriptions,  Family? family)  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState():
return $default(_that.account,_that.documents,_that.subscriptions,_that.family);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuthUser? account,  int documents,  int subscriptions,  Family? family)?  $default,) {final _that = this;
switch (_that) {
case _DeleteAccountState() when $default != null:
return $default(_that.account,_that.documents,_that.subscriptions,_that.family);case _:
  return null;

}
}

}

/// @nodoc


class _DeleteAccountState implements DeleteAccountState {
  const _DeleteAccountState({this.account, this.documents = 0, this.subscriptions = 0, this.family});
  

/// The signed-in account, or null once it's gone.
@override final  AuthUser? account;
/// The user's own documents and subscriptions on this phone, which sync to the account.
@override@JsonKey() final  int documents;
@override@JsonKey() final  int subscriptions;
/// The family the user would leave, or null when they aren't in one.
@override final  Family? family;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeleteAccountStateCopyWith<_DeleteAccountState> get copyWith => __$DeleteAccountStateCopyWithImpl<_DeleteAccountState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeleteAccountState&&(identical(other.account, account) || other.account == account)&&(identical(other.documents, documents) || other.documents == documents)&&(identical(other.subscriptions, subscriptions) || other.subscriptions == subscriptions)&&(identical(other.family, family) || other.family == family));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account,documents,subscriptions,family);
}

@override
String toString() {
    return 'DeleteAccountState(account: $account, documents: $documents, subscriptions: $subscriptions, family: $family)';
}


}

/// @nodoc
abstract mixin class _$DeleteAccountStateCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory _$DeleteAccountStateCopyWith(_DeleteAccountState value, $Res Function(_DeleteAccountState) _then) = __$DeleteAccountStateCopyWithImpl;
@override @useResult
$Res call({
 AuthUser? account, int documents, int subscriptions, Family? family
});




}
/// @nodoc
class __$DeleteAccountStateCopyWithImpl<$Res>
    implements _$DeleteAccountStateCopyWith<$Res> {
  __$DeleteAccountStateCopyWithImpl(this._self, this._then);

  final _DeleteAccountState _self;
  final $Res Function(_DeleteAccountState) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = freezed,Object? documents = null,Object? subscriptions = null,Object? family = freezed,}) {
  return _then(_DeleteAccountState(
account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AuthUser?,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as int,subscriptions: null == subscriptions ? _self.subscriptions : subscriptions // ignore: cast_nullable_to_non_nullable
as int,family: freezed == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family?,
  ));
}


}

// dart format on
