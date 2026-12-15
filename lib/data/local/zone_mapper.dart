import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/models/json_utils.dart';
import 'app_database.dart';

LocalZonesCompanion zoneFromJson(Map<String, dynamic> json) {
  final coordinates = decodeJsonField(json['coordinates_json']);
  return LocalZonesCompanion.insert(
    id: Value(requireInt(json['id'], 'zone.id')),
    parentId: Value(asInt(json['parent_id'])),
    name: asText(json['name']) ?? 'Zone ${json['id']}',
    code: Value(asText(json['code'])),
    level: Value(asText(json['level'])),
    coordinatesJson: Value(
      coordinates == null ? null : jsonEncode(coordinates),
    ),
  );
}
