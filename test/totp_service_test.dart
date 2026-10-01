import 'package:auth_app/data/services/totp_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = TotpService();
  test('parses a standard otpauth URI', () {
    final account = service.parseUri(
      'otpauth://totp/GitHub:dev@example.com?secret=JBSWY3DPEHPK3PXP&issuer=GitHub',
    );
    expect(account.issuer, 'GitHub');
    expect(account.label, 'dev@example.com');
    expect(account.digits, 6);
  });

  test('supports the 2FAS short test secret', () {
    final account = service.parseUri(
      'otpauth://totp/2FAS:Test%20token?secret=2FASTEST&issuer=2FAS',
    );

    expect(account.secret, '2FASTEST');
    expect(account.issuer, '2FAS');
    expect(account.label, 'Test token');
    expect(
      service.generate(account, DateTime.fromMillisecondsSinceEpoch(0)),
      '154007',
    );
  });
  test(
    'rejects non-TOTP URIs',
    () => expect(
      () => service.parseUri('https://example.com'),
      throwsFormatException,
    ),
  );

  test('rejects malformed setup keys before they are stored', () {
    expect(
      () => service.parseUri(
        'otpauth://totp/Example:user?secret=NOT-BASE32&issuer=Example',
      ),
      throwsFormatException,
    );
  });

  test('rejects unsafe periods and unsupported algorithms', () {
    expect(
      () => service.parseUri(
        'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&period=0',
      ),
      throwsFormatException,
    );
    expect(
      () => service.parseUri(
        'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&algorithm=MD5',
      ),
      throwsFormatException,
    );
  });

  test('sensitive models do not include secrets in toString', () {
    final account = service.parseUri(
      'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example',
    );
    expect(account.toString(), isNot(contains('JBSWY3DPEHPK3PXP')));
  });
}
