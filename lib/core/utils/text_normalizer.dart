const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', //
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y', //
  'œ': 'oe', 'æ': 'ae', '’': "'",
};

/// Minuscules sans accents : « Élodie » se retrouve en tapant « elodie ».
String normalizeForSearch(String text) => text
    .toLowerCase()
    .split('')
    .map((c) => _accents[c] ?? c)
    .join()
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
