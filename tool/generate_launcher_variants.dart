// Run: dart run tool/generate_launcher_variants.dart
// Run flutter_launcher_icons first after changing the logo source PNGs.
import 'dart:convert';
import 'dart:io';

import 'package:auth_app/core/branding/launcher_icon_palette.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  try {
    final root = p.dirname(p.dirname(p.fromUri(Platform.script)));
    generateVariants(root);
    stdout.writeln(
      'Generated ${LauncherIconPalette.colors.length} accent variants '
      'for Android and iOS.',
    );
  } catch (error) {
    stderr.writeln('Could not generate launcher icons: $error');
    exitCode = 1;
  }
}

void generateVariants(String root) {
  final sourceFile = File(
    p.join(root, 'assets', 'branding', 'tokn-foreground.png'),
  );
  final source = img.decodePng(sourceFile.readAsBytesSync());
  if (source == null || source.width != 1024 || source.height != 1024) {
    throw const FormatException('Expected a 1024 × 1024 foreground PNG.');
  }
  final res = p.join(root, 'android', 'app', 'src', 'main', 'res');
  final catalog = p.join(root, 'ios', 'Runner', 'Assets.xcassets');
  final templateFile = File(
    p.join(catalog, 'AppIcon.appiconset', 'Contents.json'),
  );
  final template =
      jsonDecode(templateFile.readAsStringSync()) as Map<String, dynamic>;
  final icons = (template['images'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .where((icon) => icon.containsKey('filename'))
      .map(
        (icon) => (
          filename: icon['filename'] as String,
          size:
              (double.parse((icon['size'] as String).split('x').first) *
                      double.parse(
                        (icon['scale'] as String).replaceAll('x', ''),
                      ))
                  .round(),
        ),
      )
      .toList();
  final manifest = File(
    p.join(root, 'android', 'app', 'src', 'main', 'AndroidManifest.xml'),
  );
  final project = File(
    p.join(root, 'ios', 'Runner.xcodeproj', 'project.pbxproj'),
  );
  // Validate both configuration files before writing any generated assets.
  final manifestText = updateManifest(manifest.readAsStringSync());
  final projectText = updateProject(project.readAsStringSync());
  final classicMask = img.copyCrop(
    img.copyResize(
      source,
      width: 1280,
      height: 1280,
      interpolation: img.Interpolation.cubic,
    ),
    x: 128,
    y: 128,
    width: 1024,
    height: 1024,
  );
  for (final entry in LauncherIconPalette.colors.entries) {
    final name = entry.key;
    final color = entry.value;
    final r = (color >> 16) & 255;
    final g = (color >> 8) & 255;
    final b = color & 255;
    final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
    final opaque = img.Image(width: 1024, height: 1024);
    for (var y = 0; y < 1024; y++) {
      for (var x = 0; x < 1024; x++) {
        foreground.setPixelRgba(x, y, r, g, b, source.getPixel(x, y).a);
        final alpha = classicMask.getPixel(x, y).a / 255;
        opaque.setPixelRgb(
          x,
          y,
          (r * alpha + 245 * (1 - alpha)).round(),
          (g * alpha + 248 * (1 - alpha)).round(),
          (b * alpha + 246 * (1 - alpha)).round(),
        );
      }
    }
    for (final (density, size, foregroundSize) in const [
      ('mdpi', 48, 108),
      ('hdpi', 72, 162),
      ('xhdpi', 96, 216),
      ('xxhdpi', 144, 324),
      ('xxxhdpi', 192, 432),
    ]) {
      writePng(
        p.join(res, 'mipmap-$density', 'ic_launcher_$name.png'),
        opaque,
        size,
      );
      writePng(
        p.join(res, 'drawable-$density', 'ic_launcher_${name}_foreground.png'),
        foreground,
        foregroundSize,
      );
    }
    writeText(
      p.join(res, 'mipmap-anydpi-v26', 'ic_launcher_$name.xml'),
      '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_${name}_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
''',
    );
    final folder = p.join(catalog, 'Tokn_$name.appiconset');
    writeText(
      p.join(folder, 'Contents.json'),
      '${const JsonEncoder.withIndent('  ').convert(template)}\n',
    );
    final resized = <int, List<int>>{};
    for (final icon in icons) {
      final bytes = resized.putIfAbsent(
        icon.size,
        () => pngBytes(opaque, icon.size),
      );
      File(p.join(folder, icon.filename)).writeAsBytesSync(bytes);
    }
  }
  manifest.writeAsStringSync(manifestText);
  project.writeAsStringSync(projectText);
}

List<int> pngBytes(img.Image source, int size) => img.encodePng(
  source.width == size && source.height == size
      ? source
      : img.copyResize(
          source,
          width: size,
          height: size,
          interpolation: img.Interpolation.average,
        ),
);

void writePng(String path, img.Image source, int size) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(pngBytes(source, size));
}

void writeText(String path, String text) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(text);
}

String updateManifest(String original) {
  final text = original.replaceAll(
    RegExp(
      r'\s*<!-- BEGIN TOKN LAUNCHER ALIASES -->.*?<!-- END TOKN LAUNCHER ALIASES -->',
      dotAll: true,
    ),
    '',
  );
  final activityEnd = text.indexOf('</activity>');
  if (activityEnd < 0) {
    throw const FormatException('Android activity not found.');
  }
  final head = text
      .substring(0, activityEnd)
      .replaceAll(
        RegExp(
          r'\s*<intent-filter>\s*<action android:name="android.intent.action.MAIN"\s*/>\s*<category android:name="android.intent.category.LAUNCHER"\s*/>\s*</intent-filter>',
        ),
        '',
      );
  final aliases = StringBuffer(
    '\n        <!-- BEGIN TOKN LAUNCHER ALIASES -->\n',
  );
  for (final name in ['default', ...LauncherIconPalette.colors.keys]) {
    final icon = name == 'default' ? 'ic_launcher' : 'ic_launcher_$name';
    final title = '${name[0].toUpperCase()}${name.substring(1)}';
    aliases.write('''        <activity-alias android:name=".Launcher$title"
            android:targetActivity=".MainActivity" android:exported="true"
            android:enabled="${name == 'default'}" android:icon="@mipmap/$icon" android:label="Tokn">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity-alias>
''');
  }
  aliases.write('        <!-- END TOKN LAUNCHER ALIASES -->');
  return '$head${text.substring(activityEnd)}'.replaceFirst(
    '</activity>',
    '</activity>$aliases',
  );
}

String updateProject(String original) {
  const marker = 'ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;';
  if (!original.contains(marker)) {
    throw const FormatException('iOS AppIcon build setting not found.');
  }
  final text = original.replaceAll(
    RegExp(
      r'^[\t ]*ASSETCATALOG_COMPILER_(?:ALTERNATE_APPICON_NAMES|INCLUDE_ALL_APPICON_ASSETS) = .*?;\r?\n',
      multiLine: true,
    ),
    '',
  );
  final names = LauncherIconPalette.colors.keys
      .map((name) => 'Tokn_$name')
      .join(' ');
  return text.replaceAll(
    marker,
    '$marker\n'
    '\t\t\t\tASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = "$names";\n'
    '\t\t\t\tASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES;',
  );
}
