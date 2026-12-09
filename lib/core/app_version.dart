import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<String>? _cached;

/// Reads the human-visible app version (without the build number) from the
/// installed platform bundle.
Future<String> loadAppVersion() async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (error) {
    debugPrint('Could not read the app version: $error');
    return '';
  }
}

/// Cached app version used by widgets so the platform is read only once.
Future<String> get appVersion => _cached ??= loadAppVersion();

@visibleForTesting
void resetAppVersionCache() => _cached = null;
