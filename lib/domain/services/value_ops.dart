import '../models/question_condition_model.dart';

/// Comparaisons identiques à celles du serveur
/// (`app/Support/Forms/ConditionMatcher.php`) : une règle doit donner le même
/// résultat ici et à la réception, sinon une fiche valide serait refusée.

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

final _numeric = RegExp(r'^[+-]?(\d+(\.\d*)?|\.\d+)([eE][+-]?\d+)?$');

/// Équivalent de `is_numeric` en PHP : « 1,5 » n'est pas un nombre.
double? parseNumeric(String text) {
  final trimmed = text.trim();
  return _numeric.hasMatch(trimmed) ? double.parse(trimmed) : null;
}

bool conditionMatches(
  ConditionOperator operator,
  Object? value,
  String? rawExpected,
) {
  if (operator == ConditionOperator.isAnswered) return isAnswered(value);
  if (!isAnswered(value)) return operator == ConditionOperator.notEquals;
  final expected = _normalize(rawExpected ?? '');
  return switch (operator) {
    ConditionOperator.equals => _equals(value, expected),
    ConditionOperator.notEquals => !_equals(value, expected),
    ConditionOperator.isIn =>
      expected.split(',').any((item) => _includes(value, item.trim())),
    ConditionOperator.greaterThan => _compare(value, expected, (a, b) => a > b),
    ConditionOperator.lessThan => _compare(value, expected, (a, b) => a < b),
    ConditionOperator.contains =>
      value is List
          ? _includes(value, expected)
          : _normalize(value).toLowerCase().contains(expected.toLowerCase()),
    ConditionOperator.isAnswered => throw StateError('traité plus haut'),
  };
}

bool _compare(
  Object? value,
  String expected,
  bool Function(double, double) test,
) {
  final left = switch (value) {
    final num v => v.toDouble(),
    final String v => parseNumeric(v),
    _ => null,
  };
  final right = parseNumeric(expected);
  return left != null && right != null && test(left, right);
}

bool _equals(Object? value, String expected) {
  if (value is List) return value.length == 1 && _equals(value[0], expected);
  final text = _normalize(value);
  final (left, right) = (parseNumeric(text), parseNumeric(expected));
  return left != null && right != null ? left == right : text == expected;
}

bool _includes(Object? value, String expected) => value is List
    ? value.any((item) => _equals(item, expected))
    : _equals(value, expected);

String _normalize(Object? value) => switch (value) {
  true || 'true' => '1',
  false || 'false' => '0',
  final num v => '${plainNumber(v)}',
  final String v => v.trim(),
  _ => '',
};

/// Au plus 4 décimales, virgule française, sans zéros inutiles.
String formatNumber(num value) {
  final rounded = plainNumber(double.parse(value.toStringAsFixed(4)));
  return '$rounded'.replaceAll('.', ',');
}
