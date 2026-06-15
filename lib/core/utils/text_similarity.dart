class TextSimilarity {
  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9\s']"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static int score(String expected, String actual) {
    final normalizedExpected = normalize(expected);
    final normalizedActual = normalize(actual);
    if (normalizedExpected.isEmpty || normalizedActual.isEmpty) {
      return 0;
    }
    if (normalizedExpected == normalizedActual) {
      return 100;
    }

    final expectedWords = normalizedExpected.split(' ').toSet();
    final actualWords = normalizedActual.split(' ').toSet();
    final sharedWords = expectedWords.intersection(actualWords).length;
    final wordScore = sharedWords / expectedWords.length;
    final distanceScore =
        1 -
        (_levenshtein(normalizedExpected, normalizedActual) /
            normalizedExpected.length);
    final blended =
        ((wordScore * 0.65) + (distanceScore.clamp(0, 1) * 0.35)) * 100;
    return blended.round().clamp(0, 100);
  }

  static int _levenshtein(String a, String b) {
    if (a == b) {
      return 0;
    }
    if (a.isEmpty) {
      return b.length;
    }
    if (b.isEmpty) {
      return a.length;
    }

    var previous = List<int>.generate(b.length + 1, (index) => index);
    for (var i = 0; i < a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0);
      current[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        final insert = current[j] + 1;
        final delete = previous[j + 1] + 1;
        final replace = previous[j] + (a[i] == b[j] ? 0 : 1);
        current[j + 1] = [
          insert,
          delete,
          replace,
        ].reduce((x, y) => x < y ? x : y);
      }
      previous = current;
    }
    return previous[b.length];
  }
}
