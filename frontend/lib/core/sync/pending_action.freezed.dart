// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_action.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PendingAction {

 String get idempotencyKey; PendingActionType get type; Map<String, Object?> get payload;/// Horodatage client, en UTC : le serveur l'accepte s'il tombe dans la
/// fenêtre d'ouverture (tolérance de 10 min, section 5.4).
 DateTime get clientTimestamp; int get attempts;
/// Create a copy of PendingAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingActionCopyWith<PendingAction> get copyWith => _$PendingActionCopyWithImpl<PendingAction>(this as PendingAction, _$identity);

  /// Serializes this PendingAction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PendingAction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingAction&&(identical(other.idempotencyKey, _this.idempotencyKey) || other.idempotencyKey == _this.idempotencyKey)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.payload, _this.payload)&&(identical(other.clientTimestamp, _this.clientTimestamp) || other.clientTimestamp == _this.clientTimestamp)&&(identical(other.attempts, _this.attempts) || other.attempts == _this.attempts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PendingAction;
  return Object.hash(runtimeType,_this.idempotencyKey,_this.type,const DeepCollectionEquality().hash(_this.payload),_this.clientTimestamp,_this.attempts);
}

@override
String toString() {
  final _this = this as PendingAction;
  return 'PendingAction(idempotencyKey: ${_this.idempotencyKey}, type: ${_this.type}, payload: ${_this.payload}, clientTimestamp: ${_this.clientTimestamp}, attempts: ${_this.attempts})';
}


}

/// @nodoc
abstract mixin class $PendingActionCopyWith<$Res>  {
  factory $PendingActionCopyWith(PendingAction value, $Res Function(PendingAction) _then) = _$PendingActionCopyWithImpl;
@useResult
$Res call({
 String idempotencyKey, PendingActionType type, Map<String, Object?> payload, DateTime clientTimestamp, int attempts
});




}
/// @nodoc
class _$PendingActionCopyWithImpl<$Res>
    implements $PendingActionCopyWith<$Res> {
  _$PendingActionCopyWithImpl(this._self, this._then);

  final PendingAction _self;
  final $Res Function(PendingAction) _then;

/// Create a copy of PendingAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? idempotencyKey = null,Object? type = null,Object? payload = null,Object? clientTimestamp = null,Object? attempts = null,}) {
  return _then(PendingAction(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PendingActionType,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,clientTimestamp: null == clientTimestamp ? _self.clientTimestamp : clientTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingAction].
extension PendingActionPatterns on PendingAction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingAction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingAction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingAction value)  $default,){
final _that = this;
switch (_that) {
case _PendingAction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingAction value)?  $default,){
final _that = this;
switch (_that) {
case _PendingAction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String idempotencyKey,  PendingActionType type,  Map<String, Object?> payload,  DateTime clientTimestamp,  int attempts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingAction() when $default != null:
return $default(_that.idempotencyKey,_that.type,_that.payload,_that.clientTimestamp,_that.attempts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String idempotencyKey,  PendingActionType type,  Map<String, Object?> payload,  DateTime clientTimestamp,  int attempts)  $default,) {final _that = this;
switch (_that) {
case _PendingAction():
return $default(_that.idempotencyKey,_that.type,_that.payload,_that.clientTimestamp,_that.attempts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String idempotencyKey,  PendingActionType type,  Map<String, Object?> payload,  DateTime clientTimestamp,  int attempts)?  $default,) {final _that = this;
switch (_that) {
case _PendingAction() when $default != null:
return $default(_that.idempotencyKey,_that.type,_that.payload,_that.clientTimestamp,_that.attempts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingAction extends PendingAction {
  const _PendingAction({required this.idempotencyKey, required this.type, required  Map<String, Object?> payload, required this.clientTimestamp, this.attempts = 0}): _payload = payload,super._();
  factory _PendingAction.fromJson(Map<String, dynamic> json) => _$PendingActionFromJson(json);

@override final  String idempotencyKey;
@override final  PendingActionType type;
 final  Map<String, Object?> _payload;
@override Map<String, Object?> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}

/// Horodatage client, en UTC : le serveur l'accepte s'il tombe dans la
/// fenêtre d'ouverture (tolérance de 10 min, section 5.4).
@override final  DateTime clientTimestamp;
@override@JsonKey() final  int attempts;

/// Create a copy of PendingAction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingActionCopyWith<_PendingAction> get copyWith => __$PendingActionCopyWithImpl<_PendingAction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingActionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingAction&&(identical(other.idempotencyKey, idempotencyKey) || other.idempotencyKey == idempotencyKey)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.payload, _payload)&&(identical(other.clientTimestamp, clientTimestamp) || other.clientTimestamp == clientTimestamp)&&(identical(other.attempts, attempts) || other.attempts == attempts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,idempotencyKey,type,const DeepCollectionEquality().hash(_payload),clientTimestamp,attempts);
}

@override
String toString() {
    return 'PendingAction(idempotencyKey: $idempotencyKey, type: $type, payload: $payload, clientTimestamp: $clientTimestamp, attempts: $attempts)';
}


}

/// @nodoc
abstract mixin class _$PendingActionCopyWith<$Res> implements $PendingActionCopyWith<$Res> {
  factory _$PendingActionCopyWith(_PendingAction value, $Res Function(_PendingAction) _then) = __$PendingActionCopyWithImpl;
@override @useResult
$Res call({
 String idempotencyKey, PendingActionType type, Map<String, Object?> payload, DateTime clientTimestamp, int attempts
});




}
/// @nodoc
class __$PendingActionCopyWithImpl<$Res>
    implements _$PendingActionCopyWith<$Res> {
  __$PendingActionCopyWithImpl(this._self, this._then);

  final _PendingAction _self;
  final $Res Function(_PendingAction) _then;

/// Create a copy of PendingAction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? idempotencyKey = null,Object? type = null,Object? payload = null,Object? clientTimestamp = null,Object? attempts = null,}) {
  return _then(_PendingAction(
idempotencyKey: null == idempotencyKey ? _self.idempotencyKey : idempotencyKey // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PendingActionType,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,clientTimestamp: null == clientTimestamp ? _self.clientTimestamp : clientTimestamp // ignore: cast_nullable_to_non_nullable
as DateTime,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
