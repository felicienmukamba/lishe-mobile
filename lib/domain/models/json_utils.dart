import 'dart:convert';

/// Lecture tolérante du JSON Laravel : selon les casts Eloquent, un même champ
/// peut arriver en `12`, `"12"`, `true`, `1`, objet JSON ou chaîne JSON.
int? asInt(Object? value) => switch (value) {
  final int v => v,
  final num v => v.toInt(),
  final String v => int.tryParse(v.trim()),
  _ => null,
};

int requireInt(Object? value, String field) =>
    asInt(value) ??
    (throw FormatException('Champ entier « $field » manquant ou invalide'));

double? asDouble(Object? value) => switch (value) {
  final num v => v.toDouble(),
  final String v => double.tryParse(v.trim().replaceAll(',', '.')),
  _ => null,
};

bool asBool(Object? value, {bool fallback = false}) => switch (value) {
  final bool v => v,
  final num v => v != 0,
  final String v => const {'1', 'true', 'yes', 'oui'}.contains(v.toLowerCase()),
  _ => fallback,
};

String? asText(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? asDateTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

/// Décode un champ `*_json` reçu soit en objet, soit en chaîne encodée.
Object? decodeJsonField(Object? value) {
  if (value is String) {
    if (value.trim().isEmpty) return null;
    return jsonDecode(value);
  }
  return value;
}

/// PHP sérialise un tableau associatif vide en `[]` : on l'accepte comme `{}`.
Map<String, dynamic> asMap(Object? value) {
  final decoded = decodeJsonField(value);
  return decoded is Map ? decoded.cast<String, dynamic>() : const {};
}

List<Map<String, dynamic>> asMapList(Object? value) {
  final decoded = decodeJsonField(value);
  if (decoded is! List) return const [];
  return [
    for (final item in decoded)
      if (item is Map)
        item.cast<String, dynamic>()
      else
        throw const FormatException('Objet JSON attendu dans la liste'),
  ];
}
