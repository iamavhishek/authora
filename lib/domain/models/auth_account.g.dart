// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthAccount _$AuthAccountFromJson(Map<String, dynamic> json) => _AuthAccount(
  id: json['id'] as String,
  issuer: json['issuer'] as String,
  label: json['label'] as String,
  secret: json['secret'] as String,
  digits: (json['digits'] as num?)?.toInt() ?? 6,
  period: (json['period'] as num?)?.toInt() ?? 30,
  algorithm: json['algorithm'] as String? ?? 'SHA1',
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
);

Map<String, dynamic> _$AuthAccountToJson(_AuthAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'issuer': instance.issuer,
      'label': instance.label,
      'secret': instance.secret,
      'digits': instance.digits,
      'period': instance.period,
      'algorithm': instance.algorithm,
      'deletedAt': instance.deletedAt?.toIso8601String(),
    };
