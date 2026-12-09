// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EventStatus {

 EventPhase get phase; DateTime get opensAt; DateTime get closesAt; int get seatsRemaining; bool get registrationOpen;/// `heure serveur - heure locale`, mesuré au chargement.
 Duration get clockOffset;/// Vrai si la valeur vient du cache local (pas de réseau).
 bool get isStale;/// Moment (heure locale) où l'état a été reçu.
 DateTime get fetchedAt;
/// Create a copy of EventStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventStatusCopyWith<EventStatus> get copyWith => _$EventStatusCopyWithImpl<EventStatus>(this as EventStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventStatus&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.opensAt, _this.opensAt) || other.opensAt == _this.opensAt)&&(identical(other.closesAt, _this.closesAt) || other.closesAt == _this.closesAt)&&(identical(other.seatsRemaining, _this.seatsRemaining) || other.seatsRemaining == _this.seatsRemaining)&&(identical(other.registrationOpen, _this.registrationOpen) || other.registrationOpen == _this.registrationOpen)&&(identical(other.clockOffset, _this.clockOffset) || other.clockOffset == _this.clockOffset)&&(identical(other.isStale, _this.isStale) || other.isStale == _this.isStale)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt));
}


@override
int get hashCode {
  final _this = this as EventStatus;
  return Object.hash(runtimeType,_this.phase,_this.opensAt,_this.closesAt,_this.seatsRemaining,_this.registrationOpen,_this.clockOffset,_this.isStale,_this.fetchedAt);
}

@override
String toString() {
  final _this = this as EventStatus;
  return 'EventStatus(phase: ${_this.phase}, opensAt: ${_this.opensAt}, closesAt: ${_this.closesAt}, seatsRemaining: ${_this.seatsRemaining}, registrationOpen: ${_this.registrationOpen}, clockOffset: ${_this.clockOffset}, isStale: ${_this.isStale}, fetchedAt: ${_this.fetchedAt})';
}


}

/// @nodoc
abstract mixin class $EventStatusCopyWith<$Res>  {
  factory $EventStatusCopyWith(EventStatus value, $Res Function(EventStatus) _then) = _$EventStatusCopyWithImpl;
@useResult
$Res call({
 EventPhase phase, DateTime opensAt, DateTime closesAt, int seatsRemaining, bool registrationOpen, Duration clockOffset, bool isStale, DateTime fetchedAt
});




}
/// @nodoc
class _$EventStatusCopyWithImpl<$Res>
    implements $EventStatusCopyWith<$Res> {
  _$EventStatusCopyWithImpl(this._self, this._then);

  final EventStatus _self;
  final $Res Function(EventStatus) _then;

/// Create a copy of EventStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? opensAt = null,Object? closesAt = null,Object? seatsRemaining = null,Object? registrationOpen = null,Object? clockOffset = null,Object? isStale = null,Object? fetchedAt = null,}) {
  return _then(EventStatus(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventPhase,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as DateTime,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,seatsRemaining: null == seatsRemaining ? _self.seatsRemaining : seatsRemaining // ignore: cast_nullable_to_non_nullable
as int,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,clockOffset: null == clockOffset ? _self.clockOffset : clockOffset // ignore: cast_nullable_to_non_nullable
as Duration,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [EventStatus].
extension EventStatusPatterns on EventStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventStatus value)  $default,){
final _that = this;
switch (_that) {
case _EventStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventStatus value)?  $default,){
final _that = this;
switch (_that) {
case _EventStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EventPhase phase,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen,  Duration clockOffset,  bool isStale,  DateTime fetchedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventStatus() when $default != null:
return $default(_that.phase,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen,_that.clockOffset,_that.isStale,_that.fetchedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EventPhase phase,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen,  Duration clockOffset,  bool isStale,  DateTime fetchedAt)  $default,) {final _that = this;
switch (_that) {
case _EventStatus():
return $default(_that.phase,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen,_that.clockOffset,_that.isStale,_that.fetchedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EventPhase phase,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen,  Duration clockOffset,  bool isStale,  DateTime fetchedAt)?  $default,) {final _that = this;
switch (_that) {
case _EventStatus() when $default != null:
return $default(_that.phase,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen,_that.clockOffset,_that.isStale,_that.fetchedAt);case _:
  return null;

}
}

}

/// @nodoc


class _EventStatus extends EventStatus {
  const _EventStatus({required this.phase, required this.opensAt, required this.closesAt, required this.seatsRemaining, required this.registrationOpen, required this.clockOffset, this.isStale = false, required this.fetchedAt}): super._();
  

@override final  EventPhase phase;
@override final  DateTime opensAt;
@override final  DateTime closesAt;
@override final  int seatsRemaining;
@override final  bool registrationOpen;
/// `heure serveur - heure locale`, mesuré au chargement.
@override final  Duration clockOffset;
/// Vrai si la valeur vient du cache local (pas de réseau).
@override@JsonKey() final  bool isStale;
/// Moment (heure locale) où l'état a été reçu.
@override final  DateTime fetchedAt;

/// Create a copy of EventStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventStatusCopyWith<_EventStatus> get copyWith => __$EventStatusCopyWithImpl<_EventStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventStatus&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.opensAt, opensAt) || other.opensAt == opensAt)&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt)&&(identical(other.seatsRemaining, seatsRemaining) || other.seatsRemaining == seatsRemaining)&&(identical(other.registrationOpen, registrationOpen) || other.registrationOpen == registrationOpen)&&(identical(other.clockOffset, clockOffset) || other.clockOffset == clockOffset)&&(identical(other.isStale, isStale) || other.isStale == isStale)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,opensAt,closesAt,seatsRemaining,registrationOpen,clockOffset,isStale,fetchedAt);
}

@override
String toString() {
    return 'EventStatus(phase: $phase, opensAt: $opensAt, closesAt: $closesAt, seatsRemaining: $seatsRemaining, registrationOpen: $registrationOpen, clockOffset: $clockOffset, isStale: $isStale, fetchedAt: $fetchedAt)';
}


}

/// @nodoc
abstract mixin class _$EventStatusCopyWith<$Res> implements $EventStatusCopyWith<$Res> {
  factory _$EventStatusCopyWith(_EventStatus value, $Res Function(_EventStatus) _then) = __$EventStatusCopyWithImpl;
@override @useResult
$Res call({
 EventPhase phase, DateTime opensAt, DateTime closesAt, int seatsRemaining, bool registrationOpen, Duration clockOffset, bool isStale, DateTime fetchedAt
});




}
/// @nodoc
class __$EventStatusCopyWithImpl<$Res>
    implements _$EventStatusCopyWith<$Res> {
  __$EventStatusCopyWithImpl(this._self, this._then);

  final _EventStatus _self;
  final $Res Function(_EventStatus) _then;

/// Create a copy of EventStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? opensAt = null,Object? closesAt = null,Object? seatsRemaining = null,Object? registrationOpen = null,Object? clockOffset = null,Object? isStale = null,Object? fetchedAt = null,}) {
  return _then(_EventStatus(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as EventPhase,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as DateTime,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,seatsRemaining: null == seatsRemaining ? _self.seatsRemaining : seatsRemaining // ignore: cast_nullable_to_non_nullable
as int,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,clockOffset: null == clockOffset ? _self.clockOffset : clockOffset // ignore: cast_nullable_to_non_nullable
as Duration,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
