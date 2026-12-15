// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalAuthSessionTable extends LocalAuthSession
    with TableInfo<$LocalAuthSessionTable, AuthSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAuthSessionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<int> organizationId = GeneratedColumn<int>(
    'organization_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta(
    'lastPullAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPullAt = GeneratedColumn<DateTime>(
    'last_pull_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullCursorMeta = const VerificationMeta(
    'lastPullCursor',
  );
  @override
  late final GeneratedColumn<String> lastPullCursor = GeneratedColumn<String>(
    'last_pull_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    organizationId,
    name,
    email,
    role,
    lastPullAt,
    lastPullCursor,
    isLocked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_auth_session';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(
        _lastPullAtMeta,
        lastPullAt.isAcceptableOrUnknown(
          data['last_pull_at']!,
          _lastPullAtMeta,
        ),
      );
    }
    if (data.containsKey('last_pull_cursor')) {
      context.handle(
        _lastPullCursorMeta,
        lastPullCursor.isAcceptableOrUnknown(
          data['last_pull_cursor']!,
          _lastPullCursorMeta,
        ),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  AuthSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthSessionRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}organization_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      lastPullAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pull_at'],
      ),
      lastPullCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_pull_cursor'],
      ),
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
    );
  }

  @override
  $LocalAuthSessionTable createAlias(String alias) {
    return $LocalAuthSessionTable(attachedDatabase, alias);
  }
}

class AuthSessionRow extends DataClass implements Insertable<AuthSessionRow> {
  final int userId;
  final int? organizationId;
  final String name;
  final String email;
  final String role;

  /// Heure (appareil) du dernier téléchargement réussi, pour l'affichage.
  final DateTime? lastPullAt;

  /// `server_time` du dernier pull, renvoyé tel quel dans `last_synced_at` :
  /// l'horloge du téléphone n'est pas fiable sur le terrain.
  final String? lastPullCursor;
  final bool isLocked;
  const AuthSessionRow({
    required this.userId,
    this.organizationId,
    required this.name,
    required this.email,
    required this.role,
    this.lastPullAt,
    this.lastPullCursor,
    required this.isLocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<int>(userId);
    if (!nullToAbsent || organizationId != null) {
      map['organization_id'] = Variable<int>(organizationId);
    }
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt);
    }
    if (!nullToAbsent || lastPullCursor != null) {
      map['last_pull_cursor'] = Variable<String>(lastPullCursor);
    }
    map['is_locked'] = Variable<bool>(isLocked);
    return map;
  }

  LocalAuthSessionCompanion toCompanion(bool nullToAbsent) {
    return LocalAuthSessionCompanion(
      userId: Value(userId),
      organizationId: organizationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organizationId),
      name: Value(name),
      email: Value(email),
      role: Value(role),
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
      lastPullCursor: lastPullCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullCursor),
      isLocked: Value(isLocked),
    );
  }

  factory AuthSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthSessionRow(
      userId: serializer.fromJson<int>(json['userId']),
      organizationId: serializer.fromJson<int?>(json['organizationId']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      role: serializer.fromJson<String>(json['role']),
      lastPullAt: serializer.fromJson<DateTime?>(json['lastPullAt']),
      lastPullCursor: serializer.fromJson<String?>(json['lastPullCursor']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<int>(userId),
      'organizationId': serializer.toJson<int?>(organizationId),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'role': serializer.toJson<String>(role),
      'lastPullAt': serializer.toJson<DateTime?>(lastPullAt),
      'lastPullCursor': serializer.toJson<String?>(lastPullCursor),
      'isLocked': serializer.toJson<bool>(isLocked),
    };
  }

  AuthSessionRow copyWith({
    int? userId,
    Value<int?> organizationId = const Value.absent(),
    String? name,
    String? email,
    String? role,
    Value<DateTime?> lastPullAt = const Value.absent(),
    Value<String?> lastPullCursor = const Value.absent(),
    bool? isLocked,
  }) => AuthSessionRow(
    userId: userId ?? this.userId,
    organizationId: organizationId.present
        ? organizationId.value
        : this.organizationId,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
    lastPullCursor: lastPullCursor.present
        ? lastPullCursor.value
        : this.lastPullCursor,
    isLocked: isLocked ?? this.isLocked,
  );
  AuthSessionRow copyWithCompanion(LocalAuthSessionCompanion data) {
    return AuthSessionRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      role: data.role.present ? data.role.value : this.role,
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
      lastPullCursor: data.lastPullCursor.present
          ? data.lastPullCursor.value
          : this.lastPullCursor,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthSessionRow(')
          ..write('userId: $userId, ')
          ..write('organizationId: $organizationId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('lastPullCursor: $lastPullCursor, ')
          ..write('isLocked: $isLocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    organizationId,
    name,
    email,
    role,
    lastPullAt,
    lastPullCursor,
    isLocked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthSessionRow &&
          other.userId == this.userId &&
          other.organizationId == this.organizationId &&
          other.name == this.name &&
          other.email == this.email &&
          other.role == this.role &&
          other.lastPullAt == this.lastPullAt &&
          other.lastPullCursor == this.lastPullCursor &&
          other.isLocked == this.isLocked);
}

class LocalAuthSessionCompanion extends UpdateCompanion<AuthSessionRow> {
  final Value<int> userId;
  final Value<int?> organizationId;
  final Value<String> name;
  final Value<String> email;
  final Value<String> role;
  final Value<DateTime?> lastPullAt;
  final Value<String?> lastPullCursor;
  final Value<bool> isLocked;
  const LocalAuthSessionCompanion({
    this.userId = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.role = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.lastPullCursor = const Value.absent(),
    this.isLocked = const Value.absent(),
  });
  LocalAuthSessionCompanion.insert({
    this.userId = const Value.absent(),
    this.organizationId = const Value.absent(),
    required String name,
    required String email,
    required String role,
    this.lastPullAt = const Value.absent(),
    this.lastPullCursor = const Value.absent(),
    this.isLocked = const Value.absent(),
  }) : name = Value(name),
       email = Value(email),
       role = Value(role);
  static Insertable<AuthSessionRow> custom({
    Expression<int>? userId,
    Expression<int>? organizationId,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? role,
    Expression<DateTime>? lastPullAt,
    Expression<String>? lastPullCursor,
    Expression<bool>? isLocked,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (organizationId != null) 'organization_id': organizationId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (role != null) 'role': role,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (lastPullCursor != null) 'last_pull_cursor': lastPullCursor,
      if (isLocked != null) 'is_locked': isLocked,
    });
  }

  LocalAuthSessionCompanion copyWith({
    Value<int>? userId,
    Value<int?>? organizationId,
    Value<String>? name,
    Value<String>? email,
    Value<String>? role,
    Value<DateTime?>? lastPullAt,
    Value<String?>? lastPullCursor,
    Value<bool>? isLocked,
  }) {
    return LocalAuthSessionCompanion(
      userId: userId ?? this.userId,
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      lastPullCursor: lastPullCursor ?? this.lastPullCursor,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<int>(organizationId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<DateTime>(lastPullAt.value);
    }
    if (lastPullCursor.present) {
      map['last_pull_cursor'] = Variable<String>(lastPullCursor.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAuthSessionCompanion(')
          ..write('userId: $userId, ')
          ..write('organizationId: $organizationId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('role: $role, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('lastPullCursor: $lastPullCursor, ')
          ..write('isLocked: $isLocked')
          ..write(')'))
        .toString();
  }
}

class $LocalZonesTable extends LocalZones
    with TableInfo<$LocalZonesTable, ZoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalZonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coordinatesJsonMeta = const VerificationMeta(
    'coordinatesJson',
  );
  @override
  late final GeneratedColumn<String> coordinatesJson = GeneratedColumn<String>(
    'coordinates_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentId,
    name,
    code,
    level,
    coordinatesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_zones';
  @override
  VerificationContext validateIntegrity(
    Insertable<ZoneRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('coordinates_json')) {
      context.handle(
        _coordinatesJsonMeta,
        coordinatesJson.isAcceptableOrUnknown(
          data['coordinates_json']!,
          _coordinatesJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ZoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ZoneRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      ),
      coordinatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coordinates_json'],
      ),
    );
  }

  @override
  $LocalZonesTable createAlias(String alias) {
    return $LocalZonesTable(attachedDatabase, alias);
  }
}

class ZoneRow extends DataClass implements Insertable<ZoneRow> {
  final int id;
  final int? parentId;
  final String name;
  final String? code;
  final String? level;
  final String? coordinatesJson;
  const ZoneRow({
    required this.id,
    this.parentId,
    required this.name,
    this.code,
    this.level,
    this.coordinatesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<String>(level);
    }
    if (!nullToAbsent || coordinatesJson != null) {
      map['coordinates_json'] = Variable<String>(coordinatesJson);
    }
    return map;
  }

  LocalZonesCompanion toCompanion(bool nullToAbsent) {
    return LocalZonesCompanion(
      id: Value(id),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      name: Value(name),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      level: level == null && nullToAbsent
          ? const Value.absent()
          : Value(level),
      coordinatesJson: coordinatesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(coordinatesJson),
    );
  }

  factory ZoneRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ZoneRow(
      id: serializer.fromJson<int>(json['id']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      name: serializer.fromJson<String>(json['name']),
      code: serializer.fromJson<String?>(json['code']),
      level: serializer.fromJson<String?>(json['level']),
      coordinatesJson: serializer.fromJson<String?>(json['coordinatesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parentId': serializer.toJson<int?>(parentId),
      'name': serializer.toJson<String>(name),
      'code': serializer.toJson<String?>(code),
      'level': serializer.toJson<String?>(level),
      'coordinatesJson': serializer.toJson<String?>(coordinatesJson),
    };
  }

  ZoneRow copyWith({
    int? id,
    Value<int?> parentId = const Value.absent(),
    String? name,
    Value<String?> code = const Value.absent(),
    Value<String?> level = const Value.absent(),
    Value<String?> coordinatesJson = const Value.absent(),
  }) => ZoneRow(
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    name: name ?? this.name,
    code: code.present ? code.value : this.code,
    level: level.present ? level.value : this.level,
    coordinatesJson: coordinatesJson.present
        ? coordinatesJson.value
        : this.coordinatesJson,
  );
  ZoneRow copyWithCompanion(LocalZonesCompanion data) {
    return ZoneRow(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      name: data.name.present ? data.name.value : this.name,
      code: data.code.present ? data.code.value : this.code,
      level: data.level.present ? data.level.value : this.level,
      coordinatesJson: data.coordinatesJson.present
          ? data.coordinatesJson.value
          : this.coordinatesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ZoneRow(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('level: $level, ')
          ..write('coordinatesJson: $coordinatesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, parentId, name, code, level, coordinatesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ZoneRow &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.name == this.name &&
          other.code == this.code &&
          other.level == this.level &&
          other.coordinatesJson == this.coordinatesJson);
}

class LocalZonesCompanion extends UpdateCompanion<ZoneRow> {
  final Value<int> id;
  final Value<int?> parentId;
  final Value<String> name;
  final Value<String?> code;
  final Value<String?> level;
  final Value<String?> coordinatesJson;
  const LocalZonesCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.name = const Value.absent(),
    this.code = const Value.absent(),
    this.level = const Value.absent(),
    this.coordinatesJson = const Value.absent(),
  });
  LocalZonesCompanion.insert({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    required String name,
    this.code = const Value.absent(),
    this.level = const Value.absent(),
    this.coordinatesJson = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ZoneRow> custom({
    Expression<int>? id,
    Expression<int>? parentId,
    Expression<String>? name,
    Expression<String>? code,
    Expression<String>? level,
    Expression<String>? coordinatesJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (name != null) 'name': name,
      if (code != null) 'code': code,
      if (level != null) 'level': level,
      if (coordinatesJson != null) 'coordinates_json': coordinatesJson,
    });
  }

  LocalZonesCompanion copyWith({
    Value<int>? id,
    Value<int?>? parentId,
    Value<String>? name,
    Value<String?>? code,
    Value<String?>? level,
    Value<String?>? coordinatesJson,
  }) {
    return LocalZonesCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      code: code ?? this.code,
      level: level ?? this.level,
      coordinatesJson: coordinatesJson ?? this.coordinatesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (coordinatesJson.present) {
      map['coordinates_json'] = Variable<String>(coordinatesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalZonesCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('level: $level, ')
          ..write('coordinatesJson: $coordinatesJson')
          ..write(')'))
        .toString();
  }
}

class $LocalSurveysTable extends LocalSurveys
    with TableInfo<$LocalSurveysTable, SurveyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSurveysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<int> organizationId = GeneratedColumn<int>(
    'organization_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surveyTypeMeta = const VerificationMeta(
    'surveyType',
  );
  @override
  late final GeneratedColumn<String> surveyType = GeneratedColumn<String>(
    'survey_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentSurveyIdMeta = const VerificationMeta(
    'parentSurveyId',
  );
  @override
  late final GeneratedColumn<int> parentSurveyId = GeneratedColumn<int>(
    'parent_survey_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyVersionIdMeta = const VerificationMeta(
    'surveyVersionId',
  );
  @override
  late final GeneratedColumn<int> surveyVersionId = GeneratedColumn<int>(
    'survey_version_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionNumberMeta = const VerificationMeta(
    'versionNumber',
  );
  @override
  late final GeneratedColumn<int> versionNumber = GeneratedColumn<int>(
    'version_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaSnapshotJsonMeta =
      const VerificationMeta('schemaSnapshotJson');
  @override
  late final GeneratedColumn<String> schemaSnapshotJson =
      GeneratedColumn<String>(
        'schema_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _targetSubmissionsMeta = const VerificationMeta(
    'targetSubmissions',
  );
  @override
  late final GeneratedColumn<int> targetSubmissions = GeneratedColumn<int>(
    'target_submissions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organizationId,
    title,
    description,
    domain,
    surveyType,
    parentSurveyId,
    status,
    surveyVersionId,
    versionNumber,
    schemaSnapshotJson,
    targetSubmissions,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_surveys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurveyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    }
    if (data.containsKey('survey_type')) {
      context.handle(
        _surveyTypeMeta,
        surveyType.isAcceptableOrUnknown(data['survey_type']!, _surveyTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyTypeMeta);
    }
    if (data.containsKey('parent_survey_id')) {
      context.handle(
        _parentSurveyIdMeta,
        parentSurveyId.isAcceptableOrUnknown(
          data['parent_survey_id']!,
          _parentSurveyIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('survey_version_id')) {
      context.handle(
        _surveyVersionIdMeta,
        surveyVersionId.isAcceptableOrUnknown(
          data['survey_version_id']!,
          _surveyVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surveyVersionIdMeta);
    }
    if (data.containsKey('version_number')) {
      context.handle(
        _versionNumberMeta,
        versionNumber.isAcceptableOrUnknown(
          data['version_number']!,
          _versionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionNumberMeta);
    }
    if (data.containsKey('schema_snapshot_json')) {
      context.handle(
        _schemaSnapshotJsonMeta,
        schemaSnapshotJson.isAcceptableOrUnknown(
          data['schema_snapshot_json']!,
          _schemaSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaSnapshotJsonMeta);
    }
    if (data.containsKey('target_submissions')) {
      context.handle(
        _targetSubmissionsMeta,
        targetSubmissions.isAcceptableOrUnknown(
          data['target_submissions']!,
          _targetSubmissionsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurveyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurveyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}organization_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      ),
      surveyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}survey_type'],
      )!,
      parentSurveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_survey_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      surveyVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}survey_version_id'],
      )!,
      versionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_number'],
      )!,
      schemaSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_snapshot_json'],
      )!,
      targetSubmissions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_submissions'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $LocalSurveysTable createAlias(String alias) {
    return $LocalSurveysTable(attachedDatabase, alias);
  }
}

class SurveyRow extends DataClass implements Insertable<SurveyRow> {
  final int id;
  final int? organizationId;
  final String title;
  final String? description;
  final String? domain;
  final String surveyType;
  final int? parentSurveyId;
  final String status;

  /// Version proposée aux nouvelles fiches.
  final int surveyVersionId;
  final int versionNumber;
  final String schemaSnapshotJson;
  final int? targetSubmissions;
  final DateTime? updatedAt;
  const SurveyRow({
    required this.id,
    this.organizationId,
    required this.title,
    this.description,
    this.domain,
    required this.surveyType,
    this.parentSurveyId,
    required this.status,
    required this.surveyVersionId,
    required this.versionNumber,
    required this.schemaSnapshotJson,
    this.targetSubmissions,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || organizationId != null) {
      map['organization_id'] = Variable<int>(organizationId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || domain != null) {
      map['domain'] = Variable<String>(domain);
    }
    map['survey_type'] = Variable<String>(surveyType);
    if (!nullToAbsent || parentSurveyId != null) {
      map['parent_survey_id'] = Variable<int>(parentSurveyId);
    }
    map['status'] = Variable<String>(status);
    map['survey_version_id'] = Variable<int>(surveyVersionId);
    map['version_number'] = Variable<int>(versionNumber);
    map['schema_snapshot_json'] = Variable<String>(schemaSnapshotJson);
    if (!nullToAbsent || targetSubmissions != null) {
      map['target_submissions'] = Variable<int>(targetSubmissions);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  LocalSurveysCompanion toCompanion(bool nullToAbsent) {
    return LocalSurveysCompanion(
      id: Value(id),
      organizationId: organizationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organizationId),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      domain: domain == null && nullToAbsent
          ? const Value.absent()
          : Value(domain),
      surveyType: Value(surveyType),
      parentSurveyId: parentSurveyId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentSurveyId),
      status: Value(status),
      surveyVersionId: Value(surveyVersionId),
      versionNumber: Value(versionNumber),
      schemaSnapshotJson: Value(schemaSnapshotJson),
      targetSubmissions: targetSubmissions == null && nullToAbsent
          ? const Value.absent()
          : Value(targetSubmissions),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory SurveyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurveyRow(
      id: serializer.fromJson<int>(json['id']),
      organizationId: serializer.fromJson<int?>(json['organizationId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      domain: serializer.fromJson<String?>(json['domain']),
      surveyType: serializer.fromJson<String>(json['surveyType']),
      parentSurveyId: serializer.fromJson<int?>(json['parentSurveyId']),
      status: serializer.fromJson<String>(json['status']),
      surveyVersionId: serializer.fromJson<int>(json['surveyVersionId']),
      versionNumber: serializer.fromJson<int>(json['versionNumber']),
      schemaSnapshotJson: serializer.fromJson<String>(
        json['schemaSnapshotJson'],
      ),
      targetSubmissions: serializer.fromJson<int?>(json['targetSubmissions']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'organizationId': serializer.toJson<int?>(organizationId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'domain': serializer.toJson<String?>(domain),
      'surveyType': serializer.toJson<String>(surveyType),
      'parentSurveyId': serializer.toJson<int?>(parentSurveyId),
      'status': serializer.toJson<String>(status),
      'surveyVersionId': serializer.toJson<int>(surveyVersionId),
      'versionNumber': serializer.toJson<int>(versionNumber),
      'schemaSnapshotJson': serializer.toJson<String>(schemaSnapshotJson),
      'targetSubmissions': serializer.toJson<int?>(targetSubmissions),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  SurveyRow copyWith({
    int? id,
    Value<int?> organizationId = const Value.absent(),
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> domain = const Value.absent(),
    String? surveyType,
    Value<int?> parentSurveyId = const Value.absent(),
    String? status,
    int? surveyVersionId,
    int? versionNumber,
    String? schemaSnapshotJson,
    Value<int?> targetSubmissions = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => SurveyRow(
    id: id ?? this.id,
    organizationId: organizationId.present
        ? organizationId.value
        : this.organizationId,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    domain: domain.present ? domain.value : this.domain,
    surveyType: surveyType ?? this.surveyType,
    parentSurveyId: parentSurveyId.present
        ? parentSurveyId.value
        : this.parentSurveyId,
    status: status ?? this.status,
    surveyVersionId: surveyVersionId ?? this.surveyVersionId,
    versionNumber: versionNumber ?? this.versionNumber,
    schemaSnapshotJson: schemaSnapshotJson ?? this.schemaSnapshotJson,
    targetSubmissions: targetSubmissions.present
        ? targetSubmissions.value
        : this.targetSubmissions,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  SurveyRow copyWithCompanion(LocalSurveysCompanion data) {
    return SurveyRow(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      domain: data.domain.present ? data.domain.value : this.domain,
      surveyType: data.surveyType.present
          ? data.surveyType.value
          : this.surveyType,
      parentSurveyId: data.parentSurveyId.present
          ? data.parentSurveyId.value
          : this.parentSurveyId,
      status: data.status.present ? data.status.value : this.status,
      surveyVersionId: data.surveyVersionId.present
          ? data.surveyVersionId.value
          : this.surveyVersionId,
      versionNumber: data.versionNumber.present
          ? data.versionNumber.value
          : this.versionNumber,
      schemaSnapshotJson: data.schemaSnapshotJson.present
          ? data.schemaSnapshotJson.value
          : this.schemaSnapshotJson,
      targetSubmissions: data.targetSubmissions.present
          ? data.targetSubmissions.value
          : this.targetSubmissions,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurveyRow(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('domain: $domain, ')
          ..write('surveyType: $surveyType, ')
          ..write('parentSurveyId: $parentSurveyId, ')
          ..write('status: $status, ')
          ..write('surveyVersionId: $surveyVersionId, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('schemaSnapshotJson: $schemaSnapshotJson, ')
          ..write('targetSubmissions: $targetSubmissions, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organizationId,
    title,
    description,
    domain,
    surveyType,
    parentSurveyId,
    status,
    surveyVersionId,
    versionNumber,
    schemaSnapshotJson,
    targetSubmissions,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurveyRow &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.title == this.title &&
          other.description == this.description &&
          other.domain == this.domain &&
          other.surveyType == this.surveyType &&
          other.parentSurveyId == this.parentSurveyId &&
          other.status == this.status &&
          other.surveyVersionId == this.surveyVersionId &&
          other.versionNumber == this.versionNumber &&
          other.schemaSnapshotJson == this.schemaSnapshotJson &&
          other.targetSubmissions == this.targetSubmissions &&
          other.updatedAt == this.updatedAt);
}

class LocalSurveysCompanion extends UpdateCompanion<SurveyRow> {
  final Value<int> id;
  final Value<int?> organizationId;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> domain;
  final Value<String> surveyType;
  final Value<int?> parentSurveyId;
  final Value<String> status;
  final Value<int> surveyVersionId;
  final Value<int> versionNumber;
  final Value<String> schemaSnapshotJson;
  final Value<int?> targetSubmissions;
  final Value<DateTime?> updatedAt;
  const LocalSurveysCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.domain = const Value.absent(),
    this.surveyType = const Value.absent(),
    this.parentSurveyId = const Value.absent(),
    this.status = const Value.absent(),
    this.surveyVersionId = const Value.absent(),
    this.versionNumber = const Value.absent(),
    this.schemaSnapshotJson = const Value.absent(),
    this.targetSubmissions = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalSurveysCompanion.insert({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.domain = const Value.absent(),
    required String surveyType,
    this.parentSurveyId = const Value.absent(),
    required String status,
    required int surveyVersionId,
    required int versionNumber,
    required String schemaSnapshotJson,
    this.targetSubmissions = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title),
       surveyType = Value(surveyType),
       status = Value(status),
       surveyVersionId = Value(surveyVersionId),
       versionNumber = Value(versionNumber),
       schemaSnapshotJson = Value(schemaSnapshotJson);
  static Insertable<SurveyRow> custom({
    Expression<int>? id,
    Expression<int>? organizationId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? domain,
    Expression<String>? surveyType,
    Expression<int>? parentSurveyId,
    Expression<String>? status,
    Expression<int>? surveyVersionId,
    Expression<int>? versionNumber,
    Expression<String>? schemaSnapshotJson,
    Expression<int>? targetSubmissions,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (domain != null) 'domain': domain,
      if (surveyType != null) 'survey_type': surveyType,
      if (parentSurveyId != null) 'parent_survey_id': parentSurveyId,
      if (status != null) 'status': status,
      if (surveyVersionId != null) 'survey_version_id': surveyVersionId,
      if (versionNumber != null) 'version_number': versionNumber,
      if (schemaSnapshotJson != null)
        'schema_snapshot_json': schemaSnapshotJson,
      if (targetSubmissions != null) 'target_submissions': targetSubmissions,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalSurveysCompanion copyWith({
    Value<int>? id,
    Value<int?>? organizationId,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? domain,
    Value<String>? surveyType,
    Value<int?>? parentSurveyId,
    Value<String>? status,
    Value<int>? surveyVersionId,
    Value<int>? versionNumber,
    Value<String>? schemaSnapshotJson,
    Value<int?>? targetSubmissions,
    Value<DateTime?>? updatedAt,
  }) {
    return LocalSurveysCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      title: title ?? this.title,
      description: description ?? this.description,
      domain: domain ?? this.domain,
      surveyType: surveyType ?? this.surveyType,
      parentSurveyId: parentSurveyId ?? this.parentSurveyId,
      status: status ?? this.status,
      surveyVersionId: surveyVersionId ?? this.surveyVersionId,
      versionNumber: versionNumber ?? this.versionNumber,
      schemaSnapshotJson: schemaSnapshotJson ?? this.schemaSnapshotJson,
      targetSubmissions: targetSubmissions ?? this.targetSubmissions,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<int>(organizationId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (surveyType.present) {
      map['survey_type'] = Variable<String>(surveyType.value);
    }
    if (parentSurveyId.present) {
      map['parent_survey_id'] = Variable<int>(parentSurveyId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (surveyVersionId.present) {
      map['survey_version_id'] = Variable<int>(surveyVersionId.value);
    }
    if (versionNumber.present) {
      map['version_number'] = Variable<int>(versionNumber.value);
    }
    if (schemaSnapshotJson.present) {
      map['schema_snapshot_json'] = Variable<String>(schemaSnapshotJson.value);
    }
    if (targetSubmissions.present) {
      map['target_submissions'] = Variable<int>(targetSubmissions.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSurveysCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('domain: $domain, ')
          ..write('surveyType: $surveyType, ')
          ..write('parentSurveyId: $parentSurveyId, ')
          ..write('status: $status, ')
          ..write('surveyVersionId: $surveyVersionId, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('schemaSnapshotJson: $schemaSnapshotJson, ')
          ..write('targetSubmissions: $targetSubmissions, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalSurveyVersionsTable extends LocalSurveyVersions
    with TableInfo<$LocalSurveyVersionsTable, SurveyVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSurveyVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surveyIdMeta = const VerificationMeta(
    'surveyId',
  );
  @override
  late final GeneratedColumn<int> surveyId = GeneratedColumn<int>(
    'survey_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyTitleMeta = const VerificationMeta(
    'surveyTitle',
  );
  @override
  late final GeneratedColumn<String> surveyTitle = GeneratedColumn<String>(
    'survey_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaSnapshotJsonMeta =
      const VerificationMeta('schemaSnapshotJson');
  @override
  late final GeneratedColumn<String> schemaSnapshotJson =
      GeneratedColumn<String>(
        'schema_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    surveyId,
    surveyTitle,
    schemaSnapshotJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_survey_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurveyVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('survey_id')) {
      context.handle(
        _surveyIdMeta,
        surveyId.isAcceptableOrUnknown(data['survey_id']!, _surveyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyIdMeta);
    }
    if (data.containsKey('survey_title')) {
      context.handle(
        _surveyTitleMeta,
        surveyTitle.isAcceptableOrUnknown(
          data['survey_title']!,
          _surveyTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surveyTitleMeta);
    }
    if (data.containsKey('schema_snapshot_json')) {
      context.handle(
        _schemaSnapshotJsonMeta,
        schemaSnapshotJson.isAcceptableOrUnknown(
          data['schema_snapshot_json']!,
          _schemaSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaSnapshotJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurveyVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurveyVersionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      surveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}survey_id'],
      )!,
      surveyTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}survey_title'],
      )!,
      schemaSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_snapshot_json'],
      )!,
    );
  }

  @override
  $LocalSurveyVersionsTable createAlias(String alias) {
    return $LocalSurveyVersionsTable(attachedDatabase, alias);
  }
}

class SurveyVersionRow extends DataClass
    implements Insertable<SurveyVersionRow> {
  final int id;
  final int surveyId;
  final String surveyTitle;
  final String schemaSnapshotJson;
  const SurveyVersionRow({
    required this.id,
    required this.surveyId,
    required this.surveyTitle,
    required this.schemaSnapshotJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['survey_id'] = Variable<int>(surveyId);
    map['survey_title'] = Variable<String>(surveyTitle);
    map['schema_snapshot_json'] = Variable<String>(schemaSnapshotJson);
    return map;
  }

  LocalSurveyVersionsCompanion toCompanion(bool nullToAbsent) {
    return LocalSurveyVersionsCompanion(
      id: Value(id),
      surveyId: Value(surveyId),
      surveyTitle: Value(surveyTitle),
      schemaSnapshotJson: Value(schemaSnapshotJson),
    );
  }

  factory SurveyVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurveyVersionRow(
      id: serializer.fromJson<int>(json['id']),
      surveyId: serializer.fromJson<int>(json['surveyId']),
      surveyTitle: serializer.fromJson<String>(json['surveyTitle']),
      schemaSnapshotJson: serializer.fromJson<String>(
        json['schemaSnapshotJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surveyId': serializer.toJson<int>(surveyId),
      'surveyTitle': serializer.toJson<String>(surveyTitle),
      'schemaSnapshotJson': serializer.toJson<String>(schemaSnapshotJson),
    };
  }

  SurveyVersionRow copyWith({
    int? id,
    int? surveyId,
    String? surveyTitle,
    String? schemaSnapshotJson,
  }) => SurveyVersionRow(
    id: id ?? this.id,
    surveyId: surveyId ?? this.surveyId,
    surveyTitle: surveyTitle ?? this.surveyTitle,
    schemaSnapshotJson: schemaSnapshotJson ?? this.schemaSnapshotJson,
  );
  SurveyVersionRow copyWithCompanion(LocalSurveyVersionsCompanion data) {
    return SurveyVersionRow(
      id: data.id.present ? data.id.value : this.id,
      surveyId: data.surveyId.present ? data.surveyId.value : this.surveyId,
      surveyTitle: data.surveyTitle.present
          ? data.surveyTitle.value
          : this.surveyTitle,
      schemaSnapshotJson: data.schemaSnapshotJson.present
          ? data.schemaSnapshotJson.value
          : this.schemaSnapshotJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurveyVersionRow(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('surveyTitle: $surveyTitle, ')
          ..write('schemaSnapshotJson: $schemaSnapshotJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, surveyId, surveyTitle, schemaSnapshotJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurveyVersionRow &&
          other.id == this.id &&
          other.surveyId == this.surveyId &&
          other.surveyTitle == this.surveyTitle &&
          other.schemaSnapshotJson == this.schemaSnapshotJson);
}

class LocalSurveyVersionsCompanion extends UpdateCompanion<SurveyVersionRow> {
  final Value<int> id;
  final Value<int> surveyId;
  final Value<String> surveyTitle;
  final Value<String> schemaSnapshotJson;
  const LocalSurveyVersionsCompanion({
    this.id = const Value.absent(),
    this.surveyId = const Value.absent(),
    this.surveyTitle = const Value.absent(),
    this.schemaSnapshotJson = const Value.absent(),
  });
  LocalSurveyVersionsCompanion.insert({
    this.id = const Value.absent(),
    required int surveyId,
    required String surveyTitle,
    required String schemaSnapshotJson,
  }) : surveyId = Value(surveyId),
       surveyTitle = Value(surveyTitle),
       schemaSnapshotJson = Value(schemaSnapshotJson);
  static Insertable<SurveyVersionRow> custom({
    Expression<int>? id,
    Expression<int>? surveyId,
    Expression<String>? surveyTitle,
    Expression<String>? schemaSnapshotJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surveyId != null) 'survey_id': surveyId,
      if (surveyTitle != null) 'survey_title': surveyTitle,
      if (schemaSnapshotJson != null)
        'schema_snapshot_json': schemaSnapshotJson,
    });
  }

  LocalSurveyVersionsCompanion copyWith({
    Value<int>? id,
    Value<int>? surveyId,
    Value<String>? surveyTitle,
    Value<String>? schemaSnapshotJson,
  }) {
    return LocalSurveyVersionsCompanion(
      id: id ?? this.id,
      surveyId: surveyId ?? this.surveyId,
      surveyTitle: surveyTitle ?? this.surveyTitle,
      schemaSnapshotJson: schemaSnapshotJson ?? this.schemaSnapshotJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surveyId.present) {
      map['survey_id'] = Variable<int>(surveyId.value);
    }
    if (surveyTitle.present) {
      map['survey_title'] = Variable<String>(surveyTitle.value);
    }
    if (schemaSnapshotJson.present) {
      map['schema_snapshot_json'] = Variable<String>(schemaSnapshotJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSurveyVersionsCompanion(')
          ..write('id: $id, ')
          ..write('surveyId: $surveyId, ')
          ..write('surveyTitle: $surveyTitle, ')
          ..write('schemaSnapshotJson: $schemaSnapshotJson')
          ..write(')'))
        .toString();
  }
}

class $LocalSubjectsTable extends LocalSubjects
    with TableInfo<$LocalSubjectsTable, SubjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSubjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUuidMeta = const VerificationMeta(
    'localUuid',
  );
  @override
  late final GeneratedColumn<String> localUuid = GeneratedColumn<String>(
    'local_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organizationIdMeta = const VerificationMeta(
    'organizationId',
  );
  @override
  late final GeneratedColumn<int> organizationId = GeneratedColumn<int>(
    'organization_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _externalCodeMeta = const VerificationMeta(
    'externalCode',
  );
  @override
  late final GeneratedColumn<String> externalCode = GeneratedColumn<String>(
    'external_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayLabelMeta = const VerificationMeta(
    'displayLabel',
  );
  @override
  late final GeneratedColumn<String> displayLabel = GeneratedColumn<String>(
    'display_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectTypeMeta = const VerificationMeta(
    'subjectType',
  );
  @override
  late final GeneratedColumn<String> subjectType = GeneratedColumn<String>(
    'subject_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interventionZoneIdMeta =
      const VerificationMeta('interventionZoneId');
  @override
  late final GeneratedColumn<int> interventionZoneId = GeneratedColumn<int>(
    'intervention_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataJsonMeta = const VerificationMeta(
    'metadataJson',
  );
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
    'metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastBaselineSummaryJsonMeta =
      const VerificationMeta('lastBaselineSummaryJson');
  @override
  late final GeneratedColumn<String> lastBaselineSummaryJson =
      GeneratedColumn<String>(
        'last_baseline_summary_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
  );
  static const VerificationMeta _syncErrorMessageMeta = const VerificationMeta(
    'syncErrorMessage',
  );
  @override
  late final GeneratedColumn<String> syncErrorMessage = GeneratedColumn<String>(
    'sync_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    localUuid,
    organizationId,
    externalCode,
    displayLabel,
    subjectType,
    interventionZoneId,
    metadataJson,
    lastBaselineSummaryJson,
    isSynced,
    syncErrorMessage,
    searchText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_subjects';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubjectRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('local_uuid')) {
      context.handle(
        _localUuidMeta,
        localUuid.isAcceptableOrUnknown(data['local_uuid']!, _localUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_localUuidMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
        _organizationIdMeta,
        organizationId.isAcceptableOrUnknown(
          data['organization_id']!,
          _organizationIdMeta,
        ),
      );
    }
    if (data.containsKey('external_code')) {
      context.handle(
        _externalCodeMeta,
        externalCode.isAcceptableOrUnknown(
          data['external_code']!,
          _externalCodeMeta,
        ),
      );
    }
    if (data.containsKey('display_label')) {
      context.handle(
        _displayLabelMeta,
        displayLabel.isAcceptableOrUnknown(
          data['display_label']!,
          _displayLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayLabelMeta);
    }
    if (data.containsKey('subject_type')) {
      context.handle(
        _subjectTypeMeta,
        subjectType.isAcceptableOrUnknown(
          data['subject_type']!,
          _subjectTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectTypeMeta);
    }
    if (data.containsKey('intervention_zone_id')) {
      context.handle(
        _interventionZoneIdMeta,
        interventionZoneId.isAcceptableOrUnknown(
          data['intervention_zone_id']!,
          _interventionZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
        _metadataJsonMeta,
        metadataJson.isAcceptableOrUnknown(
          data['metadata_json']!,
          _metadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_baseline_summary_json')) {
      context.handle(
        _lastBaselineSummaryJsonMeta,
        lastBaselineSummaryJson.isAcceptableOrUnknown(
          data['last_baseline_summary_json']!,
          _lastBaselineSummaryJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    } else if (isInserting) {
      context.missing(_isSyncedMeta);
    }
    if (data.containsKey('sync_error_message')) {
      context.handle(
        _syncErrorMessageMeta,
        syncErrorMessage.isAcceptableOrUnknown(
          data['sync_error_message']!,
          _syncErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localUuid};
  @override
  SubjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubjectRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      ),
      localUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_uuid'],
      )!,
      organizationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}organization_id'],
      ),
      externalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_code'],
      ),
      displayLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_label'],
      )!,
      subjectType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_type'],
      )!,
      interventionZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervention_zone_id'],
      ),
      metadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metadata_json'],
      ),
      lastBaselineSummaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_baseline_summary_json'],
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      syncErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error_message'],
      ),
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
    );
  }

  @override
  $LocalSubjectsTable createAlias(String alias) {
    return $LocalSubjectsTable(attachedDatabase, alias);
  }
}

class SubjectRow extends DataClass implements Insertable<SubjectRow> {
  final int? id;

  /// Clé locale : UUID v4 si créé sur un appareil, sinon `srv-<id>`.
  final String localUuid;
  final int? organizationId;
  final String? externalCode;
  final String displayLabel;
  final String subjectType;
  final int? interventionZoneId;
  final String? metadataJson;
  final String? lastBaselineSummaryJson;
  final bool isSynced;
  final String? syncErrorMessage;

  /// Code + nom en minuscules sans accents, pour la recherche.
  final String searchText;
  const SubjectRow({
    this.id,
    required this.localUuid,
    this.organizationId,
    this.externalCode,
    required this.displayLabel,
    required this.subjectType,
    this.interventionZoneId,
    this.metadataJson,
    this.lastBaselineSummaryJson,
    required this.isSynced,
    this.syncErrorMessage,
    required this.searchText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable<int>(id);
    }
    map['local_uuid'] = Variable<String>(localUuid);
    if (!nullToAbsent || organizationId != null) {
      map['organization_id'] = Variable<int>(organizationId);
    }
    if (!nullToAbsent || externalCode != null) {
      map['external_code'] = Variable<String>(externalCode);
    }
    map['display_label'] = Variable<String>(displayLabel);
    map['subject_type'] = Variable<String>(subjectType);
    if (!nullToAbsent || interventionZoneId != null) {
      map['intervention_zone_id'] = Variable<int>(interventionZoneId);
    }
    if (!nullToAbsent || metadataJson != null) {
      map['metadata_json'] = Variable<String>(metadataJson);
    }
    if (!nullToAbsent || lastBaselineSummaryJson != null) {
      map['last_baseline_summary_json'] = Variable<String>(
        lastBaselineSummaryJson,
      );
    }
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || syncErrorMessage != null) {
      map['sync_error_message'] = Variable<String>(syncErrorMessage);
    }
    map['search_text'] = Variable<String>(searchText);
    return map;
  }

  LocalSubjectsCompanion toCompanion(bool nullToAbsent) {
    return LocalSubjectsCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      localUuid: Value(localUuid),
      organizationId: organizationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organizationId),
      externalCode: externalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(externalCode),
      displayLabel: Value(displayLabel),
      subjectType: Value(subjectType),
      interventionZoneId: interventionZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(interventionZoneId),
      metadataJson: metadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataJson),
      lastBaselineSummaryJson: lastBaselineSummaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBaselineSummaryJson),
      isSynced: Value(isSynced),
      syncErrorMessage: syncErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(syncErrorMessage),
      searchText: Value(searchText),
    );
  }

  factory SubjectRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubjectRow(
      id: serializer.fromJson<int?>(json['id']),
      localUuid: serializer.fromJson<String>(json['localUuid']),
      organizationId: serializer.fromJson<int?>(json['organizationId']),
      externalCode: serializer.fromJson<String?>(json['externalCode']),
      displayLabel: serializer.fromJson<String>(json['displayLabel']),
      subjectType: serializer.fromJson<String>(json['subjectType']),
      interventionZoneId: serializer.fromJson<int?>(json['interventionZoneId']),
      metadataJson: serializer.fromJson<String?>(json['metadataJson']),
      lastBaselineSummaryJson: serializer.fromJson<String?>(
        json['lastBaselineSummaryJson'],
      ),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      syncErrorMessage: serializer.fromJson<String?>(json['syncErrorMessage']),
      searchText: serializer.fromJson<String>(json['searchText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int?>(id),
      'localUuid': serializer.toJson<String>(localUuid),
      'organizationId': serializer.toJson<int?>(organizationId),
      'externalCode': serializer.toJson<String?>(externalCode),
      'displayLabel': serializer.toJson<String>(displayLabel),
      'subjectType': serializer.toJson<String>(subjectType),
      'interventionZoneId': serializer.toJson<int?>(interventionZoneId),
      'metadataJson': serializer.toJson<String?>(metadataJson),
      'lastBaselineSummaryJson': serializer.toJson<String?>(
        lastBaselineSummaryJson,
      ),
      'isSynced': serializer.toJson<bool>(isSynced),
      'syncErrorMessage': serializer.toJson<String?>(syncErrorMessage),
      'searchText': serializer.toJson<String>(searchText),
    };
  }

  SubjectRow copyWith({
    Value<int?> id = const Value.absent(),
    String? localUuid,
    Value<int?> organizationId = const Value.absent(),
    Value<String?> externalCode = const Value.absent(),
    String? displayLabel,
    String? subjectType,
    Value<int?> interventionZoneId = const Value.absent(),
    Value<String?> metadataJson = const Value.absent(),
    Value<String?> lastBaselineSummaryJson = const Value.absent(),
    bool? isSynced,
    Value<String?> syncErrorMessage = const Value.absent(),
    String? searchText,
  }) => SubjectRow(
    id: id.present ? id.value : this.id,
    localUuid: localUuid ?? this.localUuid,
    organizationId: organizationId.present
        ? organizationId.value
        : this.organizationId,
    externalCode: externalCode.present ? externalCode.value : this.externalCode,
    displayLabel: displayLabel ?? this.displayLabel,
    subjectType: subjectType ?? this.subjectType,
    interventionZoneId: interventionZoneId.present
        ? interventionZoneId.value
        : this.interventionZoneId,
    metadataJson: metadataJson.present ? metadataJson.value : this.metadataJson,
    lastBaselineSummaryJson: lastBaselineSummaryJson.present
        ? lastBaselineSummaryJson.value
        : this.lastBaselineSummaryJson,
    isSynced: isSynced ?? this.isSynced,
    syncErrorMessage: syncErrorMessage.present
        ? syncErrorMessage.value
        : this.syncErrorMessage,
    searchText: searchText ?? this.searchText,
  );
  SubjectRow copyWithCompanion(LocalSubjectsCompanion data) {
    return SubjectRow(
      id: data.id.present ? data.id.value : this.id,
      localUuid: data.localUuid.present ? data.localUuid.value : this.localUuid,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      externalCode: data.externalCode.present
          ? data.externalCode.value
          : this.externalCode,
      displayLabel: data.displayLabel.present
          ? data.displayLabel.value
          : this.displayLabel,
      subjectType: data.subjectType.present
          ? data.subjectType.value
          : this.subjectType,
      interventionZoneId: data.interventionZoneId.present
          ? data.interventionZoneId.value
          : this.interventionZoneId,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      lastBaselineSummaryJson: data.lastBaselineSummaryJson.present
          ? data.lastBaselineSummaryJson.value
          : this.lastBaselineSummaryJson,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      syncErrorMessage: data.syncErrorMessage.present
          ? data.syncErrorMessage.value
          : this.syncErrorMessage,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubjectRow(')
          ..write('id: $id, ')
          ..write('localUuid: $localUuid, ')
          ..write('organizationId: $organizationId, ')
          ..write('externalCode: $externalCode, ')
          ..write('displayLabel: $displayLabel, ')
          ..write('subjectType: $subjectType, ')
          ..write('interventionZoneId: $interventionZoneId, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('lastBaselineSummaryJson: $lastBaselineSummaryJson, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncErrorMessage: $syncErrorMessage, ')
          ..write('searchText: $searchText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    localUuid,
    organizationId,
    externalCode,
    displayLabel,
    subjectType,
    interventionZoneId,
    metadataJson,
    lastBaselineSummaryJson,
    isSynced,
    syncErrorMessage,
    searchText,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubjectRow &&
          other.id == this.id &&
          other.localUuid == this.localUuid &&
          other.organizationId == this.organizationId &&
          other.externalCode == this.externalCode &&
          other.displayLabel == this.displayLabel &&
          other.subjectType == this.subjectType &&
          other.interventionZoneId == this.interventionZoneId &&
          other.metadataJson == this.metadataJson &&
          other.lastBaselineSummaryJson == this.lastBaselineSummaryJson &&
          other.isSynced == this.isSynced &&
          other.syncErrorMessage == this.syncErrorMessage &&
          other.searchText == this.searchText);
}

class LocalSubjectsCompanion extends UpdateCompanion<SubjectRow> {
  final Value<int?> id;
  final Value<String> localUuid;
  final Value<int?> organizationId;
  final Value<String?> externalCode;
  final Value<String> displayLabel;
  final Value<String> subjectType;
  final Value<int?> interventionZoneId;
  final Value<String?> metadataJson;
  final Value<String?> lastBaselineSummaryJson;
  final Value<bool> isSynced;
  final Value<String?> syncErrorMessage;
  final Value<String> searchText;
  final Value<int> rowid;
  const LocalSubjectsCompanion({
    this.id = const Value.absent(),
    this.localUuid = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.externalCode = const Value.absent(),
    this.displayLabel = const Value.absent(),
    this.subjectType = const Value.absent(),
    this.interventionZoneId = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.lastBaselineSummaryJson = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.syncErrorMessage = const Value.absent(),
    this.searchText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSubjectsCompanion.insert({
    this.id = const Value.absent(),
    required String localUuid,
    this.organizationId = const Value.absent(),
    this.externalCode = const Value.absent(),
    required String displayLabel,
    required String subjectType,
    this.interventionZoneId = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.lastBaselineSummaryJson = const Value.absent(),
    required bool isSynced,
    this.syncErrorMessage = const Value.absent(),
    required String searchText,
    this.rowid = const Value.absent(),
  }) : localUuid = Value(localUuid),
       displayLabel = Value(displayLabel),
       subjectType = Value(subjectType),
       isSynced = Value(isSynced),
       searchText = Value(searchText);
  static Insertable<SubjectRow> custom({
    Expression<int>? id,
    Expression<String>? localUuid,
    Expression<int>? organizationId,
    Expression<String>? externalCode,
    Expression<String>? displayLabel,
    Expression<String>? subjectType,
    Expression<int>? interventionZoneId,
    Expression<String>? metadataJson,
    Expression<String>? lastBaselineSummaryJson,
    Expression<bool>? isSynced,
    Expression<String>? syncErrorMessage,
    Expression<String>? searchText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (localUuid != null) 'local_uuid': localUuid,
      if (organizationId != null) 'organization_id': organizationId,
      if (externalCode != null) 'external_code': externalCode,
      if (displayLabel != null) 'display_label': displayLabel,
      if (subjectType != null) 'subject_type': subjectType,
      if (interventionZoneId != null)
        'intervention_zone_id': interventionZoneId,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (lastBaselineSummaryJson != null)
        'last_baseline_summary_json': lastBaselineSummaryJson,
      if (isSynced != null) 'is_synced': isSynced,
      if (syncErrorMessage != null) 'sync_error_message': syncErrorMessage,
      if (searchText != null) 'search_text': searchText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSubjectsCompanion copyWith({
    Value<int?>? id,
    Value<String>? localUuid,
    Value<int?>? organizationId,
    Value<String?>? externalCode,
    Value<String>? displayLabel,
    Value<String>? subjectType,
    Value<int?>? interventionZoneId,
    Value<String?>? metadataJson,
    Value<String?>? lastBaselineSummaryJson,
    Value<bool>? isSynced,
    Value<String?>? syncErrorMessage,
    Value<String>? searchText,
    Value<int>? rowid,
  }) {
    return LocalSubjectsCompanion(
      id: id ?? this.id,
      localUuid: localUuid ?? this.localUuid,
      organizationId: organizationId ?? this.organizationId,
      externalCode: externalCode ?? this.externalCode,
      displayLabel: displayLabel ?? this.displayLabel,
      subjectType: subjectType ?? this.subjectType,
      interventionZoneId: interventionZoneId ?? this.interventionZoneId,
      metadataJson: metadataJson ?? this.metadataJson,
      lastBaselineSummaryJson:
          lastBaselineSummaryJson ?? this.lastBaselineSummaryJson,
      isSynced: isSynced ?? this.isSynced,
      syncErrorMessage: syncErrorMessage ?? this.syncErrorMessage,
      searchText: searchText ?? this.searchText,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (localUuid.present) {
      map['local_uuid'] = Variable<String>(localUuid.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<int>(organizationId.value);
    }
    if (externalCode.present) {
      map['external_code'] = Variable<String>(externalCode.value);
    }
    if (displayLabel.present) {
      map['display_label'] = Variable<String>(displayLabel.value);
    }
    if (subjectType.present) {
      map['subject_type'] = Variable<String>(subjectType.value);
    }
    if (interventionZoneId.present) {
      map['intervention_zone_id'] = Variable<int>(interventionZoneId.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (lastBaselineSummaryJson.present) {
      map['last_baseline_summary_json'] = Variable<String>(
        lastBaselineSummaryJson.value,
      );
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (syncErrorMessage.present) {
      map['sync_error_message'] = Variable<String>(syncErrorMessage.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubjectsCompanion(')
          ..write('id: $id, ')
          ..write('localUuid: $localUuid, ')
          ..write('organizationId: $organizationId, ')
          ..write('externalCode: $externalCode, ')
          ..write('displayLabel: $displayLabel, ')
          ..write('subjectType: $subjectType, ')
          ..write('interventionZoneId: $interventionZoneId, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('lastBaselineSummaryJson: $lastBaselineSummaryJson, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncErrorMessage: $syncErrorMessage, ')
          ..write('searchText: $searchText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalResponsesTable extends LocalResponses
    with TableInfo<$LocalResponsesTable, ResponseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _clientUuidMeta = const VerificationMeta(
    'clientUuid',
  );
  @override
  late final GeneratedColumn<String> clientUuid = GeneratedColumn<String>(
    'client_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _surveyIdMeta = const VerificationMeta(
    'surveyId',
  );
  @override
  late final GeneratedColumn<int> surveyId = GeneratedColumn<int>(
    'survey_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _surveyVersionIdMeta = const VerificationMeta(
    'surveyVersionId',
  );
  @override
  late final GeneratedColumn<int> surveyVersionId = GeneratedColumn<int>(
    'survey_version_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_survey_versions (id)',
    ),
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<int> subjectId = GeneratedColumn<int>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectLocalUuidMeta = const VerificationMeta(
    'subjectLocalUuid',
  );
  @override
  late final GeneratedColumn<String> subjectLocalUuid = GeneratedColumn<String>(
    'subject_local_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_subjects (local_uuid)',
    ),
  );
  static const VerificationMeta _parentResponseIdMeta = const VerificationMeta(
    'parentResponseId',
  );
  @override
  late final GeneratedColumn<int> parentResponseId = GeneratedColumn<int>(
    'parent_response_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _interventionZoneIdMeta =
      const VerificationMeta('interventionZoneId');
  @override
  late final GeneratedColumn<int> interventionZoneId = GeneratedColumn<int>(
    'intervention_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectedAtMeta = const VerificationMeta(
    'collectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> collectedAt = GeneratedColumn<DateTime>(
    'collected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsLatMeta = const VerificationMeta('gpsLat');
  @override
  late final GeneratedColumn<double> gpsLat = GeneratedColumn<double>(
    'gps_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsLngMeta = const VerificationMeta('gpsLng');
  @override
  late final GeneratedColumn<double> gpsLng = GeneratedColumn<double>(
    'gps_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gpsAccuracyMeta = const VerificationMeta(
    'gpsAccuracy',
  );
  @override
  late final GeneratedColumn<double> gpsAccuracy = GeneratedColumn<double>(
    'gps_accuracy',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncErrorMessageMeta = const VerificationMeta(
    'syncErrorMessage',
  );
  @override
  late final GeneratedColumn<String> syncErrorMessage = GeneratedColumn<String>(
    'sync_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSectionIndexMeta = const VerificationMeta(
    'lastSectionIndex',
  );
  @override
  late final GeneratedColumn<int> lastSectionIndex = GeneratedColumn<int>(
    'last_section_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientUuid,
    surveyId,
    surveyVersionId,
    subjectId,
    subjectLocalUuid,
    parentResponseId,
    interventionZoneId,
    collectedAt,
    syncedAt,
    gpsLat,
    gpsLng,
    gpsAccuracy,
    syncStatus,
    syncErrorMessage,
    lastSectionIndex,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_responses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResponseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_uuid')) {
      context.handle(
        _clientUuidMeta,
        clientUuid.isAcceptableOrUnknown(data['client_uuid']!, _clientUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_clientUuidMeta);
    }
    if (data.containsKey('survey_id')) {
      context.handle(
        _surveyIdMeta,
        surveyId.isAcceptableOrUnknown(data['survey_id']!, _surveyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_surveyIdMeta);
    }
    if (data.containsKey('survey_version_id')) {
      context.handle(
        _surveyVersionIdMeta,
        surveyVersionId.isAcceptableOrUnknown(
          data['survey_version_id']!,
          _surveyVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_surveyVersionIdMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    if (data.containsKey('subject_local_uuid')) {
      context.handle(
        _subjectLocalUuidMeta,
        subjectLocalUuid.isAcceptableOrUnknown(
          data['subject_local_uuid']!,
          _subjectLocalUuidMeta,
        ),
      );
    }
    if (data.containsKey('parent_response_id')) {
      context.handle(
        _parentResponseIdMeta,
        parentResponseId.isAcceptableOrUnknown(
          data['parent_response_id']!,
          _parentResponseIdMeta,
        ),
      );
    }
    if (data.containsKey('intervention_zone_id')) {
      context.handle(
        _interventionZoneIdMeta,
        interventionZoneId.isAcceptableOrUnknown(
          data['intervention_zone_id']!,
          _interventionZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('collected_at')) {
      context.handle(
        _collectedAtMeta,
        collectedAt.isAcceptableOrUnknown(
          data['collected_at']!,
          _collectedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('gps_lat')) {
      context.handle(
        _gpsLatMeta,
        gpsLat.isAcceptableOrUnknown(data['gps_lat']!, _gpsLatMeta),
      );
    }
    if (data.containsKey('gps_lng')) {
      context.handle(
        _gpsLngMeta,
        gpsLng.isAcceptableOrUnknown(data['gps_lng']!, _gpsLngMeta),
      );
    }
    if (data.containsKey('gps_accuracy')) {
      context.handle(
        _gpsAccuracyMeta,
        gpsAccuracy.isAcceptableOrUnknown(
          data['gps_accuracy']!,
          _gpsAccuracyMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('sync_error_message')) {
      context.handle(
        _syncErrorMessageMeta,
        syncErrorMessage.isAcceptableOrUnknown(
          data['sync_error_message']!,
          _syncErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('last_section_index')) {
      context.handle(
        _lastSectionIndexMeta,
        lastSectionIndex.isAcceptableOrUnknown(
          data['last_section_index']!,
          _lastSectionIndexMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResponseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResponseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_uuid'],
      )!,
      surveyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}survey_id'],
      )!,
      surveyVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}survey_version_id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subject_id'],
      ),
      subjectLocalUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_local_uuid'],
      ),
      parentResponseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_response_id'],
      ),
      interventionZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intervention_zone_id'],
      ),
      collectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}collected_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      gpsLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lat'],
      ),
      gpsLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_lng'],
      ),
      gpsAccuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_accuracy'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      syncErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error_message'],
      ),
      lastSectionIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_section_index'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalResponsesTable createAlias(String alias) {
    return $LocalResponsesTable(attachedDatabase, alias);
  }
}

class ResponseRow extends DataClass implements Insertable<ResponseRow> {
  final int id;
  final String clientUuid;
  final int surveyId;
  final int surveyVersionId;
  final int? subjectId;
  final String? subjectLocalUuid;
  final int? parentResponseId;
  final int? interventionZoneId;
  final DateTime collectedAt;
  final DateTime? syncedAt;
  final double? gpsLat;
  final double? gpsLng;
  final double? gpsAccuracy;

  /// `draft`, `ready_to_sync`, `syncing`, `synced` ou `error`.
  final String syncStatus;
  final String? syncErrorMessage;

  /// Section ouverte en dernier, pour reprendre au même endroit.
  final int lastSectionIndex;
  final DateTime updatedAt;
  const ResponseRow({
    required this.id,
    required this.clientUuid,
    required this.surveyId,
    required this.surveyVersionId,
    this.subjectId,
    this.subjectLocalUuid,
    this.parentResponseId,
    this.interventionZoneId,
    required this.collectedAt,
    this.syncedAt,
    this.gpsLat,
    this.gpsLng,
    this.gpsAccuracy,
    required this.syncStatus,
    this.syncErrorMessage,
    required this.lastSectionIndex,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_uuid'] = Variable<String>(clientUuid);
    map['survey_id'] = Variable<int>(surveyId);
    map['survey_version_id'] = Variable<int>(surveyVersionId);
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<int>(subjectId);
    }
    if (!nullToAbsent || subjectLocalUuid != null) {
      map['subject_local_uuid'] = Variable<String>(subjectLocalUuid);
    }
    if (!nullToAbsent || parentResponseId != null) {
      map['parent_response_id'] = Variable<int>(parentResponseId);
    }
    if (!nullToAbsent || interventionZoneId != null) {
      map['intervention_zone_id'] = Variable<int>(interventionZoneId);
    }
    map['collected_at'] = Variable<DateTime>(collectedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    if (!nullToAbsent || gpsLat != null) {
      map['gps_lat'] = Variable<double>(gpsLat);
    }
    if (!nullToAbsent || gpsLng != null) {
      map['gps_lng'] = Variable<double>(gpsLng);
    }
    if (!nullToAbsent || gpsAccuracy != null) {
      map['gps_accuracy'] = Variable<double>(gpsAccuracy);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || syncErrorMessage != null) {
      map['sync_error_message'] = Variable<String>(syncErrorMessage);
    }
    map['last_section_index'] = Variable<int>(lastSectionIndex);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalResponsesCompanion toCompanion(bool nullToAbsent) {
    return LocalResponsesCompanion(
      id: Value(id),
      clientUuid: Value(clientUuid),
      surveyId: Value(surveyId),
      surveyVersionId: Value(surveyVersionId),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
      subjectLocalUuid: subjectLocalUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectLocalUuid),
      parentResponseId: parentResponseId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentResponseId),
      interventionZoneId: interventionZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(interventionZoneId),
      collectedAt: Value(collectedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      gpsLat: gpsLat == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLat),
      gpsLng: gpsLng == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsLng),
      gpsAccuracy: gpsAccuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsAccuracy),
      syncStatus: Value(syncStatus),
      syncErrorMessage: syncErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(syncErrorMessage),
      lastSectionIndex: Value(lastSectionIndex),
      updatedAt: Value(updatedAt),
    );
  }

  factory ResponseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResponseRow(
      id: serializer.fromJson<int>(json['id']),
      clientUuid: serializer.fromJson<String>(json['clientUuid']),
      surveyId: serializer.fromJson<int>(json['surveyId']),
      surveyVersionId: serializer.fromJson<int>(json['surveyVersionId']),
      subjectId: serializer.fromJson<int?>(json['subjectId']),
      subjectLocalUuid: serializer.fromJson<String?>(json['subjectLocalUuid']),
      parentResponseId: serializer.fromJson<int?>(json['parentResponseId']),
      interventionZoneId: serializer.fromJson<int?>(json['interventionZoneId']),
      collectedAt: serializer.fromJson<DateTime>(json['collectedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      gpsLat: serializer.fromJson<double?>(json['gpsLat']),
      gpsLng: serializer.fromJson<double?>(json['gpsLng']),
      gpsAccuracy: serializer.fromJson<double?>(json['gpsAccuracy']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      syncErrorMessage: serializer.fromJson<String?>(json['syncErrorMessage']),
      lastSectionIndex: serializer.fromJson<int>(json['lastSectionIndex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientUuid': serializer.toJson<String>(clientUuid),
      'surveyId': serializer.toJson<int>(surveyId),
      'surveyVersionId': serializer.toJson<int>(surveyVersionId),
      'subjectId': serializer.toJson<int?>(subjectId),
      'subjectLocalUuid': serializer.toJson<String?>(subjectLocalUuid),
      'parentResponseId': serializer.toJson<int?>(parentResponseId),
      'interventionZoneId': serializer.toJson<int?>(interventionZoneId),
      'collectedAt': serializer.toJson<DateTime>(collectedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'gpsLat': serializer.toJson<double?>(gpsLat),
      'gpsLng': serializer.toJson<double?>(gpsLng),
      'gpsAccuracy': serializer.toJson<double?>(gpsAccuracy),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'syncErrorMessage': serializer.toJson<String?>(syncErrorMessage),
      'lastSectionIndex': serializer.toJson<int>(lastSectionIndex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ResponseRow copyWith({
    int? id,
    String? clientUuid,
    int? surveyId,
    int? surveyVersionId,
    Value<int?> subjectId = const Value.absent(),
    Value<String?> subjectLocalUuid = const Value.absent(),
    Value<int?> parentResponseId = const Value.absent(),
    Value<int?> interventionZoneId = const Value.absent(),
    DateTime? collectedAt,
    Value<DateTime?> syncedAt = const Value.absent(),
    Value<double?> gpsLat = const Value.absent(),
    Value<double?> gpsLng = const Value.absent(),
    Value<double?> gpsAccuracy = const Value.absent(),
    String? syncStatus,
    Value<String?> syncErrorMessage = const Value.absent(),
    int? lastSectionIndex,
    DateTime? updatedAt,
  }) => ResponseRow(
    id: id ?? this.id,
    clientUuid: clientUuid ?? this.clientUuid,
    surveyId: surveyId ?? this.surveyId,
    surveyVersionId: surveyVersionId ?? this.surveyVersionId,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
    subjectLocalUuid: subjectLocalUuid.present
        ? subjectLocalUuid.value
        : this.subjectLocalUuid,
    parentResponseId: parentResponseId.present
        ? parentResponseId.value
        : this.parentResponseId,
    interventionZoneId: interventionZoneId.present
        ? interventionZoneId.value
        : this.interventionZoneId,
    collectedAt: collectedAt ?? this.collectedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    gpsLat: gpsLat.present ? gpsLat.value : this.gpsLat,
    gpsLng: gpsLng.present ? gpsLng.value : this.gpsLng,
    gpsAccuracy: gpsAccuracy.present ? gpsAccuracy.value : this.gpsAccuracy,
    syncStatus: syncStatus ?? this.syncStatus,
    syncErrorMessage: syncErrorMessage.present
        ? syncErrorMessage.value
        : this.syncErrorMessage,
    lastSectionIndex: lastSectionIndex ?? this.lastSectionIndex,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ResponseRow copyWithCompanion(LocalResponsesCompanion data) {
    return ResponseRow(
      id: data.id.present ? data.id.value : this.id,
      clientUuid: data.clientUuid.present
          ? data.clientUuid.value
          : this.clientUuid,
      surveyId: data.surveyId.present ? data.surveyId.value : this.surveyId,
      surveyVersionId: data.surveyVersionId.present
          ? data.surveyVersionId.value
          : this.surveyVersionId,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      subjectLocalUuid: data.subjectLocalUuid.present
          ? data.subjectLocalUuid.value
          : this.subjectLocalUuid,
      parentResponseId: data.parentResponseId.present
          ? data.parentResponseId.value
          : this.parentResponseId,
      interventionZoneId: data.interventionZoneId.present
          ? data.interventionZoneId.value
          : this.interventionZoneId,
      collectedAt: data.collectedAt.present
          ? data.collectedAt.value
          : this.collectedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      gpsLat: data.gpsLat.present ? data.gpsLat.value : this.gpsLat,
      gpsLng: data.gpsLng.present ? data.gpsLng.value : this.gpsLng,
      gpsAccuracy: data.gpsAccuracy.present
          ? data.gpsAccuracy.value
          : this.gpsAccuracy,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncErrorMessage: data.syncErrorMessage.present
          ? data.syncErrorMessage.value
          : this.syncErrorMessage,
      lastSectionIndex: data.lastSectionIndex.present
          ? data.lastSectionIndex.value
          : this.lastSectionIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResponseRow(')
          ..write('id: $id, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('surveyId: $surveyId, ')
          ..write('surveyVersionId: $surveyVersionId, ')
          ..write('subjectId: $subjectId, ')
          ..write('subjectLocalUuid: $subjectLocalUuid, ')
          ..write('parentResponseId: $parentResponseId, ')
          ..write('interventionZoneId: $interventionZoneId, ')
          ..write('collectedAt: $collectedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('gpsAccuracy: $gpsAccuracy, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncErrorMessage: $syncErrorMessage, ')
          ..write('lastSectionIndex: $lastSectionIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clientUuid,
    surveyId,
    surveyVersionId,
    subjectId,
    subjectLocalUuid,
    parentResponseId,
    interventionZoneId,
    collectedAt,
    syncedAt,
    gpsLat,
    gpsLng,
    gpsAccuracy,
    syncStatus,
    syncErrorMessage,
    lastSectionIndex,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResponseRow &&
          other.id == this.id &&
          other.clientUuid == this.clientUuid &&
          other.surveyId == this.surveyId &&
          other.surveyVersionId == this.surveyVersionId &&
          other.subjectId == this.subjectId &&
          other.subjectLocalUuid == this.subjectLocalUuid &&
          other.parentResponseId == this.parentResponseId &&
          other.interventionZoneId == this.interventionZoneId &&
          other.collectedAt == this.collectedAt &&
          other.syncedAt == this.syncedAt &&
          other.gpsLat == this.gpsLat &&
          other.gpsLng == this.gpsLng &&
          other.gpsAccuracy == this.gpsAccuracy &&
          other.syncStatus == this.syncStatus &&
          other.syncErrorMessage == this.syncErrorMessage &&
          other.lastSectionIndex == this.lastSectionIndex &&
          other.updatedAt == this.updatedAt);
}

class LocalResponsesCompanion extends UpdateCompanion<ResponseRow> {
  final Value<int> id;
  final Value<String> clientUuid;
  final Value<int> surveyId;
  final Value<int> surveyVersionId;
  final Value<int?> subjectId;
  final Value<String?> subjectLocalUuid;
  final Value<int?> parentResponseId;
  final Value<int?> interventionZoneId;
  final Value<DateTime> collectedAt;
  final Value<DateTime?> syncedAt;
  final Value<double?> gpsLat;
  final Value<double?> gpsLng;
  final Value<double?> gpsAccuracy;
  final Value<String> syncStatus;
  final Value<String?> syncErrorMessage;
  final Value<int> lastSectionIndex;
  final Value<DateTime> updatedAt;
  const LocalResponsesCompanion({
    this.id = const Value.absent(),
    this.clientUuid = const Value.absent(),
    this.surveyId = const Value.absent(),
    this.surveyVersionId = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.subjectLocalUuid = const Value.absent(),
    this.parentResponseId = const Value.absent(),
    this.interventionZoneId = const Value.absent(),
    this.collectedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.gpsAccuracy = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncErrorMessage = const Value.absent(),
    this.lastSectionIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalResponsesCompanion.insert({
    this.id = const Value.absent(),
    required String clientUuid,
    required int surveyId,
    required int surveyVersionId,
    this.subjectId = const Value.absent(),
    this.subjectLocalUuid = const Value.absent(),
    this.parentResponseId = const Value.absent(),
    this.interventionZoneId = const Value.absent(),
    required DateTime collectedAt,
    this.syncedAt = const Value.absent(),
    this.gpsLat = const Value.absent(),
    this.gpsLng = const Value.absent(),
    this.gpsAccuracy = const Value.absent(),
    required String syncStatus,
    this.syncErrorMessage = const Value.absent(),
    this.lastSectionIndex = const Value.absent(),
    required DateTime updatedAt,
  }) : clientUuid = Value(clientUuid),
       surveyId = Value(surveyId),
       surveyVersionId = Value(surveyVersionId),
       collectedAt = Value(collectedAt),
       syncStatus = Value(syncStatus),
       updatedAt = Value(updatedAt);
  static Insertable<ResponseRow> custom({
    Expression<int>? id,
    Expression<String>? clientUuid,
    Expression<int>? surveyId,
    Expression<int>? surveyVersionId,
    Expression<int>? subjectId,
    Expression<String>? subjectLocalUuid,
    Expression<int>? parentResponseId,
    Expression<int>? interventionZoneId,
    Expression<DateTime>? collectedAt,
    Expression<DateTime>? syncedAt,
    Expression<double>? gpsLat,
    Expression<double>? gpsLng,
    Expression<double>? gpsAccuracy,
    Expression<String>? syncStatus,
    Expression<String>? syncErrorMessage,
    Expression<int>? lastSectionIndex,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientUuid != null) 'client_uuid': clientUuid,
      if (surveyId != null) 'survey_id': surveyId,
      if (surveyVersionId != null) 'survey_version_id': surveyVersionId,
      if (subjectId != null) 'subject_id': subjectId,
      if (subjectLocalUuid != null) 'subject_local_uuid': subjectLocalUuid,
      if (parentResponseId != null) 'parent_response_id': parentResponseId,
      if (interventionZoneId != null)
        'intervention_zone_id': interventionZoneId,
      if (collectedAt != null) 'collected_at': collectedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (gpsLat != null) 'gps_lat': gpsLat,
      if (gpsLng != null) 'gps_lng': gpsLng,
      if (gpsAccuracy != null) 'gps_accuracy': gpsAccuracy,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncErrorMessage != null) 'sync_error_message': syncErrorMessage,
      if (lastSectionIndex != null) 'last_section_index': lastSectionIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalResponsesCompanion copyWith({
    Value<int>? id,
    Value<String>? clientUuid,
    Value<int>? surveyId,
    Value<int>? surveyVersionId,
    Value<int?>? subjectId,
    Value<String?>? subjectLocalUuid,
    Value<int?>? parentResponseId,
    Value<int?>? interventionZoneId,
    Value<DateTime>? collectedAt,
    Value<DateTime?>? syncedAt,
    Value<double?>? gpsLat,
    Value<double?>? gpsLng,
    Value<double?>? gpsAccuracy,
    Value<String>? syncStatus,
    Value<String?>? syncErrorMessage,
    Value<int>? lastSectionIndex,
    Value<DateTime>? updatedAt,
  }) {
    return LocalResponsesCompanion(
      id: id ?? this.id,
      clientUuid: clientUuid ?? this.clientUuid,
      surveyId: surveyId ?? this.surveyId,
      surveyVersionId: surveyVersionId ?? this.surveyVersionId,
      subjectId: subjectId ?? this.subjectId,
      subjectLocalUuid: subjectLocalUuid ?? this.subjectLocalUuid,
      parentResponseId: parentResponseId ?? this.parentResponseId,
      interventionZoneId: interventionZoneId ?? this.interventionZoneId,
      collectedAt: collectedAt ?? this.collectedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      gpsLat: gpsLat ?? this.gpsLat,
      gpsLng: gpsLng ?? this.gpsLng,
      gpsAccuracy: gpsAccuracy ?? this.gpsAccuracy,
      syncStatus: syncStatus ?? this.syncStatus,
      syncErrorMessage: syncErrorMessage ?? this.syncErrorMessage,
      lastSectionIndex: lastSectionIndex ?? this.lastSectionIndex,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientUuid.present) {
      map['client_uuid'] = Variable<String>(clientUuid.value);
    }
    if (surveyId.present) {
      map['survey_id'] = Variable<int>(surveyId.value);
    }
    if (surveyVersionId.present) {
      map['survey_version_id'] = Variable<int>(surveyVersionId.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<int>(subjectId.value);
    }
    if (subjectLocalUuid.present) {
      map['subject_local_uuid'] = Variable<String>(subjectLocalUuid.value);
    }
    if (parentResponseId.present) {
      map['parent_response_id'] = Variable<int>(parentResponseId.value);
    }
    if (interventionZoneId.present) {
      map['intervention_zone_id'] = Variable<int>(interventionZoneId.value);
    }
    if (collectedAt.present) {
      map['collected_at'] = Variable<DateTime>(collectedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (gpsLat.present) {
      map['gps_lat'] = Variable<double>(gpsLat.value);
    }
    if (gpsLng.present) {
      map['gps_lng'] = Variable<double>(gpsLng.value);
    }
    if (gpsAccuracy.present) {
      map['gps_accuracy'] = Variable<double>(gpsAccuracy.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (syncErrorMessage.present) {
      map['sync_error_message'] = Variable<String>(syncErrorMessage.value);
    }
    if (lastSectionIndex.present) {
      map['last_section_index'] = Variable<int>(lastSectionIndex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalResponsesCompanion(')
          ..write('id: $id, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('surveyId: $surveyId, ')
          ..write('surveyVersionId: $surveyVersionId, ')
          ..write('subjectId: $subjectId, ')
          ..write('subjectLocalUuid: $subjectLocalUuid, ')
          ..write('parentResponseId: $parentResponseId, ')
          ..write('interventionZoneId: $interventionZoneId, ')
          ..write('collectedAt: $collectedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('gpsLat: $gpsLat, ')
          ..write('gpsLng: $gpsLng, ')
          ..write('gpsAccuracy: $gpsAccuracy, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncErrorMessage: $syncErrorMessage, ')
          ..write('lastSectionIndex: $lastSectionIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalAnswersTable extends LocalAnswers
    with TableInfo<$LocalAnswersTable, AnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _responseClientUuidMeta =
      const VerificationMeta('responseClientUuid');
  @override
  late final GeneratedColumn<String> responseClientUuid =
      GeneratedColumn<String>(
        'response_client_uuid',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_responses (client_uuid) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCodeMeta = const VerificationMeta(
    'questionCode',
  );
  @override
  late final GeneratedColumn<String> questionCode = GeneratedColumn<String>(
    'question_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueTextMeta = const VerificationMeta(
    'valueText',
  );
  @override
  late final GeneratedColumn<String> valueText = GeneratedColumn<String>(
    'value_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueNumberMeta = const VerificationMeta(
    'valueNumber',
  );
  @override
  late final GeneratedColumn<double> valueNumber = GeneratedColumn<double>(
    'value_number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attachmentLocalPathMeta =
      const VerificationMeta('attachmentLocalPath');
  @override
  late final GeneratedColumn<String> attachmentLocalPath =
      GeneratedColumn<String>(
        'attachment_local_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _attachmentUploadedMeta =
      const VerificationMeta('attachmentUploaded');
  @override
  late final GeneratedColumn<bool> attachmentUploaded = GeneratedColumn<bool>(
    'attachment_uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("attachment_uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    responseClientUuid,
    questionId,
    questionCode,
    valueText,
    valueNumber,
    valueJson,
    attachmentLocalPath,
    attachmentUploaded,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('response_client_uuid')) {
      context.handle(
        _responseClientUuidMeta,
        responseClientUuid.isAcceptableOrUnknown(
          data['response_client_uuid']!,
          _responseClientUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseClientUuidMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('question_code')) {
      context.handle(
        _questionCodeMeta,
        questionCode.isAcceptableOrUnknown(
          data['question_code']!,
          _questionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCodeMeta);
    }
    if (data.containsKey('value_text')) {
      context.handle(
        _valueTextMeta,
        valueText.isAcceptableOrUnknown(data['value_text']!, _valueTextMeta),
      );
    }
    if (data.containsKey('value_number')) {
      context.handle(
        _valueNumberMeta,
        valueNumber.isAcceptableOrUnknown(
          data['value_number']!,
          _valueNumberMeta,
        ),
      );
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    }
    if (data.containsKey('attachment_local_path')) {
      context.handle(
        _attachmentLocalPathMeta,
        attachmentLocalPath.isAcceptableOrUnknown(
          data['attachment_local_path']!,
          _attachmentLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('attachment_uploaded')) {
      context.handle(
        _attachmentUploadedMeta,
        attachmentUploaded.isAcceptableOrUnknown(
          data['attachment_uploaded']!,
          _attachmentUploadedMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {responseClientUuid, questionId},
  ];
  @override
  AnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      responseClientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_client_uuid'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      questionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_code'],
      )!,
      valueText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_text'],
      ),
      valueNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_number'],
      ),
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      ),
      attachmentLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_local_path'],
      ),
      attachmentUploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}attachment_uploaded'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalAnswersTable createAlias(String alias) {
    return $LocalAnswersTable(attachedDatabase, alias);
  }
}

class AnswerRow extends DataClass implements Insertable<AnswerRow> {
  final int id;
  final String responseClientUuid;
  final int questionId;
  final String questionCode;
  final String? valueText;
  final double? valueNumber;
  final String? valueJson;

  /// Chemin relatif au dossier documents (le chemin absolu change sous iOS).
  final String? attachmentLocalPath;
  final bool attachmentUploaded;
  final DateTime updatedAt;
  const AnswerRow({
    required this.id,
    required this.responseClientUuid,
    required this.questionId,
    required this.questionCode,
    this.valueText,
    this.valueNumber,
    this.valueJson,
    this.attachmentLocalPath,
    required this.attachmentUploaded,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['response_client_uuid'] = Variable<String>(responseClientUuid);
    map['question_id'] = Variable<int>(questionId);
    map['question_code'] = Variable<String>(questionCode);
    if (!nullToAbsent || valueText != null) {
      map['value_text'] = Variable<String>(valueText);
    }
    if (!nullToAbsent || valueNumber != null) {
      map['value_number'] = Variable<double>(valueNumber);
    }
    if (!nullToAbsent || valueJson != null) {
      map['value_json'] = Variable<String>(valueJson);
    }
    if (!nullToAbsent || attachmentLocalPath != null) {
      map['attachment_local_path'] = Variable<String>(attachmentLocalPath);
    }
    map['attachment_uploaded'] = Variable<bool>(attachmentUploaded);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalAnswersCompanion toCompanion(bool nullToAbsent) {
    return LocalAnswersCompanion(
      id: Value(id),
      responseClientUuid: Value(responseClientUuid),
      questionId: Value(questionId),
      questionCode: Value(questionCode),
      valueText: valueText == null && nullToAbsent
          ? const Value.absent()
          : Value(valueText),
      valueNumber: valueNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(valueNumber),
      valueJson: valueJson == null && nullToAbsent
          ? const Value.absent()
          : Value(valueJson),
      attachmentLocalPath: attachmentLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentLocalPath),
      attachmentUploaded: Value(attachmentUploaded),
      updatedAt: Value(updatedAt),
    );
  }

  factory AnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnswerRow(
      id: serializer.fromJson<int>(json['id']),
      responseClientUuid: serializer.fromJson<String>(
        json['responseClientUuid'],
      ),
      questionId: serializer.fromJson<int>(json['questionId']),
      questionCode: serializer.fromJson<String>(json['questionCode']),
      valueText: serializer.fromJson<String?>(json['valueText']),
      valueNumber: serializer.fromJson<double?>(json['valueNumber']),
      valueJson: serializer.fromJson<String?>(json['valueJson']),
      attachmentLocalPath: serializer.fromJson<String?>(
        json['attachmentLocalPath'],
      ),
      attachmentUploaded: serializer.fromJson<bool>(json['attachmentUploaded']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'responseClientUuid': serializer.toJson<String>(responseClientUuid),
      'questionId': serializer.toJson<int>(questionId),
      'questionCode': serializer.toJson<String>(questionCode),
      'valueText': serializer.toJson<String?>(valueText),
      'valueNumber': serializer.toJson<double?>(valueNumber),
      'valueJson': serializer.toJson<String?>(valueJson),
      'attachmentLocalPath': serializer.toJson<String?>(attachmentLocalPath),
      'attachmentUploaded': serializer.toJson<bool>(attachmentUploaded),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AnswerRow copyWith({
    int? id,
    String? responseClientUuid,
    int? questionId,
    String? questionCode,
    Value<String?> valueText = const Value.absent(),
    Value<double?> valueNumber = const Value.absent(),
    Value<String?> valueJson = const Value.absent(),
    Value<String?> attachmentLocalPath = const Value.absent(),
    bool? attachmentUploaded,
    DateTime? updatedAt,
  }) => AnswerRow(
    id: id ?? this.id,
    responseClientUuid: responseClientUuid ?? this.responseClientUuid,
    questionId: questionId ?? this.questionId,
    questionCode: questionCode ?? this.questionCode,
    valueText: valueText.present ? valueText.value : this.valueText,
    valueNumber: valueNumber.present ? valueNumber.value : this.valueNumber,
    valueJson: valueJson.present ? valueJson.value : this.valueJson,
    attachmentLocalPath: attachmentLocalPath.present
        ? attachmentLocalPath.value
        : this.attachmentLocalPath,
    attachmentUploaded: attachmentUploaded ?? this.attachmentUploaded,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AnswerRow copyWithCompanion(LocalAnswersCompanion data) {
    return AnswerRow(
      id: data.id.present ? data.id.value : this.id,
      responseClientUuid: data.responseClientUuid.present
          ? data.responseClientUuid.value
          : this.responseClientUuid,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      questionCode: data.questionCode.present
          ? data.questionCode.value
          : this.questionCode,
      valueText: data.valueText.present ? data.valueText.value : this.valueText,
      valueNumber: data.valueNumber.present
          ? data.valueNumber.value
          : this.valueNumber,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      attachmentLocalPath: data.attachmentLocalPath.present
          ? data.attachmentLocalPath.value
          : this.attachmentLocalPath,
      attachmentUploaded: data.attachmentUploaded.present
          ? data.attachmentUploaded.value
          : this.attachmentUploaded,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnswerRow(')
          ..write('id: $id, ')
          ..write('responseClientUuid: $responseClientUuid, ')
          ..write('questionId: $questionId, ')
          ..write('questionCode: $questionCode, ')
          ..write('valueText: $valueText, ')
          ..write('valueNumber: $valueNumber, ')
          ..write('valueJson: $valueJson, ')
          ..write('attachmentLocalPath: $attachmentLocalPath, ')
          ..write('attachmentUploaded: $attachmentUploaded, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    responseClientUuid,
    questionId,
    questionCode,
    valueText,
    valueNumber,
    valueJson,
    attachmentLocalPath,
    attachmentUploaded,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnswerRow &&
          other.id == this.id &&
          other.responseClientUuid == this.responseClientUuid &&
          other.questionId == this.questionId &&
          other.questionCode == this.questionCode &&
          other.valueText == this.valueText &&
          other.valueNumber == this.valueNumber &&
          other.valueJson == this.valueJson &&
          other.attachmentLocalPath == this.attachmentLocalPath &&
          other.attachmentUploaded == this.attachmentUploaded &&
          other.updatedAt == this.updatedAt);
}

class LocalAnswersCompanion extends UpdateCompanion<AnswerRow> {
  final Value<int> id;
  final Value<String> responseClientUuid;
  final Value<int> questionId;
  final Value<String> questionCode;
  final Value<String?> valueText;
  final Value<double?> valueNumber;
  final Value<String?> valueJson;
  final Value<String?> attachmentLocalPath;
  final Value<bool> attachmentUploaded;
  final Value<DateTime> updatedAt;
  const LocalAnswersCompanion({
    this.id = const Value.absent(),
    this.responseClientUuid = const Value.absent(),
    this.questionId = const Value.absent(),
    this.questionCode = const Value.absent(),
    this.valueText = const Value.absent(),
    this.valueNumber = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.attachmentLocalPath = const Value.absent(),
    this.attachmentUploaded = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LocalAnswersCompanion.insert({
    this.id = const Value.absent(),
    required String responseClientUuid,
    required int questionId,
    required String questionCode,
    this.valueText = const Value.absent(),
    this.valueNumber = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.attachmentLocalPath = const Value.absent(),
    this.attachmentUploaded = const Value.absent(),
    required DateTime updatedAt,
  }) : responseClientUuid = Value(responseClientUuid),
       questionId = Value(questionId),
       questionCode = Value(questionCode),
       updatedAt = Value(updatedAt);
  static Insertable<AnswerRow> custom({
    Expression<int>? id,
    Expression<String>? responseClientUuid,
    Expression<int>? questionId,
    Expression<String>? questionCode,
    Expression<String>? valueText,
    Expression<double>? valueNumber,
    Expression<String>? valueJson,
    Expression<String>? attachmentLocalPath,
    Expression<bool>? attachmentUploaded,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (responseClientUuid != null)
        'response_client_uuid': responseClientUuid,
      if (questionId != null) 'question_id': questionId,
      if (questionCode != null) 'question_code': questionCode,
      if (valueText != null) 'value_text': valueText,
      if (valueNumber != null) 'value_number': valueNumber,
      if (valueJson != null) 'value_json': valueJson,
      if (attachmentLocalPath != null)
        'attachment_local_path': attachmentLocalPath,
      if (attachmentUploaded != null) 'attachment_uploaded': attachmentUploaded,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LocalAnswersCompanion copyWith({
    Value<int>? id,
    Value<String>? responseClientUuid,
    Value<int>? questionId,
    Value<String>? questionCode,
    Value<String?>? valueText,
    Value<double?>? valueNumber,
    Value<String?>? valueJson,
    Value<String?>? attachmentLocalPath,
    Value<bool>? attachmentUploaded,
    Value<DateTime>? updatedAt,
  }) {
    return LocalAnswersCompanion(
      id: id ?? this.id,
      responseClientUuid: responseClientUuid ?? this.responseClientUuid,
      questionId: questionId ?? this.questionId,
      questionCode: questionCode ?? this.questionCode,
      valueText: valueText ?? this.valueText,
      valueNumber: valueNumber ?? this.valueNumber,
      valueJson: valueJson ?? this.valueJson,
      attachmentLocalPath: attachmentLocalPath ?? this.attachmentLocalPath,
      attachmentUploaded: attachmentUploaded ?? this.attachmentUploaded,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (responseClientUuid.present) {
      map['response_client_uuid'] = Variable<String>(responseClientUuid.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (questionCode.present) {
      map['question_code'] = Variable<String>(questionCode.value);
    }
    if (valueText.present) {
      map['value_text'] = Variable<String>(valueText.value);
    }
    if (valueNumber.present) {
      map['value_number'] = Variable<double>(valueNumber.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (attachmentLocalPath.present) {
      map['attachment_local_path'] = Variable<String>(
        attachmentLocalPath.value,
      );
    }
    if (attachmentUploaded.present) {
      map['attachment_uploaded'] = Variable<bool>(attachmentUploaded.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAnswersCompanion(')
          ..write('id: $id, ')
          ..write('responseClientUuid: $responseClientUuid, ')
          ..write('questionId: $questionId, ')
          ..write('questionCode: $questionCode, ')
          ..write('valueText: $valueText, ')
          ..write('valueNumber: $valueNumber, ')
          ..write('valueJson: $valueJson, ')
          ..write('attachmentLocalPath: $attachmentLocalPath, ')
          ..write('attachmentUploaded: $attachmentUploaded, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalSyncLogsTable extends LocalSyncLogs
    with TableInfo<$LocalSyncLogsTable, SyncLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSyncLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordsCountMeta = const VerificationMeta(
    'recordsCount',
  );
  @override
  late final GeneratedColumn<int> recordsCount = GeneratedColumn<int>(
    'records_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    direction,
    status,
    recordsCount,
    details,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sync_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('records_count')) {
      context.handle(
        _recordsCountMeta,
        recordsCount.isAcceptableOrUnknown(
          data['records_count']!,
          _recordsCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordsCountMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      recordsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}records_count'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalSyncLogsTable createAlias(String alias) {
    return $LocalSyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLogRow extends DataClass implements Insertable<SyncLogRow> {
  final int id;
  final String direction;
  final String status;
  final int recordsCount;
  final String? details;
  final DateTime createdAt;
  const SyncLogRow({
    required this.id,
    required this.direction,
    required this.status,
    required this.recordsCount,
    this.details,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['direction'] = Variable<String>(direction);
    map['status'] = Variable<String>(status);
    map['records_count'] = Variable<int>(recordsCount);
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalSyncLogsCompanion toCompanion(bool nullToAbsent) {
    return LocalSyncLogsCompanion(
      id: Value(id),
      direction: Value(direction),
      status: Value(status),
      recordsCount: Value(recordsCount),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
      createdAt: Value(createdAt),
    );
  }

  factory SyncLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogRow(
      id: serializer.fromJson<int>(json['id']),
      direction: serializer.fromJson<String>(json['direction']),
      status: serializer.fromJson<String>(json['status']),
      recordsCount: serializer.fromJson<int>(json['recordsCount']),
      details: serializer.fromJson<String?>(json['details']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'direction': serializer.toJson<String>(direction),
      'status': serializer.toJson<String>(status),
      'recordsCount': serializer.toJson<int>(recordsCount),
      'details': serializer.toJson<String?>(details),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncLogRow copyWith({
    int? id,
    String? direction,
    String? status,
    int? recordsCount,
    Value<String?> details = const Value.absent(),
    DateTime? createdAt,
  }) => SyncLogRow(
    id: id ?? this.id,
    direction: direction ?? this.direction,
    status: status ?? this.status,
    recordsCount: recordsCount ?? this.recordsCount,
    details: details.present ? details.value : this.details,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncLogRow copyWithCompanion(LocalSyncLogsCompanion data) {
    return SyncLogRow(
      id: data.id.present ? data.id.value : this.id,
      direction: data.direction.present ? data.direction.value : this.direction,
      status: data.status.present ? data.status.value : this.status,
      recordsCount: data.recordsCount.present
          ? data.recordsCount.value
          : this.recordsCount,
      details: data.details.present ? data.details.value : this.details,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogRow(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('recordsCount: $recordsCount, ')
          ..write('details: $details, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, direction, status, recordsCount, details, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogRow &&
          other.id == this.id &&
          other.direction == this.direction &&
          other.status == this.status &&
          other.recordsCount == this.recordsCount &&
          other.details == this.details &&
          other.createdAt == this.createdAt);
}

class LocalSyncLogsCompanion extends UpdateCompanion<SyncLogRow> {
  final Value<int> id;
  final Value<String> direction;
  final Value<String> status;
  final Value<int> recordsCount;
  final Value<String?> details;
  final Value<DateTime> createdAt;
  const LocalSyncLogsCompanion({
    this.id = const Value.absent(),
    this.direction = const Value.absent(),
    this.status = const Value.absent(),
    this.recordsCount = const Value.absent(),
    this.details = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LocalSyncLogsCompanion.insert({
    this.id = const Value.absent(),
    required String direction,
    required String status,
    required int recordsCount,
    this.details = const Value.absent(),
    required DateTime createdAt,
  }) : direction = Value(direction),
       status = Value(status),
       recordsCount = Value(recordsCount),
       createdAt = Value(createdAt);
  static Insertable<SyncLogRow> custom({
    Expression<int>? id,
    Expression<String>? direction,
    Expression<String>? status,
    Expression<int>? recordsCount,
    Expression<String>? details,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
      if (recordsCount != null) 'records_count': recordsCount,
      if (details != null) 'details': details,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LocalSyncLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? direction,
    Value<String>? status,
    Value<int>? recordsCount,
    Value<String?>? details,
    Value<DateTime>? createdAt,
  }) {
    return LocalSyncLogsCompanion(
      id: id ?? this.id,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      recordsCount: recordsCount ?? this.recordsCount,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (recordsCount.present) {
      map['records_count'] = Variable<int>(recordsCount.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('recordsCount: $recordsCount, ')
          ..write('details: $details, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LocalSettingsTable extends LocalSettings
    with TableInfo<$LocalSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalSettingsTable createAlias(String alias) {
    return $LocalSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(LocalSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalAuthSessionTable localAuthSession = $LocalAuthSessionTable(
    this,
  );
  late final $LocalZonesTable localZones = $LocalZonesTable(this);
  late final $LocalSurveysTable localSurveys = $LocalSurveysTable(this);
  late final $LocalSurveyVersionsTable localSurveyVersions =
      $LocalSurveyVersionsTable(this);
  late final $LocalSubjectsTable localSubjects = $LocalSubjectsTable(this);
  late final $LocalResponsesTable localResponses = $LocalResponsesTable(this);
  late final $LocalAnswersTable localAnswers = $LocalAnswersTable(this);
  late final $LocalSyncLogsTable localSyncLogs = $LocalSyncLogsTable(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final Index idxSubjectsServerId = Index(
    'idx_subjects_server_id',
    'CREATE UNIQUE INDEX idx_subjects_server_id ON local_subjects (id)',
  );
  late final Index idxSubjectsZone = Index(
    'idx_subjects_zone',
    'CREATE INDEX idx_subjects_zone ON local_subjects (intervention_zone_id)',
  );
  late final Index idxResponsesStatus = Index(
    'idx_responses_status',
    'CREATE INDEX idx_responses_status ON local_responses (sync_status)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localAuthSession,
    localZones,
    localSurveys,
    localSurveyVersions,
    localSubjects,
    localResponses,
    localAnswers,
    localSyncLogs,
    localSettings,
    idxSubjectsServerId,
    idxSubjectsZone,
    idxResponsesStatus,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_responses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_answers', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$LocalAuthSessionTableCreateCompanionBuilder =
    LocalAuthSessionCompanion Function({
      Value<int> userId,
      Value<int?> organizationId,
      required String name,
      required String email,
      required String role,
      Value<DateTime?> lastPullAt,
      Value<String?> lastPullCursor,
      Value<bool> isLocked,
    });
typedef $$LocalAuthSessionTableUpdateCompanionBuilder =
    LocalAuthSessionCompanion Function({
      Value<int> userId,
      Value<int?> organizationId,
      Value<String> name,
      Value<String> email,
      Value<String> role,
      Value<DateTime?> lastPullAt,
      Value<String?> lastPullCursor,
      Value<bool> isLocked,
    });

class $$LocalAuthSessionTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAuthSessionTable> {
  $$LocalAuthSessionTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalAuthSessionTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAuthSessionTable> {
  $$LocalAuthSessionTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalAuthSessionTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAuthSessionTable> {
  $$LocalAuthSessionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPullCursor => $composableBuilder(
    column: $table.lastPullCursor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);
}

class $$LocalAuthSessionTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAuthSessionTable,
          AuthSessionRow,
          $$LocalAuthSessionTableFilterComposer,
          $$LocalAuthSessionTableOrderingComposer,
          $$LocalAuthSessionTableAnnotationComposer,
          $$LocalAuthSessionTableCreateCompanionBuilder,
          $$LocalAuthSessionTableUpdateCompanionBuilder,
          (
            AuthSessionRow,
            BaseReferences<
              _$AppDatabase,
              $LocalAuthSessionTable,
              AuthSessionRow
            >,
          ),
          AuthSessionRow,
          PrefetchHooks Function()
        > {
  $$LocalAuthSessionTableTableManager(
    _$AppDatabase db,
    $LocalAuthSessionTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAuthSessionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAuthSessionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAuthSessionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<int?> organizationId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<String?> lastPullCursor = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
              }) => LocalAuthSessionCompanion(
                userId: userId,
                organizationId: organizationId,
                name: name,
                email: email,
                role: role,
                lastPullAt: lastPullAt,
                lastPullCursor: lastPullCursor,
                isLocked: isLocked,
              ),
          createCompanionCallback:
              ({
                Value<int> userId = const Value.absent(),
                Value<int?> organizationId = const Value.absent(),
                required String name,
                required String email,
                required String role,
                Value<DateTime?> lastPullAt = const Value.absent(),
                Value<String?> lastPullCursor = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
              }) => LocalAuthSessionCompanion.insert(
                userId: userId,
                organizationId: organizationId,
                name: name,
                email: email,
                role: role,
                lastPullAt: lastPullAt,
                lastPullCursor: lastPullCursor,
                isLocked: isLocked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalAuthSessionTable, AuthSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalAuthSessionTable,
                    AuthSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalAuthSessionTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAuthSessionTable,
      AuthSessionRow,
      $$LocalAuthSessionTableFilterComposer,
      $$LocalAuthSessionTableOrderingComposer,
      $$LocalAuthSessionTableAnnotationComposer,
      $$LocalAuthSessionTableCreateCompanionBuilder,
      $$LocalAuthSessionTableUpdateCompanionBuilder,
      (
        AuthSessionRow,
        BaseReferences<_$AppDatabase, $LocalAuthSessionTable, AuthSessionRow>,
      ),
      AuthSessionRow,
      PrefetchHooks Function()
    >;
typedef $$LocalZonesTableCreateCompanionBuilder = LocalZonesCompanion Function({
  Value<int> id,
  Value<int?> parentId,
  required String name,
  Value<String?> code,
  Value<String?> level,
  Value<String?> coordinatesJson,
});
typedef $$LocalZonesTableUpdateCompanionBuilder = LocalZonesCompanion Function({
  Value<int> id,
  Value<int?> parentId,
  Value<String> name,
  Value<String?> code,
  Value<String?> level,
  Value<String?> coordinatesJson,
});

class $$LocalZonesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalZonesTable> {
  $$LocalZonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coordinatesJson => $composableBuilder(
    column: $table.coordinatesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalZonesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalZonesTable> {
  $$LocalZonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coordinatesJson => $composableBuilder(
    column: $table.coordinatesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalZonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalZonesTable> {
  $$LocalZonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get coordinatesJson => $composableBuilder(
    column: $table.coordinatesJson,
    builder: (column) => column,
  );
}

class $$LocalZonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalZonesTable,
          ZoneRow,
          $$LocalZonesTableFilterComposer,
          $$LocalZonesTableOrderingComposer,
          $$LocalZonesTableAnnotationComposer,
          $$LocalZonesTableCreateCompanionBuilder,
          $$LocalZonesTableUpdateCompanionBuilder,
          (ZoneRow, BaseReferences<_$AppDatabase, $LocalZonesTable, ZoneRow>),
          ZoneRow,
          PrefetchHooks Function()
        > {
  $$LocalZonesTableTableManager(_$AppDatabase db, $LocalZonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalZonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalZonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalZonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> coordinatesJson = const Value.absent(),
              }) => LocalZonesCompanion(
                id: id,
                parentId: parentId,
                name: name,
                code: code,
                level: level,
                coordinatesJson: coordinatesJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                required String name,
                Value<String?> code = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> coordinatesJson = const Value.absent(),
              }) => LocalZonesCompanion.insert(
                id: id,
                parentId: parentId,
                name: name,
                code: code,
                level: level,
                coordinatesJson: coordinatesJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalZonesTable, ZoneRow>(table),
                  BaseReferences<_$AppDatabase, $LocalZonesTable, ZoneRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalZonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalZonesTable,
      ZoneRow,
      $$LocalZonesTableFilterComposer,
      $$LocalZonesTableOrderingComposer,
      $$LocalZonesTableAnnotationComposer,
      $$LocalZonesTableCreateCompanionBuilder,
      $$LocalZonesTableUpdateCompanionBuilder,
      (ZoneRow, BaseReferences<_$AppDatabase, $LocalZonesTable, ZoneRow>),
      ZoneRow,
      PrefetchHooks Function()
    >;
typedef $$LocalSurveysTableCreateCompanionBuilder =
    LocalSurveysCompanion Function({
      Value<int> id,
      Value<int?> organizationId,
      required String title,
      Value<String?> description,
      Value<String?> domain,
      required String surveyType,
      Value<int?> parentSurveyId,
      required String status,
      required int surveyVersionId,
      required int versionNumber,
      required String schemaSnapshotJson,
      Value<int?> targetSubmissions,
      Value<DateTime?> updatedAt,
    });
typedef $$LocalSurveysTableUpdateCompanionBuilder =
    LocalSurveysCompanion Function({
      Value<int> id,
      Value<int?> organizationId,
      Value<String> title,
      Value<String?> description,
      Value<String?> domain,
      Value<String> surveyType,
      Value<int?> parentSurveyId,
      Value<String> status,
      Value<int> surveyVersionId,
      Value<int> versionNumber,
      Value<String> schemaSnapshotJson,
      Value<int?> targetSubmissions,
      Value<DateTime?> updatedAt,
    });

class $$LocalSurveysTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSurveysTable> {
  $$LocalSurveysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surveyType => $composableBuilder(
    column: $table.surveyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentSurveyId => $composableBuilder(
    column: $table.parentSurveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surveyVersionId => $composableBuilder(
    column: $table.surveyVersionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSubmissions => $composableBuilder(
    column: $table.targetSubmissions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSurveysTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSurveysTable> {
  $$LocalSurveysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surveyType => $composableBuilder(
    column: $table.surveyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentSurveyId => $composableBuilder(
    column: $table.parentSurveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surveyVersionId => $composableBuilder(
    column: $table.surveyVersionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSubmissions => $composableBuilder(
    column: $table.targetSubmissions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSurveysTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSurveysTable> {
  $$LocalSurveysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get surveyType => $composableBuilder(
    column: $table.surveyType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parentSurveyId => $composableBuilder(
    column: $table.parentSurveyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get surveyVersionId => $composableBuilder(
    column: $table.surveyVersionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetSubmissions => $composableBuilder(
    column: $table.targetSubmissions,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalSurveysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSurveysTable,
          SurveyRow,
          $$LocalSurveysTableFilterComposer,
          $$LocalSurveysTableOrderingComposer,
          $$LocalSurveysTableAnnotationComposer,
          $$LocalSurveysTableCreateCompanionBuilder,
          $$LocalSurveysTableUpdateCompanionBuilder,
          (
            SurveyRow,
            BaseReferences<_$AppDatabase, $LocalSurveysTable, SurveyRow>,
          ),
          SurveyRow,
          PrefetchHooks Function()
        > {
  $$LocalSurveysTableTableManager(_$AppDatabase db, $LocalSurveysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSurveysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSurveysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSurveysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> organizationId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> domain = const Value.absent(),
                Value<String> surveyType = const Value.absent(),
                Value<int?> parentSurveyId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> surveyVersionId = const Value.absent(),
                Value<int> versionNumber = const Value.absent(),
                Value<String> schemaSnapshotJson = const Value.absent(),
                Value<int?> targetSubmissions = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => LocalSurveysCompanion(
                id: id,
                organizationId: organizationId,
                title: title,
                description: description,
                domain: domain,
                surveyType: surveyType,
                parentSurveyId: parentSurveyId,
                status: status,
                surveyVersionId: surveyVersionId,
                versionNumber: versionNumber,
                schemaSnapshotJson: schemaSnapshotJson,
                targetSubmissions: targetSubmissions,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> organizationId = const Value.absent(),
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> domain = const Value.absent(),
                required String surveyType,
                Value<int?> parentSurveyId = const Value.absent(),
                required String status,
                required int surveyVersionId,
                required int versionNumber,
                required String schemaSnapshotJson,
                Value<int?> targetSubmissions = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => LocalSurveysCompanion.insert(
                id: id,
                organizationId: organizationId,
                title: title,
                description: description,
                domain: domain,
                surveyType: surveyType,
                parentSurveyId: parentSurveyId,
                status: status,
                surveyVersionId: surveyVersionId,
                versionNumber: versionNumber,
                schemaSnapshotJson: schemaSnapshotJson,
                targetSubmissions: targetSubmissions,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSurveysTable, SurveyRow>(table),
                  BaseReferences<_$AppDatabase, $LocalSurveysTable, SurveyRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSurveysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSurveysTable,
      SurveyRow,
      $$LocalSurveysTableFilterComposer,
      $$LocalSurveysTableOrderingComposer,
      $$LocalSurveysTableAnnotationComposer,
      $$LocalSurveysTableCreateCompanionBuilder,
      $$LocalSurveysTableUpdateCompanionBuilder,
      (SurveyRow, BaseReferences<_$AppDatabase, $LocalSurveysTable, SurveyRow>),
      SurveyRow,
      PrefetchHooks Function()
    >;
typedef $$LocalSurveyVersionsTableCreateCompanionBuilder =
    LocalSurveyVersionsCompanion Function({
      Value<int> id,
      required int surveyId,
      required String surveyTitle,
      required String schemaSnapshotJson,
    });
typedef $$LocalSurveyVersionsTableUpdateCompanionBuilder =
    LocalSurveyVersionsCompanion Function({
      Value<int> id,
      Value<int> surveyId,
      Value<String> surveyTitle,
      Value<String> schemaSnapshotJson,
    });

final class $$LocalSurveyVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocalSurveyVersionsTable,
          SurveyVersionRow
        > {
  $$LocalSurveyVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LocalResponsesTable, List<ResponseRow>>
  _localResponsesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localResponses,
    aliasName: 'local_survey_versions__id__local_responses__survey_version_id',
  );

  $$LocalResponsesTableProcessedTableManager get localResponsesRefs {
    final manager = $$LocalResponsesTableTableManager(
      $_db,
      $_db.localResponses,
    ).filter((f) => f.surveyVersionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_localResponsesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalSurveyVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSurveyVersionsTable> {
  $$LocalSurveyVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surveyTitle => $composableBuilder(
    column: $table.surveyTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> localResponsesRefs(
    Expression<bool> Function($$LocalResponsesTableFilterComposer f) f,
  ) {
    final $$LocalResponsesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.surveyVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableFilterComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSurveyVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSurveyVersionsTable> {
  $$LocalSurveyVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surveyTitle => $composableBuilder(
    column: $table.surveyTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSurveyVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSurveyVersionsTable> {
  $$LocalSurveyVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surveyId =>
      $composableBuilder(column: $table.surveyId, builder: (column) => column);

  GeneratedColumn<String> get surveyTitle => $composableBuilder(
    column: $table.surveyTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schemaSnapshotJson => $composableBuilder(
    column: $table.schemaSnapshotJson,
    builder: (column) => column,
  );

  Expression<T> localResponsesRefs<T extends Object>(
    Expression<T> Function($$LocalResponsesTableAnnotationComposer a) f,
  ) {
    final $$LocalResponsesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.surveyVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableAnnotationComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSurveyVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSurveyVersionsTable,
          SurveyVersionRow,
          $$LocalSurveyVersionsTableFilterComposer,
          $$LocalSurveyVersionsTableOrderingComposer,
          $$LocalSurveyVersionsTableAnnotationComposer,
          $$LocalSurveyVersionsTableCreateCompanionBuilder,
          $$LocalSurveyVersionsTableUpdateCompanionBuilder,
          (SurveyVersionRow, $$LocalSurveyVersionsTableReferences),
          SurveyVersionRow,
          PrefetchHooks Function({bool localResponsesRefs})
        > {
  $$LocalSurveyVersionsTableTableManager(
    _$AppDatabase db,
    $LocalSurveyVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSurveyVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSurveyVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalSurveyVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> surveyId = const Value.absent(),
                Value<String> surveyTitle = const Value.absent(),
                Value<String> schemaSnapshotJson = const Value.absent(),
              }) => LocalSurveyVersionsCompanion(
                id: id,
                surveyId: surveyId,
                surveyTitle: surveyTitle,
                schemaSnapshotJson: schemaSnapshotJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int surveyId,
                required String surveyTitle,
                required String schemaSnapshotJson,
              }) => LocalSurveyVersionsCompanion.insert(
                id: id,
                surveyId: surveyId,
                surveyTitle: surveyTitle,
                schemaSnapshotJson: schemaSnapshotJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSurveyVersionsTable, SurveyVersionRow>(
                    table,
                  ),
                  $$LocalSurveyVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localResponsesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localResponsesRefs) db.localResponses,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localResponsesRefs)
                    await $_getPrefetchedDataByColumns<
                      SurveyVersionRow,
                      $LocalSurveyVersionsTable,
                      ResponseRow,
                      $LocalResponsesTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalSurveyVersionsTableReferences
                          ._localResponsesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalSurveyVersionsTableReferences(
                            db,
                            table,
                            p0,
                          ).localResponsesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'survey_version_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalSurveyVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSurveyVersionsTable,
      SurveyVersionRow,
      $$LocalSurveyVersionsTableFilterComposer,
      $$LocalSurveyVersionsTableOrderingComposer,
      $$LocalSurveyVersionsTableAnnotationComposer,
      $$LocalSurveyVersionsTableCreateCompanionBuilder,
      $$LocalSurveyVersionsTableUpdateCompanionBuilder,
      (SurveyVersionRow, $$LocalSurveyVersionsTableReferences),
      SurveyVersionRow,
      PrefetchHooks Function({bool localResponsesRefs})
    >;
typedef $$LocalSubjectsTableCreateCompanionBuilder =
    LocalSubjectsCompanion Function({
      Value<int?> id,
      required String localUuid,
      Value<int?> organizationId,
      Value<String?> externalCode,
      required String displayLabel,
      required String subjectType,
      Value<int?> interventionZoneId,
      Value<String?> metadataJson,
      Value<String?> lastBaselineSummaryJson,
      required bool isSynced,
      Value<String?> syncErrorMessage,
      required String searchText,
      Value<int> rowid,
    });
typedef $$LocalSubjectsTableUpdateCompanionBuilder =
    LocalSubjectsCompanion Function({
      Value<int?> id,
      Value<String> localUuid,
      Value<int?> organizationId,
      Value<String?> externalCode,
      Value<String> displayLabel,
      Value<String> subjectType,
      Value<int?> interventionZoneId,
      Value<String?> metadataJson,
      Value<String?> lastBaselineSummaryJson,
      Value<bool> isSynced,
      Value<String?> syncErrorMessage,
      Value<String> searchText,
      Value<int> rowid,
    });

final class $$LocalSubjectsTableReferences
    extends BaseReferences<_$AppDatabase, $LocalSubjectsTable, SubjectRow> {
  $$LocalSubjectsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LocalResponsesTable, List<ResponseRow>>
  _localResponsesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localResponses,
    aliasName:
        'local_subjects__local_uuid__local_responses__subject_local_uuid',
  );

  $$LocalResponsesTableProcessedTableManager get localResponsesRefs {
    final manager = $$LocalResponsesTableTableManager($_db, $_db.localResponses)
        .filter(
          (f) => f.subjectLocalUuid.localUuid.sqlEquals(
            $_itemColumn<String>('local_uuid')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_localResponsesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalSubjectsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localUuid => $composableBuilder(
    column: $table.localUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalCode => $composableBuilder(
    column: $table.externalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayLabel => $composableBuilder(
    column: $table.displayLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastBaselineSummaryJson => $composableBuilder(
    column: $table.lastBaselineSummaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> localResponsesRefs(
    Expression<bool> Function($$LocalResponsesTableFilterComposer f) f,
  ) {
    final $$LocalResponsesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localUuid,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.subjectLocalUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableFilterComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSubjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localUuid => $composableBuilder(
    column: $table.localUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalCode => $composableBuilder(
    column: $table.externalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayLabel => $composableBuilder(
    column: $table.displayLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastBaselineSummaryJson => $composableBuilder(
    column: $table.lastBaselineSummaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSubjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get localUuid =>
      $composableBuilder(column: $table.localUuid, builder: (column) => column);

  GeneratedColumn<int> get organizationId => $composableBuilder(
    column: $table.organizationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalCode => $composableBuilder(
    column: $table.externalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayLabel => $composableBuilder(
    column: $table.displayLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metadataJson => $composableBuilder(
    column: $table.metadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastBaselineSummaryJson => $composableBuilder(
    column: $table.lastBaselineSummaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  Expression<T> localResponsesRefs<T extends Object>(
    Expression<T> Function($$LocalResponsesTableAnnotationComposer a) f,
  ) {
    final $$LocalResponsesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.localUuid,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.subjectLocalUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableAnnotationComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSubjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSubjectsTable,
          SubjectRow,
          $$LocalSubjectsTableFilterComposer,
          $$LocalSubjectsTableOrderingComposer,
          $$LocalSubjectsTableAnnotationComposer,
          $$LocalSubjectsTableCreateCompanionBuilder,
          $$LocalSubjectsTableUpdateCompanionBuilder,
          (SubjectRow, $$LocalSubjectsTableReferences),
          SubjectRow,
          PrefetchHooks Function({bool localResponsesRefs})
        > {
  $$LocalSubjectsTableTableManager(_$AppDatabase db, $LocalSubjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSubjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSubjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSubjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int?> id = const Value.absent(),
                Value<String> localUuid = const Value.absent(),
                Value<int?> organizationId = const Value.absent(),
                Value<String?> externalCode = const Value.absent(),
                Value<String> displayLabel = const Value.absent(),
                Value<String> subjectType = const Value.absent(),
                Value<int?> interventionZoneId = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<String?> lastBaselineSummaryJson = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String?> syncErrorMessage = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSubjectsCompanion(
                id: id,
                localUuid: localUuid,
                organizationId: organizationId,
                externalCode: externalCode,
                displayLabel: displayLabel,
                subjectType: subjectType,
                interventionZoneId: interventionZoneId,
                metadataJson: metadataJson,
                lastBaselineSummaryJson: lastBaselineSummaryJson,
                isSynced: isSynced,
                syncErrorMessage: syncErrorMessage,
                searchText: searchText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int?> id = const Value.absent(),
                required String localUuid,
                Value<int?> organizationId = const Value.absent(),
                Value<String?> externalCode = const Value.absent(),
                required String displayLabel,
                required String subjectType,
                Value<int?> interventionZoneId = const Value.absent(),
                Value<String?> metadataJson = const Value.absent(),
                Value<String?> lastBaselineSummaryJson = const Value.absent(),
                required bool isSynced,
                Value<String?> syncErrorMessage = const Value.absent(),
                required String searchText,
                Value<int> rowid = const Value.absent(),
              }) => LocalSubjectsCompanion.insert(
                id: id,
                localUuid: localUuid,
                organizationId: organizationId,
                externalCode: externalCode,
                displayLabel: displayLabel,
                subjectType: subjectType,
                interventionZoneId: interventionZoneId,
                metadataJson: metadataJson,
                lastBaselineSummaryJson: lastBaselineSummaryJson,
                isSynced: isSynced,
                syncErrorMessage: syncErrorMessage,
                searchText: searchText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSubjectsTable, SubjectRow>(table),
                  $$LocalSubjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localResponsesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localResponsesRefs) db.localResponses,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localResponsesRefs)
                    await $_getPrefetchedDataByColumns<
                      SubjectRow,
                      $LocalSubjectsTable,
                      ResponseRow,
                      $LocalResponsesTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalSubjectsTableReferences
                          ._localResponsesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalSubjectsTableReferences(
                            db,
                            table,
                            p0,
                          ).localResponsesRefs,
                      currentColumn: 'local_uuid',
                      referencedColumn: 'subject_local_uuid',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalSubjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSubjectsTable,
      SubjectRow,
      $$LocalSubjectsTableFilterComposer,
      $$LocalSubjectsTableOrderingComposer,
      $$LocalSubjectsTableAnnotationComposer,
      $$LocalSubjectsTableCreateCompanionBuilder,
      $$LocalSubjectsTableUpdateCompanionBuilder,
      (SubjectRow, $$LocalSubjectsTableReferences),
      SubjectRow,
      PrefetchHooks Function({bool localResponsesRefs})
    >;
typedef $$LocalResponsesTableCreateCompanionBuilder =
    LocalResponsesCompanion Function({
      Value<int> id,
      required String clientUuid,
      required int surveyId,
      required int surveyVersionId,
      Value<int?> subjectId,
      Value<String?> subjectLocalUuid,
      Value<int?> parentResponseId,
      Value<int?> interventionZoneId,
      required DateTime collectedAt,
      Value<DateTime?> syncedAt,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<double?> gpsAccuracy,
      required String syncStatus,
      Value<String?> syncErrorMessage,
      Value<int> lastSectionIndex,
      required DateTime updatedAt,
    });
typedef $$LocalResponsesTableUpdateCompanionBuilder =
    LocalResponsesCompanion Function({
      Value<int> id,
      Value<String> clientUuid,
      Value<int> surveyId,
      Value<int> surveyVersionId,
      Value<int?> subjectId,
      Value<String?> subjectLocalUuid,
      Value<int?> parentResponseId,
      Value<int?> interventionZoneId,
      Value<DateTime> collectedAt,
      Value<DateTime?> syncedAt,
      Value<double?> gpsLat,
      Value<double?> gpsLng,
      Value<double?> gpsAccuracy,
      Value<String> syncStatus,
      Value<String?> syncErrorMessage,
      Value<int> lastSectionIndex,
      Value<DateTime> updatedAt,
    });

final class $$LocalResponsesTableReferences
    extends BaseReferences<_$AppDatabase, $LocalResponsesTable, ResponseRow> {
  $$LocalResponsesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalSurveyVersionsTable _surveyVersionIdTable(_$AppDatabase db) =>
      db.localSurveyVersions.createAlias(
        'local_responses__survey_version_id__local_survey_versions__id',
      );

  $$LocalSurveyVersionsTableProcessedTableManager get surveyVersionId {
    final $_column = $_itemColumn<int>('survey_version_id')!;

    final manager = $$LocalSurveyVersionsTableTableManager(
      $_db,
      $_db.localSurveyVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surveyVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LocalSubjectsTable _subjectLocalUuidTable(_$AppDatabase db) =>
      db.localSubjects.createAlias(
        'local_responses__subject_local_uuid__local_subjects__local_uuid',
      );

  $$LocalSubjectsTableProcessedTableManager? get subjectLocalUuid {
    final $_column = $_itemColumn<String>('subject_local_uuid');
    if ($_column == null) return null;
    final manager = $$LocalSubjectsTableTableManager(
      $_db,
      $_db.localSubjects,
    ).filter((f) => f.localUuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subjectLocalUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LocalAnswersTable, List<AnswerRow>>
  _localAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localAnswers,
    aliasName:
        'local_responses__client_uuid__local_answers__response_client_uuid',
  );

  $$LocalAnswersTableProcessedTableManager get localAnswersRefs {
    final manager = $$LocalAnswersTableTableManager($_db, $_db.localAnswers)
        .filter(
          (f) => f.responseClientUuid.clientUuid.sqlEquals(
            $_itemColumn<String>('client_uuid')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_localAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalResponsesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalResponsesTable> {
  $$LocalResponsesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentResponseId => $composableBuilder(
    column: $table.parentResponseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get collectedAt => $composableBuilder(
    column: $table.collectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsAccuracy => $composableBuilder(
    column: $table.gpsAccuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSectionIndex => $composableBuilder(
    column: $table.lastSectionIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalSurveyVersionsTableFilterComposer get surveyVersionId {
    final $$LocalSurveyVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.surveyVersionId,
      referencedTable: $db.localSurveyVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSurveyVersionsTableFilterComposer(
            $db: $db,
            $table: $db.localSurveyVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalSubjectsTableFilterComposer get subjectLocalUuid {
    final $$LocalSubjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectLocalUuid,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.localUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableFilterComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> localAnswersRefs(
    Expression<bool> Function($$LocalAnswersTableFilterComposer f) f,
  ) {
    final $$LocalAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientUuid,
      referencedTable: $db.localAnswers,
      getReferencedColumn: (t) => t.responseClientUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalAnswersTableFilterComposer(
            $db: $db,
            $table: $db.localAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalResponsesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalResponsesTable> {
  $$LocalResponsesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get surveyId => $composableBuilder(
    column: $table.surveyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentResponseId => $composableBuilder(
    column: $table.parentResponseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get collectedAt => $composableBuilder(
    column: $table.collectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLat => $composableBuilder(
    column: $table.gpsLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsLng => $composableBuilder(
    column: $table.gpsLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsAccuracy => $composableBuilder(
    column: $table.gpsAccuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSectionIndex => $composableBuilder(
    column: $table.lastSectionIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalSurveyVersionsTableOrderingComposer get surveyVersionId {
    final $$LocalSurveyVersionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.surveyVersionId,
          referencedTable: $db.localSurveyVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalSurveyVersionsTableOrderingComposer(
                $db: $db,
                $table: $db.localSurveyVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$LocalSubjectsTableOrderingComposer get subjectLocalUuid {
    final $$LocalSubjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectLocalUuid,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.localUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableOrderingComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalResponsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalResponsesTable> {
  $$LocalResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientUuid => $composableBuilder(
    column: $table.clientUuid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get surveyId =>
      $composableBuilder(column: $table.surveyId, builder: (column) => column);

  GeneratedColumn<int> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<int> get parentResponseId => $composableBuilder(
    column: $table.parentResponseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interventionZoneId => $composableBuilder(
    column: $table.interventionZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get collectedAt => $composableBuilder(
    column: $table.collectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<double> get gpsLat =>
      $composableBuilder(column: $table.gpsLat, builder: (column) => column);

  GeneratedColumn<double> get gpsLng =>
      $composableBuilder(column: $table.gpsLng, builder: (column) => column);

  GeneratedColumn<double> get gpsAccuracy => $composableBuilder(
    column: $table.gpsAccuracy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncErrorMessage => $composableBuilder(
    column: $table.syncErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSectionIndex => $composableBuilder(
    column: $table.lastSectionIndex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalSurveyVersionsTableAnnotationComposer get surveyVersionId {
    final $$LocalSurveyVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.surveyVersionId,
          referencedTable: $db.localSurveyVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalSurveyVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.localSurveyVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$LocalSubjectsTableAnnotationComposer get subjectLocalUuid {
    final $$LocalSubjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectLocalUuid,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.localUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> localAnswersRefs<T extends Object>(
    Expression<T> Function($$LocalAnswersTableAnnotationComposer a) f,
  ) {
    final $$LocalAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientUuid,
      referencedTable: $db.localAnswers,
      getReferencedColumn: (t) => t.responseClientUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.localAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalResponsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalResponsesTable,
          ResponseRow,
          $$LocalResponsesTableFilterComposer,
          $$LocalResponsesTableOrderingComposer,
          $$LocalResponsesTableAnnotationComposer,
          $$LocalResponsesTableCreateCompanionBuilder,
          $$LocalResponsesTableUpdateCompanionBuilder,
          (ResponseRow, $$LocalResponsesTableReferences),
          ResponseRow,
          PrefetchHooks Function({
            bool surveyVersionId,
            bool subjectLocalUuid,
            bool localAnswersRefs,
          })
        > {
  $$LocalResponsesTableTableManager(
    _$AppDatabase db,
    $LocalResponsesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalResponsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalResponsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalResponsesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientUuid = const Value.absent(),
                Value<int> surveyId = const Value.absent(),
                Value<int> surveyVersionId = const Value.absent(),
                Value<int?> subjectId = const Value.absent(),
                Value<String?> subjectLocalUuid = const Value.absent(),
                Value<int?> parentResponseId = const Value.absent(),
                Value<int?> interventionZoneId = const Value.absent(),
                Value<DateTime> collectedAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<double?> gpsAccuracy = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> syncErrorMessage = const Value.absent(),
                Value<int> lastSectionIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LocalResponsesCompanion(
                id: id,
                clientUuid: clientUuid,
                surveyId: surveyId,
                surveyVersionId: surveyVersionId,
                subjectId: subjectId,
                subjectLocalUuid: subjectLocalUuid,
                parentResponseId: parentResponseId,
                interventionZoneId: interventionZoneId,
                collectedAt: collectedAt,
                syncedAt: syncedAt,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                gpsAccuracy: gpsAccuracy,
                syncStatus: syncStatus,
                syncErrorMessage: syncErrorMessage,
                lastSectionIndex: lastSectionIndex,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientUuid,
                required int surveyId,
                required int surveyVersionId,
                Value<int?> subjectId = const Value.absent(),
                Value<String?> subjectLocalUuid = const Value.absent(),
                Value<int?> parentResponseId = const Value.absent(),
                Value<int?> interventionZoneId = const Value.absent(),
                required DateTime collectedAt,
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<double?> gpsLat = const Value.absent(),
                Value<double?> gpsLng = const Value.absent(),
                Value<double?> gpsAccuracy = const Value.absent(),
                required String syncStatus,
                Value<String?> syncErrorMessage = const Value.absent(),
                Value<int> lastSectionIndex = const Value.absent(),
                required DateTime updatedAt,
              }) => LocalResponsesCompanion.insert(
                id: id,
                clientUuid: clientUuid,
                surveyId: surveyId,
                surveyVersionId: surveyVersionId,
                subjectId: subjectId,
                subjectLocalUuid: subjectLocalUuid,
                parentResponseId: parentResponseId,
                interventionZoneId: interventionZoneId,
                collectedAt: collectedAt,
                syncedAt: syncedAt,
                gpsLat: gpsLat,
                gpsLng: gpsLng,
                gpsAccuracy: gpsAccuracy,
                syncStatus: syncStatus,
                syncErrorMessage: syncErrorMessage,
                lastSectionIndex: lastSectionIndex,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalResponsesTable, ResponseRow>(table),
                  $$LocalResponsesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                surveyVersionId = false,
                subjectLocalUuid = false,
                localAnswersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (localAnswersRefs) db.localAnswers,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (surveyVersionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.surveyVersionId,
                            referencedTable: $$LocalResponsesTableReferences
                                ._surveyVersionIdTable(db),
                            referencedColumn: $$LocalResponsesTableReferences
                                ._surveyVersionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (subjectLocalUuid) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.subjectLocalUuid,
                            referencedTable: $$LocalResponsesTableReferences
                                ._subjectLocalUuidTable(db),
                            referencedColumn: $$LocalResponsesTableReferences
                                ._subjectLocalUuidTable(db)
                                .localUuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (localAnswersRefs)
                        await $_getPrefetchedDataByColumns<
                          ResponseRow,
                          $LocalResponsesTable,
                          AnswerRow,
                          $LocalAnswersTable
                        >(
                          currentTable: table,
                          referencedTable: $$LocalResponsesTableReferences
                              ._localAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalResponsesTableReferences(
                                db,
                                table,
                                p0,
                              ).localAnswersRefs,
                          currentColumn: 'client_uuid',
                          referencedColumn: 'response_client_uuid',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LocalResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalResponsesTable,
      ResponseRow,
      $$LocalResponsesTableFilterComposer,
      $$LocalResponsesTableOrderingComposer,
      $$LocalResponsesTableAnnotationComposer,
      $$LocalResponsesTableCreateCompanionBuilder,
      $$LocalResponsesTableUpdateCompanionBuilder,
      (ResponseRow, $$LocalResponsesTableReferences),
      ResponseRow,
      PrefetchHooks Function({
        bool surveyVersionId,
        bool subjectLocalUuid,
        bool localAnswersRefs,
      })
    >;
typedef $$LocalAnswersTableCreateCompanionBuilder =
    LocalAnswersCompanion Function({
      Value<int> id,
      required String responseClientUuid,
      required int questionId,
      required String questionCode,
      Value<String?> valueText,
      Value<double?> valueNumber,
      Value<String?> valueJson,
      Value<String?> attachmentLocalPath,
      Value<bool> attachmentUploaded,
      required DateTime updatedAt,
    });
typedef $$LocalAnswersTableUpdateCompanionBuilder =
    LocalAnswersCompanion Function({
      Value<int> id,
      Value<String> responseClientUuid,
      Value<int> questionId,
      Value<String> questionCode,
      Value<String?> valueText,
      Value<double?> valueNumber,
      Value<String?> valueJson,
      Value<String?> attachmentLocalPath,
      Value<bool> attachmentUploaded,
      Value<DateTime> updatedAt,
    });

final class $$LocalAnswersTableReferences
    extends BaseReferences<_$AppDatabase, $LocalAnswersTable, AnswerRow> {
  $$LocalAnswersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LocalResponsesTable _responseClientUuidTable(_$AppDatabase db) =>
      db.localResponses.createAlias(
        'local_answers__response_client_uuid__local_responses__client_uuid',
      );

  $$LocalResponsesTableProcessedTableManager get responseClientUuid {
    final $_column = $_itemColumn<String>('response_client_uuid')!;

    final manager = $$LocalResponsesTableTableManager(
      $_db,
      $_db.localResponses,
    ).filter((f) => f.clientUuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_responseClientUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $LocalAnswersTable> {
  $$LocalAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valueNumber => $composableBuilder(
    column: $table.valueNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentLocalPath => $composableBuilder(
    column: $table.attachmentLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get attachmentUploaded => $composableBuilder(
    column: $table.attachmentUploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalResponsesTableFilterComposer get responseClientUuid {
    final $$LocalResponsesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responseClientUuid,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.clientUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableFilterComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalAnswersTable> {
  $$LocalAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueText => $composableBuilder(
    column: $table.valueText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valueNumber => $composableBuilder(
    column: $table.valueNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentLocalPath => $composableBuilder(
    column: $table.attachmentLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get attachmentUploaded => $composableBuilder(
    column: $table.attachmentUploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalResponsesTableOrderingComposer get responseClientUuid {
    final $$LocalResponsesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responseClientUuid,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.clientUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableOrderingComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalAnswersTable> {
  $$LocalAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionCode => $composableBuilder(
    column: $table.questionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valueText =>
      $composableBuilder(column: $table.valueText, builder: (column) => column);

  GeneratedColumn<double> get valueNumber => $composableBuilder(
    column: $table.valueNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<String> get attachmentLocalPath => $composableBuilder(
    column: $table.attachmentLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get attachmentUploaded => $composableBuilder(
    column: $table.attachmentUploaded,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$LocalResponsesTableAnnotationComposer get responseClientUuid {
    final $$LocalResponsesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.responseClientUuid,
      referencedTable: $db.localResponses,
      getReferencedColumn: (t) => t.clientUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalResponsesTableAnnotationComposer(
            $db: $db,
            $table: $db.localResponses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalAnswersTable,
          AnswerRow,
          $$LocalAnswersTableFilterComposer,
          $$LocalAnswersTableOrderingComposer,
          $$LocalAnswersTableAnnotationComposer,
          $$LocalAnswersTableCreateCompanionBuilder,
          $$LocalAnswersTableUpdateCompanionBuilder,
          (AnswerRow, $$LocalAnswersTableReferences),
          AnswerRow,
          PrefetchHooks Function({bool responseClientUuid})
        > {
  $$LocalAnswersTableTableManager(_$AppDatabase db, $LocalAnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> responseClientUuid = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<String> questionCode = const Value.absent(),
                Value<String?> valueText = const Value.absent(),
                Value<double?> valueNumber = const Value.absent(),
                Value<String?> valueJson = const Value.absent(),
                Value<String?> attachmentLocalPath = const Value.absent(),
                Value<bool> attachmentUploaded = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LocalAnswersCompanion(
                id: id,
                responseClientUuid: responseClientUuid,
                questionId: questionId,
                questionCode: questionCode,
                valueText: valueText,
                valueNumber: valueNumber,
                valueJson: valueJson,
                attachmentLocalPath: attachmentLocalPath,
                attachmentUploaded: attachmentUploaded,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String responseClientUuid,
                required int questionId,
                required String questionCode,
                Value<String?> valueText = const Value.absent(),
                Value<double?> valueNumber = const Value.absent(),
                Value<String?> valueJson = const Value.absent(),
                Value<String?> attachmentLocalPath = const Value.absent(),
                Value<bool> attachmentUploaded = const Value.absent(),
                required DateTime updatedAt,
              }) => LocalAnswersCompanion.insert(
                id: id,
                responseClientUuid: responseClientUuid,
                questionId: questionId,
                questionCode: questionCode,
                valueText: valueText,
                valueNumber: valueNumber,
                valueJson: valueJson,
                attachmentLocalPath: attachmentLocalPath,
                attachmentUploaded: attachmentUploaded,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalAnswersTable, AnswerRow>(table),
                  $$LocalAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({responseClientUuid = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (responseClientUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.responseClientUuid,
                        referencedTable: $$LocalAnswersTableReferences
                            ._responseClientUuidTable(db),
                        referencedColumn: $$LocalAnswersTableReferences
                            ._responseClientUuidTable(db)
                            .clientUuid,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LocalAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalAnswersTable,
      AnswerRow,
      $$LocalAnswersTableFilterComposer,
      $$LocalAnswersTableOrderingComposer,
      $$LocalAnswersTableAnnotationComposer,
      $$LocalAnswersTableCreateCompanionBuilder,
      $$LocalAnswersTableUpdateCompanionBuilder,
      (AnswerRow, $$LocalAnswersTableReferences),
      AnswerRow,
      PrefetchHooks Function({bool responseClientUuid})
    >;
typedef $$LocalSyncLogsTableCreateCompanionBuilder =
    LocalSyncLogsCompanion Function({
      Value<int> id,
      required String direction,
      required String status,
      required int recordsCount,
      Value<String?> details,
      required DateTime createdAt,
    });
typedef $$LocalSyncLogsTableUpdateCompanionBuilder =
    LocalSyncLogsCompanion Function({
      Value<int> id,
      Value<String> direction,
      Value<String> status,
      Value<int> recordsCount,
      Value<String?> details,
      Value<DateTime> createdAt,
    });

class $$LocalSyncLogsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSyncLogsTable> {
  $$LocalSyncLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordsCount => $composableBuilder(
    column: $table.recordsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSyncLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSyncLogsTable> {
  $$LocalSyncLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordsCount => $composableBuilder(
    column: $table.recordsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSyncLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSyncLogsTable> {
  $$LocalSyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get recordsCount => $composableBuilder(
    column: $table.recordsCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LocalSyncLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSyncLogsTable,
          SyncLogRow,
          $$LocalSyncLogsTableFilterComposer,
          $$LocalSyncLogsTableOrderingComposer,
          $$LocalSyncLogsTableAnnotationComposer,
          $$LocalSyncLogsTableCreateCompanionBuilder,
          $$LocalSyncLogsTableUpdateCompanionBuilder,
          (
            SyncLogRow,
            BaseReferences<_$AppDatabase, $LocalSyncLogsTable, SyncLogRow>,
          ),
          SyncLogRow,
          PrefetchHooks Function()
        > {
  $$LocalSyncLogsTableTableManager(_$AppDatabase db, $LocalSyncLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> recordsCount = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LocalSyncLogsCompanion(
                id: id,
                direction: direction,
                status: status,
                recordsCount: recordsCount,
                details: details,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String direction,
                required String status,
                required int recordsCount,
                Value<String?> details = const Value.absent(),
                required DateTime createdAt,
              }) => LocalSyncLogsCompanion.insert(
                id: id,
                direction: direction,
                status: status,
                recordsCount: recordsCount,
                details: details,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSyncLogsTable, SyncLogRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSyncLogsTable,
                    SyncLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSyncLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSyncLogsTable,
      SyncLogRow,
      $$LocalSyncLogsTableFilterComposer,
      $$LocalSyncLogsTableOrderingComposer,
      $$LocalSyncLogsTableAnnotationComposer,
      $$LocalSyncLogsTableCreateCompanionBuilder,
      $$LocalSyncLogsTableUpdateCompanionBuilder,
      (
        SyncLogRow,
        BaseReferences<_$AppDatabase, $LocalSyncLogsTable, SyncLogRow>,
      ),
      SyncLogRow,
      PrefetchHooks Function()
    >;
typedef $$LocalSettingsTableCreateCompanionBuilder =
    LocalSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalSettingsTableUpdateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSettingsTable,
          SettingRow,
          $$LocalSettingsTableFilterComposer,
          $$LocalSettingsTableOrderingComposer,
          $$LocalSettingsTableAnnotationComposer,
          $$LocalSettingsTableCreateCompanionBuilder,
          $$LocalSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $LocalSettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$LocalSettingsTableTableManager(_$AppDatabase db, $LocalSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSettingsTable, SettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSettingsTable,
                    SettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSettingsTable,
      SettingRow,
      $$LocalSettingsTableFilterComposer,
      $$LocalSettingsTableOrderingComposer,
      $$LocalSettingsTableAnnotationComposer,
      $$LocalSettingsTableCreateCompanionBuilder,
      $$LocalSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $LocalSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalAuthSessionTableTableManager get localAuthSession =>
      $$LocalAuthSessionTableTableManager(_db, _db.localAuthSession);
  $$LocalZonesTableTableManager get localZones =>
      $$LocalZonesTableTableManager(_db, _db.localZones);
  $$LocalSurveysTableTableManager get localSurveys =>
      $$LocalSurveysTableTableManager(_db, _db.localSurveys);
  $$LocalSurveyVersionsTableTableManager get localSurveyVersions =>
      $$LocalSurveyVersionsTableTableManager(_db, _db.localSurveyVersions);
  $$LocalSubjectsTableTableManager get localSubjects =>
      $$LocalSubjectsTableTableManager(_db, _db.localSubjects);
  $$LocalResponsesTableTableManager get localResponses =>
      $$LocalResponsesTableTableManager(_db, _db.localResponses);
  $$LocalAnswersTableTableManager get localAnswers =>
      $$LocalAnswersTableTableManager(_db, _db.localAnswers);
  $$LocalSyncLogsTableTableManager get localSyncLogs =>
      $$LocalSyncLogsTableTableManager(_db, _db.localSyncLogs);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
}
