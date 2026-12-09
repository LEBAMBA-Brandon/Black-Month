// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_status_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventStatusDto {

 DateTime get serverTime; String get state; DateTime get opensAt; DateTime get closesAt; int get seatsRemaining; bool get registrationOpen;
/// Create a copy of EventStatusDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventStatusDtoCopyWith<EventStatusDto> get copyWith => _$EventStatusDtoCopyWithImpl<EventStatusDto>(this as EventStatusDto, _$identity);

  /// Serializes this EventStatusDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EventStatusDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventStatusDto&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.opensAt, _this.opensAt) || other.opensAt == _this.opensAt)&&(identical(other.closesAt, _this.closesAt) || other.closesAt == _this.closesAt)&&(identical(other.seatsRemaining, _this.seatsRemaining) || other.seatsRemaining == _this.seatsRemaining)&&(identical(other.registrationOpen, _this.registrationOpen) || other.registrationOpen == _this.registrationOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventStatusDto;
  return Object.hash(runtimeType,_this.serverTime,_this.state,_this.opensAt,_this.closesAt,_this.seatsRemaining,_this.registrationOpen);
}

@override
String toString() {
  final _this = this as EventStatusDto;
  return 'EventStatusDto(serverTime: ${_this.serverTime}, state: ${_this.state}, opensAt: ${_this.opensAt}, closesAt: ${_this.closesAt}, seatsRemaining: ${_this.seatsRemaining}, registrationOpen: ${_this.registrationOpen})';
}


}

/// @nodoc
abstract mixin class $EventStatusDtoCopyWith<$Res>  {
  factory $EventStatusDtoCopyWith(EventStatusDto value, $Res Function(EventStatusDto) _then) = _$EventStatusDtoCopyWithImpl;
@useResult
$Res call({
 DateTime serverTime, String state, DateTime opensAt, DateTime closesAt, int seatsRemaining, bool registrationOpen
});




}
/// @nodoc
class _$EventStatusDtoCopyWithImpl<$Res>
    implements $EventStatusDtoCopyWith<$Res> {
  _$EventStatusDtoCopyWithImpl(this._self, this._then);

  final EventStatusDto _self;
  final $Res Function(EventStatusDto) _then;

/// Create a copy of EventStatusDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? state = null,Object? opensAt = null,Object? closesAt = null,Object? seatsRemaining = null,Object? registrationOpen = null,}) {
  return _then(EventStatusDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as DateTime,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,seatsRemaining: null == seatsRemaining ? _self.seatsRemaining : seatsRemaining // ignore: cast_nullable_to_non_nullable
as int,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EventStatusDto].
extension EventStatusDtoPatterns on EventStatusDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventStatusDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventStatusDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventStatusDto value)  $default,){
final _that = this;
switch (_that) {
case _EventStatusDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventStatusDto value)?  $default,){
final _that = this;
switch (_that) {
case _EventStatusDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime serverTime,  String state,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventStatusDto() when $default != null:
return $default(_that.serverTime,_that.state,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime serverTime,  String state,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen)  $default,) {final _that = this;
switch (_that) {
case _EventStatusDto():
return $default(_that.serverTime,_that.state,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime serverTime,  String state,  DateTime opensAt,  DateTime closesAt,  int seatsRemaining,  bool registrationOpen)?  $default,) {final _that = this;
switch (_that) {
case _EventStatusDto() when $default != null:
return $default(_that.serverTime,_that.state,_that.opensAt,_that.closesAt,_that.seatsRemaining,_that.registrationOpen);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventStatusDto extends EventStatusDto {
  const _EventStatusDto({required this.serverTime, required this.state, required this.opensAt, required this.closesAt, required this.seatsRemaining, required this.registrationOpen}): super._();
  factory _EventStatusDto.fromJson(Map<String, dynamic> json) => _$EventStatusDtoFromJson(json);

@override final  DateTime serverTime;
@override final  String state;
@override final  DateTime opensAt;
@override final  DateTime closesAt;
@override final  int seatsRemaining;
@override final  bool registrationOpen;

/// Create a copy of EventStatusDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventStatusDtoCopyWith<_EventStatusDto> get copyWith => __$EventStatusDtoCopyWithImpl<_EventStatusDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventStatusDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventStatusDto&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&(identical(other.state, state) || other.state == state)&&(identical(other.opensAt, opensAt) || other.opensAt == opensAt)&&(identical(other.closesAt, closesAt) || other.closesAt == closesAt)&&(identical(other.seatsRemaining, seatsRemaining) || other.seatsRemaining == seatsRemaining)&&(identical(other.registrationOpen, registrationOpen) || other.registrationOpen == registrationOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,state,opensAt,closesAt,seatsRemaining,registrationOpen);
}

@override
String toString() {
    return 'EventStatusDto(serverTime: $serverTime, state: $state, opensAt: $opensAt, closesAt: $closesAt, seatsRemaining: $seatsRemaining, registrationOpen: $registrationOpen)';
}


}

/// @nodoc
abstract mixin class _$EventStatusDtoCopyWith<$Res> implements $EventStatusDtoCopyWith<$Res> {
  factory _$EventStatusDtoCopyWith(_EventStatusDto value, $Res Function(_EventStatusDto) _then) = __$EventStatusDtoCopyWithImpl;
@override @useResult
$Res call({
 DateTime serverTime, String state, DateTime opensAt, DateTime closesAt, int seatsRemaining, bool registrationOpen
});




}
/// @nodoc
class __$EventStatusDtoCopyWithImpl<$Res>
    implements _$EventStatusDtoCopyWith<$Res> {
  __$EventStatusDtoCopyWithImpl(this._self, this._then);

  final _EventStatusDto _self;
  final $Res Function(_EventStatusDto) _then;

/// Create a copy of EventStatusDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? state = null,Object? opensAt = null,Object? closesAt = null,Object? seatsRemaining = null,Object? registrationOpen = null,}) {
  return _then(_EventStatusDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,opensAt: null == opensAt ? _self.opensAt : opensAt // ignore: cast_nullable_to_non_nullable
as DateTime,closesAt: null == closesAt ? _self.closesAt : closesAt // ignore: cast_nullable_to_non_nullable
as DateTime,seatsRemaining: null == seatsRemaining ? _self.seatsRemaining : seatsRemaining // ignore: cast_nullable_to_non_nullable
as int,registrationOpen: null == registrationOpen ? _self.registrationOpen : registrationOpen // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
