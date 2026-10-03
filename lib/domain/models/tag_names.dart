abstract final class TagNames {
  static List<String> normalize(Iterable<String> tags) {
    final seen = <String>{};
    return [
      for (final tag in tags.map((value) => value.trim()))
        if (tag.isNotEmpty && seen.add(tag.toLowerCase())) tag,
    ];
  }
}
