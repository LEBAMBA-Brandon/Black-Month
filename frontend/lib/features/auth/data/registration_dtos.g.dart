// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registration_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterRequestDto _$RegisterRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_RegisterRequestDto',
  json,
  ($checkedConvert) {
    final val = _RegisterRequestDto(
      firstName: $checkedConvert('first_name', (v) => v as String),
      lastName: $checkedConvert('last_name', (v) => v as String),
      email: $checkedConvert('email', (v) => v as String),
      password: $checkedConvert('password', (v) => v as String),
      phone: $checkedConvert('phone', (v) => v as String?),
      organization: $checkedConvert('organization', (v) => v as String?),
      ageGroup: $checkedConvert('age_group', (v) => v as String),
      acceptTerms: $checkedConvert('accept_terms', (v) => v as bool),
      parentalConsent: $checkedConvert('parental_consent', (v) => v as bool),
      termsVersion: $checkedConvert('terms_version', (v) => v as String),
      turnstileToken: $checkedConvert('turnstile_token', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {
    'firstName': 'first_name',
    'lastName': 'last_name',
    'ageGroup': 'age_group',
    'acceptTerms': 'accept_terms',
    'parentalConsent': 'parental_consent',
    'termsVersion': 'terms_version',
    'turnstileToken': 'turnstile_token',
  },
);

Map<String, dynamic> _$RegisterRequestDtoToJson(_RegisterRequestDto instance) =>
    <String, dynamic>{
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'email': instance.email,
      'password': instance.password,
      'phone': instance.phone,
      'organization': instance.organization,
      'age_group': instance.ageGroup,
      'accept_terms': instance.acceptTerms,
      'parental_consent': instance.parentalConsent,
      'terms_version': instance.termsVersion,
      'turnstile_token': instance.turnstileToken,
    };

_CodeSentDto _$CodeSentDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_CodeSentDto', json, ($checkedConvert) {
      final val = _CodeSentDto(
        message: $checkedConvert(
          'message',
          (v) => v as String? ?? 'Si ce compte existe, un email a été envoyé.',
        ),
        resendAvailableIn: $checkedConvert(
          'resend_available_in',
          (v) => (v as num?)?.toInt() ?? 60,
        ),
      );
      return val;
    }, fieldKeyMap: const {'resendAvailableIn': 'resend_available_in'});

Map<String, dynamic> _$CodeSentDtoToJson(_CodeSentDto instance) =>
    <String, dynamic>{
      'message': instance.message,
      'resend_available_in': instance.resendAvailableIn,
    };

_VerifyEmailRequestDto _$VerifyEmailRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_VerifyEmailRequestDto', json, ($checkedConvert) {
  final val = _VerifyEmailRequestDto(
    email: $checkedConvert('email', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    joinWaitlist: $checkedConvert('join_waitlist', (v) => v as bool? ?? false),
  );
  return val;
}, fieldKeyMap: const {'joinWaitlist': 'join_waitlist'});

Map<String, dynamic> _$VerifyEmailRequestDtoToJson(
  _VerifyEmailRequestDto instance,
) => <String, dynamic>{
  'email': instance.email,
  'code': instance.code,
  'join_waitlist': instance.joinWaitlist,
};

_VerifyEmailResponseDto _$VerifyEmailResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  '_VerifyEmailResponseDto',
  json,
  ($checkedConvert) {
    final val = _VerifyEmailResponseDto(
      status: $checkedConvert('status', (v) => v as String),
      accessToken: $checkedConvert('access_token', (v) => v as String?),
      waitlistPosition: $checkedConvert(
        'waitlist_position',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'accessToken': 'access_token',
    'waitlistPosition': 'waitlist_position',
  },
);

Map<String, dynamic> _$VerifyEmailResponseDtoToJson(
  _VerifyEmailResponseDto instance,
) => <String, dynamic>{
  'status': instance.status,
  'access_token': instance.accessToken,
  'waitlist_position': instance.waitlistPosition,
};

_ResendCodeRequestDto _$ResendCodeRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_ResendCodeRequestDto', json, ($checkedConvert) {
  final val = _ResendCodeRequestDto(
    email: $checkedConvert('email', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ResendCodeRequestDtoToJson(
  _ResendCodeRequestDto instance,
) => <String, dynamic>{'email': instance.email};
