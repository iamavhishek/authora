import 'dart:typed_data';

import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

class StressSecureStorage extends Mock implements FlutterSecureStorage {}

FlutterSecureStorage stressStorage(Map<String, String> data) {
  final storage = StressSecureStorage();
  when(() => storage.read(key: any(named: 'key')))
      .thenAnswer((call) async => data[call.namedArguments[#key]]);
  when(() => storage.containsKey(key: any(named: 'key')))
      .thenAnswer((call) async => data.containsKey(call.namedArguments[#key]));
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((call) async {
    data[call.namedArguments[#key] as String] =
        call.namedArguments[#value] as String;
  });
  when(() => storage.delete(key: any(named: 'key'))).thenAnswer((call) async {
    data.remove(call.namedArguments[#key]);
  });
  return storage;
}

String stressQrUri(int index) {
  final bytes = Uint8List.fromList(
    List.generate(64, (offset) => (index * 17 + offset * 23) % 256),
  );
  final hotp = index % 5 == 0;
  final issuer = [
    'GitHub',
    'Google',
    'Microsoft',
    'Amazon',
    'Dropbox',
    'GitLab',
    'Proton',
    'Discord',
  ][index % 8];
  return Uri(
    scheme: 'otpauth',
    host: hotp ? 'hotp' : 'totp',
    path: '$issuer:stress-${index.toString().padLeft(3, '0')}@example.test',
    queryParameters: {
      'secret': Base32Codec.encode(bytes, pad: false),
      'issuer': issuer,
      'algorithm': ['SHA1', 'SHA256', 'SHA512'][index % 3],
      'digits': index.isEven ? '6' : '8',
      if (hotp)
        'counter': '$index'
      else
        'period': ['30', '60', '90'][index % 3],
    },
  ).toString();
}
