// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedUserProfilesTable extends CachedUserProfiles
    with TableInfo<$CachedUserProfilesTable, CachedUserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedUserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _preferredLanguageMeta =
      const VerificationMeta('preferredLanguage');
  @override
  late final GeneratedColumn<String> preferredLanguage =
      GeneratedColumn<String>('preferred_language', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('en'));
  static const VerificationMeta _dailyGoalMinutesMeta =
      const VerificationMeta('dailyGoalMinutes');
  @override
  late final GeneratedColumn<int> dailyGoalMinutes = GeneratedColumn<int>(
      'daily_goal_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(15));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, email, preferredLanguage, dailyGoalMinutes, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<CachedUserProfile> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('preferred_language')) {
      context.handle(
          _preferredLanguageMeta,
          preferredLanguage.isAcceptableOrUnknown(
              data['preferred_language']!, _preferredLanguageMeta));
    }
    if (data.containsKey('daily_goal_minutes')) {
      context.handle(
          _dailyGoalMinutesMeta,
          dailyGoalMinutes.isAcceptableOrUnknown(
              data['daily_goal_minutes']!, _dailyGoalMinutesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedUserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedUserProfile(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      preferredLanguage: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}preferred_language'])!,
      dailyGoalMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}daily_goal_minutes'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CachedUserProfilesTable createAlias(String alias) {
    return $CachedUserProfilesTable(attachedDatabase, alias);
  }
}

class CachedUserProfile extends DataClass
    implements Insertable<CachedUserProfile> {
  final int id;
  final String name;
  final String email;
  final String preferredLanguage;
  final int dailyGoalMinutes;
  final DateTime updatedAt;
  const CachedUserProfile(
      {required this.id,
      required this.name,
      required this.email,
      required this.preferredLanguage,
      required this.dailyGoalMinutes,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['preferred_language'] = Variable<String>(preferredLanguage);
    map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedUserProfilesCompanion toCompanion(bool nullToAbsent) {
    return CachedUserProfilesCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      preferredLanguage: Value(preferredLanguage),
      dailyGoalMinutes: Value(dailyGoalMinutes),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedUserProfile.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedUserProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      preferredLanguage: serializer.fromJson<String>(json['preferredLanguage']),
      dailyGoalMinutes: serializer.fromJson<int>(json['dailyGoalMinutes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'preferredLanguage': serializer.toJson<String>(preferredLanguage),
      'dailyGoalMinutes': serializer.toJson<int>(dailyGoalMinutes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedUserProfile copyWith(
          {int? id,
          String? name,
          String? email,
          String? preferredLanguage,
          int? dailyGoalMinutes,
          DateTime? updatedAt}) =>
      CachedUserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        preferredLanguage: preferredLanguage ?? this.preferredLanguage,
        dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CachedUserProfile copyWithCompanion(CachedUserProfilesCompanion data) {
    return CachedUserProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      preferredLanguage: data.preferredLanguage.present
          ? data.preferredLanguage.value
          : this.preferredLanguage,
      dailyGoalMinutes: data.dailyGoalMinutes.present
          ? data.dailyGoalMinutes.value
          : this.dailyGoalMinutes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('preferredLanguage: $preferredLanguage, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, email, preferredLanguage, dailyGoalMinutes, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedUserProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.preferredLanguage == this.preferredLanguage &&
          other.dailyGoalMinutes == this.dailyGoalMinutes &&
          other.updatedAt == this.updatedAt);
}

class CachedUserProfilesCompanion extends UpdateCompanion<CachedUserProfile> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> email;
  final Value<String> preferredLanguage;
  final Value<int> dailyGoalMinutes;
  final Value<DateTime> updatedAt;
  const CachedUserProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.preferredLanguage = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CachedUserProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String email,
    this.preferredLanguage = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : name = Value(name),
        email = Value(email);
  static Insertable<CachedUserProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? preferredLanguage,
    Expression<int>? dailyGoalMinutes,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      if (dailyGoalMinutes != null) 'daily_goal_minutes': dailyGoalMinutes,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CachedUserProfilesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? email,
      Value<String>? preferredLanguage,
      Value<int>? dailyGoalMinutes,
      Value<DateTime>? updatedAt}) {
    return CachedUserProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (preferredLanguage.present) {
      map['preferred_language'] = Variable<String>(preferredLanguage.value);
    }
    if (dailyGoalMinutes.present) {
      map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedUserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('preferredLanguage: $preferredLanguage, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(Insertable<AppPreference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  const AppPreference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppPreference.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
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

  AppPreference copyWith({String? key, String? value}) => AppPreference(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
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
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<AppPreference> custom({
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

  AppPreferencesCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppPreferencesCompanion(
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
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HifzProgressLogsTable extends HifzProgressLogs
    with TableInfo<$HifzProgressLogsTable, HifzProgressLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HifzProgressLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
      'user_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _surahNumberMeta =
      const VerificationMeta('surahNumber');
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
      'surah_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ayahNumberMeta =
      const VerificationMeta('ayahNumber');
  @override
  late final GeneratedColumn<int> ayahNumber = GeneratedColumn<int>(
      'ayah_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('learning'));
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>('last_reviewed_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        surahNumber,
        ayahNumber,
        status,
        lastReviewedAt,
        createdAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hifz_progress_logs';
  @override
  VerificationContext validateIntegrity(Insertable<HifzProgressLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('surah_number')) {
      context.handle(
          _surahNumberMeta,
          surahNumber.isAcceptableOrUnknown(
              data['surah_number']!, _surahNumberMeta));
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('ayah_number')) {
      context.handle(
          _ayahNumberMeta,
          ayahNumber.isAcceptableOrUnknown(
              data['ayah_number']!, _ayahNumberMeta));
    } else if (isInserting) {
      context.missing(_ayahNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HifzProgressLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HifzProgressLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}user_id'])!,
      surahNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_number'])!,
      ayahNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_number'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $HifzProgressLogsTable createAlias(String alias) {
    return $HifzProgressLogsTable(attachedDatabase, alias);
  }
}

class HifzProgressLog extends DataClass implements Insertable<HifzProgressLog> {
  final int id;
  final int userId;
  final int surahNumber;
  final int ayahNumber;
  final String status;
  final DateTime? lastReviewedAt;
  final DateTime createdAt;
  final DateTime? deletedAt;
  const HifzProgressLog(
      {required this.id,
      required this.userId,
      required this.surahNumber,
      required this.ayahNumber,
      required this.status,
      this.lastReviewedAt,
      required this.createdAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['surah_number'] = Variable<int>(surahNumber);
    map['ayah_number'] = Variable<int>(ayahNumber);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HifzProgressLogsCompanion toCompanion(bool nullToAbsent) {
    return HifzProgressLogsCompanion(
      id: Value(id),
      userId: Value(userId),
      surahNumber: Value(surahNumber),
      ayahNumber: Value(ayahNumber),
      status: Value(status),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      createdAt: Value(createdAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HifzProgressLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HifzProgressLog(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      ayahNumber: serializer.fromJson<int>(json['ayahNumber']),
      status: serializer.fromJson<String>(json['status']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'ayahNumber': serializer.toJson<int>(ayahNumber),
      'status': serializer.toJson<String>(status),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HifzProgressLog copyWith(
          {int? id,
          int? userId,
          int? surahNumber,
          int? ayahNumber,
          String? status,
          Value<DateTime?> lastReviewedAt = const Value.absent(),
          DateTime? createdAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      HifzProgressLog(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        surahNumber: surahNumber ?? this.surahNumber,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        status: status ?? this.status,
        lastReviewedAt:
            lastReviewedAt.present ? lastReviewedAt.value : this.lastReviewedAt,
        createdAt: createdAt ?? this.createdAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  HifzProgressLog copyWithCompanion(HifzProgressLogsCompanion data) {
    return HifzProgressLog(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      surahNumber:
          data.surahNumber.present ? data.surahNumber.value : this.surahNumber,
      ayahNumber:
          data.ayahNumber.present ? data.ayahNumber.value : this.ayahNumber,
      status: data.status.present ? data.status.value : this.status,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HifzProgressLog(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('status: $status, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, surahNumber, ayahNumber, status,
      lastReviewedAt, createdAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HifzProgressLog &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.surahNumber == this.surahNumber &&
          other.ayahNumber == this.ayahNumber &&
          other.status == this.status &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.createdAt == this.createdAt &&
          other.deletedAt == this.deletedAt);
}

class HifzProgressLogsCompanion extends UpdateCompanion<HifzProgressLog> {
  final Value<int> id;
  final Value<int> userId;
  final Value<int> surahNumber;
  final Value<int> ayahNumber;
  final Value<String> status;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime?> deletedAt;
  const HifzProgressLogsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.ayahNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  HifzProgressLogsCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required int surahNumber,
    required int ayahNumber,
    this.status = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  })  : userId = Value(userId),
        surahNumber = Value(surahNumber),
        ayahNumber = Value(ayahNumber);
  static Insertable<HifzProgressLog> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<int>? surahNumber,
    Expression<int>? ayahNumber,
    Expression<String>? status,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (ayahNumber != null) 'ayah_number': ayahNumber,
      if (status != null) 'status': status,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  HifzProgressLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? userId,
      Value<int>? surahNumber,
      Value<int>? ayahNumber,
      Value<String>? status,
      Value<DateTime?>? lastReviewedAt,
      Value<DateTime>? createdAt,
      Value<DateTime?>? deletedAt}) {
    return HifzProgressLogsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      status: status ?? this.status,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      createdAt: createdAt ?? this.createdAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (ayahNumber.present) {
      map['ayah_number'] = Variable<int>(ayahNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HifzProgressLogsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahNumber: $ayahNumber, ')
          ..write('status: $status, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalMemorizationSessionsTable extends LocalMemorizationSessions
    with TableInfo<$LocalMemorizationSessionsTable, LocalMemorizationSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMemorizationSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientSessionIdMeta =
      const VerificationMeta('clientSessionId');
  @override
  late final GeneratedColumn<String> clientSessionId = GeneratedColumn<String>(
      'client_session_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _portionIdMeta =
      const VerificationMeta('portionId');
  @override
  late final GeneratedColumn<int> portionId = GeneratedColumn<int>(
      'portion_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _startAyahMeta =
      const VerificationMeta('startAyah');
  @override
  late final GeneratedColumn<int> startAyah = GeneratedColumn<int>(
      'start_ayah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endAyahMeta =
      const VerificationMeta('endAyah');
  @override
  late final GeneratedColumn<int> endAyah = GeneratedColumn<int>(
      'end_ayah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineReferenceMeta =
      const VerificationMeta('lineReference');
  @override
  late final GeneratedColumn<String> lineReference = GeneratedColumn<String>(
      'line_reference', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currentStepMeta =
      const VerificationMeta('currentStep');
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
      'current_step', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _checklistJsonMeta =
      const VerificationMeta('checklistJson');
  @override
  late final GeneratedColumn<String> checklistJson = GeneratedColumn<String>(
      'checklist_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _confirmedAttemptedMeta =
      const VerificationMeta('confirmedAttempted');
  @override
  late final GeneratedColumn<bool> confirmedAttempted = GeneratedColumn<bool>(
      'confirmed_attempted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("confirmed_attempted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _confirmedSelfTestedMeta =
      const VerificationMeta('confirmedSelfTested');
  @override
  late final GeneratedColumn<bool> confirmedSelfTested = GeneratedColumn<bool>(
      'confirmed_self_tested', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("confirmed_self_tested" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _recallQualityMeta =
      const VerificationMeta('recallQuality');
  @override
  late final GeneratedColumn<String> recallQuality = GeneratedColumn<String>(
      'recall_quality', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('in_progress'));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        clientSessionId,
        surahId,
        portionId,
        startAyah,
        endAyah,
        lineReference,
        currentStep,
        checklistJson,
        confirmedAttempted,
        confirmedSelfTested,
        recallQuality,
        status,
        completedAt,
        syncedAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_memorization_sessions';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalMemorizationSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_session_id')) {
      context.handle(
          _clientSessionIdMeta,
          clientSessionId.isAcceptableOrUnknown(
              data['client_session_id']!, _clientSessionIdMeta));
    } else if (isInserting) {
      context.missing(_clientSessionIdMeta);
    }
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('portion_id')) {
      context.handle(_portionIdMeta,
          portionId.isAcceptableOrUnknown(data['portion_id']!, _portionIdMeta));
    }
    if (data.containsKey('start_ayah')) {
      context.handle(_startAyahMeta,
          startAyah.isAcceptableOrUnknown(data['start_ayah']!, _startAyahMeta));
    } else if (isInserting) {
      context.missing(_startAyahMeta);
    }
    if (data.containsKey('end_ayah')) {
      context.handle(_endAyahMeta,
          endAyah.isAcceptableOrUnknown(data['end_ayah']!, _endAyahMeta));
    } else if (isInserting) {
      context.missing(_endAyahMeta);
    }
    if (data.containsKey('line_reference')) {
      context.handle(
          _lineReferenceMeta,
          lineReference.isAcceptableOrUnknown(
              data['line_reference']!, _lineReferenceMeta));
    }
    if (data.containsKey('current_step')) {
      context.handle(
          _currentStepMeta,
          currentStep.isAcceptableOrUnknown(
              data['current_step']!, _currentStepMeta));
    }
    if (data.containsKey('checklist_json')) {
      context.handle(
          _checklistJsonMeta,
          checklistJson.isAcceptableOrUnknown(
              data['checklist_json']!, _checklistJsonMeta));
    }
    if (data.containsKey('confirmed_attempted')) {
      context.handle(
          _confirmedAttemptedMeta,
          confirmedAttempted.isAcceptableOrUnknown(
              data['confirmed_attempted']!, _confirmedAttemptedMeta));
    }
    if (data.containsKey('confirmed_self_tested')) {
      context.handle(
          _confirmedSelfTestedMeta,
          confirmedSelfTested.isAcceptableOrUnknown(
              data['confirmed_self_tested']!, _confirmedSelfTestedMeta));
    }
    if (data.containsKey('recall_quality')) {
      context.handle(
          _recallQualityMeta,
          recallQuality.isAcceptableOrUnknown(
              data['recall_quality']!, _recallQualityMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientSessionId};
  @override
  LocalMemorizationSession map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMemorizationSession(
      clientSessionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_session_id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      portionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}portion_id']),
      startAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_ayah'])!,
      endAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end_ayah'])!,
      lineReference: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}line_reference']),
      currentStep: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_step'])!,
      checklistJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}checklist_json'])!,
      confirmedAttempted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}confirmed_attempted'])!,
      confirmedSelfTested: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}confirmed_self_tested'])!,
      recallQuality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recall_quality']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}synced_at']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalMemorizationSessionsTable createAlias(String alias) {
    return $LocalMemorizationSessionsTable(attachedDatabase, alias);
  }
}

class LocalMemorizationSession extends DataClass
    implements Insertable<LocalMemorizationSession> {
  final String clientSessionId;
  final int surahId;
  final int? portionId;
  final int startAyah;
  final int endAyah;
  final String? lineReference;
  final int currentStep;
  final String checklistJson;
  final bool confirmedAttempted;
  final bool confirmedSelfTested;
  final String? recallQuality;
  final String status;
  final DateTime? completedAt;
  final DateTime? syncedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalMemorizationSession(
      {required this.clientSessionId,
      required this.surahId,
      this.portionId,
      required this.startAyah,
      required this.endAyah,
      this.lineReference,
      required this.currentStep,
      required this.checklistJson,
      required this.confirmedAttempted,
      required this.confirmedSelfTested,
      this.recallQuality,
      required this.status,
      this.completedAt,
      this.syncedAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_session_id'] = Variable<String>(clientSessionId);
    map['surah_id'] = Variable<int>(surahId);
    if (!nullToAbsent || portionId != null) {
      map['portion_id'] = Variable<int>(portionId);
    }
    map['start_ayah'] = Variable<int>(startAyah);
    map['end_ayah'] = Variable<int>(endAyah);
    if (!nullToAbsent || lineReference != null) {
      map['line_reference'] = Variable<String>(lineReference);
    }
    map['current_step'] = Variable<int>(currentStep);
    map['checklist_json'] = Variable<String>(checklistJson);
    map['confirmed_attempted'] = Variable<bool>(confirmedAttempted);
    map['confirmed_self_tested'] = Variable<bool>(confirmedSelfTested);
    if (!nullToAbsent || recallQuality != null) {
      map['recall_quality'] = Variable<String>(recallQuality);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalMemorizationSessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalMemorizationSessionsCompanion(
      clientSessionId: Value(clientSessionId),
      surahId: Value(surahId),
      portionId: portionId == null && nullToAbsent
          ? const Value.absent()
          : Value(portionId),
      startAyah: Value(startAyah),
      endAyah: Value(endAyah),
      lineReference: lineReference == null && nullToAbsent
          ? const Value.absent()
          : Value(lineReference),
      currentStep: Value(currentStep),
      checklistJson: Value(checklistJson),
      confirmedAttempted: Value(confirmedAttempted),
      confirmedSelfTested: Value(confirmedSelfTested),
      recallQuality: recallQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(recallQuality),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalMemorizationSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMemorizationSession(
      clientSessionId: serializer.fromJson<String>(json['clientSessionId']),
      surahId: serializer.fromJson<int>(json['surahId']),
      portionId: serializer.fromJson<int?>(json['portionId']),
      startAyah: serializer.fromJson<int>(json['startAyah']),
      endAyah: serializer.fromJson<int>(json['endAyah']),
      lineReference: serializer.fromJson<String?>(json['lineReference']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      checklistJson: serializer.fromJson<String>(json['checklistJson']),
      confirmedAttempted: serializer.fromJson<bool>(json['confirmedAttempted']),
      confirmedSelfTested:
          serializer.fromJson<bool>(json['confirmedSelfTested']),
      recallQuality: serializer.fromJson<String?>(json['recallQuality']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientSessionId': serializer.toJson<String>(clientSessionId),
      'surahId': serializer.toJson<int>(surahId),
      'portionId': serializer.toJson<int?>(portionId),
      'startAyah': serializer.toJson<int>(startAyah),
      'endAyah': serializer.toJson<int>(endAyah),
      'lineReference': serializer.toJson<String?>(lineReference),
      'currentStep': serializer.toJson<int>(currentStep),
      'checklistJson': serializer.toJson<String>(checklistJson),
      'confirmedAttempted': serializer.toJson<bool>(confirmedAttempted),
      'confirmedSelfTested': serializer.toJson<bool>(confirmedSelfTested),
      'recallQuality': serializer.toJson<String?>(recallQuality),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalMemorizationSession copyWith(
          {String? clientSessionId,
          int? surahId,
          Value<int?> portionId = const Value.absent(),
          int? startAyah,
          int? endAyah,
          Value<String?> lineReference = const Value.absent(),
          int? currentStep,
          String? checklistJson,
          bool? confirmedAttempted,
          bool? confirmedSelfTested,
          Value<String?> recallQuality = const Value.absent(),
          String? status,
          Value<DateTime?> completedAt = const Value.absent(),
          Value<DateTime?> syncedAt = const Value.absent(),
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalMemorizationSession(
        clientSessionId: clientSessionId ?? this.clientSessionId,
        surahId: surahId ?? this.surahId,
        portionId: portionId.present ? portionId.value : this.portionId,
        startAyah: startAyah ?? this.startAyah,
        endAyah: endAyah ?? this.endAyah,
        lineReference:
            lineReference.present ? lineReference.value : this.lineReference,
        currentStep: currentStep ?? this.currentStep,
        checklistJson: checklistJson ?? this.checklistJson,
        confirmedAttempted: confirmedAttempted ?? this.confirmedAttempted,
        confirmedSelfTested: confirmedSelfTested ?? this.confirmedSelfTested,
        recallQuality:
            recallQuality.present ? recallQuality.value : this.recallQuality,
        status: status ?? this.status,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalMemorizationSession copyWithCompanion(
      LocalMemorizationSessionsCompanion data) {
    return LocalMemorizationSession(
      clientSessionId: data.clientSessionId.present
          ? data.clientSessionId.value
          : this.clientSessionId,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      portionId: data.portionId.present ? data.portionId.value : this.portionId,
      startAyah: data.startAyah.present ? data.startAyah.value : this.startAyah,
      endAyah: data.endAyah.present ? data.endAyah.value : this.endAyah,
      lineReference: data.lineReference.present
          ? data.lineReference.value
          : this.lineReference,
      currentStep:
          data.currentStep.present ? data.currentStep.value : this.currentStep,
      checklistJson: data.checklistJson.present
          ? data.checklistJson.value
          : this.checklistJson,
      confirmedAttempted: data.confirmedAttempted.present
          ? data.confirmedAttempted.value
          : this.confirmedAttempted,
      confirmedSelfTested: data.confirmedSelfTested.present
          ? data.confirmedSelfTested.value
          : this.confirmedSelfTested,
      recallQuality: data.recallQuality.present
          ? data.recallQuality.value
          : this.recallQuality,
      status: data.status.present ? data.status.value : this.status,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMemorizationSession(')
          ..write('clientSessionId: $clientSessionId, ')
          ..write('surahId: $surahId, ')
          ..write('portionId: $portionId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('lineReference: $lineReference, ')
          ..write('currentStep: $currentStep, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('confirmedAttempted: $confirmedAttempted, ')
          ..write('confirmedSelfTested: $confirmedSelfTested, ')
          ..write('recallQuality: $recallQuality, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      clientSessionId,
      surahId,
      portionId,
      startAyah,
      endAyah,
      lineReference,
      currentStep,
      checklistJson,
      confirmedAttempted,
      confirmedSelfTested,
      recallQuality,
      status,
      completedAt,
      syncedAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMemorizationSession &&
          other.clientSessionId == this.clientSessionId &&
          other.surahId == this.surahId &&
          other.portionId == this.portionId &&
          other.startAyah == this.startAyah &&
          other.endAyah == this.endAyah &&
          other.lineReference == this.lineReference &&
          other.currentStep == this.currentStep &&
          other.checklistJson == this.checklistJson &&
          other.confirmedAttempted == this.confirmedAttempted &&
          other.confirmedSelfTested == this.confirmedSelfTested &&
          other.recallQuality == this.recallQuality &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.syncedAt == this.syncedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalMemorizationSessionsCompanion
    extends UpdateCompanion<LocalMemorizationSession> {
  final Value<String> clientSessionId;
  final Value<int> surahId;
  final Value<int?> portionId;
  final Value<int> startAyah;
  final Value<int> endAyah;
  final Value<String?> lineReference;
  final Value<int> currentStep;
  final Value<String> checklistJson;
  final Value<bool> confirmedAttempted;
  final Value<bool> confirmedSelfTested;
  final Value<String?> recallQuality;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> syncedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LocalMemorizationSessionsCompanion({
    this.clientSessionId = const Value.absent(),
    this.surahId = const Value.absent(),
    this.portionId = const Value.absent(),
    this.startAyah = const Value.absent(),
    this.endAyah = const Value.absent(),
    this.lineReference = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.confirmedAttempted = const Value.absent(),
    this.confirmedSelfTested = const Value.absent(),
    this.recallQuality = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMemorizationSessionsCompanion.insert({
    required String clientSessionId,
    required int surahId,
    this.portionId = const Value.absent(),
    required int startAyah,
    required int endAyah,
    this.lineReference = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.confirmedAttempted = const Value.absent(),
    this.confirmedSelfTested = const Value.absent(),
    this.recallQuality = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : clientSessionId = Value(clientSessionId),
        surahId = Value(surahId),
        startAyah = Value(startAyah),
        endAyah = Value(endAyah);
  static Insertable<LocalMemorizationSession> custom({
    Expression<String>? clientSessionId,
    Expression<int>? surahId,
    Expression<int>? portionId,
    Expression<int>? startAyah,
    Expression<int>? endAyah,
    Expression<String>? lineReference,
    Expression<int>? currentStep,
    Expression<String>? checklistJson,
    Expression<bool>? confirmedAttempted,
    Expression<bool>? confirmedSelfTested,
    Expression<String>? recallQuality,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? syncedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientSessionId != null) 'client_session_id': clientSessionId,
      if (surahId != null) 'surah_id': surahId,
      if (portionId != null) 'portion_id': portionId,
      if (startAyah != null) 'start_ayah': startAyah,
      if (endAyah != null) 'end_ayah': endAyah,
      if (lineReference != null) 'line_reference': lineReference,
      if (currentStep != null) 'current_step': currentStep,
      if (checklistJson != null) 'checklist_json': checklistJson,
      if (confirmedAttempted != null) 'confirmed_attempted': confirmedAttempted,
      if (confirmedSelfTested != null)
        'confirmed_self_tested': confirmedSelfTested,
      if (recallQuality != null) 'recall_quality': recallQuality,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMemorizationSessionsCompanion copyWith(
      {Value<String>? clientSessionId,
      Value<int>? surahId,
      Value<int?>? portionId,
      Value<int>? startAyah,
      Value<int>? endAyah,
      Value<String?>? lineReference,
      Value<int>? currentStep,
      Value<String>? checklistJson,
      Value<bool>? confirmedAttempted,
      Value<bool>? confirmedSelfTested,
      Value<String?>? recallQuality,
      Value<String>? status,
      Value<DateTime?>? completedAt,
      Value<DateTime?>? syncedAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LocalMemorizationSessionsCompanion(
      clientSessionId: clientSessionId ?? this.clientSessionId,
      surahId: surahId ?? this.surahId,
      portionId: portionId ?? this.portionId,
      startAyah: startAyah ?? this.startAyah,
      endAyah: endAyah ?? this.endAyah,
      lineReference: lineReference ?? this.lineReference,
      currentStep: currentStep ?? this.currentStep,
      checklistJson: checklistJson ?? this.checklistJson,
      confirmedAttempted: confirmedAttempted ?? this.confirmedAttempted,
      confirmedSelfTested: confirmedSelfTested ?? this.confirmedSelfTested,
      recallQuality: recallQuality ?? this.recallQuality,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientSessionId.present) {
      map['client_session_id'] = Variable<String>(clientSessionId.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (portionId.present) {
      map['portion_id'] = Variable<int>(portionId.value);
    }
    if (startAyah.present) {
      map['start_ayah'] = Variable<int>(startAyah.value);
    }
    if (endAyah.present) {
      map['end_ayah'] = Variable<int>(endAyah.value);
    }
    if (lineReference.present) {
      map['line_reference'] = Variable<String>(lineReference.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (checklistJson.present) {
      map['checklist_json'] = Variable<String>(checklistJson.value);
    }
    if (confirmedAttempted.present) {
      map['confirmed_attempted'] = Variable<bool>(confirmedAttempted.value);
    }
    if (confirmedSelfTested.present) {
      map['confirmed_self_tested'] = Variable<bool>(confirmedSelfTested.value);
    }
    if (recallQuality.present) {
      map['recall_quality'] = Variable<String>(recallQuality.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMemorizationSessionsCompanion(')
          ..write('clientSessionId: $clientSessionId, ')
          ..write('surahId: $surahId, ')
          ..write('portionId: $portionId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('lineReference: $lineReference, ')
          ..write('currentStep: $currentStep, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('confirmedAttempted: $confirmedAttempted, ')
          ..write('confirmedSelfTested: $confirmedSelfTested, ')
          ..write('recallQuality: $recallQuality, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalRevisionSchedulesTable extends LocalRevisionSchedules
    with TableInfo<$LocalRevisionSchedulesTable, LocalRevisionSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRevisionSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startAyahMeta =
      const VerificationMeta('startAyah');
  @override
  late final GeneratedColumn<int> startAyah = GeneratedColumn<int>(
      'start_ayah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _endAyahMeta =
      const VerificationMeta('endAyah');
  @override
  late final GeneratedColumn<int> endAyah = GeneratedColumn<int>(
      'end_ayah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('new_hifz'));
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
      'due_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _intervalDaysMeta =
      const VerificationMeta('intervalDays');
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
      'interval_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _easeFactorMeta =
      const VerificationMeta('easeFactor');
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
      'ease_factor', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.0));
  static const VerificationMeta _lapseCountMeta =
      const VerificationMeta('lapseCount');
  @override
  late final GeneratedColumn<int> lapseCount = GeneratedColumn<int>(
      'lapse_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _consecutiveStrongMeta =
      const VerificationMeta('consecutiveStrong');
  @override
  late final GeneratedColumn<int> consecutiveStrong = GeneratedColumn<int>(
      'consecutive_strong', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastQualityMeta =
      const VerificationMeta('lastQuality');
  @override
  late final GeneratedColumn<String> lastQuality = GeneratedColumn<String>(
      'last_quality', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _completionStatusMeta =
      const VerificationMeta('completionStatus');
  @override
  late final GeneratedColumn<String> completionStatus = GeneratedColumn<String>(
      'completion_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>('last_reviewed_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahId,
        startAyah,
        endAyah,
        category,
        dueDate,
        intervalDays,
        easeFactor,
        lapseCount,
        consecutiveStrong,
        lastQuality,
        completionStatus,
        lastReviewedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_revision_schedules';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalRevisionSchedule> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('start_ayah')) {
      context.handle(_startAyahMeta,
          startAyah.isAcceptableOrUnknown(data['start_ayah']!, _startAyahMeta));
    } else if (isInserting) {
      context.missing(_startAyahMeta);
    }
    if (data.containsKey('end_ayah')) {
      context.handle(_endAyahMeta,
          endAyah.isAcceptableOrUnknown(data['end_ayah']!, _endAyahMeta));
    } else if (isInserting) {
      context.missing(_endAyahMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
          _intervalDaysMeta,
          intervalDays.isAcceptableOrUnknown(
              data['interval_days']!, _intervalDaysMeta));
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
          _easeFactorMeta,
          easeFactor.isAcceptableOrUnknown(
              data['ease_factor']!, _easeFactorMeta));
    }
    if (data.containsKey('lapse_count')) {
      context.handle(
          _lapseCountMeta,
          lapseCount.isAcceptableOrUnknown(
              data['lapse_count']!, _lapseCountMeta));
    }
    if (data.containsKey('consecutive_strong')) {
      context.handle(
          _consecutiveStrongMeta,
          consecutiveStrong.isAcceptableOrUnknown(
              data['consecutive_strong']!, _consecutiveStrongMeta));
    }
    if (data.containsKey('last_quality')) {
      context.handle(
          _lastQualityMeta,
          lastQuality.isAcceptableOrUnknown(
              data['last_quality']!, _lastQualityMeta));
    }
    if (data.containsKey('completion_status')) {
      context.handle(
          _completionStatusMeta,
          completionStatus.isAcceptableOrUnknown(
              data['completion_status']!, _completionStatusMeta));
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRevisionSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRevisionSchedule(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      startAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_ayah'])!,
      endAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end_ayah'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_date'])!,
      intervalDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_days'])!,
      easeFactor: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ease_factor'])!,
      lapseCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lapse_count'])!,
      consecutiveStrong: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_strong'])!,
      lastQuality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_quality']),
      completionStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}completion_status'])!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed_at']),
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LocalRevisionSchedulesTable createAlias(String alias) {
    return $LocalRevisionSchedulesTable(attachedDatabase, alias);
  }
}

class LocalRevisionSchedule extends DataClass
    implements Insertable<LocalRevisionSchedule> {
  final int id;
  final int surahId;
  final int startAyah;
  final int endAyah;
  final String category;
  final DateTime dueDate;
  final int intervalDays;
  final double easeFactor;
  final int lapseCount;
  final int consecutiveStrong;
  final String? lastQuality;
  final String completionStatus;
  final DateTime? lastReviewedAt;
  final DateTime? deletedAt;
  const LocalRevisionSchedule(
      {required this.id,
      required this.surahId,
      required this.startAyah,
      required this.endAyah,
      required this.category,
      required this.dueDate,
      required this.intervalDays,
      required this.easeFactor,
      required this.lapseCount,
      required this.consecutiveStrong,
      this.lastQuality,
      required this.completionStatus,
      this.lastReviewedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['start_ayah'] = Variable<int>(startAyah);
    map['end_ayah'] = Variable<int>(endAyah);
    map['category'] = Variable<String>(category);
    map['due_date'] = Variable<DateTime>(dueDate);
    map['interval_days'] = Variable<int>(intervalDays);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['lapse_count'] = Variable<int>(lapseCount);
    map['consecutive_strong'] = Variable<int>(consecutiveStrong);
    if (!nullToAbsent || lastQuality != null) {
      map['last_quality'] = Variable<String>(lastQuality);
    }
    map['completion_status'] = Variable<String>(completionStatus);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LocalRevisionSchedulesCompanion toCompanion(bool nullToAbsent) {
    return LocalRevisionSchedulesCompanion(
      id: Value(id),
      surahId: Value(surahId),
      startAyah: Value(startAyah),
      endAyah: Value(endAyah),
      category: Value(category),
      dueDate: Value(dueDate),
      intervalDays: Value(intervalDays),
      easeFactor: Value(easeFactor),
      lapseCount: Value(lapseCount),
      consecutiveStrong: Value(consecutiveStrong),
      lastQuality: lastQuality == null && nullToAbsent
          ? const Value.absent()
          : Value(lastQuality),
      completionStatus: Value(completionStatus),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalRevisionSchedule.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRevisionSchedule(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      startAyah: serializer.fromJson<int>(json['startAyah']),
      endAyah: serializer.fromJson<int>(json['endAyah']),
      category: serializer.fromJson<String>(json['category']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      lapseCount: serializer.fromJson<int>(json['lapseCount']),
      consecutiveStrong: serializer.fromJson<int>(json['consecutiveStrong']),
      lastQuality: serializer.fromJson<String?>(json['lastQuality']),
      completionStatus: serializer.fromJson<String>(json['completionStatus']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'startAyah': serializer.toJson<int>(startAyah),
      'endAyah': serializer.toJson<int>(endAyah),
      'category': serializer.toJson<String>(category),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'lapseCount': serializer.toJson<int>(lapseCount),
      'consecutiveStrong': serializer.toJson<int>(consecutiveStrong),
      'lastQuality': serializer.toJson<String?>(lastQuality),
      'completionStatus': serializer.toJson<String>(completionStatus),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalRevisionSchedule copyWith(
          {int? id,
          int? surahId,
          int? startAyah,
          int? endAyah,
          String? category,
          DateTime? dueDate,
          int? intervalDays,
          double? easeFactor,
          int? lapseCount,
          int? consecutiveStrong,
          Value<String?> lastQuality = const Value.absent(),
          String? completionStatus,
          Value<DateTime?> lastReviewedAt = const Value.absent(),
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LocalRevisionSchedule(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        startAyah: startAyah ?? this.startAyah,
        endAyah: endAyah ?? this.endAyah,
        category: category ?? this.category,
        dueDate: dueDate ?? this.dueDate,
        intervalDays: intervalDays ?? this.intervalDays,
        easeFactor: easeFactor ?? this.easeFactor,
        lapseCount: lapseCount ?? this.lapseCount,
        consecutiveStrong: consecutiveStrong ?? this.consecutiveStrong,
        lastQuality: lastQuality.present ? lastQuality.value : this.lastQuality,
        completionStatus: completionStatus ?? this.completionStatus,
        lastReviewedAt:
            lastReviewedAt.present ? lastReviewedAt.value : this.lastReviewedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LocalRevisionSchedule copyWithCompanion(
      LocalRevisionSchedulesCompanion data) {
    return LocalRevisionSchedule(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      startAyah: data.startAyah.present ? data.startAyah.value : this.startAyah,
      endAyah: data.endAyah.present ? data.endAyah.value : this.endAyah,
      category: data.category.present ? data.category.value : this.category,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      easeFactor:
          data.easeFactor.present ? data.easeFactor.value : this.easeFactor,
      lapseCount:
          data.lapseCount.present ? data.lapseCount.value : this.lapseCount,
      consecutiveStrong: data.consecutiveStrong.present
          ? data.consecutiveStrong.value
          : this.consecutiveStrong,
      lastQuality:
          data.lastQuality.present ? data.lastQuality.value : this.lastQuality,
      completionStatus: data.completionStatus.present
          ? data.completionStatus.value
          : this.completionStatus,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRevisionSchedule(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('category: $category, ')
          ..write('dueDate: $dueDate, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('consecutiveStrong: $consecutiveStrong, ')
          ..write('lastQuality: $lastQuality, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      surahId,
      startAyah,
      endAyah,
      category,
      dueDate,
      intervalDays,
      easeFactor,
      lapseCount,
      consecutiveStrong,
      lastQuality,
      completionStatus,
      lastReviewedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRevisionSchedule &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.startAyah == this.startAyah &&
          other.endAyah == this.endAyah &&
          other.category == this.category &&
          other.dueDate == this.dueDate &&
          other.intervalDays == this.intervalDays &&
          other.easeFactor == this.easeFactor &&
          other.lapseCount == this.lapseCount &&
          other.consecutiveStrong == this.consecutiveStrong &&
          other.lastQuality == this.lastQuality &&
          other.completionStatus == this.completionStatus &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.deletedAt == this.deletedAt);
}

class LocalRevisionSchedulesCompanion
    extends UpdateCompanion<LocalRevisionSchedule> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> startAyah;
  final Value<int> endAyah;
  final Value<String> category;
  final Value<DateTime> dueDate;
  final Value<int> intervalDays;
  final Value<double> easeFactor;
  final Value<int> lapseCount;
  final Value<int> consecutiveStrong;
  final Value<String?> lastQuality;
  final Value<String> completionStatus;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime?> deletedAt;
  const LocalRevisionSchedulesCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.startAyah = const Value.absent(),
    this.endAyah = const Value.absent(),
    this.category = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.consecutiveStrong = const Value.absent(),
    this.lastQuality = const Value.absent(),
    this.completionStatus = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  LocalRevisionSchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int startAyah,
    required int endAyah,
    this.category = const Value.absent(),
    required DateTime dueDate,
    this.intervalDays = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lapseCount = const Value.absent(),
    this.consecutiveStrong = const Value.absent(),
    this.lastQuality = const Value.absent(),
    this.completionStatus = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  })  : surahId = Value(surahId),
        startAyah = Value(startAyah),
        endAyah = Value(endAyah),
        dueDate = Value(dueDate);
  static Insertable<LocalRevisionSchedule> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? startAyah,
    Expression<int>? endAyah,
    Expression<String>? category,
    Expression<DateTime>? dueDate,
    Expression<int>? intervalDays,
    Expression<double>? easeFactor,
    Expression<int>? lapseCount,
    Expression<int>? consecutiveStrong,
    Expression<String>? lastQuality,
    Expression<String>? completionStatus,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (startAyah != null) 'start_ayah': startAyah,
      if (endAyah != null) 'end_ayah': endAyah,
      if (category != null) 'category': category,
      if (dueDate != null) 'due_date': dueDate,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (lapseCount != null) 'lapse_count': lapseCount,
      if (consecutiveStrong != null) 'consecutive_strong': consecutiveStrong,
      if (lastQuality != null) 'last_quality': lastQuality,
      if (completionStatus != null) 'completion_status': completionStatus,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  LocalRevisionSchedulesCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<int>? startAyah,
      Value<int>? endAyah,
      Value<String>? category,
      Value<DateTime>? dueDate,
      Value<int>? intervalDays,
      Value<double>? easeFactor,
      Value<int>? lapseCount,
      Value<int>? consecutiveStrong,
      Value<String?>? lastQuality,
      Value<String>? completionStatus,
      Value<DateTime?>? lastReviewedAt,
      Value<DateTime?>? deletedAt}) {
    return LocalRevisionSchedulesCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      startAyah: startAyah ?? this.startAyah,
      endAyah: endAyah ?? this.endAyah,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      intervalDays: intervalDays ?? this.intervalDays,
      easeFactor: easeFactor ?? this.easeFactor,
      lapseCount: lapseCount ?? this.lapseCount,
      consecutiveStrong: consecutiveStrong ?? this.consecutiveStrong,
      lastQuality: lastQuality ?? this.lastQuality,
      completionStatus: completionStatus ?? this.completionStatus,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (startAyah.present) {
      map['start_ayah'] = Variable<int>(startAyah.value);
    }
    if (endAyah.present) {
      map['end_ayah'] = Variable<int>(endAyah.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (lapseCount.present) {
      map['lapse_count'] = Variable<int>(lapseCount.value);
    }
    if (consecutiveStrong.present) {
      map['consecutive_strong'] = Variable<int>(consecutiveStrong.value);
    }
    if (lastQuality.present) {
      map['last_quality'] = Variable<String>(lastQuality.value);
    }
    if (completionStatus.present) {
      map['completion_status'] = Variable<String>(completionStatus.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRevisionSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('category: $category, ')
          ..write('dueDate: $dueDate, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lapseCount: $lapseCount, ')
          ..write('consecutiveStrong: $consecutiveStrong, ')
          ..write('lastQuality: $lastQuality, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $LocalRevisionLogsTable extends LocalRevisionLogs
    with TableInfo<$LocalRevisionLogsTable, LocalRevisionLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalRevisionLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientLogIdMeta =
      const VerificationMeta('clientLogId');
  @override
  late final GeneratedColumn<String> clientLogId = GeneratedColumn<String>(
      'client_log_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scheduleIdMeta =
      const VerificationMeta('scheduleId');
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
      'schedule_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _qualityMeta =
      const VerificationMeta('quality');
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
      'quality', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _reviewedAtMeta =
      const VerificationMeta('reviewedAt');
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
      'reviewed_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [clientLogId, scheduleId, quality, reviewedAt, syncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_revision_logs';
  @override
  VerificationContext validateIntegrity(Insertable<LocalRevisionLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_log_id')) {
      context.handle(
          _clientLogIdMeta,
          clientLogId.isAcceptableOrUnknown(
              data['client_log_id']!, _clientLogIdMeta));
    } else if (isInserting) {
      context.missing(_clientLogIdMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
          _scheduleIdMeta,
          scheduleId.isAcceptableOrUnknown(
              data['schedule_id']!, _scheduleIdMeta));
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(_qualityMeta,
          quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta));
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
          _reviewedAtMeta,
          reviewedAt.isAcceptableOrUnknown(
              data['reviewed_at']!, _reviewedAtMeta));
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientLogId};
  @override
  LocalRevisionLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRevisionLog(
      clientLogId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_log_id'])!,
      scheduleId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}schedule_id'])!,
      quality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quality'])!,
      reviewedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}reviewed_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $LocalRevisionLogsTable createAlias(String alias) {
    return $LocalRevisionLogsTable(attachedDatabase, alias);
  }
}

class LocalRevisionLog extends DataClass
    implements Insertable<LocalRevisionLog> {
  final String clientLogId;
  final int scheduleId;
  final String quality;
  final DateTime reviewedAt;
  final DateTime? syncedAt;
  const LocalRevisionLog(
      {required this.clientLogId,
      required this.scheduleId,
      required this.quality,
      required this.reviewedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_log_id'] = Variable<String>(clientLogId);
    map['schedule_id'] = Variable<int>(scheduleId);
    map['quality'] = Variable<String>(quality);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  LocalRevisionLogsCompanion toCompanion(bool nullToAbsent) {
    return LocalRevisionLogsCompanion(
      clientLogId: Value(clientLogId),
      scheduleId: Value(scheduleId),
      quality: Value(quality),
      reviewedAt: Value(reviewedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory LocalRevisionLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRevisionLog(
      clientLogId: serializer.fromJson<String>(json['clientLogId']),
      scheduleId: serializer.fromJson<int>(json['scheduleId']),
      quality: serializer.fromJson<String>(json['quality']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientLogId': serializer.toJson<String>(clientLogId),
      'scheduleId': serializer.toJson<int>(scheduleId),
      'quality': serializer.toJson<String>(quality),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  LocalRevisionLog copyWith(
          {String? clientLogId,
          int? scheduleId,
          String? quality,
          DateTime? reviewedAt,
          Value<DateTime?> syncedAt = const Value.absent()}) =>
      LocalRevisionLog(
        clientLogId: clientLogId ?? this.clientLogId,
        scheduleId: scheduleId ?? this.scheduleId,
        quality: quality ?? this.quality,
        reviewedAt: reviewedAt ?? this.reviewedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  LocalRevisionLog copyWithCompanion(LocalRevisionLogsCompanion data) {
    return LocalRevisionLog(
      clientLogId:
          data.clientLogId.present ? data.clientLogId.value : this.clientLogId,
      scheduleId:
          data.scheduleId.present ? data.scheduleId.value : this.scheduleId,
      quality: data.quality.present ? data.quality.value : this.quality,
      reviewedAt:
          data.reviewedAt.present ? data.reviewedAt.value : this.reviewedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRevisionLog(')
          ..write('clientLogId: $clientLogId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('quality: $quality, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientLogId, scheduleId, quality, reviewedAt, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRevisionLog &&
          other.clientLogId == this.clientLogId &&
          other.scheduleId == this.scheduleId &&
          other.quality == this.quality &&
          other.reviewedAt == this.reviewedAt &&
          other.syncedAt == this.syncedAt);
}

class LocalRevisionLogsCompanion extends UpdateCompanion<LocalRevisionLog> {
  final Value<String> clientLogId;
  final Value<int> scheduleId;
  final Value<String> quality;
  final Value<DateTime> reviewedAt;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const LocalRevisionLogsCompanion({
    this.clientLogId = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.quality = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalRevisionLogsCompanion.insert({
    required String clientLogId,
    required int scheduleId,
    required String quality,
    required DateTime reviewedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : clientLogId = Value(clientLogId),
        scheduleId = Value(scheduleId),
        quality = Value(quality),
        reviewedAt = Value(reviewedAt);
  static Insertable<LocalRevisionLog> custom({
    Expression<String>? clientLogId,
    Expression<int>? scheduleId,
    Expression<String>? quality,
    Expression<DateTime>? reviewedAt,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientLogId != null) 'client_log_id': clientLogId,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (quality != null) 'quality': quality,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalRevisionLogsCompanion copyWith(
      {Value<String>? clientLogId,
      Value<int>? scheduleId,
      Value<String>? quality,
      Value<DateTime>? reviewedAt,
      Value<DateTime?>? syncedAt,
      Value<int>? rowid}) {
    return LocalRevisionLogsCompanion(
      clientLogId: clientLogId ?? this.clientLogId,
      scheduleId: scheduleId ?? this.scheduleId,
      quality: quality ?? this.quality,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientLogId.present) {
      map['client_log_id'] = Variable<String>(clientLogId.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalRevisionLogsCompanion(')
          ..write('clientLogId: $clientLogId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('quality: $quality, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedUserProfilesTable cachedUserProfiles =
      $CachedUserProfilesTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $HifzProgressLogsTable hifzProgressLogs =
      $HifzProgressLogsTable(this);
  late final $LocalMemorizationSessionsTable localMemorizationSessions =
      $LocalMemorizationSessionsTable(this);
  late final $LocalRevisionSchedulesTable localRevisionSchedules =
      $LocalRevisionSchedulesTable(this);
  late final $LocalRevisionLogsTable localRevisionLogs =
      $LocalRevisionLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        cachedUserProfiles,
        appPreferences,
        hifzProgressLogs,
        localMemorizationSessions,
        localRevisionSchedules,
        localRevisionLogs
      ];
}

typedef $$CachedUserProfilesTableCreateCompanionBuilder
    = CachedUserProfilesCompanion Function({
  Value<int> id,
  required String name,
  required String email,
  Value<String> preferredLanguage,
  Value<int> dailyGoalMinutes,
  Value<DateTime> updatedAt,
});
typedef $$CachedUserProfilesTableUpdateCompanionBuilder
    = CachedUserProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> email,
  Value<String> preferredLanguage,
  Value<int> dailyGoalMinutes,
  Value<DateTime> updatedAt,
});

class $$CachedUserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedUserProfilesTable> {
  $$CachedUserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get preferredLanguage => $composableBuilder(
      column: $table.preferredLanguage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyGoalMinutes => $composableBuilder(
      column: $table.dailyGoalMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedUserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedUserProfilesTable> {
  $$CachedUserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get preferredLanguage => $composableBuilder(
      column: $table.preferredLanguage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyGoalMinutes => $composableBuilder(
      column: $table.dailyGoalMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedUserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedUserProfilesTable> {
  $$CachedUserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get preferredLanguage => $composableBuilder(
      column: $table.preferredLanguage, builder: (column) => column);

  GeneratedColumn<int> get dailyGoalMinutes => $composableBuilder(
      column: $table.dailyGoalMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedUserProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedUserProfilesTable,
    CachedUserProfile,
    $$CachedUserProfilesTableFilterComposer,
    $$CachedUserProfilesTableOrderingComposer,
    $$CachedUserProfilesTableAnnotationComposer,
    $$CachedUserProfilesTableCreateCompanionBuilder,
    $$CachedUserProfilesTableUpdateCompanionBuilder,
    (
      CachedUserProfile,
      BaseReferences<_$AppDatabase, $CachedUserProfilesTable, CachedUserProfile>
    ),
    CachedUserProfile,
    PrefetchHooks Function()> {
  $$CachedUserProfilesTableTableManager(
      _$AppDatabase db, $CachedUserProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedUserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedUserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedUserProfilesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> preferredLanguage = const Value.absent(),
            Value<int> dailyGoalMinutes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CachedUserProfilesCompanion(
            id: id,
            name: name,
            email: email,
            preferredLanguage: preferredLanguage,
            dailyGoalMinutes: dailyGoalMinutes,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String email,
            Value<String> preferredLanguage = const Value.absent(),
            Value<int> dailyGoalMinutes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CachedUserProfilesCompanion.insert(
            id: id,
            name: name,
            email: email,
            preferredLanguage: preferredLanguage,
            dailyGoalMinutes: dailyGoalMinutes,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedUserProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedUserProfilesTable,
    CachedUserProfile,
    $$CachedUserProfilesTableFilterComposer,
    $$CachedUserProfilesTableOrderingComposer,
    $$CachedUserProfilesTableAnnotationComposer,
    $$CachedUserProfilesTableCreateCompanionBuilder,
    $$CachedUserProfilesTableUpdateCompanionBuilder,
    (
      CachedUserProfile,
      BaseReferences<_$AppDatabase, $CachedUserProfilesTable, CachedUserProfile>
    ),
    CachedUserProfile,
    PrefetchHooks Function()>;
typedef $$AppPreferencesTableCreateCompanionBuilder = AppPreferencesCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppPreferencesTableUpdateCompanionBuilder = AppPreferencesCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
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

class $$AppPreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppPreferencesTable,
    AppPreference,
    $$AppPreferencesTableFilterComposer,
    $$AppPreferencesTableOrderingComposer,
    $$AppPreferencesTableAnnotationComposer,
    $$AppPreferencesTableCreateCompanionBuilder,
    $$AppPreferencesTableUpdateCompanionBuilder,
    (
      AppPreference,
      BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>
    ),
    AppPreference,
    PrefetchHooks Function()> {
  $$AppPreferencesTableTableManager(
      _$AppDatabase db, $AppPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppPreferencesCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppPreferencesCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppPreferencesTable,
    AppPreference,
    $$AppPreferencesTableFilterComposer,
    $$AppPreferencesTableOrderingComposer,
    $$AppPreferencesTableAnnotationComposer,
    $$AppPreferencesTableCreateCompanionBuilder,
    $$AppPreferencesTableUpdateCompanionBuilder,
    (
      AppPreference,
      BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>
    ),
    AppPreference,
    PrefetchHooks Function()>;
typedef $$HifzProgressLogsTableCreateCompanionBuilder
    = HifzProgressLogsCompanion Function({
  Value<int> id,
  required int userId,
  required int surahNumber,
  required int ayahNumber,
  Value<String> status,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
});
typedef $$HifzProgressLogsTableUpdateCompanionBuilder
    = HifzProgressLogsCompanion Function({
  Value<int> id,
  Value<int> userId,
  Value<int> surahNumber,
  Value<int> ayahNumber,
  Value<String> status,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime> createdAt,
  Value<DateTime?> deletedAt,
});

class $$HifzProgressLogsTableFilterComposer
    extends Composer<_$AppDatabase, $HifzProgressLogsTable> {
  $$HifzProgressLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$HifzProgressLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $HifzProgressLogsTable> {
  $$HifzProgressLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$HifzProgressLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HifzProgressLogsTable> {
  $$HifzProgressLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => column);

  GeneratedColumn<int> get ayahNumber => $composableBuilder(
      column: $table.ayahNumber, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HifzProgressLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HifzProgressLogsTable,
    HifzProgressLog,
    $$HifzProgressLogsTableFilterComposer,
    $$HifzProgressLogsTableOrderingComposer,
    $$HifzProgressLogsTableAnnotationComposer,
    $$HifzProgressLogsTableCreateCompanionBuilder,
    $$HifzProgressLogsTableUpdateCompanionBuilder,
    (
      HifzProgressLog,
      BaseReferences<_$AppDatabase, $HifzProgressLogsTable, HifzProgressLog>
    ),
    HifzProgressLog,
    PrefetchHooks Function()> {
  $$HifzProgressLogsTableTableManager(
      _$AppDatabase db, $HifzProgressLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HifzProgressLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HifzProgressLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HifzProgressLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> userId = const Value.absent(),
            Value<int> surahNumber = const Value.absent(),
            Value<int> ayahNumber = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              HifzProgressLogsCompanion(
            id: id,
            userId: userId,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            status: status,
            lastReviewedAt: lastReviewedAt,
            createdAt: createdAt,
            deletedAt: deletedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int userId,
            required int surahNumber,
            required int ayahNumber,
            Value<String> status = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              HifzProgressLogsCompanion.insert(
            id: id,
            userId: userId,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            status: status,
            lastReviewedAt: lastReviewedAt,
            createdAt: createdAt,
            deletedAt: deletedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HifzProgressLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HifzProgressLogsTable,
    HifzProgressLog,
    $$HifzProgressLogsTableFilterComposer,
    $$HifzProgressLogsTableOrderingComposer,
    $$HifzProgressLogsTableAnnotationComposer,
    $$HifzProgressLogsTableCreateCompanionBuilder,
    $$HifzProgressLogsTableUpdateCompanionBuilder,
    (
      HifzProgressLog,
      BaseReferences<_$AppDatabase, $HifzProgressLogsTable, HifzProgressLog>
    ),
    HifzProgressLog,
    PrefetchHooks Function()>;
typedef $$LocalMemorizationSessionsTableCreateCompanionBuilder
    = LocalMemorizationSessionsCompanion Function({
  required String clientSessionId,
  required int surahId,
  Value<int?> portionId,
  required int startAyah,
  required int endAyah,
  Value<String?> lineReference,
  Value<int> currentStep,
  Value<String> checklistJson,
  Value<bool> confirmedAttempted,
  Value<bool> confirmedSelfTested,
  Value<String?> recallQuality,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<DateTime?> syncedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LocalMemorizationSessionsTableUpdateCompanionBuilder
    = LocalMemorizationSessionsCompanion Function({
  Value<String> clientSessionId,
  Value<int> surahId,
  Value<int?> portionId,
  Value<int> startAyah,
  Value<int> endAyah,
  Value<String?> lineReference,
  Value<int> currentStep,
  Value<String> checklistJson,
  Value<bool> confirmedAttempted,
  Value<bool> confirmedSelfTested,
  Value<String?> recallQuality,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<DateTime?> syncedAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$LocalMemorizationSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMemorizationSessionsTable> {
  $$LocalMemorizationSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientSessionId => $composableBuilder(
      column: $table.clientSessionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get portionId => $composableBuilder(
      column: $table.portionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startAyah => $composableBuilder(
      column: $table.startAyah, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endAyah => $composableBuilder(
      column: $table.endAyah, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lineReference => $composableBuilder(
      column: $table.lineReference, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checklistJson => $composableBuilder(
      column: $table.checklistJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get confirmedAttempted => $composableBuilder(
      column: $table.confirmedAttempted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get confirmedSelfTested => $composableBuilder(
      column: $table.confirmedSelfTested,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recallQuality => $composableBuilder(
      column: $table.recallQuality, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalMemorizationSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMemorizationSessionsTable> {
  $$LocalMemorizationSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientSessionId => $composableBuilder(
      column: $table.clientSessionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get portionId => $composableBuilder(
      column: $table.portionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startAyah => $composableBuilder(
      column: $table.startAyah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endAyah => $composableBuilder(
      column: $table.endAyah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lineReference => $composableBuilder(
      column: $table.lineReference,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checklistJson => $composableBuilder(
      column: $table.checklistJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get confirmedAttempted => $composableBuilder(
      column: $table.confirmedAttempted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get confirmedSelfTested => $composableBuilder(
      column: $table.confirmedSelfTested,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recallQuality => $composableBuilder(
      column: $table.recallQuality,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalMemorizationSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMemorizationSessionsTable> {
  $$LocalMemorizationSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientSessionId => $composableBuilder(
      column: $table.clientSessionId, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get portionId =>
      $composableBuilder(column: $table.portionId, builder: (column) => column);

  GeneratedColumn<int> get startAyah =>
      $composableBuilder(column: $table.startAyah, builder: (column) => column);

  GeneratedColumn<int> get endAyah =>
      $composableBuilder(column: $table.endAyah, builder: (column) => column);

  GeneratedColumn<String> get lineReference => $composableBuilder(
      column: $table.lineReference, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
      column: $table.currentStep, builder: (column) => column);

  GeneratedColumn<String> get checklistJson => $composableBuilder(
      column: $table.checklistJson, builder: (column) => column);

  GeneratedColumn<bool> get confirmedAttempted => $composableBuilder(
      column: $table.confirmedAttempted, builder: (column) => column);

  GeneratedColumn<bool> get confirmedSelfTested => $composableBuilder(
      column: $table.confirmedSelfTested, builder: (column) => column);

  GeneratedColumn<String> get recallQuality => $composableBuilder(
      column: $table.recallQuality, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalMemorizationSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalMemorizationSessionsTable,
    LocalMemorizationSession,
    $$LocalMemorizationSessionsTableFilterComposer,
    $$LocalMemorizationSessionsTableOrderingComposer,
    $$LocalMemorizationSessionsTableAnnotationComposer,
    $$LocalMemorizationSessionsTableCreateCompanionBuilder,
    $$LocalMemorizationSessionsTableUpdateCompanionBuilder,
    (
      LocalMemorizationSession,
      BaseReferences<_$AppDatabase, $LocalMemorizationSessionsTable,
          LocalMemorizationSession>
    ),
    LocalMemorizationSession,
    PrefetchHooks Function()> {
  $$LocalMemorizationSessionsTableTableManager(
      _$AppDatabase db, $LocalMemorizationSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMemorizationSessionsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMemorizationSessionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMemorizationSessionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientSessionId = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int?> portionId = const Value.absent(),
            Value<int> startAyah = const Value.absent(),
            Value<int> endAyah = const Value.absent(),
            Value<String?> lineReference = const Value.absent(),
            Value<int> currentStep = const Value.absent(),
            Value<String> checklistJson = const Value.absent(),
            Value<bool> confirmedAttempted = const Value.absent(),
            Value<bool> confirmedSelfTested = const Value.absent(),
            Value<String?> recallQuality = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMemorizationSessionsCompanion(
            clientSessionId: clientSessionId,
            surahId: surahId,
            portionId: portionId,
            startAyah: startAyah,
            endAyah: endAyah,
            lineReference: lineReference,
            currentStep: currentStep,
            checklistJson: checklistJson,
            confirmedAttempted: confirmedAttempted,
            confirmedSelfTested: confirmedSelfTested,
            recallQuality: recallQuality,
            status: status,
            completedAt: completedAt,
            syncedAt: syncedAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientSessionId,
            required int surahId,
            Value<int?> portionId = const Value.absent(),
            required int startAyah,
            required int endAyah,
            Value<String?> lineReference = const Value.absent(),
            Value<int> currentStep = const Value.absent(),
            Value<String> checklistJson = const Value.absent(),
            Value<bool> confirmedAttempted = const Value.absent(),
            Value<bool> confirmedSelfTested = const Value.absent(),
            Value<String?> recallQuality = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalMemorizationSessionsCompanion.insert(
            clientSessionId: clientSessionId,
            surahId: surahId,
            portionId: portionId,
            startAyah: startAyah,
            endAyah: endAyah,
            lineReference: lineReference,
            currentStep: currentStep,
            checklistJson: checklistJson,
            confirmedAttempted: confirmedAttempted,
            confirmedSelfTested: confirmedSelfTested,
            recallQuality: recallQuality,
            status: status,
            completedAt: completedAt,
            syncedAt: syncedAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalMemorizationSessionsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalMemorizationSessionsTable,
        LocalMemorizationSession,
        $$LocalMemorizationSessionsTableFilterComposer,
        $$LocalMemorizationSessionsTableOrderingComposer,
        $$LocalMemorizationSessionsTableAnnotationComposer,
        $$LocalMemorizationSessionsTableCreateCompanionBuilder,
        $$LocalMemorizationSessionsTableUpdateCompanionBuilder,
        (
          LocalMemorizationSession,
          BaseReferences<_$AppDatabase, $LocalMemorizationSessionsTable,
              LocalMemorizationSession>
        ),
        LocalMemorizationSession,
        PrefetchHooks Function()>;
typedef $$LocalRevisionSchedulesTableCreateCompanionBuilder
    = LocalRevisionSchedulesCompanion Function({
  Value<int> id,
  required int surahId,
  required int startAyah,
  required int endAyah,
  Value<String> category,
  required DateTime dueDate,
  Value<int> intervalDays,
  Value<double> easeFactor,
  Value<int> lapseCount,
  Value<int> consecutiveStrong,
  Value<String?> lastQuality,
  Value<String> completionStatus,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime?> deletedAt,
});
typedef $$LocalRevisionSchedulesTableUpdateCompanionBuilder
    = LocalRevisionSchedulesCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> startAyah,
  Value<int> endAyah,
  Value<String> category,
  Value<DateTime> dueDate,
  Value<int> intervalDays,
  Value<double> easeFactor,
  Value<int> lapseCount,
  Value<int> consecutiveStrong,
  Value<String?> lastQuality,
  Value<String> completionStatus,
  Value<DateTime?> lastReviewedAt,
  Value<DateTime?> deletedAt,
});

class $$LocalRevisionSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRevisionSchedulesTable> {
  $$LocalRevisionSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startAyah => $composableBuilder(
      column: $table.startAyah, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endAyah => $composableBuilder(
      column: $table.endAyah, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveStrong => $composableBuilder(
      column: $table.consecutiveStrong,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastQuality => $composableBuilder(
      column: $table.lastQuality, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get completionStatus => $composableBuilder(
      column: $table.completionStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalRevisionSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRevisionSchedulesTable> {
  $$LocalRevisionSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahId => $composableBuilder(
      column: $table.surahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startAyah => $composableBuilder(
      column: $table.startAyah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endAyah => $composableBuilder(
      column: $table.endAyah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveStrong => $composableBuilder(
      column: $table.consecutiveStrong,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastQuality => $composableBuilder(
      column: $table.lastQuality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get completionStatus => $composableBuilder(
      column: $table.completionStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalRevisionSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRevisionSchedulesTable> {
  $$LocalRevisionSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahId =>
      $composableBuilder(column: $table.surahId, builder: (column) => column);

  GeneratedColumn<int> get startAyah =>
      $composableBuilder(column: $table.startAyah, builder: (column) => column);

  GeneratedColumn<int> get endAyah =>
      $composableBuilder(column: $table.endAyah, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => column);

  GeneratedColumn<double> get easeFactor => $composableBuilder(
      column: $table.easeFactor, builder: (column) => column);

  GeneratedColumn<int> get lapseCount => $composableBuilder(
      column: $table.lapseCount, builder: (column) => column);

  GeneratedColumn<int> get consecutiveStrong => $composableBuilder(
      column: $table.consecutiveStrong, builder: (column) => column);

  GeneratedColumn<String> get lastQuality => $composableBuilder(
      column: $table.lastQuality, builder: (column) => column);

  GeneratedColumn<String> get completionStatus => $composableBuilder(
      column: $table.completionStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$LocalRevisionSchedulesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalRevisionSchedulesTable,
    LocalRevisionSchedule,
    $$LocalRevisionSchedulesTableFilterComposer,
    $$LocalRevisionSchedulesTableOrderingComposer,
    $$LocalRevisionSchedulesTableAnnotationComposer,
    $$LocalRevisionSchedulesTableCreateCompanionBuilder,
    $$LocalRevisionSchedulesTableUpdateCompanionBuilder,
    (
      LocalRevisionSchedule,
      BaseReferences<_$AppDatabase, $LocalRevisionSchedulesTable,
          LocalRevisionSchedule>
    ),
    LocalRevisionSchedule,
    PrefetchHooks Function()> {
  $$LocalRevisionSchedulesTableTableManager(
      _$AppDatabase db, $LocalRevisionSchedulesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRevisionSchedulesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRevisionSchedulesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRevisionSchedulesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int> startAyah = const Value.absent(),
            Value<int> endAyah = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<DateTime> dueDate = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> lapseCount = const Value.absent(),
            Value<int> consecutiveStrong = const Value.absent(),
            Value<String?> lastQuality = const Value.absent(),
            Value<String> completionStatus = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              LocalRevisionSchedulesCompanion(
            id: id,
            surahId: surahId,
            startAyah: startAyah,
            endAyah: endAyah,
            category: category,
            dueDate: dueDate,
            intervalDays: intervalDays,
            easeFactor: easeFactor,
            lapseCount: lapseCount,
            consecutiveStrong: consecutiveStrong,
            lastQuality: lastQuality,
            completionStatus: completionStatus,
            lastReviewedAt: lastReviewedAt,
            deletedAt: deletedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required int startAyah,
            required int endAyah,
            Value<String> category = const Value.absent(),
            required DateTime dueDate,
            Value<int> intervalDays = const Value.absent(),
            Value<double> easeFactor = const Value.absent(),
            Value<int> lapseCount = const Value.absent(),
            Value<int> consecutiveStrong = const Value.absent(),
            Value<String?> lastQuality = const Value.absent(),
            Value<String> completionStatus = const Value.absent(),
            Value<DateTime?> lastReviewedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
          }) =>
              LocalRevisionSchedulesCompanion.insert(
            id: id,
            surahId: surahId,
            startAyah: startAyah,
            endAyah: endAyah,
            category: category,
            dueDate: dueDate,
            intervalDays: intervalDays,
            easeFactor: easeFactor,
            lapseCount: lapseCount,
            consecutiveStrong: consecutiveStrong,
            lastQuality: lastQuality,
            completionStatus: completionStatus,
            lastReviewedAt: lastReviewedAt,
            deletedAt: deletedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalRevisionSchedulesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LocalRevisionSchedulesTable,
        LocalRevisionSchedule,
        $$LocalRevisionSchedulesTableFilterComposer,
        $$LocalRevisionSchedulesTableOrderingComposer,
        $$LocalRevisionSchedulesTableAnnotationComposer,
        $$LocalRevisionSchedulesTableCreateCompanionBuilder,
        $$LocalRevisionSchedulesTableUpdateCompanionBuilder,
        (
          LocalRevisionSchedule,
          BaseReferences<_$AppDatabase, $LocalRevisionSchedulesTable,
              LocalRevisionSchedule>
        ),
        LocalRevisionSchedule,
        PrefetchHooks Function()>;
typedef $$LocalRevisionLogsTableCreateCompanionBuilder
    = LocalRevisionLogsCompanion Function({
  required String clientLogId,
  required int scheduleId,
  required String quality,
  required DateTime reviewedAt,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});
typedef $$LocalRevisionLogsTableUpdateCompanionBuilder
    = LocalRevisionLogsCompanion Function({
  Value<String> clientLogId,
  Value<int> scheduleId,
  Value<String> quality,
  Value<DateTime> reviewedAt,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});

class $$LocalRevisionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalRevisionLogsTable> {
  $$LocalRevisionLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientLogId => $composableBuilder(
      column: $table.clientLogId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quality => $composableBuilder(
      column: $table.quality, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalRevisionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalRevisionLogsTable> {
  $$LocalRevisionLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientLogId => $composableBuilder(
      column: $table.clientLogId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quality => $composableBuilder(
      column: $table.quality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalRevisionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalRevisionLogsTable> {
  $$LocalRevisionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientLogId => $composableBuilder(
      column: $table.clientLogId, builder: (column) => column);

  GeneratedColumn<int> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => column);

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
      column: $table.reviewedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$LocalRevisionLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LocalRevisionLogsTable,
    LocalRevisionLog,
    $$LocalRevisionLogsTableFilterComposer,
    $$LocalRevisionLogsTableOrderingComposer,
    $$LocalRevisionLogsTableAnnotationComposer,
    $$LocalRevisionLogsTableCreateCompanionBuilder,
    $$LocalRevisionLogsTableUpdateCompanionBuilder,
    (
      LocalRevisionLog,
      BaseReferences<_$AppDatabase, $LocalRevisionLogsTable, LocalRevisionLog>
    ),
    LocalRevisionLog,
    PrefetchHooks Function()> {
  $$LocalRevisionLogsTableTableManager(
      _$AppDatabase db, $LocalRevisionLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalRevisionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalRevisionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalRevisionLogsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientLogId = const Value.absent(),
            Value<int> scheduleId = const Value.absent(),
            Value<String> quality = const Value.absent(),
            Value<DateTime> reviewedAt = const Value.absent(),
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalRevisionLogsCompanion(
            clientLogId: clientLogId,
            scheduleId: scheduleId,
            quality: quality,
            reviewedAt: reviewedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientLogId,
            required int scheduleId,
            required String quality,
            required DateTime reviewedAt,
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalRevisionLogsCompanion.insert(
            clientLogId: clientLogId,
            scheduleId: scheduleId,
            quality: quality,
            reviewedAt: reviewedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalRevisionLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LocalRevisionLogsTable,
    LocalRevisionLog,
    $$LocalRevisionLogsTableFilterComposer,
    $$LocalRevisionLogsTableOrderingComposer,
    $$LocalRevisionLogsTableAnnotationComposer,
    $$LocalRevisionLogsTableCreateCompanionBuilder,
    $$LocalRevisionLogsTableUpdateCompanionBuilder,
    (
      LocalRevisionLog,
      BaseReferences<_$AppDatabase, $LocalRevisionLogsTable, LocalRevisionLog>
    ),
    LocalRevisionLog,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedUserProfilesTableTableManager get cachedUserProfiles =>
      $$CachedUserProfilesTableTableManager(_db, _db.cachedUserProfiles);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$HifzProgressLogsTableTableManager get hifzProgressLogs =>
      $$HifzProgressLogsTableTableManager(_db, _db.hifzProgressLogs);
  $$LocalMemorizationSessionsTableTableManager get localMemorizationSessions =>
      $$LocalMemorizationSessionsTableTableManager(
          _db, _db.localMemorizationSessions);
  $$LocalRevisionSchedulesTableTableManager get localRevisionSchedules =>
      $$LocalRevisionSchedulesTableTableManager(
          _db, _db.localRevisionSchedules);
  $$LocalRevisionLogsTableTableManager get localRevisionLogs =>
      $$LocalRevisionLogsTableTableManager(_db, _db.localRevisionLogs);
}
