// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MeDto _$MeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_MeDto',
  json,
  ($checkedConvert) {
    final val = _MeDto(
      id: $checkedConvert('id', (v) => v as String),
      firstName: $checkedConvert('first_name', (v) => v as String),
      lastName: $checkedConvert('last_name', (v) => v as String),
      displayName: $checkedConvert('display_name', (v) => v as String?),
      emailMasked: $checkedConvert('email_masked', (v) => v as String),
      role: $checkedConvert('role', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {
    'firstName': 'first_name',
    'lastName': 'last_name',
    'displayName': 'display_name',
    'emailMasked': 'email_masked',
  },
);

Map<String, dynamic> _$MeDtoToJson(_MeDto instance) => <String, dynamic>{
  'id': instance.id,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'display_name': instance.displayName,
  'email_masked': instance.emailMasked,
  'role': instance.role,
};

_AccessTokenDto _$AccessTokenDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      '_AccessTokenDto',
      json,
      ($checkedConvert) {
        final val = _AccessTokenDto(
          accessToken: $checkedConvert('access_token', (v) => v as String),
          tokenType: $checkedConvert(
            'token_type',
            (v) => v as String? ?? 'bearer',
          ),
          expiresIn: $checkedConvert(
            'expires_in',
            (v) => (v as num?)?.toInt() ?? 900,
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'accessToken': 'access_token',
        'tokenType': 'token_type',
        'expiresIn': 'expires_in',
      },
    );

Map<String, dynamic> _$AccessTokenDtoToJson(_AccessTokenDto instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'token_type': instance.tokenType,
      'expires_in': instance.expiresIn,
    };

_LoginRequestDto _$LoginRequestDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_LoginRequestDto', json, ($checkedConvert) {
      final val = _LoginRequestDto(
        email: $checkedConvert('email', (v) => v as String),
        password: $checkedConvert('password', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoginRequestDtoToJson(_LoginRequestDto instance) =>
    <String, dynamic>{'email': instance.email, 'password': instance.password};
