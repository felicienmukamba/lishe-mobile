import 'dart:convert';

/// Comparaisons tolérantes partagées par les conditions et les formules : une
/// même valeur peut être `1`, `"1"` ou `1.0` selon qu'elle vient du schéma ou
/// de la saisie.

bool isAnswered(Object? value) => switch (value) {
  null => false,
  final String v => v.trim().isNotEmpty,
  final List v => v.isNotEmpty,
  _ => true,
};

/// `3.0` -> `3`, pour que « 3 » s'affiche et se compare comme un entier.
num plainNumber(num value) =>
    value is double && value.isFinite && value == value.truncateToDouble()
    ? value.toInt()
    : value;

num? toNum(Object? value) => switch (value) {
  final num v => v.isFinite ? v : null,
  final bool v => v ? 1 : 0,
  final String v => num.tryParse(v.trim().replaceAll(',', '.')),
  _ => null,
};

bool? toBool(Object? value) => switch (value) {
  final bool v => v,
  final num v => v != 0,
  final String v => switch (v.trim().toLowerCase()) {
    'true' || '1' || 'yes' || 'oui' => true,
    'false' || '0' || 'no' || 'non' => false,
    _ => null,
  },
  _ => null,
};

bool looseEquals(Object? a, Object? b) {
  if (a == null || b == null) return false;
  if (a is List || b is List) {
    final left = a is List ? a : [a];
    final right = b is List ? b : [b];
    return left.length == right.length &&
        left.every((x) => right.any((y) => looseEquals(x, y)));
  }
  if (a is bool || b is bool) return toBool(a) == toBool(b);
  // Deux chaînes sont des codes : « 01 » et « 1 » restent distincts.
  if (a is String && b is String) return a.trim() == b.trim();
  final left = toNum(a);
  return left != null && left == toNum(b);
}

/// Négatif, nul ou positif ; `null` si les valeurs ne sont pas comparables.
/// Les dates ISO (`YYYY-MM-DD`) et heures (`HH:mm`) se comparent comme du texte.
int? looseCompare(Object? a, Object? b) {
  final left = toNum(a);
  final right = toNum(b);
  if (left != null && right != null) return left.compareTo(right);
  if (left == null && right == null && a is String && b is String) {
    return a.compareTo(b);
  }
  return null;
}

/// Liste attendue par l'opérateur `in` : tableau, JSON encodé ou `a,b,c`.
List<Object?> toValueList(Object? value) {
  if (value is List) return value;
  if (value is String) {
    final text = value.trim();
    if (text.startsWith('[')) {
      final decoded = jsonDecode(text);
      if (decoded is List) return decoded;
    }
    return [for (final part in text.split(',')) part.trim()];
  }
  return [value];
}
