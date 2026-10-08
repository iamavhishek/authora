/// Colors packaged as alternate mobile launcher icons.
class LauncherIconPalette {
  static const colors = <String, int>{
    'emerald': 0xFF0B8F64,
    'mint': 0xFF16A394,
    'cyan': 0xFF0891B2,
    'ocean': 0xFF1479E8,
    'indigo': 0xFF4F46E5,
    'violet': 0xFF7557D3,
    'purple': 0xFF9333EA,
    'magenta': 0xFFC026D3,
    'sunset': 0xFFE96832,
    'amber': 0xFFD97706,
    'rose': 0xFFD94B73,
    'crimson': 0xFFDC3F4D,
    'forest': 0xFF38734A,
    'olive': 0xFF707B32,
    'lime': 0xFF70A52B,
    'turquoise': 0xFF008A87,
    'sky': 0xFF2588C5,
    'navy': 0xFF35558B,
    'lavender': 0xFF8770B3,
    'coral': 0xFFD65B50,
    'copper': 0xFFA86B43,
    'slate': 0xFF64748B,
  };

  static String resolve(String accent, int? deviceAccent) {
    if (accent != 'system' || deviceAccent == null) {
      return colors.containsKey(accent) ? accent : 'emerald';
    }
    int distance(int color) {
      var result = 0;
      for (final shift in [16, 8, 0]) {
        final delta =
            ((color >> shift) & 255) - ((deviceAccent >> shift) & 255);
        result += delta * delta;
      }
      return result;
    }

    return colors.entries
        .reduce(
          (a, b) => distance(a.value) <= distance(b.value) ? a : b,
        )
        .key;
  }
}
