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
  test(
    'rejects non-TOTP URIs',
    () => expect(
      () => service.parseUri('https://example.com'),
      throwsFormatException,
    ),
  );
}
