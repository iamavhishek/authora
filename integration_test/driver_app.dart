import 'package:flutter/widgets.dart';
import 'package:flutter_driver/driver_extension.dart';

import 'support/test_app.dart';

Future<void> main() async {
  enableFlutterDriverExtension();
  WidgetsFlutterBinding.ensureInitialized();
  final harness = TestAppHarness();
  await harness.initialize();
  runApp(harness.app);
}
