import 'dart:io';

Future<void> deleteTemporaryPickedImage(String path) async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  final file = File(path);
  try {
    if (await file.exists()) await file.delete();
  } on FileSystemException {
    // Cache cleanup is best-effort; never fail account enrollment for it.
  }
}
