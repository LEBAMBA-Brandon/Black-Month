// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RegisterRequestDto {

 String get firstName; String get lastName; String get email; String get password; String? get phone; String? get organization; String get ageGroup; bool get acceptTerms; bool get parentalConsent; String get termsVersion; String get turnstileToken;
/// Create a copy of RegisterRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterRequestDtoCopyWith<RegisterRequestDto> get copyWith => _$RegisterRequestDtoCopyWithImpl<RegisterRequestDto>(this as RegisterRequestDto, _$identity);

  /// Serializes this RegisterRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RegisterRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterRequestDto&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.organization, _this.organization) || other.organization == _this.organization)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.acceptTerms, _this.acceptTerms) || other.acceptTerms == _this.acceptTerms)&&(identical(other.parentalConsent, _this.parentalConsent) || other.parentalConsent == _this.parentalConsent)&&(identical(other.termsVersion, _this.termsVersion) || other.termsVersion == _this.termsVersion)&&(identical(other.turnstileToken, _this.turnstileToken) || other.turnstileToken == _this.turnstileToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RegisterRequestDto;
  return Object.hash(runtimeType,_this.firstName,_this.lastName,_this.email,_this.password,_this.phone,_this.organization,_this.ageGroup,_this.acceptTerms,_this.parentalConsent,_this.termsVersion,_this.turnstileToken);
}

@override
String toString() {
  final _this = this as RegisterRequestDto;
  return 'RegisterRequestDto(firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, password: ${_this.password}, phone: ${_this.phone}, organization: ${_this.organization}, ageGroup: ${_this.ageGroup}, acceptTerms: ${_this.acceptTerms}, parentalConsent: ${_this.parentalConsent}, termsVersion: ${_this.termsVersion}, turnstileToken: ${_this.turnstileToken})';
}


}

/// @nodoc
abstract mixin class $RegisterRequestDtoCopyWith<$Res>  {
  factory $RegisterRequestDtoCopyWith(RegisterRequestDto value, $Res Function(RegisterRequestDto) _then) = _$RegisterRequestDtoCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String email, String password, String? phone, String? organization, String ageGroup, bool acceptTerms, bool parentalConsent, String termsVersion, String turnstileToken
});




}
/// @nodoc
class _$RegisterRequestDtoCopyWithImpl<$Res>
    implements $RegisterRequestDtoCopyWith<$Res> {
  _$RegisterRequestDtoCopyWithImpl(this._self, this._then);

  final RegisterRequestDto _self;
  final $Res Function(RegisterRequestDto) _then;

/// Create a copy of RegisterRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? password = null,Object? phone = freezed,Object? organization = freezed,Object? ageGroup = null,Object? acceptTerms = null,Object? parentalConsent = null,Object? termsVersion = null,Object? turnstileToken = null,}) {
  return _then(RegisterRequestDto(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String,acceptTerms: null == acceptTerms ? _self.acceptTerms : acceptTerms // ignore: cast_nullable_to_non_nullable
as bool,parentalConsent: null == parentalConsent ? _self.parentalConsent : parentalConsent // ignore: cast_nullable_to_non_nullable
as bool,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,turnstileToken: null == turnstileToken ? _self.turnstileToken : turnstileToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterRequestDto].
extension RegisterRequestDtoPatterns on RegisterRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _RegisterRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  String ageGroup,  bool acceptTerms,  bool parentalConsent,  String termsVersion,  String turnstileToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterRequestDto() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.termsVersion,_that.turnstileToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  String ageGroup,  bool acceptTerms,  bool parentalConsent,  String termsVersion,  String turnstileToken)  $default,) {final _that = this;
switch (_that) {
case _RegisterRequestDto():
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.termsVersion,_that.turnstileToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  String ageGroup,  bool acceptTerms,  bool parentalConsent,  String termsVersion,  String turnstileToken)?  $default,) {final _that = this;
switch (_that) {
case _RegisterRequestDto() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.termsVersion,_that.turnstileToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterRequestDto implements RegisterRequestDto {
  const _RegisterRequestDto({required this.firstName, required this.lastName, required this.email, required this.password, this.phone, this.organization, required this.ageGroup, required this.acceptTerms, required this.parentalConsent, required this.termsVersion, required this.turnstileToken});
  factory _RegisterRequestDto.fromJson(Map<String, dynamic> json) => _$RegisterRequestDtoFromJson(json);

@override final  String firstName;
@override final  String lastName;
@override final  String email;
@override final  String password;
@override final  String? phone;
@override final  String? organization;
@override final  String ageGroup;
@override final  bool acceptTerms;
@override final  bool parentalConsent;
@override final  String termsVersion;
@override final  String turnstileToken;

/// Create a copy of RegisterRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterRequestDtoCopyWith<_RegisterRequestDto> get copyWith => __$RegisterRequestDtoCopyWithImpl<_RegisterRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterRequestDto&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.organization, organization) || other.organization == organization)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.acceptTerms, acceptTerms) || other.acceptTerms == acceptTerms)&&(identical(other.parentalConsent, parentalConsent) || other.parentalConsent == parentalConsent)&&(identical(other.termsVersion, termsVersion) || other.termsVersion == termsVersion)&&(identical(other.turnstileToken, turnstileToken) || other.turnstileToken == turnstileToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,email,password,phone,organization,ageGroup,acceptTerms,parentalConsent,termsVersion,turnstileToken);
}

@override
String toString() {
    return 'RegisterRequestDto(firstName: $firstName, lastName: $lastName, email: $email, password: $password, phone: $phone, organization: $organization, ageGroup: $ageGroup, acceptTerms: $acceptTerms, parentalConsent: $parentalConsent, termsVersion: $termsVersion, turnstileToken: $turnstileToken)';
}


}

/// @nodoc
abstract mixin class _$RegisterRequestDtoCopyWith<$Res> implements $RegisterRequestDtoCopyWith<$Res> {
  factory _$RegisterRequestDtoCopyWith(_RegisterRequestDto value, $Res Function(_RegisterRequestDto) _then) = __$RegisterRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String lastName, String email, String password, String? phone, String? organization, String ageGroup, bool acceptTerms, bool parentalConsent, String termsVersion, String turnstileToken
});




}
/// @nodoc
class __$RegisterRequestDtoCopyWithImpl<$Res>
    implements _$RegisterRequestDtoCopyWith<$Res> {
  __$RegisterRequestDtoCopyWithImpl(this._self, this._then);

  final _RegisterRequestDto _self;
  final $Res Function(_RegisterRequestDto) _then;

/// Create a copy of RegisterRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? password = null,Object? phone = freezed,Object? organization = freezed,Object? ageGroup = null,Object? acceptTerms = null,Object? parentalConsent = null,Object? termsVersion = null,Object? turnstileToken = null,}) {
  return _then(_RegisterRequestDto(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String,acceptTerms: null == acceptTerms ? _self.acceptTerms : acceptTerms // ignore: cast_nullable_to_non_nullable
as bool,parentalConsent: null == parentalConsent ? _self.parentalConsent : parentalConsent // ignore: cast_nullable_to_non_nullable
as bool,termsVersion: null == termsVersion ? _self.termsVersion : termsVersion // ignore: cast_nullable_to_non_nullable
as String,turnstileToken: null == turnstileToken ? _self.turnstileToken : turnstileToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CodeSentDto {

 String get message; int get resendAvailableIn;
/// Create a copy of CodeSentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeSentDtoCopyWith<CodeSentDto> get copyWith => _$CodeSentDtoCopyWithImpl<CodeSentDto>(this as CodeSentDto, _$identity);

  /// Serializes this CodeSentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CodeSentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeSentDto&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.resendAvailableIn, _this.resendAvailableIn) || other.resendAvailableIn == _this.resendAvailableIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CodeSentDto;
  return Object.hash(runtimeType,_this.message,_this.resendAvailableIn);
}

@override
String toString() {
  final _this = this as CodeSentDto;
  return 'CodeSentDto(message: ${_this.message}, resendAvailableIn: ${_this.resendAvailableIn})';
}


}

/// @nodoc
abstract mixin class $CodeSentDtoCopyWith<$Res>  {
  factory $CodeSentDtoCopyWith(CodeSentDto value, $Res Function(CodeSentDto) _then) = _$CodeSentDtoCopyWithImpl;
@useResult
$Res call({
 String message, int resendAvailableIn
});




}
/// @nodoc
class _$CodeSentDtoCopyWithImpl<$Res>
    implements $CodeSentDtoCopyWith<$Res> {
  _$CodeSentDtoCopyWithImpl(this._self, this._then);

  final CodeSentDto _self;
  final $Res Function(CodeSentDto) _then;

/// Create a copy of CodeSentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? resendAvailableIn = null,}) {
  return _then(CodeSentDto(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,resendAvailableIn: null == resendAvailableIn ? _self.resendAvailableIn : resendAvailableIn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeSentDto].
extension CodeSentDtoPatterns on CodeSentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeSentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeSentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeSentDto value)  $default,){
final _that = this;
switch (_that) {
case _CodeSentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeSentDto value)?  $default,){
final _that = this;
switch (_that) {
case _CodeSentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  int resendAvailableIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeSentDto() when $default != null:
return $default(_that.message,_that.resendAvailableIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  int resendAvailableIn)  $default,) {final _that = this;
switch (_that) {
case _CodeSentDto():
return $default(_that.message,_that.resendAvailableIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  int resendAvailableIn)?  $default,) {final _that = this;
switch (_that) {
case _CodeSentDto() when $default != null:
return $default(_that.message,_that.resendAvailableIn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeSentDto extends CodeSentDto {
  const _CodeSentDto({this.message = 'Si ce compte existe, un email a été envoyé.', this.resendAvailableIn = 60}): super._();
  factory _CodeSentDto.fromJson(Map<String, dynamic> json) => _$CodeSentDtoFromJson(json);

@override@JsonKey() final  String message;
@override@JsonKey() final  int resendAvailableIn;

/// Create a copy of CodeSentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeSentDtoCopyWith<_CodeSentDto> get copyWith => __$CodeSentDtoCopyWithImpl<_CodeSentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeSentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeSentDto&&(identical(other.message, message) || other.message == message)&&(identical(other.resendAvailableIn, resendAvailableIn) || other.resendAvailableIn == resendAvailableIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,resendAvailableIn);
}

@override
String toString() {
    return 'CodeSentDto(message: $message, resendAvailableIn: $resendAvailableIn)';
}


}

/// @nodoc
abstract mixin class _$CodeSentDtoCopyWith<$Res> implements $CodeSentDtoCopyWith<$Res> {
  factory _$CodeSentDtoCopyWith(_CodeSentDto value, $Res Function(_CodeSentDto) _then) = __$CodeSentDtoCopyWithImpl;
@override @useResult
$Res call({
 String message, int resendAvailableIn
});




}
/// @nodoc
class __$CodeSentDtoCopyWithImpl<$Res>
    implements _$CodeSentDtoCopyWith<$Res> {
  __$CodeSentDtoCopyWithImpl(this._self, this._then);

  final _CodeSentDto _self;
  final $Res Function(_CodeSentDto) _then;

/// Create a copy of CodeSentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? resendAvailableIn = null,}) {
  return _then(_CodeSentDto(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,resendAvailableIn: null == resendAvailableIn ? _self.resendAvailableIn : resendAvailableIn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$VerifyEmailRequestDto {

 String get email; String get code; bool get joinWaitlist;
/// Create a copy of VerifyEmailRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyEmailRequestDtoCopyWith<VerifyEmailRequestDto> get copyWith => _$VerifyEmailRequestDtoCopyWithImpl<VerifyEmailRequestDto>(this as VerifyEmailRequestDto, _$identity);

  /// Serializes this VerifyEmailRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerifyEmailRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyEmailRequestDto&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.joinWaitlist, _this.joinWaitlist) || other.joinWaitlist == _this.joinWaitlist));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerifyEmailRequestDto;
  return Object.hash(runtimeType,_this.email,_this.code,_this.joinWaitlist);
}

@override
String toString() {
  final _this = this as VerifyEmailRequestDto;
  return 'VerifyEmailRequestDto(email: ${_this.email}, code: ${_this.code}, joinWaitlist: ${_this.joinWaitlist})';
}


}

/// @nodoc
abstract mixin class $VerifyEmailRequestDtoCopyWith<$Res>  {
  factory $VerifyEmailRequestDtoCopyWith(VerifyEmailRequestDto value, $Res Function(VerifyEmailRequestDto) _then) = _$VerifyEmailRequestDtoCopyWithImpl;
@useResult
$Res call({
 String email, String code, bool joinWaitlist
});




}
/// @nodoc
class _$VerifyEmailRequestDtoCopyWithImpl<$Res>
    implements $VerifyEmailRequestDtoCopyWith<$Res> {
  _$VerifyEmailRequestDtoCopyWithImpl(this._self, this._then);

  final VerifyEmailRequestDto _self;
  final $Res Function(VerifyEmailRequestDto) _then;

/// Create a copy of VerifyEmailRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? code = null,Object? joinWaitlist = null,}) {
  return _then(VerifyEmailRequestDto(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinWaitlist: null == joinWaitlist ? _self.joinWaitlist : joinWaitlist // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VerifyEmailRequestDto].
extension VerifyEmailRequestDtoPatterns on VerifyEmailRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerifyEmailRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerifyEmailRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerifyEmailRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerifyEmailRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  String code,  bool joinWaitlist)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerifyEmailRequestDto() when $default != null:
return $default(_that.email,_that.code,_that.joinWaitlist);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  String code,  bool joinWaitlist)  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailRequestDto():
return $default(_that.email,_that.code,_that.joinWaitlist);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  String code,  bool joinWaitlist)?  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailRequestDto() when $default != null:
return $default(_that.email,_that.code,_that.joinWaitlist);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerifyEmailRequestDto implements VerifyEmailRequestDto {
  const _VerifyEmailRequestDto({required this.email, required this.code, this.joinWaitlist = false});
  factory _VerifyEmailRequestDto.fromJson(Map<String, dynamic> json) => _$VerifyEmailRequestDtoFromJson(json);

@override final  String email;
@override final  String code;
@override@JsonKey() final  bool joinWaitlist;

/// Create a copy of VerifyEmailRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerifyEmailRequestDtoCopyWith<_VerifyEmailRequestDto> get copyWith => __$VerifyEmailRequestDtoCopyWithImpl<_VerifyEmailRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerifyEmailRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerifyEmailRequestDto&&(identical(other.email, email) || other.email == email)&&(identical(other.code, code) || other.code == code)&&(identical(other.joinWaitlist, joinWaitlist) || other.joinWaitlist == joinWaitlist));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,email,code,joinWaitlist);
}

@override
String toString() {
    return 'VerifyEmailRequestDto(email: $email, code: $code, joinWaitlist: $joinWaitlist)';
}


}

/// @nodoc
abstract mixin class _$VerifyEmailRequestDtoCopyWith<$Res> implements $VerifyEmailRequestDtoCopyWith<$Res> {
  factory _$VerifyEmailRequestDtoCopyWith(_VerifyEmailRequestDto value, $Res Function(_VerifyEmailRequestDto) _then) = __$VerifyEmailRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String email, String code, bool joinWaitlist
});




}
/// @nodoc
class __$VerifyEmailRequestDtoCopyWithImpl<$Res>
    implements _$VerifyEmailRequestDtoCopyWith<$Res> {
  __$VerifyEmailRequestDtoCopyWithImpl(this._self, this._then);

  final _VerifyEmailRequestDto _self;
  final $Res Function(_VerifyEmailRequestDto) _then;

/// Create a copy of VerifyEmailRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? code = null,Object? joinWaitlist = null,}) {
  return _then(_VerifyEmailRequestDto(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinWaitlist: null == joinWaitlist ? _self.joinWaitlist : joinWaitlist // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$VerifyEmailResponseDto {

 String get status; String? get accessToken; int? get waitlistPosition;
/// Create a copy of VerifyEmailResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyEmailResponseDtoCopyWith<VerifyEmailResponseDto> get copyWith => _$VerifyEmailResponseDtoCopyWithImpl<VerifyEmailResponseDto>(this as VerifyEmailResponseDto, _$identity);

  /// Serializes this VerifyEmailResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerifyEmailResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyEmailResponseDto&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.waitlistPosition, _this.waitlistPosition) || other.waitlistPosition == _this.waitlistPosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerifyEmailResponseDto;
  return Object.hash(runtimeType,_this.status,_this.accessToken,_this.waitlistPosition);
}

@override
String toString() {
  final _this = this as VerifyEmailResponseDto;
  return 'VerifyEmailResponseDto(status: ${_this.status}, accessToken: ${_this.accessToken}, waitlistPosition: ${_this.waitlistPosition})';
}


}

/// @nodoc
abstract mixin class $VerifyEmailResponseDtoCopyWith<$Res>  {
  factory $VerifyEmailResponseDtoCopyWith(VerifyEmailResponseDto value, $Res Function(VerifyEmailResponseDto) _then) = _$VerifyEmailResponseDtoCopyWithImpl;
@useResult
$Res call({
 String status, String? accessToken, int? waitlistPosition
});




}
/// @nodoc
class _$VerifyEmailResponseDtoCopyWithImpl<$Res>
    implements $VerifyEmailResponseDtoCopyWith<$Res> {
  _$VerifyEmailResponseDtoCopyWithImpl(this._self, this._then);

  final VerifyEmailResponseDto _self;
  final $Res Function(VerifyEmailResponseDto) _then;

/// Create a copy of VerifyEmailResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? accessToken = freezed,Object? waitlistPosition = freezed,}) {
  return _then(VerifyEmailResponseDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,accessToken: freezed == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String?,waitlistPosition: freezed == waitlistPosition ? _self.waitlistPosition : waitlistPosition // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VerifyEmailResponseDto].
extension VerifyEmailResponseDtoPatterns on VerifyEmailResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerifyEmailResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerifyEmailResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerifyEmailResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerifyEmailResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _VerifyEmailResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String? accessToken,  int? waitlistPosition)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerifyEmailResponseDto() when $default != null:
return $default(_that.status,_that.accessToken,_that.waitlistPosition);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String? accessToken,  int? waitlistPosition)  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailResponseDto():
return $default(_that.status,_that.accessToken,_that.waitlistPosition);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String? accessToken,  int? waitlistPosition)?  $default,) {final _that = this;
switch (_that) {
case _VerifyEmailResponseDto() when $default != null:
return $default(_that.status,_that.accessToken,_that.waitlistPosition);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerifyEmailResponseDto implements VerifyEmailResponseDto {
  const _VerifyEmailResponseDto({required this.status, this.accessToken, this.waitlistPosition});
  factory _VerifyEmailResponseDto.fromJson(Map<String, dynamic> json) => _$VerifyEmailResponseDtoFromJson(json);

@override final  String status;
@override final  String? accessToken;
@override final  int? waitlistPosition;

/// Create a copy of VerifyEmailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerifyEmailResponseDtoCopyWith<_VerifyEmailResponseDto> get copyWith => __$VerifyEmailResponseDtoCopyWithImpl<_VerifyEmailResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerifyEmailResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerifyEmailResponseDto&&(identical(other.status, status) || other.status == status)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.waitlistPosition, waitlistPosition) || other.waitlistPosition == waitlistPosition));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,accessToken,waitlistPosition);
}

@override
String toString() {
    return 'VerifyEmailResponseDto(status: $status, accessToken: $accessToken, waitlistPosition: $waitlistPosition)';
}


}

/// @nodoc
abstract mixin class _$VerifyEmailResponseDtoCopyWith<$Res> implements $VerifyEmailResponseDtoCopyWith<$Res> {
  factory _$VerifyEmailResponseDtoCopyWith(_VerifyEmailResponseDto value, $Res Function(_VerifyEmailResponseDto) _then) = __$VerifyEmailResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String status, String? accessToken, int? waitlistPosition
});




}
/// @nodoc
class __$VerifyEmailResponseDtoCopyWithImpl<$Res>
    implements _$VerifyEmailResponseDtoCopyWith<$Res> {
  __$VerifyEmailResponseDtoCopyWithImpl(this._self, this._then);

  final _VerifyEmailResponseDto _self;
  final $Res Function(_VerifyEmailResponseDto) _then;

/// Create a copy of VerifyEmailResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? accessToken = freezed,Object? waitlistPosition = freezed,}) {
  return _then(_VerifyEmailResponseDto(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,accessToken: freezed == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String?,waitlistPosition: freezed == waitlistPosition ? _self.waitlistPosition : waitlistPosition // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ResendCodeRequestDto {

 String get email;
/// Create a copy of ResendCodeRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResendCodeRequestDtoCopyWith<ResendCodeRequestDto> get copyWith => _$ResendCodeRequestDtoCopyWithImpl<ResendCodeRequestDto>(this as ResendCodeRequestDto, _$identity);

  /// Serializes this ResendCodeRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResendCodeRequestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResendCodeRequestDto&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResendCodeRequestDto;
  return Object.hash(runtimeType,_this.email);
}

@override
String toString() {
  final _this = this as ResendCodeRequestDto;
  return 'ResendCodeRequestDto(email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $ResendCodeRequestDtoCopyWith<$Res>  {
  factory $ResendCodeRequestDtoCopyWith(ResendCodeRequestDto value, $Res Function(ResendCodeRequestDto) _then) = _$ResendCodeRequestDtoCopyWithImpl;
@useResult
$Res call({
 String email
});




}
/// @nodoc
class _$ResendCodeRequestDtoCopyWithImpl<$Res>
    implements $ResendCodeRequestDtoCopyWith<$Res> {
  _$ResendCodeRequestDtoCopyWithImpl(this._self, this._then);

  final ResendCodeRequestDto _self;
  final $Res Function(ResendCodeRequestDto) _then;

/// Create a copy of ResendCodeRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,}) {
  return _then(ResendCodeRequestDto(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ResendCodeRequestDto].
extension ResendCodeRequestDtoPatterns on ResendCodeRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResendCodeRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResendCodeRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResendCodeRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _ResendCodeRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResendCodeRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _ResendCodeRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResendCodeRequestDto() when $default != null:
return $default(_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email)  $default,) {final _that = this;
switch (_that) {
case _ResendCodeRequestDto():
return $default(_that.email);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email)?  $default,) {final _that = this;
switch (_that) {
case _ResendCodeRequestDto() when $default != null:
return $default(_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResendCodeRequestDto implements ResendCodeRequestDto {
  const _ResendCodeRequestDto({required this.email});
  factory _ResendCodeRequestDto.fromJson(Map<String, dynamic> json) => _$ResendCodeRequestDtoFromJson(json);

@override final  String email;

/// Create a copy of ResendCodeRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResendCodeRequestDtoCopyWith<_ResendCodeRequestDto> get copyWith => __$ResendCodeRequestDtoCopyWithImpl<_ResendCodeRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResendCodeRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResendCodeRequestDto&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,email);
}

@override
String toString() {
    return 'ResendCodeRequestDto(email: $email)';
}


}

/// @nodoc
abstract mixin class _$ResendCodeRequestDtoCopyWith<$Res> implements $ResendCodeRequestDtoCopyWith<$Res> {
  factory _$ResendCodeRequestDtoCopyWith(_ResendCodeRequestDto value, $Res Function(_ResendCodeRequestDto) _then) = __$ResendCodeRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String email
});




}
/// @nodoc
class __$ResendCodeRequestDtoCopyWithImpl<$Res>
    implements _$ResendCodeRequestDtoCopyWith<$Res> {
  __$ResendCodeRequestDtoCopyWithImpl(this._self, this._then);

  final _ResendCodeRequestDto _self;
  final $Res Function(_ResendCodeRequestDto) _then;

/// Create a copy of ResendCodeRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,}) {
  return _then(_ResendCodeRequestDto(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
