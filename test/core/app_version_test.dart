import 'package:authora/core/app_version.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  setUp(resetAppVersionCache);

  test('reads the version from the installed package', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Authora',
      packageName: 'np.com.abhishekd.authora',
      version: '9.9.9',
      buildNumber: '42',
      buildSignature: 'test-signature',
    );

    expect(await appVersion, '9.9.9');
    expect(await loadAppVersion(), '9.9.9');
  });
}
