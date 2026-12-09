// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'registration.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RegistrationForm {

 String get firstName; String get lastName; String get email; String get password; String? get phone; String? get organization; AgeGroup get ageGroup; bool get acceptTerms; bool get parentalConsent; String get turnstileToken;
/// Create a copy of RegistrationForm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegistrationFormCopyWith<RegistrationForm> get copyWith => _$RegistrationFormCopyWithImpl<RegistrationForm>(this as RegistrationForm, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RegistrationForm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegistrationForm&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.organization, _this.organization) || other.organization == _this.organization)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup)&&(identical(other.acceptTerms, _this.acceptTerms) || other.acceptTerms == _this.acceptTerms)&&(identical(other.parentalConsent, _this.parentalConsent) || other.parentalConsent == _this.parentalConsent)&&(identical(other.turnstileToken, _this.turnstileToken) || other.turnstileToken == _this.turnstileToken));
}


@override
int get hashCode {
  final _this = this as RegistrationForm;
  return Object.hash(runtimeType,_this.firstName,_this.lastName,_this.email,_this.password,_this.phone,_this.organization,_this.ageGroup,_this.acceptTerms,_this.parentalConsent,_this.turnstileToken);
}

@override
String toString() {
  final _this = this as RegistrationForm;
  return 'RegistrationForm(firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, password: ${_this.password}, phone: ${_this.phone}, organization: ${_this.organization}, ageGroup: ${_this.ageGroup}, acceptTerms: ${_this.acceptTerms}, parentalConsent: ${_this.parentalConsent}, turnstileToken: ${_this.turnstileToken})';
}


}

/// @nodoc
abstract mixin class $RegistrationFormCopyWith<$Res>  {
  factory $RegistrationFormCopyWith(RegistrationForm value, $Res Function(RegistrationForm) _then) = _$RegistrationFormCopyWithImpl;
@useResult
$Res call({
 String firstName, String lastName, String email, String password, String? phone, String? organization, AgeGroup ageGroup, bool acceptTerms, bool parentalConsent, String turnstileToken
});




}
/// @nodoc
class _$RegistrationFormCopyWithImpl<$Res>
    implements $RegistrationFormCopyWith<$Res> {
  _$RegistrationFormCopyWithImpl(this._self, this._then);

  final RegistrationForm _self;
  final $Res Function(RegistrationForm) _then;

/// Create a copy of RegistrationForm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? password = null,Object? phone = freezed,Object? organization = freezed,Object? ageGroup = null,Object? acceptTerms = null,Object? parentalConsent = null,Object? turnstileToken = null,}) {
  return _then(RegistrationForm(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AgeGroup,acceptTerms: null == acceptTerms ? _self.acceptTerms : acceptTerms // ignore: cast_nullable_to_non_nullable
as bool,parentalConsent: null == parentalConsent ? _self.parentalConsent : parentalConsent // ignore: cast_nullable_to_non_nullable
as bool,turnstileToken: null == turnstileToken ? _self.turnstileToken : turnstileToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RegistrationForm].
extension RegistrationFormPatterns on RegistrationForm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegistrationForm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegistrationForm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegistrationForm value)  $default,){
final _that = this;
switch (_that) {
case _RegistrationForm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegistrationForm value)?  $default,){
final _that = this;
switch (_that) {
case _RegistrationForm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  AgeGroup ageGroup,  bool acceptTerms,  bool parentalConsent,  String turnstileToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegistrationForm() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.turnstileToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  AgeGroup ageGroup,  bool acceptTerms,  bool parentalConsent,  String turnstileToken)  $default,) {final _that = this;
switch (_that) {
case _RegistrationForm():
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.turnstileToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  String lastName,  String email,  String password,  String? phone,  String? organization,  AgeGroup ageGroup,  bool acceptTerms,  bool parentalConsent,  String turnstileToken)?  $default,) {final _that = this;
switch (_that) {
case _RegistrationForm() when $default != null:
return $default(_that.firstName,_that.lastName,_that.email,_that.password,_that.phone,_that.organization,_that.ageGroup,_that.acceptTerms,_that.parentalConsent,_that.turnstileToken);case _:
  return null;

}
}

}

/// @nodoc


class _RegistrationForm implements RegistrationForm {
  const _RegistrationForm({required this.firstName, required this.lastName, required this.email, required this.password, this.phone, this.organization, required this.ageGroup, required this.acceptTerms, this.parentalConsent = false, required this.turnstileToken});
  

@override final  String firstName;
@override final  String lastName;
@override final  String email;
@override final  String password;
@override final  String? phone;
@override final  String? organization;
@override final  AgeGroup ageGroup;
@override final  bool acceptTerms;
@override@JsonKey() final  bool parentalConsent;
@override final  String turnstileToken;

/// Create a copy of RegistrationForm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegistrationFormCopyWith<_RegistrationForm> get copyWith => __$RegistrationFormCopyWithImpl<_RegistrationForm>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegistrationForm&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.password, password) || other.password == password)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.organization, organization) || other.organization == organization)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup)&&(identical(other.acceptTerms, acceptTerms) || other.acceptTerms == acceptTerms)&&(identical(other.parentalConsent, parentalConsent) || other.parentalConsent == parentalConsent)&&(identical(other.turnstileToken, turnstileToken) || other.turnstileToken == turnstileToken));
}


@override
int get hashCode {
    return Object.hash(runtimeType,firstName,lastName,email,password,phone,organization,ageGroup,acceptTerms,parentalConsent,turnstileToken);
}

@override
String toString() {
    return 'RegistrationForm(firstName: $firstName, lastName: $lastName, email: $email, password: $password, phone: $phone, organization: $organization, ageGroup: $ageGroup, acceptTerms: $acceptTerms, parentalConsent: $parentalConsent, turnstileToken: $turnstileToken)';
}


}

/// @nodoc
abstract mixin class _$RegistrationFormCopyWith<$Res> implements $RegistrationFormCopyWith<$Res> {
  factory _$RegistrationFormCopyWith(_RegistrationForm value, $Res Function(_RegistrationForm) _then) = __$RegistrationFormCopyWithImpl;
@override @useResult
$Res call({
 String firstName, String lastName, String email, String password, String? phone, String? organization, AgeGroup ageGroup, bool acceptTerms, bool parentalConsent, String turnstileToken
});




}
/// @nodoc
class __$RegistrationFormCopyWithImpl<$Res>
    implements _$RegistrationFormCopyWith<$Res> {
  __$RegistrationFormCopyWithImpl(this._self, this._then);

  final _RegistrationForm _self;
  final $Res Function(_RegistrationForm) _then;

/// Create a copy of RegistrationForm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? lastName = null,Object? email = null,Object? password = null,Object? phone = freezed,Object? organization = freezed,Object? ageGroup = null,Object? acceptTerms = null,Object? parentalConsent = null,Object? turnstileToken = null,}) {
  return _then(_RegistrationForm(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,lastName: null == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,organization: freezed == organization ? _self.organization : organization // ignore: cast_nullable_to_non_nullable
as String?,ageGroup: null == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as AgeGroup,acceptTerms: null == acceptTerms ? _self.acceptTerms : acceptTerms // ignore: cast_nullable_to_non_nullable
as bool,parentalConsent: null == parentalConsent ? _self.parentalConsent : parentalConsent // ignore: cast_nullable_to_non_nullable
as bool,turnstileToken: null == turnstileToken ? _self.turnstileToken : turnstileToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CodeSent {

 String get message;/// Délai avant de pouvoir redemander un code (60 s, F-03).
 Duration get resendAvailableIn;
/// Create a copy of CodeSent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeSentCopyWith<CodeSent> get copyWith => _$CodeSentCopyWithImpl<CodeSent>(this as CodeSent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CodeSent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeSent&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.resendAvailableIn, _this.resendAvailableIn) || other.resendAvailableIn == _this.resendAvailableIn));
}


@override
int get hashCode {
  final _this = this as CodeSent;
  return Object.hash(runtimeType,_this.message,_this.resendAvailableIn);
}

@override
String toString() {
  final _this = this as CodeSent;
  return 'CodeSent(message: ${_this.message}, resendAvailableIn: ${_this.resendAvailableIn})';
}


}

/// @nodoc
abstract mixin class $CodeSentCopyWith<$Res>  {
  factory $CodeSentCopyWith(CodeSent value, $Res Function(CodeSent) _then) = _$CodeSentCopyWithImpl;
@useResult
$Res call({
 String message, Duration resendAvailableIn
});




}
/// @nodoc
class _$CodeSentCopyWithImpl<$Res>
    implements $CodeSentCopyWith<$Res> {
  _$CodeSentCopyWithImpl(this._self, this._then);

  final CodeSent _self;
  final $Res Function(CodeSent) _then;

/// Create a copy of CodeSent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? resendAvailableIn = null,}) {
  return _then(CodeSent(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,resendAvailableIn: null == resendAvailableIn ? _self.resendAvailableIn : resendAvailableIn // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeSent].
extension CodeSentPatterns on CodeSent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeSent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeSent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeSent value)  $default,){
final _that = this;
switch (_that) {
case _CodeSent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeSent value)?  $default,){
final _that = this;
switch (_that) {
case _CodeSent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String message,  Duration resendAvailableIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeSent() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String message,  Duration resendAvailableIn)  $default,) {final _that = this;
switch (_that) {
case _CodeSent():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String message,  Duration resendAvailableIn)?  $default,) {final _that = this;
switch (_that) {
case _CodeSent() when $default != null:
return $default(_that.message,_that.resendAvailableIn);case _:
  return null;

}
}

}

/// @nodoc


class _CodeSent implements CodeSent {
  const _CodeSent({required this.message, required this.resendAvailableIn});
  

@override final  String message;
/// Délai avant de pouvoir redemander un code (60 s, F-03).
@override final  Duration resendAvailableIn;

/// Create a copy of CodeSent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeSentCopyWith<_CodeSent> get copyWith => __$CodeSentCopyWithImpl<_CodeSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeSent&&(identical(other.message, message) || other.message == message)&&(identical(other.resendAvailableIn, resendAvailableIn) || other.resendAvailableIn == resendAvailableIn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,resendAvailableIn);
}

@override
String toString() {
    return 'CodeSent(message: $message, resendAvailableIn: $resendAvailableIn)';
}


}

/// @nodoc
abstract mixin class _$CodeSentCopyWith<$Res> implements $CodeSentCopyWith<$Res> {
  factory _$CodeSentCopyWith(_CodeSent value, $Res Function(_CodeSent) _then) = __$CodeSentCopyWithImpl;
@override @useResult
$Res call({
 String message, Duration resendAvailableIn
});




}
/// @nodoc
class __$CodeSentCopyWithImpl<$Res>
    implements _$CodeSentCopyWith<$Res> {
  __$CodeSentCopyWithImpl(this._self, this._then);

  final _CodeSent _self;
  final $Res Function(_CodeSent) _then;

/// Create a copy of CodeSent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? resendAvailableIn = null,}) {
  return _then(_CodeSent(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,resendAvailableIn: null == resendAvailableIn ? _self.resendAvailableIn : resendAvailableIn // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
