// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserRhythmProfilesTable extends UserRhythmProfiles
    with TableInfo<$UserRhythmProfilesTable, UserRhythmProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserRhythmProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peakFocusWindowsJsonMeta =
      const VerificationMeta('peakFocusWindowsJson');
  @override
  late final GeneratedColumn<String> peakFocusWindowsJson =
      GeneratedColumn<String>(
        'peak_focus_windows_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _highInterruptionHoursJsonMeta =
      const VerificationMeta('highInterruptionHoursJson');
  @override
  late final GeneratedColumn<String> highInterruptionHoursJson =
      GeneratedColumn<String>(
        'high_interruption_hours_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _preferredBlockByLoadJsonMeta =
      const VerificationMeta('preferredBlockByLoadJson');
  @override
  late final GeneratedColumn<String> preferredBlockByLoadJson =
      GeneratedColumn<String>(
        'preferred_block_by_load_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _defaultBlocklistIdMeta =
      const VerificationMeta('defaultBlocklistId');
  @override
  late final GeneratedColumn<String> defaultBlocklistId =
      GeneratedColumn<String>(
        'default_blocklist_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _privacyModeMeta = const VerificationMeta(
    'privacyMode',
  );
  @override
  late final GeneratedColumn<String> privacyMode = GeneratedColumn<String>(
    'privacy_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('on_device_preferred'),
  );
  static const VerificationMeta _audioRetentionDaysMeta =
      const VerificationMeta('audioRetentionDays');
  @override
  late final GeneratedColumn<int> audioRetentionDays = GeneratedColumn<int>(
    'audio_retention_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    peakFocusWindowsJson,
    highInterruptionHoursJson,
    preferredBlockByLoadJson,
    defaultBlocklistId,
    privacyMode,
    audioRetentionDays,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_rhythm_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRhythmProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('peak_focus_windows_json')) {
      context.handle(
        _peakFocusWindowsJsonMeta,
        peakFocusWindowsJson.isAcceptableOrUnknown(
          data['peak_focus_windows_json']!,
          _peakFocusWindowsJsonMeta,
        ),
      );
    }
    if (data.containsKey('high_interruption_hours_json')) {
      context.handle(
        _highInterruptionHoursJsonMeta,
        highInterruptionHoursJson.isAcceptableOrUnknown(
          data['high_interruption_hours_json']!,
          _highInterruptionHoursJsonMeta,
        ),
      );
    }
    if (data.containsKey('preferred_block_by_load_json')) {
      context.handle(
        _preferredBlockByLoadJsonMeta,
        preferredBlockByLoadJson.isAcceptableOrUnknown(
          data['preferred_block_by_load_json']!,
          _preferredBlockByLoadJsonMeta,
        ),
      );
    }
    if (data.containsKey('default_blocklist_id')) {
      context.handle(
        _defaultBlocklistIdMeta,
        defaultBlocklistId.isAcceptableOrUnknown(
          data['default_blocklist_id']!,
          _defaultBlocklistIdMeta,
        ),
      );
    }
    if (data.containsKey('privacy_mode')) {
      context.handle(
        _privacyModeMeta,
        privacyMode.isAcceptableOrUnknown(
          data['privacy_mode']!,
          _privacyModeMeta,
        ),
      );
    }
    if (data.containsKey('audio_retention_days')) {
      context.handle(
        _audioRetentionDaysMeta,
        audioRetentionDays.isAcceptableOrUnknown(
          data['audio_retention_days']!,
          _audioRetentionDaysMeta,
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
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserRhythmProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRhythmProfile(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      peakFocusWindowsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peak_focus_windows_json'],
      )!,
      highInterruptionHoursJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}high_interruption_hours_json'],
      )!,
      preferredBlockByLoadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_block_by_load_json'],
      )!,
      defaultBlocklistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_blocklist_id'],
      ),
      privacyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}privacy_mode'],
      )!,
      audioRetentionDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}audio_retention_days'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserRhythmProfilesTable createAlias(String alias) {
    return $UserRhythmProfilesTable(attachedDatabase, alias);
  }
}

class UserRhythmProfile extends DataClass
    implements Insertable<UserRhythmProfile> {
  final String userId;
  final String peakFocusWindowsJson;
  final String highInterruptionHoursJson;
  final String preferredBlockByLoadJson;
  final String? defaultBlocklistId;
  final String privacyMode;
  final int audioRetentionDays;
  final String updatedAt;
  const UserRhythmProfile({
    required this.userId,
    required this.peakFocusWindowsJson,
    required this.highInterruptionHoursJson,
    required this.preferredBlockByLoadJson,
    this.defaultBlocklistId,
    required this.privacyMode,
    required this.audioRetentionDays,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['peak_focus_windows_json'] = Variable<String>(peakFocusWindowsJson);
    map['high_interruption_hours_json'] = Variable<String>(
      highInterruptionHoursJson,
    );
    map['preferred_block_by_load_json'] = Variable<String>(
      preferredBlockByLoadJson,
    );
    if (!nullToAbsent || defaultBlocklistId != null) {
      map['default_blocklist_id'] = Variable<String>(defaultBlocklistId);
    }
    map['privacy_mode'] = Variable<String>(privacyMode);
    map['audio_retention_days'] = Variable<int>(audioRetentionDays);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  UserRhythmProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserRhythmProfilesCompanion(
      userId: Value(userId),
      peakFocusWindowsJson: Value(peakFocusWindowsJson),
      highInterruptionHoursJson: Value(highInterruptionHoursJson),
      preferredBlockByLoadJson: Value(preferredBlockByLoadJson),
      defaultBlocklistId: defaultBlocklistId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultBlocklistId),
      privacyMode: Value(privacyMode),
      audioRetentionDays: Value(audioRetentionDays),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserRhythmProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRhythmProfile(
      userId: serializer.fromJson<String>(json['userId']),
      peakFocusWindowsJson: serializer.fromJson<String>(
        json['peakFocusWindowsJson'],
      ),
      highInterruptionHoursJson: serializer.fromJson<String>(
        json['highInterruptionHoursJson'],
      ),
      preferredBlockByLoadJson: serializer.fromJson<String>(
        json['preferredBlockByLoadJson'],
      ),
      defaultBlocklistId: serializer.fromJson<String?>(
        json['defaultBlocklistId'],
      ),
      privacyMode: serializer.fromJson<String>(json['privacyMode']),
      audioRetentionDays: serializer.fromJson<int>(json['audioRetentionDays']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'peakFocusWindowsJson': serializer.toJson<String>(peakFocusWindowsJson),
      'highInterruptionHoursJson': serializer.toJson<String>(
        highInterruptionHoursJson,
      ),
      'preferredBlockByLoadJson': serializer.toJson<String>(
        preferredBlockByLoadJson,
      ),
      'defaultBlocklistId': serializer.toJson<String?>(defaultBlocklistId),
      'privacyMode': serializer.toJson<String>(privacyMode),
      'audioRetentionDays': serializer.toJson<int>(audioRetentionDays),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  UserRhythmProfile copyWith({
    String? userId,
    String? peakFocusWindowsJson,
    String? highInterruptionHoursJson,
    String? preferredBlockByLoadJson,
    Value<String?> defaultBlocklistId = const Value.absent(),
    String? privacyMode,
    int? audioRetentionDays,
    String? updatedAt,
  }) => UserRhythmProfile(
    userId: userId ?? this.userId,
    peakFocusWindowsJson: peakFocusWindowsJson ?? this.peakFocusWindowsJson,
    highInterruptionHoursJson:
        highInterruptionHoursJson ?? this.highInterruptionHoursJson,
    preferredBlockByLoadJson:
        preferredBlockByLoadJson ?? this.preferredBlockByLoadJson,
    defaultBlocklistId: defaultBlocklistId.present
        ? defaultBlocklistId.value
        : this.defaultBlocklistId,
    privacyMode: privacyMode ?? this.privacyMode,
    audioRetentionDays: audioRetentionDays ?? this.audioRetentionDays,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserRhythmProfile copyWithCompanion(UserRhythmProfilesCompanion data) {
    return UserRhythmProfile(
      userId: data.userId.present ? data.userId.value : this.userId,
      peakFocusWindowsJson: data.peakFocusWindowsJson.present
          ? data.peakFocusWindowsJson.value
          : this.peakFocusWindowsJson,
      highInterruptionHoursJson: data.highInterruptionHoursJson.present
          ? data.highInterruptionHoursJson.value
          : this.highInterruptionHoursJson,
      preferredBlockByLoadJson: data.preferredBlockByLoadJson.present
          ? data.preferredBlockByLoadJson.value
          : this.preferredBlockByLoadJson,
      defaultBlocklistId: data.defaultBlocklistId.present
          ? data.defaultBlocklistId.value
          : this.defaultBlocklistId,
      privacyMode: data.privacyMode.present
          ? data.privacyMode.value
          : this.privacyMode,
      audioRetentionDays: data.audioRetentionDays.present
          ? data.audioRetentionDays.value
          : this.audioRetentionDays,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRhythmProfile(')
          ..write('userId: $userId, ')
          ..write('peakFocusWindowsJson: $peakFocusWindowsJson, ')
          ..write('highInterruptionHoursJson: $highInterruptionHoursJson, ')
          ..write('preferredBlockByLoadJson: $preferredBlockByLoadJson, ')
          ..write('defaultBlocklistId: $defaultBlocklistId, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('audioRetentionDays: $audioRetentionDays, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    peakFocusWindowsJson,
    highInterruptionHoursJson,
    preferredBlockByLoadJson,
    defaultBlocklistId,
    privacyMode,
    audioRetentionDays,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRhythmProfile &&
          other.userId == this.userId &&
          other.peakFocusWindowsJson == this.peakFocusWindowsJson &&
          other.highInterruptionHoursJson == this.highInterruptionHoursJson &&
          other.preferredBlockByLoadJson == this.preferredBlockByLoadJson &&
          other.defaultBlocklistId == this.defaultBlocklistId &&
          other.privacyMode == this.privacyMode &&
          other.audioRetentionDays == this.audioRetentionDays &&
          other.updatedAt == this.updatedAt);
}

class UserRhythmProfilesCompanion extends UpdateCompanion<UserRhythmProfile> {
  final Value<String> userId;
  final Value<String> peakFocusWindowsJson;
  final Value<String> highInterruptionHoursJson;
  final Value<String> preferredBlockByLoadJson;
  final Value<String?> defaultBlocklistId;
  final Value<String> privacyMode;
  final Value<int> audioRetentionDays;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const UserRhythmProfilesCompanion({
    this.userId = const Value.absent(),
    this.peakFocusWindowsJson = const Value.absent(),
    this.highInterruptionHoursJson = const Value.absent(),
    this.preferredBlockByLoadJson = const Value.absent(),
    this.defaultBlocklistId = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.audioRetentionDays = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserRhythmProfilesCompanion.insert({
    required String userId,
    this.peakFocusWindowsJson = const Value.absent(),
    this.highInterruptionHoursJson = const Value.absent(),
    this.preferredBlockByLoadJson = const Value.absent(),
    this.defaultBlocklistId = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.audioRetentionDays = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       updatedAt = Value(updatedAt);
  static Insertable<UserRhythmProfile> custom({
    Expression<String>? userId,
    Expression<String>? peakFocusWindowsJson,
    Expression<String>? highInterruptionHoursJson,
    Expression<String>? preferredBlockByLoadJson,
    Expression<String>? defaultBlocklistId,
    Expression<String>? privacyMode,
    Expression<int>? audioRetentionDays,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (peakFocusWindowsJson != null)
        'peak_focus_windows_json': peakFocusWindowsJson,
      if (highInterruptionHoursJson != null)
        'high_interruption_hours_json': highInterruptionHoursJson,
      if (preferredBlockByLoadJson != null)
        'preferred_block_by_load_json': preferredBlockByLoadJson,
      if (defaultBlocklistId != null)
        'default_blocklist_id': defaultBlocklistId,
      if (privacyMode != null) 'privacy_mode': privacyMode,
      if (audioRetentionDays != null)
        'audio_retention_days': audioRetentionDays,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserRhythmProfilesCompanion copyWith({
    Value<String>? userId,
    Value<String>? peakFocusWindowsJson,
    Value<String>? highInterruptionHoursJson,
    Value<String>? preferredBlockByLoadJson,
    Value<String?>? defaultBlocklistId,
    Value<String>? privacyMode,
    Value<int>? audioRetentionDays,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserRhythmProfilesCompanion(
      userId: userId ?? this.userId,
      peakFocusWindowsJson: peakFocusWindowsJson ?? this.peakFocusWindowsJson,
      highInterruptionHoursJson:
          highInterruptionHoursJson ?? this.highInterruptionHoursJson,
      preferredBlockByLoadJson:
          preferredBlockByLoadJson ?? this.preferredBlockByLoadJson,
      defaultBlocklistId: defaultBlocklistId ?? this.defaultBlocklistId,
      privacyMode: privacyMode ?? this.privacyMode,
      audioRetentionDays: audioRetentionDays ?? this.audioRetentionDays,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (peakFocusWindowsJson.present) {
      map['peak_focus_windows_json'] = Variable<String>(
        peakFocusWindowsJson.value,
      );
    }
    if (highInterruptionHoursJson.present) {
      map['high_interruption_hours_json'] = Variable<String>(
        highInterruptionHoursJson.value,
      );
    }
    if (preferredBlockByLoadJson.present) {
      map['preferred_block_by_load_json'] = Variable<String>(
        preferredBlockByLoadJson.value,
      );
    }
    if (defaultBlocklistId.present) {
      map['default_blocklist_id'] = Variable<String>(defaultBlocklistId.value);
    }
    if (privacyMode.present) {
      map['privacy_mode'] = Variable<String>(privacyMode.value);
    }
    if (audioRetentionDays.present) {
      map['audio_retention_days'] = Variable<int>(audioRetentionDays.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserRhythmProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('peakFocusWindowsJson: $peakFocusWindowsJson, ')
          ..write('highInterruptionHoursJson: $highInterruptionHoursJson, ')
          ..write('preferredBlockByLoadJson: $preferredBlockByLoadJson, ')
          ..write('defaultBlocklistId: $defaultBlocklistId, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('audioRetentionDays: $audioRetentionDays, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppBlockRulesTable extends AppBlockRules
    with TableInfo<$AppBlockRulesTable, AppBlockRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppBlockRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformAppTokensJsonMeta =
      const VerificationMeta('platformAppTokensJson');
  @override
  late final GeneratedColumn<String> platformAppTokensJson =
      GeneratedColumn<String>(
        'platform_app_tokens_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<String> startsAt = GeneratedColumn<String>(
    'starts_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<String> endsAt = GeneratedColumn<String>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keepActiveOnBreakMeta = const VerificationMeta(
    'keepActiveOnBreak',
  );
  @override
  late final GeneratedColumn<bool> keepActiveOnBreak = GeneratedColumn<bool>(
    'keep_active_on_break',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_active_on_break" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _shieldAttemptsCountMeta =
      const VerificationMeta('shieldAttemptsCount');
  @override
  late final GeneratedColumn<int> shieldAttemptsCount = GeneratedColumn<int>(
    'shield_attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    label,
    platform,
    platformAppTokensJson,
    mode,
    startsAt,
    endsAt,
    keepActiveOnBreak,
    shieldAttemptsCount,
    active,
    createdAt,
    updatedAt,
    deletedAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_block_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppBlockRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('platform_app_tokens_json')) {
      context.handle(
        _platformAppTokensJsonMeta,
        platformAppTokensJson.isAcceptableOrUnknown(
          data['platform_app_tokens_json']!,
          _platformAppTokensJsonMeta,
        ),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('keep_active_on_break')) {
      context.handle(
        _keepActiveOnBreakMeta,
        keepActiveOnBreak.isAcceptableOrUnknown(
          data['keep_active_on_break']!,
          _keepActiveOnBreakMeta,
        ),
      );
    }
    if (data.containsKey('shield_attempts_count')) {
      context.handle(
        _shieldAttemptsCountMeta,
        shieldAttemptsCount.isAcceptableOrUnknown(
          data['shield_attempts_count']!,
          _shieldAttemptsCountMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppBlockRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppBlockRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      platformAppTokensJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_app_tokens_json'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_at'],
      ),
      keepActiveOnBreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_active_on_break'],
      )!,
      shieldAttemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shield_attempts_count'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $AppBlockRulesTable createAlias(String alias) {
    return $AppBlockRulesTable(attachedDatabase, alias);
  }
}

class AppBlockRule extends DataClass implements Insertable<AppBlockRule> {
  final String id;
  final String userId;
  final String label;
  final String platform;
  final String platformAppTokensJson;
  final String mode;
  final String? startsAt;
  final String? endsAt;
  final bool keepActiveOnBreak;
  final int shieldAttemptsCount;
  final bool active;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final String? syncedAt;
  const AppBlockRule({
    required this.id,
    required this.userId,
    required this.label,
    required this.platform,
    required this.platformAppTokensJson,
    required this.mode,
    this.startsAt,
    this.endsAt,
    required this.keepActiveOnBreak,
    required this.shieldAttemptsCount,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['label'] = Variable<String>(label);
    map['platform'] = Variable<String>(platform);
    map['platform_app_tokens_json'] = Variable<String>(platformAppTokensJson);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || startsAt != null) {
      map['starts_at'] = Variable<String>(startsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<String>(endsAt);
    }
    map['keep_active_on_break'] = Variable<bool>(keepActiveOnBreak);
    map['shield_attempts_count'] = Variable<int>(shieldAttemptsCount);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  AppBlockRulesCompanion toCompanion(bool nullToAbsent) {
    return AppBlockRulesCompanion(
      id: Value(id),
      userId: Value(userId),
      label: Value(label),
      platform: Value(platform),
      platformAppTokensJson: Value(platformAppTokensJson),
      mode: Value(mode),
      startsAt: startsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      keepActiveOnBreak: Value(keepActiveOnBreak),
      shieldAttemptsCount: Value(shieldAttemptsCount),
      active: Value(active),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory AppBlockRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppBlockRule(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      label: serializer.fromJson<String>(json['label']),
      platform: serializer.fromJson<String>(json['platform']),
      platformAppTokensJson: serializer.fromJson<String>(
        json['platformAppTokensJson'],
      ),
      mode: serializer.fromJson<String>(json['mode']),
      startsAt: serializer.fromJson<String?>(json['startsAt']),
      endsAt: serializer.fromJson<String?>(json['endsAt']),
      keepActiveOnBreak: serializer.fromJson<bool>(json['keepActiveOnBreak']),
      shieldAttemptsCount: serializer.fromJson<int>(
        json['shieldAttemptsCount'],
      ),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'label': serializer.toJson<String>(label),
      'platform': serializer.toJson<String>(platform),
      'platformAppTokensJson': serializer.toJson<String>(platformAppTokensJson),
      'mode': serializer.toJson<String>(mode),
      'startsAt': serializer.toJson<String?>(startsAt),
      'endsAt': serializer.toJson<String?>(endsAt),
      'keepActiveOnBreak': serializer.toJson<bool>(keepActiveOnBreak),
      'shieldAttemptsCount': serializer.toJson<int>(shieldAttemptsCount),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  AppBlockRule copyWith({
    String? id,
    String? userId,
    String? label,
    String? platform,
    String? platformAppTokensJson,
    String? mode,
    Value<String?> startsAt = const Value.absent(),
    Value<String?> endsAt = const Value.absent(),
    bool? keepActiveOnBreak,
    int? shieldAttemptsCount,
    bool? active,
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    Value<String?> syncedAt = const Value.absent(),
  }) => AppBlockRule(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    label: label ?? this.label,
    platform: platform ?? this.platform,
    platformAppTokensJson: platformAppTokensJson ?? this.platformAppTokensJson,
    mode: mode ?? this.mode,
    startsAt: startsAt.present ? startsAt.value : this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    keepActiveOnBreak: keepActiveOnBreak ?? this.keepActiveOnBreak,
    shieldAttemptsCount: shieldAttemptsCount ?? this.shieldAttemptsCount,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  AppBlockRule copyWithCompanion(AppBlockRulesCompanion data) {
    return AppBlockRule(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      label: data.label.present ? data.label.value : this.label,
      platform: data.platform.present ? data.platform.value : this.platform,
      platformAppTokensJson: data.platformAppTokensJson.present
          ? data.platformAppTokensJson.value
          : this.platformAppTokensJson,
      mode: data.mode.present ? data.mode.value : this.mode,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      keepActiveOnBreak: data.keepActiveOnBreak.present
          ? data.keepActiveOnBreak.value
          : this.keepActiveOnBreak,
      shieldAttemptsCount: data.shieldAttemptsCount.present
          ? data.shieldAttemptsCount.value
          : this.shieldAttemptsCount,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppBlockRule(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('label: $label, ')
          ..write('platform: $platform, ')
          ..write('platformAppTokensJson: $platformAppTokensJson, ')
          ..write('mode: $mode, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('keepActiveOnBreak: $keepActiveOnBreak, ')
          ..write('shieldAttemptsCount: $shieldAttemptsCount, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    label,
    platform,
    platformAppTokensJson,
    mode,
    startsAt,
    endsAt,
    keepActiveOnBreak,
    shieldAttemptsCount,
    active,
    createdAt,
    updatedAt,
    deletedAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppBlockRule &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.label == this.label &&
          other.platform == this.platform &&
          other.platformAppTokensJson == this.platformAppTokensJson &&
          other.mode == this.mode &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.keepActiveOnBreak == this.keepActiveOnBreak &&
          other.shieldAttemptsCount == this.shieldAttemptsCount &&
          other.active == this.active &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncedAt == this.syncedAt);
}

class AppBlockRulesCompanion extends UpdateCompanion<AppBlockRule> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> label;
  final Value<String> platform;
  final Value<String> platformAppTokensJson;
  final Value<String> mode;
  final Value<String?> startsAt;
  final Value<String?> endsAt;
  final Value<bool> keepActiveOnBreak;
  final Value<int> shieldAttemptsCount;
  final Value<bool> active;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const AppBlockRulesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.label = const Value.absent(),
    this.platform = const Value.absent(),
    this.platformAppTokensJson = const Value.absent(),
    this.mode = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.keepActiveOnBreak = const Value.absent(),
    this.shieldAttemptsCount = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppBlockRulesCompanion.insert({
    required String id,
    required String userId,
    required String label,
    required String platform,
    this.platformAppTokensJson = const Value.absent(),
    required String mode,
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.keepActiveOnBreak = const Value.absent(),
    this.shieldAttemptsCount = const Value.absent(),
    this.active = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       label = Value(label),
       platform = Value(platform),
       mode = Value(mode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AppBlockRule> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? label,
    Expression<String>? platform,
    Expression<String>? platformAppTokensJson,
    Expression<String>? mode,
    Expression<String>? startsAt,
    Expression<String>? endsAt,
    Expression<bool>? keepActiveOnBreak,
    Expression<int>? shieldAttemptsCount,
    Expression<bool>? active,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (label != null) 'label': label,
      if (platform != null) 'platform': platform,
      if (platformAppTokensJson != null)
        'platform_app_tokens_json': platformAppTokensJson,
      if (mode != null) 'mode': mode,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (keepActiveOnBreak != null) 'keep_active_on_break': keepActiveOnBreak,
      if (shieldAttemptsCount != null)
        'shield_attempts_count': shieldAttemptsCount,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppBlockRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? label,
    Value<String>? platform,
    Value<String>? platformAppTokensJson,
    Value<String>? mode,
    Value<String?>? startsAt,
    Value<String?>? endsAt,
    Value<bool>? keepActiveOnBreak,
    Value<int>? shieldAttemptsCount,
    Value<bool>? active,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<String?>? syncedAt,
    Value<int>? rowid,
  }) {
    return AppBlockRulesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      platform: platform ?? this.platform,
      platformAppTokensJson:
          platformAppTokensJson ?? this.platformAppTokensJson,
      mode: mode ?? this.mode,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      keepActiveOnBreak: keepActiveOnBreak ?? this.keepActiveOnBreak,
      shieldAttemptsCount: shieldAttemptsCount ?? this.shieldAttemptsCount,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (platformAppTokensJson.present) {
      map['platform_app_tokens_json'] = Variable<String>(
        platformAppTokensJson.value,
      );
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<String>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<String>(endsAt.value);
    }
    if (keepActiveOnBreak.present) {
      map['keep_active_on_break'] = Variable<bool>(keepActiveOnBreak.value);
    }
    if (shieldAttemptsCount.present) {
      map['shield_attempts_count'] = Variable<int>(shieldAttemptsCount.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppBlockRulesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('label: $label, ')
          ..write('platform: $platform, ')
          ..write('platformAppTokensJson: $platformAppTokensJson, ')
          ..write('mode: $mode, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('keepActiveOnBreak: $keepActiveOnBreak, ')
          ..write('shieldAttemptsCount: $shieldAttemptsCount, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusWindowsTable extends FocusWindows
    with TableInfo<$FocusWindowsTable, FocusWindow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusWindowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskTitleMeta = const VerificationMeta(
    'taskTitle',
  );
  @override
  late final GeneratedColumn<String> taskTitle = GeneratedColumn<String>(
    'task_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reentryAnchorMeta = const VerificationMeta(
    'reentryAnchor',
  );
  @override
  late final GeneratedColumn<String> reentryAnchor = GeneratedColumn<String>(
    'reentry_anchor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cognitiveLoadMeta = const VerificationMeta(
    'cognitiveLoad',
  );
  @override
  late final GeneratedColumn<String> cognitiveLoad = GeneratedColumn<String>(
    'cognitive_load',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _energyLevelMeta = const VerificationMeta(
    'energyLevel',
  );
  @override
  late final GeneratedColumn<String> energyLevel = GeneratedColumn<String>(
    'energy_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedFocusSecMeta = const VerificationMeta(
    'suggestedFocusSec',
  );
  @override
  late final GeneratedColumn<int> suggestedFocusSec = GeneratedColumn<int>(
    'suggested_focus_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedBreakSecMeta = const VerificationMeta(
    'suggestedBreakSec',
  );
  @override
  late final GeneratedColumn<int> suggestedBreakSec = GeneratedColumn<int>(
    'suggested_break_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _actualFocusSecMeta = const VerificationMeta(
    'actualFocusSec',
  );
  @override
  late final GeneratedColumn<int> actualFocusSec = GeneratedColumn<int>(
    'actual_focus_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _blocklistEnabledMeta = const VerificationMeta(
    'blocklistEnabled',
  );
  @override
  late final GeneratedColumn<bool> blocklistEnabled = GeneratedColumn<bool>(
    'blocklist_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blocklist_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _selectedAppRuleIdsJsonMeta =
      const VerificationMeta('selectedAppRuleIdsJson');
  @override
  late final GeneratedColumn<String> selectedAppRuleIdsJson =
      GeneratedColumn<String>(
        'selected_app_rule_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('in_progress'),
  );
  static const VerificationMeta _drainRatingMeta = const VerificationMeta(
    'drainRating',
  );
  @override
  late final GeneratedColumn<String> drainRating = GeneratedColumn<String>(
    'drain_rating',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiSuggestedObjectiveMeta =
      const VerificationMeta('aiSuggestedObjective');
  @override
  late final GeneratedColumn<String> aiSuggestedObjective =
      GeneratedColumn<String>(
        'ai_suggested_objective',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _aiSuggestedFocusSecMeta =
      const VerificationMeta('aiSuggestedFocusSec');
  @override
  late final GeneratedColumn<int> aiSuggestedFocusSec = GeneratedColumn<int>(
    'ai_suggested_focus_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiSuggestedBreakSecMeta =
      const VerificationMeta('aiSuggestedBreakSec');
  @override
  late final GeneratedColumn<int> aiSuggestedBreakSec = GeneratedColumn<int>(
    'ai_suggested_break_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictWarningShownMeta =
      const VerificationMeta('conflictWarningShown');
  @override
  late final GeneratedColumn<bool> conflictWarningShown = GeneratedColumn<bool>(
    'conflict_warning_shown',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("conflict_warning_shown" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    taskTitle,
    reentryAnchor,
    cognitiveLoad,
    energyLevel,
    suggestedFocusSec,
    suggestedBreakSec,
    actualFocusSec,
    blocklistEnabled,
    selectedAppRuleIdsJson,
    status,
    drainRating,
    startedAt,
    endedAt,
    aiSuggestedObjective,
    aiSuggestedFocusSec,
    aiSuggestedBreakSec,
    conflictWarningShown,
    syncedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_windows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusWindow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('task_title')) {
      context.handle(
        _taskTitleMeta,
        taskTitle.isAcceptableOrUnknown(data['task_title']!, _taskTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTitleMeta);
    }
    if (data.containsKey('reentry_anchor')) {
      context.handle(
        _reentryAnchorMeta,
        reentryAnchor.isAcceptableOrUnknown(
          data['reentry_anchor']!,
          _reentryAnchorMeta,
        ),
      );
    }
    if (data.containsKey('cognitive_load')) {
      context.handle(
        _cognitiveLoadMeta,
        cognitiveLoad.isAcceptableOrUnknown(
          data['cognitive_load']!,
          _cognitiveLoadMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cognitiveLoadMeta);
    }
    if (data.containsKey('energy_level')) {
      context.handle(
        _energyLevelMeta,
        energyLevel.isAcceptableOrUnknown(
          data['energy_level']!,
          _energyLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_energyLevelMeta);
    }
    if (data.containsKey('suggested_focus_sec')) {
      context.handle(
        _suggestedFocusSecMeta,
        suggestedFocusSec.isAcceptableOrUnknown(
          data['suggested_focus_sec']!,
          _suggestedFocusSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestedFocusSecMeta);
    }
    if (data.containsKey('suggested_break_sec')) {
      context.handle(
        _suggestedBreakSecMeta,
        suggestedBreakSec.isAcceptableOrUnknown(
          data['suggested_break_sec']!,
          _suggestedBreakSecMeta,
        ),
      );
    }
    if (data.containsKey('actual_focus_sec')) {
      context.handle(
        _actualFocusSecMeta,
        actualFocusSec.isAcceptableOrUnknown(
          data['actual_focus_sec']!,
          _actualFocusSecMeta,
        ),
      );
    }
    if (data.containsKey('blocklist_enabled')) {
      context.handle(
        _blocklistEnabledMeta,
        blocklistEnabled.isAcceptableOrUnknown(
          data['blocklist_enabled']!,
          _blocklistEnabledMeta,
        ),
      );
    }
    if (data.containsKey('selected_app_rule_ids_json')) {
      context.handle(
        _selectedAppRuleIdsJsonMeta,
        selectedAppRuleIdsJson.isAcceptableOrUnknown(
          data['selected_app_rule_ids_json']!,
          _selectedAppRuleIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('drain_rating')) {
      context.handle(
        _drainRatingMeta,
        drainRating.isAcceptableOrUnknown(
          data['drain_rating']!,
          _drainRatingMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('ai_suggested_objective')) {
      context.handle(
        _aiSuggestedObjectiveMeta,
        aiSuggestedObjective.isAcceptableOrUnknown(
          data['ai_suggested_objective']!,
          _aiSuggestedObjectiveMeta,
        ),
      );
    }
    if (data.containsKey('ai_suggested_focus_sec')) {
      context.handle(
        _aiSuggestedFocusSecMeta,
        aiSuggestedFocusSec.isAcceptableOrUnknown(
          data['ai_suggested_focus_sec']!,
          _aiSuggestedFocusSecMeta,
        ),
      );
    }
    if (data.containsKey('ai_suggested_break_sec')) {
      context.handle(
        _aiSuggestedBreakSecMeta,
        aiSuggestedBreakSec.isAcceptableOrUnknown(
          data['ai_suggested_break_sec']!,
          _aiSuggestedBreakSecMeta,
        ),
      );
    }
    if (data.containsKey('conflict_warning_shown')) {
      context.handle(
        _conflictWarningShownMeta,
        conflictWarningShown.isAcceptableOrUnknown(
          data['conflict_warning_shown']!,
          _conflictWarningShownMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusWindow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusWindow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      taskTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_title'],
      )!,
      reentryAnchor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reentry_anchor'],
      ),
      cognitiveLoad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cognitive_load'],
      )!,
      energyLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}energy_level'],
      )!,
      suggestedFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suggested_focus_sec'],
      )!,
      suggestedBreakSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suggested_break_sec'],
      )!,
      actualFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_focus_sec'],
      )!,
      blocklistEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blocklist_enabled'],
      )!,
      selectedAppRuleIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_app_rule_ids_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      drainRating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drain_rating'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      ),
      aiSuggestedObjective: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_suggested_objective'],
      ),
      aiSuggestedFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ai_suggested_focus_sec'],
      ),
      aiSuggestedBreakSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ai_suggested_break_sec'],
      ),
      conflictWarningShown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}conflict_warning_shown'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $FocusWindowsTable createAlias(String alias) {
    return $FocusWindowsTable(attachedDatabase, alias);
  }
}

class FocusWindow extends DataClass implements Insertable<FocusWindow> {
  final String id;
  final String userId;
  final String taskTitle;
  final String? reentryAnchor;
  final String cognitiveLoad;
  final String energyLevel;
  final int suggestedFocusSec;
  final int suggestedBreakSec;
  final int actualFocusSec;
  final bool blocklistEnabled;
  final String selectedAppRuleIdsJson;
  final String status;
  final String? drainRating;
  final String startedAt;
  final String? endedAt;
  final String? aiSuggestedObjective;
  final int? aiSuggestedFocusSec;
  final int? aiSuggestedBreakSec;
  final bool conflictWarningShown;
  final String? syncedAt;
  final String updatedAt;
  final String? deletedAt;
  const FocusWindow({
    required this.id,
    required this.userId,
    required this.taskTitle,
    this.reentryAnchor,
    required this.cognitiveLoad,
    required this.energyLevel,
    required this.suggestedFocusSec,
    required this.suggestedBreakSec,
    required this.actualFocusSec,
    required this.blocklistEnabled,
    required this.selectedAppRuleIdsJson,
    required this.status,
    this.drainRating,
    required this.startedAt,
    this.endedAt,
    this.aiSuggestedObjective,
    this.aiSuggestedFocusSec,
    this.aiSuggestedBreakSec,
    required this.conflictWarningShown,
    this.syncedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['task_title'] = Variable<String>(taskTitle);
    if (!nullToAbsent || reentryAnchor != null) {
      map['reentry_anchor'] = Variable<String>(reentryAnchor);
    }
    map['cognitive_load'] = Variable<String>(cognitiveLoad);
    map['energy_level'] = Variable<String>(energyLevel);
    map['suggested_focus_sec'] = Variable<int>(suggestedFocusSec);
    map['suggested_break_sec'] = Variable<int>(suggestedBreakSec);
    map['actual_focus_sec'] = Variable<int>(actualFocusSec);
    map['blocklist_enabled'] = Variable<bool>(blocklistEnabled);
    map['selected_app_rule_ids_json'] = Variable<String>(
      selectedAppRuleIdsJson,
    );
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || drainRating != null) {
      map['drain_rating'] = Variable<String>(drainRating);
    }
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(endedAt);
    }
    if (!nullToAbsent || aiSuggestedObjective != null) {
      map['ai_suggested_objective'] = Variable<String>(aiSuggestedObjective);
    }
    if (!nullToAbsent || aiSuggestedFocusSec != null) {
      map['ai_suggested_focus_sec'] = Variable<int>(aiSuggestedFocusSec);
    }
    if (!nullToAbsent || aiSuggestedBreakSec != null) {
      map['ai_suggested_break_sec'] = Variable<int>(aiSuggestedBreakSec);
    }
    map['conflict_warning_shown'] = Variable<bool>(conflictWarningShown);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  FocusWindowsCompanion toCompanion(bool nullToAbsent) {
    return FocusWindowsCompanion(
      id: Value(id),
      userId: Value(userId),
      taskTitle: Value(taskTitle),
      reentryAnchor: reentryAnchor == null && nullToAbsent
          ? const Value.absent()
          : Value(reentryAnchor),
      cognitiveLoad: Value(cognitiveLoad),
      energyLevel: Value(energyLevel),
      suggestedFocusSec: Value(suggestedFocusSec),
      suggestedBreakSec: Value(suggestedBreakSec),
      actualFocusSec: Value(actualFocusSec),
      blocklistEnabled: Value(blocklistEnabled),
      selectedAppRuleIdsJson: Value(selectedAppRuleIdsJson),
      status: Value(status),
      drainRating: drainRating == null && nullToAbsent
          ? const Value.absent()
          : Value(drainRating),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      aiSuggestedObjective: aiSuggestedObjective == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSuggestedObjective),
      aiSuggestedFocusSec: aiSuggestedFocusSec == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSuggestedFocusSec),
      aiSuggestedBreakSec: aiSuggestedBreakSec == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSuggestedBreakSec),
      conflictWarningShown: Value(conflictWarningShown),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FocusWindow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusWindow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      taskTitle: serializer.fromJson<String>(json['taskTitle']),
      reentryAnchor: serializer.fromJson<String?>(json['reentryAnchor']),
      cognitiveLoad: serializer.fromJson<String>(json['cognitiveLoad']),
      energyLevel: serializer.fromJson<String>(json['energyLevel']),
      suggestedFocusSec: serializer.fromJson<int>(json['suggestedFocusSec']),
      suggestedBreakSec: serializer.fromJson<int>(json['suggestedBreakSec']),
      actualFocusSec: serializer.fromJson<int>(json['actualFocusSec']),
      blocklistEnabled: serializer.fromJson<bool>(json['blocklistEnabled']),
      selectedAppRuleIdsJson: serializer.fromJson<String>(
        json['selectedAppRuleIdsJson'],
      ),
      status: serializer.fromJson<String>(json['status']),
      drainRating: serializer.fromJson<String?>(json['drainRating']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String?>(json['endedAt']),
      aiSuggestedObjective: serializer.fromJson<String?>(
        json['aiSuggestedObjective'],
      ),
      aiSuggestedFocusSec: serializer.fromJson<int?>(
        json['aiSuggestedFocusSec'],
      ),
      aiSuggestedBreakSec: serializer.fromJson<int?>(
        json['aiSuggestedBreakSec'],
      ),
      conflictWarningShown: serializer.fromJson<bool>(
        json['conflictWarningShown'],
      ),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'taskTitle': serializer.toJson<String>(taskTitle),
      'reentryAnchor': serializer.toJson<String?>(reentryAnchor),
      'cognitiveLoad': serializer.toJson<String>(cognitiveLoad),
      'energyLevel': serializer.toJson<String>(energyLevel),
      'suggestedFocusSec': serializer.toJson<int>(suggestedFocusSec),
      'suggestedBreakSec': serializer.toJson<int>(suggestedBreakSec),
      'actualFocusSec': serializer.toJson<int>(actualFocusSec),
      'blocklistEnabled': serializer.toJson<bool>(blocklistEnabled),
      'selectedAppRuleIdsJson': serializer.toJson<String>(
        selectedAppRuleIdsJson,
      ),
      'status': serializer.toJson<String>(status),
      'drainRating': serializer.toJson<String?>(drainRating),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String?>(endedAt),
      'aiSuggestedObjective': serializer.toJson<String?>(aiSuggestedObjective),
      'aiSuggestedFocusSec': serializer.toJson<int?>(aiSuggestedFocusSec),
      'aiSuggestedBreakSec': serializer.toJson<int?>(aiSuggestedBreakSec),
      'conflictWarningShown': serializer.toJson<bool>(conflictWarningShown),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  FocusWindow copyWith({
    String? id,
    String? userId,
    String? taskTitle,
    Value<String?> reentryAnchor = const Value.absent(),
    String? cognitiveLoad,
    String? energyLevel,
    int? suggestedFocusSec,
    int? suggestedBreakSec,
    int? actualFocusSec,
    bool? blocklistEnabled,
    String? selectedAppRuleIdsJson,
    String? status,
    Value<String?> drainRating = const Value.absent(),
    String? startedAt,
    Value<String?> endedAt = const Value.absent(),
    Value<String?> aiSuggestedObjective = const Value.absent(),
    Value<int?> aiSuggestedFocusSec = const Value.absent(),
    Value<int?> aiSuggestedBreakSec = const Value.absent(),
    bool? conflictWarningShown,
    Value<String?> syncedAt = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => FocusWindow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    taskTitle: taskTitle ?? this.taskTitle,
    reentryAnchor: reentryAnchor.present
        ? reentryAnchor.value
        : this.reentryAnchor,
    cognitiveLoad: cognitiveLoad ?? this.cognitiveLoad,
    energyLevel: energyLevel ?? this.energyLevel,
    suggestedFocusSec: suggestedFocusSec ?? this.suggestedFocusSec,
    suggestedBreakSec: suggestedBreakSec ?? this.suggestedBreakSec,
    actualFocusSec: actualFocusSec ?? this.actualFocusSec,
    blocklistEnabled: blocklistEnabled ?? this.blocklistEnabled,
    selectedAppRuleIdsJson:
        selectedAppRuleIdsJson ?? this.selectedAppRuleIdsJson,
    status: status ?? this.status,
    drainRating: drainRating.present ? drainRating.value : this.drainRating,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    aiSuggestedObjective: aiSuggestedObjective.present
        ? aiSuggestedObjective.value
        : this.aiSuggestedObjective,
    aiSuggestedFocusSec: aiSuggestedFocusSec.present
        ? aiSuggestedFocusSec.value
        : this.aiSuggestedFocusSec,
    aiSuggestedBreakSec: aiSuggestedBreakSec.present
        ? aiSuggestedBreakSec.value
        : this.aiSuggestedBreakSec,
    conflictWarningShown: conflictWarningShown ?? this.conflictWarningShown,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  FocusWindow copyWithCompanion(FocusWindowsCompanion data) {
    return FocusWindow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      taskTitle: data.taskTitle.present ? data.taskTitle.value : this.taskTitle,
      reentryAnchor: data.reentryAnchor.present
          ? data.reentryAnchor.value
          : this.reentryAnchor,
      cognitiveLoad: data.cognitiveLoad.present
          ? data.cognitiveLoad.value
          : this.cognitiveLoad,
      energyLevel: data.energyLevel.present
          ? data.energyLevel.value
          : this.energyLevel,
      suggestedFocusSec: data.suggestedFocusSec.present
          ? data.suggestedFocusSec.value
          : this.suggestedFocusSec,
      suggestedBreakSec: data.suggestedBreakSec.present
          ? data.suggestedBreakSec.value
          : this.suggestedBreakSec,
      actualFocusSec: data.actualFocusSec.present
          ? data.actualFocusSec.value
          : this.actualFocusSec,
      blocklistEnabled: data.blocklistEnabled.present
          ? data.blocklistEnabled.value
          : this.blocklistEnabled,
      selectedAppRuleIdsJson: data.selectedAppRuleIdsJson.present
          ? data.selectedAppRuleIdsJson.value
          : this.selectedAppRuleIdsJson,
      status: data.status.present ? data.status.value : this.status,
      drainRating: data.drainRating.present
          ? data.drainRating.value
          : this.drainRating,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      aiSuggestedObjective: data.aiSuggestedObjective.present
          ? data.aiSuggestedObjective.value
          : this.aiSuggestedObjective,
      aiSuggestedFocusSec: data.aiSuggestedFocusSec.present
          ? data.aiSuggestedFocusSec.value
          : this.aiSuggestedFocusSec,
      aiSuggestedBreakSec: data.aiSuggestedBreakSec.present
          ? data.aiSuggestedBreakSec.value
          : this.aiSuggestedBreakSec,
      conflictWarningShown: data.conflictWarningShown.present
          ? data.conflictWarningShown.value
          : this.conflictWarningShown,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusWindow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('reentryAnchor: $reentryAnchor, ')
          ..write('cognitiveLoad: $cognitiveLoad, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('suggestedFocusSec: $suggestedFocusSec, ')
          ..write('suggestedBreakSec: $suggestedBreakSec, ')
          ..write('actualFocusSec: $actualFocusSec, ')
          ..write('blocklistEnabled: $blocklistEnabled, ')
          ..write('selectedAppRuleIdsJson: $selectedAppRuleIdsJson, ')
          ..write('status: $status, ')
          ..write('drainRating: $drainRating, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('aiSuggestedObjective: $aiSuggestedObjective, ')
          ..write('aiSuggestedFocusSec: $aiSuggestedFocusSec, ')
          ..write('aiSuggestedBreakSec: $aiSuggestedBreakSec, ')
          ..write('conflictWarningShown: $conflictWarningShown, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    taskTitle,
    reentryAnchor,
    cognitiveLoad,
    energyLevel,
    suggestedFocusSec,
    suggestedBreakSec,
    actualFocusSec,
    blocklistEnabled,
    selectedAppRuleIdsJson,
    status,
    drainRating,
    startedAt,
    endedAt,
    aiSuggestedObjective,
    aiSuggestedFocusSec,
    aiSuggestedBreakSec,
    conflictWarningShown,
    syncedAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusWindow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.taskTitle == this.taskTitle &&
          other.reentryAnchor == this.reentryAnchor &&
          other.cognitiveLoad == this.cognitiveLoad &&
          other.energyLevel == this.energyLevel &&
          other.suggestedFocusSec == this.suggestedFocusSec &&
          other.suggestedBreakSec == this.suggestedBreakSec &&
          other.actualFocusSec == this.actualFocusSec &&
          other.blocklistEnabled == this.blocklistEnabled &&
          other.selectedAppRuleIdsJson == this.selectedAppRuleIdsJson &&
          other.status == this.status &&
          other.drainRating == this.drainRating &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.aiSuggestedObjective == this.aiSuggestedObjective &&
          other.aiSuggestedFocusSec == this.aiSuggestedFocusSec &&
          other.aiSuggestedBreakSec == this.aiSuggestedBreakSec &&
          other.conflictWarningShown == this.conflictWarningShown &&
          other.syncedAt == this.syncedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FocusWindowsCompanion extends UpdateCompanion<FocusWindow> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> taskTitle;
  final Value<String?> reentryAnchor;
  final Value<String> cognitiveLoad;
  final Value<String> energyLevel;
  final Value<int> suggestedFocusSec;
  final Value<int> suggestedBreakSec;
  final Value<int> actualFocusSec;
  final Value<bool> blocklistEnabled;
  final Value<String> selectedAppRuleIdsJson;
  final Value<String> status;
  final Value<String?> drainRating;
  final Value<String> startedAt;
  final Value<String?> endedAt;
  final Value<String?> aiSuggestedObjective;
  final Value<int?> aiSuggestedFocusSec;
  final Value<int?> aiSuggestedBreakSec;
  final Value<bool> conflictWarningShown;
  final Value<String?> syncedAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const FocusWindowsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.taskTitle = const Value.absent(),
    this.reentryAnchor = const Value.absent(),
    this.cognitiveLoad = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.suggestedFocusSec = const Value.absent(),
    this.suggestedBreakSec = const Value.absent(),
    this.actualFocusSec = const Value.absent(),
    this.blocklistEnabled = const Value.absent(),
    this.selectedAppRuleIdsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.drainRating = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.aiSuggestedObjective = const Value.absent(),
    this.aiSuggestedFocusSec = const Value.absent(),
    this.aiSuggestedBreakSec = const Value.absent(),
    this.conflictWarningShown = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusWindowsCompanion.insert({
    required String id,
    required String userId,
    required String taskTitle,
    this.reentryAnchor = const Value.absent(),
    required String cognitiveLoad,
    required String energyLevel,
    required int suggestedFocusSec,
    this.suggestedBreakSec = const Value.absent(),
    this.actualFocusSec = const Value.absent(),
    this.blocklistEnabled = const Value.absent(),
    this.selectedAppRuleIdsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.drainRating = const Value.absent(),
    required String startedAt,
    this.endedAt = const Value.absent(),
    this.aiSuggestedObjective = const Value.absent(),
    this.aiSuggestedFocusSec = const Value.absent(),
    this.aiSuggestedBreakSec = const Value.absent(),
    this.conflictWarningShown = const Value.absent(),
    this.syncedAt = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       taskTitle = Value(taskTitle),
       cognitiveLoad = Value(cognitiveLoad),
       energyLevel = Value(energyLevel),
       suggestedFocusSec = Value(suggestedFocusSec),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<FocusWindow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? taskTitle,
    Expression<String>? reentryAnchor,
    Expression<String>? cognitiveLoad,
    Expression<String>? energyLevel,
    Expression<int>? suggestedFocusSec,
    Expression<int>? suggestedBreakSec,
    Expression<int>? actualFocusSec,
    Expression<bool>? blocklistEnabled,
    Expression<String>? selectedAppRuleIdsJson,
    Expression<String>? status,
    Expression<String>? drainRating,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<String>? aiSuggestedObjective,
    Expression<int>? aiSuggestedFocusSec,
    Expression<int>? aiSuggestedBreakSec,
    Expression<bool>? conflictWarningShown,
    Expression<String>? syncedAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (taskTitle != null) 'task_title': taskTitle,
      if (reentryAnchor != null) 'reentry_anchor': reentryAnchor,
      if (cognitiveLoad != null) 'cognitive_load': cognitiveLoad,
      if (energyLevel != null) 'energy_level': energyLevel,
      if (suggestedFocusSec != null) 'suggested_focus_sec': suggestedFocusSec,
      if (suggestedBreakSec != null) 'suggested_break_sec': suggestedBreakSec,
      if (actualFocusSec != null) 'actual_focus_sec': actualFocusSec,
      if (blocklistEnabled != null) 'blocklist_enabled': blocklistEnabled,
      if (selectedAppRuleIdsJson != null)
        'selected_app_rule_ids_json': selectedAppRuleIdsJson,
      if (status != null) 'status': status,
      if (drainRating != null) 'drain_rating': drainRating,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (aiSuggestedObjective != null)
        'ai_suggested_objective': aiSuggestedObjective,
      if (aiSuggestedFocusSec != null)
        'ai_suggested_focus_sec': aiSuggestedFocusSec,
      if (aiSuggestedBreakSec != null)
        'ai_suggested_break_sec': aiSuggestedBreakSec,
      if (conflictWarningShown != null)
        'conflict_warning_shown': conflictWarningShown,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusWindowsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? taskTitle,
    Value<String?>? reentryAnchor,
    Value<String>? cognitiveLoad,
    Value<String>? energyLevel,
    Value<int>? suggestedFocusSec,
    Value<int>? suggestedBreakSec,
    Value<int>? actualFocusSec,
    Value<bool>? blocklistEnabled,
    Value<String>? selectedAppRuleIdsJson,
    Value<String>? status,
    Value<String?>? drainRating,
    Value<String>? startedAt,
    Value<String?>? endedAt,
    Value<String?>? aiSuggestedObjective,
    Value<int?>? aiSuggestedFocusSec,
    Value<int?>? aiSuggestedBreakSec,
    Value<bool>? conflictWarningShown,
    Value<String?>? syncedAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return FocusWindowsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      taskTitle: taskTitle ?? this.taskTitle,
      reentryAnchor: reentryAnchor ?? this.reentryAnchor,
      cognitiveLoad: cognitiveLoad ?? this.cognitiveLoad,
      energyLevel: energyLevel ?? this.energyLevel,
      suggestedFocusSec: suggestedFocusSec ?? this.suggestedFocusSec,
      suggestedBreakSec: suggestedBreakSec ?? this.suggestedBreakSec,
      actualFocusSec: actualFocusSec ?? this.actualFocusSec,
      blocklistEnabled: blocklistEnabled ?? this.blocklistEnabled,
      selectedAppRuleIdsJson:
          selectedAppRuleIdsJson ?? this.selectedAppRuleIdsJson,
      status: status ?? this.status,
      drainRating: drainRating ?? this.drainRating,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      aiSuggestedObjective: aiSuggestedObjective ?? this.aiSuggestedObjective,
      aiSuggestedFocusSec: aiSuggestedFocusSec ?? this.aiSuggestedFocusSec,
      aiSuggestedBreakSec: aiSuggestedBreakSec ?? this.aiSuggestedBreakSec,
      conflictWarningShown: conflictWarningShown ?? this.conflictWarningShown,
      syncedAt: syncedAt ?? this.syncedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (taskTitle.present) {
      map['task_title'] = Variable<String>(taskTitle.value);
    }
    if (reentryAnchor.present) {
      map['reentry_anchor'] = Variable<String>(reentryAnchor.value);
    }
    if (cognitiveLoad.present) {
      map['cognitive_load'] = Variable<String>(cognitiveLoad.value);
    }
    if (energyLevel.present) {
      map['energy_level'] = Variable<String>(energyLevel.value);
    }
    if (suggestedFocusSec.present) {
      map['suggested_focus_sec'] = Variable<int>(suggestedFocusSec.value);
    }
    if (suggestedBreakSec.present) {
      map['suggested_break_sec'] = Variable<int>(suggestedBreakSec.value);
    }
    if (actualFocusSec.present) {
      map['actual_focus_sec'] = Variable<int>(actualFocusSec.value);
    }
    if (blocklistEnabled.present) {
      map['blocklist_enabled'] = Variable<bool>(blocklistEnabled.value);
    }
    if (selectedAppRuleIdsJson.present) {
      map['selected_app_rule_ids_json'] = Variable<String>(
        selectedAppRuleIdsJson.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (drainRating.present) {
      map['drain_rating'] = Variable<String>(drainRating.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (aiSuggestedObjective.present) {
      map['ai_suggested_objective'] = Variable<String>(
        aiSuggestedObjective.value,
      );
    }
    if (aiSuggestedFocusSec.present) {
      map['ai_suggested_focus_sec'] = Variable<int>(aiSuggestedFocusSec.value);
    }
    if (aiSuggestedBreakSec.present) {
      map['ai_suggested_break_sec'] = Variable<int>(aiSuggestedBreakSec.value);
    }
    if (conflictWarningShown.present) {
      map['conflict_warning_shown'] = Variable<bool>(
        conflictWarningShown.value,
      );
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusWindowsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('taskTitle: $taskTitle, ')
          ..write('reentryAnchor: $reentryAnchor, ')
          ..write('cognitiveLoad: $cognitiveLoad, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('suggestedFocusSec: $suggestedFocusSec, ')
          ..write('suggestedBreakSec: $suggestedBreakSec, ')
          ..write('actualFocusSec: $actualFocusSec, ')
          ..write('blocklistEnabled: $blocklistEnabled, ')
          ..write('selectedAppRuleIdsJson: $selectedAppRuleIdsJson, ')
          ..write('status: $status, ')
          ..write('drainRating: $drainRating, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('aiSuggestedObjective: $aiSuggestedObjective, ')
          ..write('aiSuggestedFocusSec: $aiSuggestedFocusSec, ')
          ..write('aiSuggestedBreakSec: $aiSuggestedBreakSec, ')
          ..write('conflictWarningShown: $conflictWarningShown, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InterruptionLogsTable extends InterruptionLogs
    with TableInfo<$InterruptionLogsTable, InterruptionLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InterruptionLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusWindowIdMeta = const VerificationMeta(
    'focusWindowId',
  );
  @override
  late final GeneratedColumn<String> focusWindowId = GeneratedColumn<String>(
    'focus_window_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES focus_windows (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioR2KeyMeta = const VerificationMeta(
    'audioR2Key',
  );
  @override
  late final GeneratedColumn<String> audioR2Key = GeneratedColumn<String>(
    'audio_r2_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _resumedSessionMeta = const VerificationMeta(
    'resumedSession',
  );
  @override
  late final GeneratedColumn<bool> resumedSession = GeneratedColumn<bool>(
    'resumed_session',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resumed_session" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiCategoryMeta = const VerificationMeta(
    'aiCategory',
  );
  @override
  late final GeneratedColumn<String> aiCategory = GeneratedColumn<String>(
    'ai_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiSummaryMeta = const VerificationMeta(
    'aiSummary',
  );
  @override
  late final GeneratedColumn<String> aiSummary = GeneratedColumn<String>(
    'ai_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiExtractedTodosJsonMeta =
      const VerificationMeta('aiExtractedTodosJson');
  @override
  late final GeneratedColumn<String> aiExtractedTodosJson =
      GeneratedColumn<String>(
        'ai_extracted_todos_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _aiReentryBriefMeta = const VerificationMeta(
    'aiReentryBrief',
  );
  @override
  late final GeneratedColumn<String> aiReentryBrief = GeneratedColumn<String>(
    'ai_reentry_brief',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    focusWindowId,
    userId,
    audioR2Key,
    transcript,
    category,
    durationSec,
    resumedSession,
    createdAt,
    aiCategory,
    aiSummary,
    aiExtractedTodosJson,
    aiReentryBrief,
    syncedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'interruption_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<InterruptionLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('focus_window_id')) {
      context.handle(
        _focusWindowIdMeta,
        focusWindowId.isAcceptableOrUnknown(
          data['focus_window_id']!,
          _focusWindowIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusWindowIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('audio_r2_key')) {
      context.handle(
        _audioR2KeyMeta,
        audioR2Key.isAcceptableOrUnknown(
          data['audio_r2_key']!,
          _audioR2KeyMeta,
        ),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('resumed_session')) {
      context.handle(
        _resumedSessionMeta,
        resumedSession.isAcceptableOrUnknown(
          data['resumed_session']!,
          _resumedSessionMeta,
        ),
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
    if (data.containsKey('ai_category')) {
      context.handle(
        _aiCategoryMeta,
        aiCategory.isAcceptableOrUnknown(data['ai_category']!, _aiCategoryMeta),
      );
    }
    if (data.containsKey('ai_summary')) {
      context.handle(
        _aiSummaryMeta,
        aiSummary.isAcceptableOrUnknown(data['ai_summary']!, _aiSummaryMeta),
      );
    }
    if (data.containsKey('ai_extracted_todos_json')) {
      context.handle(
        _aiExtractedTodosJsonMeta,
        aiExtractedTodosJson.isAcceptableOrUnknown(
          data['ai_extracted_todos_json']!,
          _aiExtractedTodosJsonMeta,
        ),
      );
    }
    if (data.containsKey('ai_reentry_brief')) {
      context.handle(
        _aiReentryBriefMeta,
        aiReentryBrief.isAcceptableOrUnknown(
          data['ai_reentry_brief']!,
          _aiReentryBriefMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InterruptionLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InterruptionLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      focusWindowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_window_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      audioR2Key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_r2_key'],
      ),
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      resumedSession: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resumed_session'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      aiCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_category'],
      ),
      aiSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_summary'],
      ),
      aiExtractedTodosJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_extracted_todos_json'],
      )!,
      aiReentryBrief: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_reentry_brief'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $InterruptionLogsTable createAlias(String alias) {
    return $InterruptionLogsTable(attachedDatabase, alias);
  }
}

class InterruptionLog extends DataClass implements Insertable<InterruptionLog> {
  final String id;
  final String focusWindowId;
  final String userId;
  final String? audioR2Key;
  final String? transcript;
  final String? category;
  final int durationSec;
  final bool resumedSession;
  final String createdAt;
  final String? aiCategory;
  final String? aiSummary;
  final String aiExtractedTodosJson;
  final String? aiReentryBrief;
  final String? syncedAt;
  final String updatedAt;
  final String? deletedAt;
  const InterruptionLog({
    required this.id,
    required this.focusWindowId,
    required this.userId,
    this.audioR2Key,
    this.transcript,
    this.category,
    required this.durationSec,
    required this.resumedSession,
    required this.createdAt,
    this.aiCategory,
    this.aiSummary,
    required this.aiExtractedTodosJson,
    this.aiReentryBrief,
    this.syncedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['focus_window_id'] = Variable<String>(focusWindowId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || audioR2Key != null) {
      map['audio_r2_key'] = Variable<String>(audioR2Key);
    }
    if (!nullToAbsent || transcript != null) {
      map['transcript'] = Variable<String>(transcript);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['duration_sec'] = Variable<int>(durationSec);
    map['resumed_session'] = Variable<bool>(resumedSession);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || aiCategory != null) {
      map['ai_category'] = Variable<String>(aiCategory);
    }
    if (!nullToAbsent || aiSummary != null) {
      map['ai_summary'] = Variable<String>(aiSummary);
    }
    map['ai_extracted_todos_json'] = Variable<String>(aiExtractedTodosJson);
    if (!nullToAbsent || aiReentryBrief != null) {
      map['ai_reentry_brief'] = Variable<String>(aiReentryBrief);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  InterruptionLogsCompanion toCompanion(bool nullToAbsent) {
    return InterruptionLogsCompanion(
      id: Value(id),
      focusWindowId: Value(focusWindowId),
      userId: Value(userId),
      audioR2Key: audioR2Key == null && nullToAbsent
          ? const Value.absent()
          : Value(audioR2Key),
      transcript: transcript == null && nullToAbsent
          ? const Value.absent()
          : Value(transcript),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      durationSec: Value(durationSec),
      resumedSession: Value(resumedSession),
      createdAt: Value(createdAt),
      aiCategory: aiCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(aiCategory),
      aiSummary: aiSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(aiSummary),
      aiExtractedTodosJson: Value(aiExtractedTodosJson),
      aiReentryBrief: aiReentryBrief == null && nullToAbsent
          ? const Value.absent()
          : Value(aiReentryBrief),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory InterruptionLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InterruptionLog(
      id: serializer.fromJson<String>(json['id']),
      focusWindowId: serializer.fromJson<String>(json['focusWindowId']),
      userId: serializer.fromJson<String>(json['userId']),
      audioR2Key: serializer.fromJson<String?>(json['audioR2Key']),
      transcript: serializer.fromJson<String?>(json['transcript']),
      category: serializer.fromJson<String?>(json['category']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      resumedSession: serializer.fromJson<bool>(json['resumedSession']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      aiCategory: serializer.fromJson<String?>(json['aiCategory']),
      aiSummary: serializer.fromJson<String?>(json['aiSummary']),
      aiExtractedTodosJson: serializer.fromJson<String>(
        json['aiExtractedTodosJson'],
      ),
      aiReentryBrief: serializer.fromJson<String?>(json['aiReentryBrief']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'focusWindowId': serializer.toJson<String>(focusWindowId),
      'userId': serializer.toJson<String>(userId),
      'audioR2Key': serializer.toJson<String?>(audioR2Key),
      'transcript': serializer.toJson<String?>(transcript),
      'category': serializer.toJson<String?>(category),
      'durationSec': serializer.toJson<int>(durationSec),
      'resumedSession': serializer.toJson<bool>(resumedSession),
      'createdAt': serializer.toJson<String>(createdAt),
      'aiCategory': serializer.toJson<String?>(aiCategory),
      'aiSummary': serializer.toJson<String?>(aiSummary),
      'aiExtractedTodosJson': serializer.toJson<String>(aiExtractedTodosJson),
      'aiReentryBrief': serializer.toJson<String?>(aiReentryBrief),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  InterruptionLog copyWith({
    String? id,
    String? focusWindowId,
    String? userId,
    Value<String?> audioR2Key = const Value.absent(),
    Value<String?> transcript = const Value.absent(),
    Value<String?> category = const Value.absent(),
    int? durationSec,
    bool? resumedSession,
    String? createdAt,
    Value<String?> aiCategory = const Value.absent(),
    Value<String?> aiSummary = const Value.absent(),
    String? aiExtractedTodosJson,
    Value<String?> aiReentryBrief = const Value.absent(),
    Value<String?> syncedAt = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => InterruptionLog(
    id: id ?? this.id,
    focusWindowId: focusWindowId ?? this.focusWindowId,
    userId: userId ?? this.userId,
    audioR2Key: audioR2Key.present ? audioR2Key.value : this.audioR2Key,
    transcript: transcript.present ? transcript.value : this.transcript,
    category: category.present ? category.value : this.category,
    durationSec: durationSec ?? this.durationSec,
    resumedSession: resumedSession ?? this.resumedSession,
    createdAt: createdAt ?? this.createdAt,
    aiCategory: aiCategory.present ? aiCategory.value : this.aiCategory,
    aiSummary: aiSummary.present ? aiSummary.value : this.aiSummary,
    aiExtractedTodosJson: aiExtractedTodosJson ?? this.aiExtractedTodosJson,
    aiReentryBrief: aiReentryBrief.present
        ? aiReentryBrief.value
        : this.aiReentryBrief,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  InterruptionLog copyWithCompanion(InterruptionLogsCompanion data) {
    return InterruptionLog(
      id: data.id.present ? data.id.value : this.id,
      focusWindowId: data.focusWindowId.present
          ? data.focusWindowId.value
          : this.focusWindowId,
      userId: data.userId.present ? data.userId.value : this.userId,
      audioR2Key: data.audioR2Key.present
          ? data.audioR2Key.value
          : this.audioR2Key,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      category: data.category.present ? data.category.value : this.category,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      resumedSession: data.resumedSession.present
          ? data.resumedSession.value
          : this.resumedSession,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      aiCategory: data.aiCategory.present
          ? data.aiCategory.value
          : this.aiCategory,
      aiSummary: data.aiSummary.present ? data.aiSummary.value : this.aiSummary,
      aiExtractedTodosJson: data.aiExtractedTodosJson.present
          ? data.aiExtractedTodosJson.value
          : this.aiExtractedTodosJson,
      aiReentryBrief: data.aiReentryBrief.present
          ? data.aiReentryBrief.value
          : this.aiReentryBrief,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InterruptionLog(')
          ..write('id: $id, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('userId: $userId, ')
          ..write('audioR2Key: $audioR2Key, ')
          ..write('transcript: $transcript, ')
          ..write('category: $category, ')
          ..write('durationSec: $durationSec, ')
          ..write('resumedSession: $resumedSession, ')
          ..write('createdAt: $createdAt, ')
          ..write('aiCategory: $aiCategory, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('aiExtractedTodosJson: $aiExtractedTodosJson, ')
          ..write('aiReentryBrief: $aiReentryBrief, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    focusWindowId,
    userId,
    audioR2Key,
    transcript,
    category,
    durationSec,
    resumedSession,
    createdAt,
    aiCategory,
    aiSummary,
    aiExtractedTodosJson,
    aiReentryBrief,
    syncedAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InterruptionLog &&
          other.id == this.id &&
          other.focusWindowId == this.focusWindowId &&
          other.userId == this.userId &&
          other.audioR2Key == this.audioR2Key &&
          other.transcript == this.transcript &&
          other.category == this.category &&
          other.durationSec == this.durationSec &&
          other.resumedSession == this.resumedSession &&
          other.createdAt == this.createdAt &&
          other.aiCategory == this.aiCategory &&
          other.aiSummary == this.aiSummary &&
          other.aiExtractedTodosJson == this.aiExtractedTodosJson &&
          other.aiReentryBrief == this.aiReentryBrief &&
          other.syncedAt == this.syncedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class InterruptionLogsCompanion extends UpdateCompanion<InterruptionLog> {
  final Value<String> id;
  final Value<String> focusWindowId;
  final Value<String> userId;
  final Value<String?> audioR2Key;
  final Value<String?> transcript;
  final Value<String?> category;
  final Value<int> durationSec;
  final Value<bool> resumedSession;
  final Value<String> createdAt;
  final Value<String?> aiCategory;
  final Value<String?> aiSummary;
  final Value<String> aiExtractedTodosJson;
  final Value<String?> aiReentryBrief;
  final Value<String?> syncedAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const InterruptionLogsCompanion({
    this.id = const Value.absent(),
    this.focusWindowId = const Value.absent(),
    this.userId = const Value.absent(),
    this.audioR2Key = const Value.absent(),
    this.transcript = const Value.absent(),
    this.category = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.resumedSession = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.aiCategory = const Value.absent(),
    this.aiSummary = const Value.absent(),
    this.aiExtractedTodosJson = const Value.absent(),
    this.aiReentryBrief = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InterruptionLogsCompanion.insert({
    required String id,
    required String focusWindowId,
    required String userId,
    this.audioR2Key = const Value.absent(),
    this.transcript = const Value.absent(),
    this.category = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.resumedSession = const Value.absent(),
    required String createdAt,
    this.aiCategory = const Value.absent(),
    this.aiSummary = const Value.absent(),
    this.aiExtractedTodosJson = const Value.absent(),
    this.aiReentryBrief = const Value.absent(),
    this.syncedAt = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       focusWindowId = Value(focusWindowId),
       userId = Value(userId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<InterruptionLog> custom({
    Expression<String>? id,
    Expression<String>? focusWindowId,
    Expression<String>? userId,
    Expression<String>? audioR2Key,
    Expression<String>? transcript,
    Expression<String>? category,
    Expression<int>? durationSec,
    Expression<bool>? resumedSession,
    Expression<String>? createdAt,
    Expression<String>? aiCategory,
    Expression<String>? aiSummary,
    Expression<String>? aiExtractedTodosJson,
    Expression<String>? aiReentryBrief,
    Expression<String>? syncedAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (focusWindowId != null) 'focus_window_id': focusWindowId,
      if (userId != null) 'user_id': userId,
      if (audioR2Key != null) 'audio_r2_key': audioR2Key,
      if (transcript != null) 'transcript': transcript,
      if (category != null) 'category': category,
      if (durationSec != null) 'duration_sec': durationSec,
      if (resumedSession != null) 'resumed_session': resumedSession,
      if (createdAt != null) 'created_at': createdAt,
      if (aiCategory != null) 'ai_category': aiCategory,
      if (aiSummary != null) 'ai_summary': aiSummary,
      if (aiExtractedTodosJson != null)
        'ai_extracted_todos_json': aiExtractedTodosJson,
      if (aiReentryBrief != null) 'ai_reentry_brief': aiReentryBrief,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InterruptionLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? focusWindowId,
    Value<String>? userId,
    Value<String?>? audioR2Key,
    Value<String?>? transcript,
    Value<String?>? category,
    Value<int>? durationSec,
    Value<bool>? resumedSession,
    Value<String>? createdAt,
    Value<String?>? aiCategory,
    Value<String?>? aiSummary,
    Value<String>? aiExtractedTodosJson,
    Value<String?>? aiReentryBrief,
    Value<String?>? syncedAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return InterruptionLogsCompanion(
      id: id ?? this.id,
      focusWindowId: focusWindowId ?? this.focusWindowId,
      userId: userId ?? this.userId,
      audioR2Key: audioR2Key ?? this.audioR2Key,
      transcript: transcript ?? this.transcript,
      category: category ?? this.category,
      durationSec: durationSec ?? this.durationSec,
      resumedSession: resumedSession ?? this.resumedSession,
      createdAt: createdAt ?? this.createdAt,
      aiCategory: aiCategory ?? this.aiCategory,
      aiSummary: aiSummary ?? this.aiSummary,
      aiExtractedTodosJson: aiExtractedTodosJson ?? this.aiExtractedTodosJson,
      aiReentryBrief: aiReentryBrief ?? this.aiReentryBrief,
      syncedAt: syncedAt ?? this.syncedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (focusWindowId.present) {
      map['focus_window_id'] = Variable<String>(focusWindowId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (audioR2Key.present) {
      map['audio_r2_key'] = Variable<String>(audioR2Key.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (resumedSession.present) {
      map['resumed_session'] = Variable<bool>(resumedSession.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (aiCategory.present) {
      map['ai_category'] = Variable<String>(aiCategory.value);
    }
    if (aiSummary.present) {
      map['ai_summary'] = Variable<String>(aiSummary.value);
    }
    if (aiExtractedTodosJson.present) {
      map['ai_extracted_todos_json'] = Variable<String>(
        aiExtractedTodosJson.value,
      );
    }
    if (aiReentryBrief.present) {
      map['ai_reentry_brief'] = Variable<String>(aiReentryBrief.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InterruptionLogsCompanion(')
          ..write('id: $id, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('userId: $userId, ')
          ..write('audioR2Key: $audioR2Key, ')
          ..write('transcript: $transcript, ')
          ..write('category: $category, ')
          ..write('durationSec: $durationSec, ')
          ..write('resumedSession: $resumedSession, ')
          ..write('createdAt: $createdAt, ')
          ..write('aiCategory: $aiCategory, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('aiExtractedTodosJson: $aiExtractedTodosJson, ')
          ..write('aiReentryBrief: $aiReentryBrief, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OpenLoopsTable extends OpenLoops
    with TableInfo<$OpenLoopsTable, OpenLoop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpenLoopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interruptionLogIdMeta = const VerificationMeta(
    'interruptionLogId',
  );
  @override
  late final GeneratedColumn<String> interruptionLogId =
      GeneratedColumn<String>(
        'interruption_log_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES interruption_logs (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _focusWindowIdMeta = const VerificationMeta(
    'focusWindowId',
  );
  @override
  late final GeneratedColumn<String> focusWindowId = GeneratedColumn<String>(
    'focus_window_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES focus_windows (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _dueHintMeta = const VerificationMeta(
    'dueHint',
  );
  @override
  late final GeneratedColumn<String> dueHint = GeneratedColumn<String>(
    'due_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _scheduledWindowIdMeta = const VerificationMeta(
    'scheduledWindowId',
  );
  @override
  late final GeneratedColumn<String> scheduledWindowId =
      GeneratedColumn<String>(
        'scheduled_window_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES focus_windows (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    interruptionLogId,
    focusWindowId,
    title,
    dueHint,
    status,
    scheduledWindowId,
    createdAt,
    updatedAt,
    deletedAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'open_loops';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpenLoop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('interruption_log_id')) {
      context.handle(
        _interruptionLogIdMeta,
        interruptionLogId.isAcceptableOrUnknown(
          data['interruption_log_id']!,
          _interruptionLogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interruptionLogIdMeta);
    }
    if (data.containsKey('focus_window_id')) {
      context.handle(
        _focusWindowIdMeta,
        focusWindowId.isAcceptableOrUnknown(
          data['focus_window_id']!,
          _focusWindowIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusWindowIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('due_hint')) {
      context.handle(
        _dueHintMeta,
        dueHint.isAcceptableOrUnknown(data['due_hint']!, _dueHintMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('scheduled_window_id')) {
      context.handle(
        _scheduledWindowIdMeta,
        scheduledWindowId.isAcceptableOrUnknown(
          data['scheduled_window_id']!,
          _scheduledWindowIdMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OpenLoop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpenLoop(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      interruptionLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interruption_log_id'],
      )!,
      focusWindowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_window_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      dueHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_hint'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      scheduledWindowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_window_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $OpenLoopsTable createAlias(String alias) {
    return $OpenLoopsTable(attachedDatabase, alias);
  }
}

class OpenLoop extends DataClass implements Insertable<OpenLoop> {
  final String id;
  final String userId;
  final String interruptionLogId;
  final String focusWindowId;
  final String title;
  final String? dueHint;
  final String status;
  final String? scheduledWindowId;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final String? syncedAt;
  const OpenLoop({
    required this.id,
    required this.userId,
    required this.interruptionLogId,
    required this.focusWindowId,
    required this.title,
    this.dueHint,
    required this.status,
    this.scheduledWindowId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['interruption_log_id'] = Variable<String>(interruptionLogId);
    map['focus_window_id'] = Variable<String>(focusWindowId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || dueHint != null) {
      map['due_hint'] = Variable<String>(dueHint);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || scheduledWindowId != null) {
      map['scheduled_window_id'] = Variable<String>(scheduledWindowId);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  OpenLoopsCompanion toCompanion(bool nullToAbsent) {
    return OpenLoopsCompanion(
      id: Value(id),
      userId: Value(userId),
      interruptionLogId: Value(interruptionLogId),
      focusWindowId: Value(focusWindowId),
      title: Value(title),
      dueHint: dueHint == null && nullToAbsent
          ? const Value.absent()
          : Value(dueHint),
      status: Value(status),
      scheduledWindowId: scheduledWindowId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledWindowId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory OpenLoop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpenLoop(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      interruptionLogId: serializer.fromJson<String>(json['interruptionLogId']),
      focusWindowId: serializer.fromJson<String>(json['focusWindowId']),
      title: serializer.fromJson<String>(json['title']),
      dueHint: serializer.fromJson<String?>(json['dueHint']),
      status: serializer.fromJson<String>(json['status']),
      scheduledWindowId: serializer.fromJson<String?>(
        json['scheduledWindowId'],
      ),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'interruptionLogId': serializer.toJson<String>(interruptionLogId),
      'focusWindowId': serializer.toJson<String>(focusWindowId),
      'title': serializer.toJson<String>(title),
      'dueHint': serializer.toJson<String?>(dueHint),
      'status': serializer.toJson<String>(status),
      'scheduledWindowId': serializer.toJson<String?>(scheduledWindowId),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  OpenLoop copyWith({
    String? id,
    String? userId,
    String? interruptionLogId,
    String? focusWindowId,
    String? title,
    Value<String?> dueHint = const Value.absent(),
    String? status,
    Value<String?> scheduledWindowId = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
    Value<String?> syncedAt = const Value.absent(),
  }) => OpenLoop(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    interruptionLogId: interruptionLogId ?? this.interruptionLogId,
    focusWindowId: focusWindowId ?? this.focusWindowId,
    title: title ?? this.title,
    dueHint: dueHint.present ? dueHint.value : this.dueHint,
    status: status ?? this.status,
    scheduledWindowId: scheduledWindowId.present
        ? scheduledWindowId.value
        : this.scheduledWindowId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  OpenLoop copyWithCompanion(OpenLoopsCompanion data) {
    return OpenLoop(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      interruptionLogId: data.interruptionLogId.present
          ? data.interruptionLogId.value
          : this.interruptionLogId,
      focusWindowId: data.focusWindowId.present
          ? data.focusWindowId.value
          : this.focusWindowId,
      title: data.title.present ? data.title.value : this.title,
      dueHint: data.dueHint.present ? data.dueHint.value : this.dueHint,
      status: data.status.present ? data.status.value : this.status,
      scheduledWindowId: data.scheduledWindowId.present
          ? data.scheduledWindowId.value
          : this.scheduledWindowId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpenLoop(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('interruptionLogId: $interruptionLogId, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('title: $title, ')
          ..write('dueHint: $dueHint, ')
          ..write('status: $status, ')
          ..write('scheduledWindowId: $scheduledWindowId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    interruptionLogId,
    focusWindowId,
    title,
    dueHint,
    status,
    scheduledWindowId,
    createdAt,
    updatedAt,
    deletedAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpenLoop &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.interruptionLogId == this.interruptionLogId &&
          other.focusWindowId == this.focusWindowId &&
          other.title == this.title &&
          other.dueHint == this.dueHint &&
          other.status == this.status &&
          other.scheduledWindowId == this.scheduledWindowId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.syncedAt == this.syncedAt);
}

class OpenLoopsCompanion extends UpdateCompanion<OpenLoop> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> interruptionLogId;
  final Value<String> focusWindowId;
  final Value<String> title;
  final Value<String?> dueHint;
  final Value<String> status;
  final Value<String?> scheduledWindowId;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const OpenLoopsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.interruptionLogId = const Value.absent(),
    this.focusWindowId = const Value.absent(),
    this.title = const Value.absent(),
    this.dueHint = const Value.absent(),
    this.status = const Value.absent(),
    this.scheduledWindowId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpenLoopsCompanion.insert({
    required String id,
    required String userId,
    required String interruptionLogId,
    required String focusWindowId,
    required String title,
    this.dueHint = const Value.absent(),
    this.status = const Value.absent(),
    this.scheduledWindowId = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       interruptionLogId = Value(interruptionLogId),
       focusWindowId = Value(focusWindowId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OpenLoop> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? interruptionLogId,
    Expression<String>? focusWindowId,
    Expression<String>? title,
    Expression<String>? dueHint,
    Expression<String>? status,
    Expression<String>? scheduledWindowId,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (interruptionLogId != null) 'interruption_log_id': interruptionLogId,
      if (focusWindowId != null) 'focus_window_id': focusWindowId,
      if (title != null) 'title': title,
      if (dueHint != null) 'due_hint': dueHint,
      if (status != null) 'status': status,
      if (scheduledWindowId != null) 'scheduled_window_id': scheduledWindowId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpenLoopsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? interruptionLogId,
    Value<String>? focusWindowId,
    Value<String>? title,
    Value<String?>? dueHint,
    Value<String>? status,
    Value<String?>? scheduledWindowId,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<String?>? syncedAt,
    Value<int>? rowid,
  }) {
    return OpenLoopsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      interruptionLogId: interruptionLogId ?? this.interruptionLogId,
      focusWindowId: focusWindowId ?? this.focusWindowId,
      title: title ?? this.title,
      dueHint: dueHint ?? this.dueHint,
      status: status ?? this.status,
      scheduledWindowId: scheduledWindowId ?? this.scheduledWindowId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (interruptionLogId.present) {
      map['interruption_log_id'] = Variable<String>(interruptionLogId.value);
    }
    if (focusWindowId.present) {
      map['focus_window_id'] = Variable<String>(focusWindowId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dueHint.present) {
      map['due_hint'] = Variable<String>(dueHint.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (scheduledWindowId.present) {
      map['scheduled_window_id'] = Variable<String>(scheduledWindowId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpenLoopsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('interruptionLogId: $interruptionLogId, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('title: $title, ')
          ..write('dueHint: $dueHint, ')
          ..write('status: $status, ')
          ..write('scheduledWindowId: $scheduledWindowId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BreakSessionsTable extends BreakSessions
    with TableInfo<$BreakSessionsTable, BreakSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreakSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusWindowIdMeta = const VerificationMeta(
    'focusWindowId',
  );
  @override
  late final GeneratedColumn<String> focusWindowId = GeneratedColumn<String>(
    'focus_window_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES focus_windows (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedSecMeta = const VerificationMeta(
    'suggestedSec',
  );
  @override
  late final GeneratedColumn<int> suggestedSec = GeneratedColumn<int>(
    'suggested_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualSecMeta = const VerificationMeta(
    'actualSec',
  );
  @override
  late final GeneratedColumn<int> actualSec = GeneratedColumn<int>(
    'actual_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _promptSelectedMeta = const VerificationMeta(
    'promptSelected',
  );
  @override
  late final GeneratedColumn<String> promptSelected = GeneratedColumn<String>(
    'prompt_selected',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    focusWindowId,
    userId,
    suggestedSec,
    actualSec,
    promptSelected,
    completed,
    startedAt,
    endedAt,
    syncedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'break_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreakSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('focus_window_id')) {
      context.handle(
        _focusWindowIdMeta,
        focusWindowId.isAcceptableOrUnknown(
          data['focus_window_id']!,
          _focusWindowIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusWindowIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('suggested_sec')) {
      context.handle(
        _suggestedSecMeta,
        suggestedSec.isAcceptableOrUnknown(
          data['suggested_sec']!,
          _suggestedSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestedSecMeta);
    }
    if (data.containsKey('actual_sec')) {
      context.handle(
        _actualSecMeta,
        actualSec.isAcceptableOrUnknown(data['actual_sec']!, _actualSecMeta),
      );
    }
    if (data.containsKey('prompt_selected')) {
      context.handle(
        _promptSelectedMeta,
        promptSelected.isAcceptableOrUnknown(
          data['prompt_selected']!,
          _promptSelectedMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreakSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreakSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      focusWindowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_window_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      suggestedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}suggested_sec'],
      )!,
      actualSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_sec'],
      )!,
      promptSelected: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_selected'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $BreakSessionsTable createAlias(String alias) {
    return $BreakSessionsTable(attachedDatabase, alias);
  }
}

class BreakSession extends DataClass implements Insertable<BreakSession> {
  final String id;
  final String focusWindowId;
  final String userId;
  final int suggestedSec;
  final int actualSec;
  final String? promptSelected;
  final bool completed;
  final String startedAt;
  final String? endedAt;
  final String? syncedAt;
  final String updatedAt;
  final String? deletedAt;
  const BreakSession({
    required this.id,
    required this.focusWindowId,
    required this.userId,
    required this.suggestedSec,
    required this.actualSec,
    this.promptSelected,
    required this.completed,
    required this.startedAt,
    this.endedAt,
    this.syncedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['focus_window_id'] = Variable<String>(focusWindowId);
    map['user_id'] = Variable<String>(userId);
    map['suggested_sec'] = Variable<int>(suggestedSec);
    map['actual_sec'] = Variable<int>(actualSec);
    if (!nullToAbsent || promptSelected != null) {
      map['prompt_selected'] = Variable<String>(promptSelected);
    }
    map['completed'] = Variable<bool>(completed);
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<String>(endedAt);
    }
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  BreakSessionsCompanion toCompanion(bool nullToAbsent) {
    return BreakSessionsCompanion(
      id: Value(id),
      focusWindowId: Value(focusWindowId),
      userId: Value(userId),
      suggestedSec: Value(suggestedSec),
      actualSec: Value(actualSec),
      promptSelected: promptSelected == null && nullToAbsent
          ? const Value.absent()
          : Value(promptSelected),
      completed: Value(completed),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory BreakSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreakSession(
      id: serializer.fromJson<String>(json['id']),
      focusWindowId: serializer.fromJson<String>(json['focusWindowId']),
      userId: serializer.fromJson<String>(json['userId']),
      suggestedSec: serializer.fromJson<int>(json['suggestedSec']),
      actualSec: serializer.fromJson<int>(json['actualSec']),
      promptSelected: serializer.fromJson<String?>(json['promptSelected']),
      completed: serializer.fromJson<bool>(json['completed']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String?>(json['endedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'focusWindowId': serializer.toJson<String>(focusWindowId),
      'userId': serializer.toJson<String>(userId),
      'suggestedSec': serializer.toJson<int>(suggestedSec),
      'actualSec': serializer.toJson<int>(actualSec),
      'promptSelected': serializer.toJson<String?>(promptSelected),
      'completed': serializer.toJson<bool>(completed),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String?>(endedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  BreakSession copyWith({
    String? id,
    String? focusWindowId,
    String? userId,
    int? suggestedSec,
    int? actualSec,
    Value<String?> promptSelected = const Value.absent(),
    bool? completed,
    String? startedAt,
    Value<String?> endedAt = const Value.absent(),
    Value<String?> syncedAt = const Value.absent(),
    String? updatedAt,
    Value<String?> deletedAt = const Value.absent(),
  }) => BreakSession(
    id: id ?? this.id,
    focusWindowId: focusWindowId ?? this.focusWindowId,
    userId: userId ?? this.userId,
    suggestedSec: suggestedSec ?? this.suggestedSec,
    actualSec: actualSec ?? this.actualSec,
    promptSelected: promptSelected.present
        ? promptSelected.value
        : this.promptSelected,
    completed: completed ?? this.completed,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  BreakSession copyWithCompanion(BreakSessionsCompanion data) {
    return BreakSession(
      id: data.id.present ? data.id.value : this.id,
      focusWindowId: data.focusWindowId.present
          ? data.focusWindowId.value
          : this.focusWindowId,
      userId: data.userId.present ? data.userId.value : this.userId,
      suggestedSec: data.suggestedSec.present
          ? data.suggestedSec.value
          : this.suggestedSec,
      actualSec: data.actualSec.present ? data.actualSec.value : this.actualSec,
      promptSelected: data.promptSelected.present
          ? data.promptSelected.value
          : this.promptSelected,
      completed: data.completed.present ? data.completed.value : this.completed,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreakSession(')
          ..write('id: $id, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('userId: $userId, ')
          ..write('suggestedSec: $suggestedSec, ')
          ..write('actualSec: $actualSec, ')
          ..write('promptSelected: $promptSelected, ')
          ..write('completed: $completed, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    focusWindowId,
    userId,
    suggestedSec,
    actualSec,
    promptSelected,
    completed,
    startedAt,
    endedAt,
    syncedAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreakSession &&
          other.id == this.id &&
          other.focusWindowId == this.focusWindowId &&
          other.userId == this.userId &&
          other.suggestedSec == this.suggestedSec &&
          other.actualSec == this.actualSec &&
          other.promptSelected == this.promptSelected &&
          other.completed == this.completed &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.syncedAt == this.syncedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class BreakSessionsCompanion extends UpdateCompanion<BreakSession> {
  final Value<String> id;
  final Value<String> focusWindowId;
  final Value<String> userId;
  final Value<int> suggestedSec;
  final Value<int> actualSec;
  final Value<String?> promptSelected;
  final Value<bool> completed;
  final Value<String> startedAt;
  final Value<String?> endedAt;
  final Value<String?> syncedAt;
  final Value<String> updatedAt;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const BreakSessionsCompanion({
    this.id = const Value.absent(),
    this.focusWindowId = const Value.absent(),
    this.userId = const Value.absent(),
    this.suggestedSec = const Value.absent(),
    this.actualSec = const Value.absent(),
    this.promptSelected = const Value.absent(),
    this.completed = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BreakSessionsCompanion.insert({
    required String id,
    required String focusWindowId,
    required String userId,
    required int suggestedSec,
    this.actualSec = const Value.absent(),
    this.promptSelected = const Value.absent(),
    this.completed = const Value.absent(),
    required String startedAt,
    this.endedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       focusWindowId = Value(focusWindowId),
       userId = Value(userId),
       suggestedSec = Value(suggestedSec),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<BreakSession> custom({
    Expression<String>? id,
    Expression<String>? focusWindowId,
    Expression<String>? userId,
    Expression<int>? suggestedSec,
    Expression<int>? actualSec,
    Expression<String>? promptSelected,
    Expression<bool>? completed,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<String>? syncedAt,
    Expression<String>? updatedAt,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (focusWindowId != null) 'focus_window_id': focusWindowId,
      if (userId != null) 'user_id': userId,
      if (suggestedSec != null) 'suggested_sec': suggestedSec,
      if (actualSec != null) 'actual_sec': actualSec,
      if (promptSelected != null) 'prompt_selected': promptSelected,
      if (completed != null) 'completed': completed,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BreakSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? focusWindowId,
    Value<String>? userId,
    Value<int>? suggestedSec,
    Value<int>? actualSec,
    Value<String?>? promptSelected,
    Value<bool>? completed,
    Value<String>? startedAt,
    Value<String?>? endedAt,
    Value<String?>? syncedAt,
    Value<String>? updatedAt,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return BreakSessionsCompanion(
      id: id ?? this.id,
      focusWindowId: focusWindowId ?? this.focusWindowId,
      userId: userId ?? this.userId,
      suggestedSec: suggestedSec ?? this.suggestedSec,
      actualSec: actualSec ?? this.actualSec,
      promptSelected: promptSelected ?? this.promptSelected,
      completed: completed ?? this.completed,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (focusWindowId.present) {
      map['focus_window_id'] = Variable<String>(focusWindowId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (suggestedSec.present) {
      map['suggested_sec'] = Variable<int>(suggestedSec.value);
    }
    if (actualSec.present) {
      map['actual_sec'] = Variable<int>(actualSec.value);
    }
    if (promptSelected.present) {
      map['prompt_selected'] = Variable<String>(promptSelected.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreakSessionsCompanion(')
          ..write('id: $id, ')
          ..write('focusWindowId: $focusWindowId, ')
          ..write('userId: $userId, ')
          ..write('suggestedSec: $suggestedSec, ')
          ..write('actualSec: $actualSec, ')
          ..write('promptSelected: $promptSelected, ')
          ..write('completed: $completed, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoachingSuggestionsTable extends CoachingSuggestions
    with TableInfo<$CoachingSuggestionsTable, CoachingSuggestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoachingSuggestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<String> periodEnd = GeneratedColumn<String>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestionTypeMeta = const VerificationMeta(
    'suggestionType',
  );
  @override
  late final GeneratedColumn<String> suggestionType = GeneratedColumn<String>(
    'suggestion_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rationaleMetricsJsonMeta =
      const VerificationMeta('rationaleMetricsJson');
  @override
  late final GeneratedColumn<String> rationaleMetricsJson =
      GeneratedColumn<String>(
        'rationale_metrics_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _recommendedActionJsonMeta =
      const VerificationMeta('recommendedActionJson');
  @override
  late final GeneratedColumn<String> recommendedActionJson =
      GeneratedColumn<String>(
        'recommended_action_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('proposed'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    periodStart,
    periodEnd,
    suggestionType,
    title,
    description,
    rationaleMetricsJson,
    recommendedActionJson,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coaching_suggestions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoachingSuggestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('suggestion_type')) {
      context.handle(
        _suggestionTypeMeta,
        suggestionType.isAcceptableOrUnknown(
          data['suggestion_type']!,
          _suggestionTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestionTypeMeta);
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
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('rationale_metrics_json')) {
      context.handle(
        _rationaleMetricsJsonMeta,
        rationaleMetricsJson.isAcceptableOrUnknown(
          data['rationale_metrics_json']!,
          _rationaleMetricsJsonMeta,
        ),
      );
    }
    if (data.containsKey('recommended_action_json')) {
      context.handle(
        _recommendedActionJsonMeta,
        recommendedActionJson.isAcceptableOrUnknown(
          data['recommended_action_json']!,
          _recommendedActionJsonMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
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
  CoachingSuggestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoachingSuggestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_end'],
      )!,
      suggestionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggestion_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      rationaleMetricsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rationale_metrics_json'],
      )!,
      recommendedActionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommended_action_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CoachingSuggestionsTable createAlias(String alias) {
    return $CoachingSuggestionsTable(attachedDatabase, alias);
  }
}

class CoachingSuggestion extends DataClass
    implements Insertable<CoachingSuggestion> {
  final String id;
  final String userId;
  final String periodStart;
  final String periodEnd;
  final String suggestionType;
  final String title;
  final String description;
  final String rationaleMetricsJson;
  final String recommendedActionJson;
  final String status;
  final String createdAt;
  final String updatedAt;
  const CoachingSuggestion({
    required this.id,
    required this.userId,
    required this.periodStart,
    required this.periodEnd,
    required this.suggestionType,
    required this.title,
    required this.description,
    required this.rationaleMetricsJson,
    required this.recommendedActionJson,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['period_start'] = Variable<String>(periodStart);
    map['period_end'] = Variable<String>(periodEnd);
    map['suggestion_type'] = Variable<String>(suggestionType);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['rationale_metrics_json'] = Variable<String>(rationaleMetricsJson);
    map['recommended_action_json'] = Variable<String>(recommendedActionJson);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CoachingSuggestionsCompanion toCompanion(bool nullToAbsent) {
    return CoachingSuggestionsCompanion(
      id: Value(id),
      userId: Value(userId),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      suggestionType: Value(suggestionType),
      title: Value(title),
      description: Value(description),
      rationaleMetricsJson: Value(rationaleMetricsJson),
      recommendedActionJson: Value(recommendedActionJson),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CoachingSuggestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoachingSuggestion(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      periodStart: serializer.fromJson<String>(json['periodStart']),
      periodEnd: serializer.fromJson<String>(json['periodEnd']),
      suggestionType: serializer.fromJson<String>(json['suggestionType']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      rationaleMetricsJson: serializer.fromJson<String>(
        json['rationaleMetricsJson'],
      ),
      recommendedActionJson: serializer.fromJson<String>(
        json['recommendedActionJson'],
      ),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'periodStart': serializer.toJson<String>(periodStart),
      'periodEnd': serializer.toJson<String>(periodEnd),
      'suggestionType': serializer.toJson<String>(suggestionType),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'rationaleMetricsJson': serializer.toJson<String>(rationaleMetricsJson),
      'recommendedActionJson': serializer.toJson<String>(recommendedActionJson),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  CoachingSuggestion copyWith({
    String? id,
    String? userId,
    String? periodStart,
    String? periodEnd,
    String? suggestionType,
    String? title,
    String? description,
    String? rationaleMetricsJson,
    String? recommendedActionJson,
    String? status,
    String? createdAt,
    String? updatedAt,
  }) => CoachingSuggestion(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    suggestionType: suggestionType ?? this.suggestionType,
    title: title ?? this.title,
    description: description ?? this.description,
    rationaleMetricsJson: rationaleMetricsJson ?? this.rationaleMetricsJson,
    recommendedActionJson: recommendedActionJson ?? this.recommendedActionJson,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CoachingSuggestion copyWithCompanion(CoachingSuggestionsCompanion data) {
    return CoachingSuggestion(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      suggestionType: data.suggestionType.present
          ? data.suggestionType.value
          : this.suggestionType,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      rationaleMetricsJson: data.rationaleMetricsJson.present
          ? data.rationaleMetricsJson.value
          : this.rationaleMetricsJson,
      recommendedActionJson: data.recommendedActionJson.present
          ? data.recommendedActionJson.value
          : this.recommendedActionJson,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoachingSuggestion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('suggestionType: $suggestionType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('rationaleMetricsJson: $rationaleMetricsJson, ')
          ..write('recommendedActionJson: $recommendedActionJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    periodStart,
    periodEnd,
    suggestionType,
    title,
    description,
    rationaleMetricsJson,
    recommendedActionJson,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoachingSuggestion &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.suggestionType == this.suggestionType &&
          other.title == this.title &&
          other.description == this.description &&
          other.rationaleMetricsJson == this.rationaleMetricsJson &&
          other.recommendedActionJson == this.recommendedActionJson &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CoachingSuggestionsCompanion extends UpdateCompanion<CoachingSuggestion> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> periodStart;
  final Value<String> periodEnd;
  final Value<String> suggestionType;
  final Value<String> title;
  final Value<String> description;
  final Value<String> rationaleMetricsJson;
  final Value<String> recommendedActionJson;
  final Value<String> status;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const CoachingSuggestionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.suggestionType = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.rationaleMetricsJson = const Value.absent(),
    this.recommendedActionJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoachingSuggestionsCompanion.insert({
    required String id,
    required String userId,
    required String periodStart,
    required String periodEnd,
    required String suggestionType,
    required String title,
    required String description,
    this.rationaleMetricsJson = const Value.absent(),
    this.recommendedActionJson = const Value.absent(),
    this.status = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       suggestionType = Value(suggestionType),
       title = Value(title),
       description = Value(description),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CoachingSuggestion> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? periodStart,
    Expression<String>? periodEnd,
    Expression<String>? suggestionType,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? rationaleMetricsJson,
    Expression<String>? recommendedActionJson,
    Expression<String>? status,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (suggestionType != null) 'suggestion_type': suggestionType,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (rationaleMetricsJson != null)
        'rationale_metrics_json': rationaleMetricsJson,
      if (recommendedActionJson != null)
        'recommended_action_json': recommendedActionJson,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoachingSuggestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? periodStart,
    Value<String>? periodEnd,
    Value<String>? suggestionType,
    Value<String>? title,
    Value<String>? description,
    Value<String>? rationaleMetricsJson,
    Value<String>? recommendedActionJson,
    Value<String>? status,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return CoachingSuggestionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      suggestionType: suggestionType ?? this.suggestionType,
      title: title ?? this.title,
      description: description ?? this.description,
      rationaleMetricsJson: rationaleMetricsJson ?? this.rationaleMetricsJson,
      recommendedActionJson:
          recommendedActionJson ?? this.recommendedActionJson,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<String>(periodEnd.value);
    }
    if (suggestionType.present) {
      map['suggestion_type'] = Variable<String>(suggestionType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rationaleMetricsJson.present) {
      map['rationale_metrics_json'] = Variable<String>(
        rationaleMetricsJson.value,
      );
    }
    if (recommendedActionJson.present) {
      map['recommended_action_json'] = Variable<String>(
        recommendedActionJson.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoachingSuggestionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('suggestionType: $suggestionType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('rationaleMetricsJson: $rationaleMetricsJson, ')
          ..write('recommendedActionJson: $recommendedActionJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyFocusRollupsTable extends DailyFocusRollups
    with TableInfo<$DailyFocusRollupsTable, DailyFocusRollup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyFocusRollupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateUtcMeta = const VerificationMeta(
    'dateUtc',
  );
  @override
  late final GeneratedColumn<String> dateUtc = GeneratedColumn<String>(
    'date_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedFocusSecMeta = const VerificationMeta(
    'plannedFocusSec',
  );
  @override
  late final GeneratedColumn<int> plannedFocusSec = GeneratedColumn<int>(
    'planned_focus_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualFocusSecMeta = const VerificationMeta(
    'actualFocusSec',
  );
  @override
  late final GeneratedColumn<int> actualFocusSec = GeneratedColumn<int>(
    'actual_focus_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _netFocusSecMeta = const VerificationMeta(
    'netFocusSec',
  );
  @override
  late final GeneratedColumn<int> netFocusSec = GeneratedColumn<int>(
    'net_focus_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _windowsStartedMeta = const VerificationMeta(
    'windowsStarted',
  );
  @override
  late final GeneratedColumn<int> windowsStarted = GeneratedColumn<int>(
    'windows_started',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _windowsCompletedMeta = const VerificationMeta(
    'windowsCompleted',
  );
  @override
  late final GeneratedColumn<int> windowsCompleted = GeneratedColumn<int>(
    'windows_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _windowsEndedEarlyMeta = const VerificationMeta(
    'windowsEndedEarly',
  );
  @override
  late final GeneratedColumn<int> windowsEndedEarly = GeneratedColumn<int>(
    'windows_ended_early',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _interruptionsCountMeta =
      const VerificationMeta('interruptionsCount');
  @override
  late final GeneratedColumn<int> interruptionsCount = GeneratedColumn<int>(
    'interruptions_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _interruptionsTotalSecMeta =
      const VerificationMeta('interruptionsTotalSec');
  @override
  late final GeneratedColumn<int> interruptionsTotalSec = GeneratedColumn<int>(
    'interruptions_total_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _interruptionsResumedMeta =
      const VerificationMeta('interruptionsResumed');
  @override
  late final GeneratedColumn<int> interruptionsResumed = GeneratedColumn<int>(
    'interruptions_resumed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _breaksSuggestedMeta = const VerificationMeta(
    'breaksSuggested',
  );
  @override
  late final GeneratedColumn<int> breaksSuggested = GeneratedColumn<int>(
    'breaks_suggested',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _breaksCompletedMeta = const VerificationMeta(
    'breaksCompleted',
  );
  @override
  late final GeneratedColumn<int> breaksCompleted = GeneratedColumn<int>(
    'breaks_completed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shieldAttemptsCountMeta =
      const VerificationMeta('shieldAttemptsCount');
  @override
  late final GeneratedColumn<int> shieldAttemptsCount = GeneratedColumn<int>(
    'shield_attempts_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hourlyInterruptionsJsonMeta =
      const VerificationMeta('hourlyInterruptionsJson');
  @override
  late final GeneratedColumn<String> hourlyInterruptionsJson =
      GeneratedColumn<String>(
        'hourly_interruptions_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _categoryCountsJsonMeta =
      const VerificationMeta('categoryCountsJson');
  @override
  late final GeneratedColumn<String> categoryCountsJson =
      GeneratedColumn<String>(
        'category_counts_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    dateUtc,
    plannedFocusSec,
    actualFocusSec,
    netFocusSec,
    windowsStarted,
    windowsCompleted,
    windowsEndedEarly,
    interruptionsCount,
    interruptionsTotalSec,
    interruptionsResumed,
    breaksSuggested,
    breaksCompleted,
    shieldAttemptsCount,
    hourlyInterruptionsJson,
    categoryCountsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_focus_rollups';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyFocusRollup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('date_utc')) {
      context.handle(
        _dateUtcMeta,
        dateUtc.isAcceptableOrUnknown(data['date_utc']!, _dateUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_dateUtcMeta);
    }
    if (data.containsKey('planned_focus_sec')) {
      context.handle(
        _plannedFocusSecMeta,
        plannedFocusSec.isAcceptableOrUnknown(
          data['planned_focus_sec']!,
          _plannedFocusSecMeta,
        ),
      );
    }
    if (data.containsKey('actual_focus_sec')) {
      context.handle(
        _actualFocusSecMeta,
        actualFocusSec.isAcceptableOrUnknown(
          data['actual_focus_sec']!,
          _actualFocusSecMeta,
        ),
      );
    }
    if (data.containsKey('net_focus_sec')) {
      context.handle(
        _netFocusSecMeta,
        netFocusSec.isAcceptableOrUnknown(
          data['net_focus_sec']!,
          _netFocusSecMeta,
        ),
      );
    }
    if (data.containsKey('windows_started')) {
      context.handle(
        _windowsStartedMeta,
        windowsStarted.isAcceptableOrUnknown(
          data['windows_started']!,
          _windowsStartedMeta,
        ),
      );
    }
    if (data.containsKey('windows_completed')) {
      context.handle(
        _windowsCompletedMeta,
        windowsCompleted.isAcceptableOrUnknown(
          data['windows_completed']!,
          _windowsCompletedMeta,
        ),
      );
    }
    if (data.containsKey('windows_ended_early')) {
      context.handle(
        _windowsEndedEarlyMeta,
        windowsEndedEarly.isAcceptableOrUnknown(
          data['windows_ended_early']!,
          _windowsEndedEarlyMeta,
        ),
      );
    }
    if (data.containsKey('interruptions_count')) {
      context.handle(
        _interruptionsCountMeta,
        interruptionsCount.isAcceptableOrUnknown(
          data['interruptions_count']!,
          _interruptionsCountMeta,
        ),
      );
    }
    if (data.containsKey('interruptions_total_sec')) {
      context.handle(
        _interruptionsTotalSecMeta,
        interruptionsTotalSec.isAcceptableOrUnknown(
          data['interruptions_total_sec']!,
          _interruptionsTotalSecMeta,
        ),
      );
    }
    if (data.containsKey('interruptions_resumed')) {
      context.handle(
        _interruptionsResumedMeta,
        interruptionsResumed.isAcceptableOrUnknown(
          data['interruptions_resumed']!,
          _interruptionsResumedMeta,
        ),
      );
    }
    if (data.containsKey('breaks_suggested')) {
      context.handle(
        _breaksSuggestedMeta,
        breaksSuggested.isAcceptableOrUnknown(
          data['breaks_suggested']!,
          _breaksSuggestedMeta,
        ),
      );
    }
    if (data.containsKey('breaks_completed')) {
      context.handle(
        _breaksCompletedMeta,
        breaksCompleted.isAcceptableOrUnknown(
          data['breaks_completed']!,
          _breaksCompletedMeta,
        ),
      );
    }
    if (data.containsKey('shield_attempts_count')) {
      context.handle(
        _shieldAttemptsCountMeta,
        shieldAttemptsCount.isAcceptableOrUnknown(
          data['shield_attempts_count']!,
          _shieldAttemptsCountMeta,
        ),
      );
    }
    if (data.containsKey('hourly_interruptions_json')) {
      context.handle(
        _hourlyInterruptionsJsonMeta,
        hourlyInterruptionsJson.isAcceptableOrUnknown(
          data['hourly_interruptions_json']!,
          _hourlyInterruptionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('category_counts_json')) {
      context.handle(
        _categoryCountsJsonMeta,
        categoryCountsJson.isAcceptableOrUnknown(
          data['category_counts_json']!,
          _categoryCountsJsonMeta,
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
  Set<GeneratedColumn> get $primaryKey => {userId, dateUtc};
  @override
  DailyFocusRollup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyFocusRollup(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      dateUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_utc'],
      )!,
      plannedFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_focus_sec'],
      )!,
      actualFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_focus_sec'],
      )!,
      netFocusSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_focus_sec'],
      )!,
      windowsStarted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}windows_started'],
      )!,
      windowsCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}windows_completed'],
      )!,
      windowsEndedEarly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}windows_ended_early'],
      )!,
      interruptionsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interruptions_count'],
      )!,
      interruptionsTotalSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interruptions_total_sec'],
      )!,
      interruptionsResumed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interruptions_resumed'],
      )!,
      breaksSuggested: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}breaks_suggested'],
      )!,
      breaksCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}breaks_completed'],
      )!,
      shieldAttemptsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shield_attempts_count'],
      )!,
      hourlyInterruptionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hourly_interruptions_json'],
      )!,
      categoryCountsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_counts_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailyFocusRollupsTable createAlias(String alias) {
    return $DailyFocusRollupsTable(attachedDatabase, alias);
  }
}

class DailyFocusRollup extends DataClass
    implements Insertable<DailyFocusRollup> {
  final String userId;
  final String dateUtc;
  final int plannedFocusSec;
  final int actualFocusSec;
  final int netFocusSec;
  final int windowsStarted;
  final int windowsCompleted;
  final int windowsEndedEarly;
  final int interruptionsCount;
  final int interruptionsTotalSec;
  final int interruptionsResumed;
  final int breaksSuggested;
  final int breaksCompleted;
  final int shieldAttemptsCount;
  final String hourlyInterruptionsJson;
  final String categoryCountsJson;
  final String updatedAt;
  const DailyFocusRollup({
    required this.userId,
    required this.dateUtc,
    required this.plannedFocusSec,
    required this.actualFocusSec,
    required this.netFocusSec,
    required this.windowsStarted,
    required this.windowsCompleted,
    required this.windowsEndedEarly,
    required this.interruptionsCount,
    required this.interruptionsTotalSec,
    required this.interruptionsResumed,
    required this.breaksSuggested,
    required this.breaksCompleted,
    required this.shieldAttemptsCount,
    required this.hourlyInterruptionsJson,
    required this.categoryCountsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['date_utc'] = Variable<String>(dateUtc);
    map['planned_focus_sec'] = Variable<int>(plannedFocusSec);
    map['actual_focus_sec'] = Variable<int>(actualFocusSec);
    map['net_focus_sec'] = Variable<int>(netFocusSec);
    map['windows_started'] = Variable<int>(windowsStarted);
    map['windows_completed'] = Variable<int>(windowsCompleted);
    map['windows_ended_early'] = Variable<int>(windowsEndedEarly);
    map['interruptions_count'] = Variable<int>(interruptionsCount);
    map['interruptions_total_sec'] = Variable<int>(interruptionsTotalSec);
    map['interruptions_resumed'] = Variable<int>(interruptionsResumed);
    map['breaks_suggested'] = Variable<int>(breaksSuggested);
    map['breaks_completed'] = Variable<int>(breaksCompleted);
    map['shield_attempts_count'] = Variable<int>(shieldAttemptsCount);
    map['hourly_interruptions_json'] = Variable<String>(
      hourlyInterruptionsJson,
    );
    map['category_counts_json'] = Variable<String>(categoryCountsJson);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  DailyFocusRollupsCompanion toCompanion(bool nullToAbsent) {
    return DailyFocusRollupsCompanion(
      userId: Value(userId),
      dateUtc: Value(dateUtc),
      plannedFocusSec: Value(plannedFocusSec),
      actualFocusSec: Value(actualFocusSec),
      netFocusSec: Value(netFocusSec),
      windowsStarted: Value(windowsStarted),
      windowsCompleted: Value(windowsCompleted),
      windowsEndedEarly: Value(windowsEndedEarly),
      interruptionsCount: Value(interruptionsCount),
      interruptionsTotalSec: Value(interruptionsTotalSec),
      interruptionsResumed: Value(interruptionsResumed),
      breaksSuggested: Value(breaksSuggested),
      breaksCompleted: Value(breaksCompleted),
      shieldAttemptsCount: Value(shieldAttemptsCount),
      hourlyInterruptionsJson: Value(hourlyInterruptionsJson),
      categoryCountsJson: Value(categoryCountsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyFocusRollup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyFocusRollup(
      userId: serializer.fromJson<String>(json['userId']),
      dateUtc: serializer.fromJson<String>(json['dateUtc']),
      plannedFocusSec: serializer.fromJson<int>(json['plannedFocusSec']),
      actualFocusSec: serializer.fromJson<int>(json['actualFocusSec']),
      netFocusSec: serializer.fromJson<int>(json['netFocusSec']),
      windowsStarted: serializer.fromJson<int>(json['windowsStarted']),
      windowsCompleted: serializer.fromJson<int>(json['windowsCompleted']),
      windowsEndedEarly: serializer.fromJson<int>(json['windowsEndedEarly']),
      interruptionsCount: serializer.fromJson<int>(json['interruptionsCount']),
      interruptionsTotalSec: serializer.fromJson<int>(
        json['interruptionsTotalSec'],
      ),
      interruptionsResumed: serializer.fromJson<int>(
        json['interruptionsResumed'],
      ),
      breaksSuggested: serializer.fromJson<int>(json['breaksSuggested']),
      breaksCompleted: serializer.fromJson<int>(json['breaksCompleted']),
      shieldAttemptsCount: serializer.fromJson<int>(
        json['shieldAttemptsCount'],
      ),
      hourlyInterruptionsJson: serializer.fromJson<String>(
        json['hourlyInterruptionsJson'],
      ),
      categoryCountsJson: serializer.fromJson<String>(
        json['categoryCountsJson'],
      ),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'dateUtc': serializer.toJson<String>(dateUtc),
      'plannedFocusSec': serializer.toJson<int>(plannedFocusSec),
      'actualFocusSec': serializer.toJson<int>(actualFocusSec),
      'netFocusSec': serializer.toJson<int>(netFocusSec),
      'windowsStarted': serializer.toJson<int>(windowsStarted),
      'windowsCompleted': serializer.toJson<int>(windowsCompleted),
      'windowsEndedEarly': serializer.toJson<int>(windowsEndedEarly),
      'interruptionsCount': serializer.toJson<int>(interruptionsCount),
      'interruptionsTotalSec': serializer.toJson<int>(interruptionsTotalSec),
      'interruptionsResumed': serializer.toJson<int>(interruptionsResumed),
      'breaksSuggested': serializer.toJson<int>(breaksSuggested),
      'breaksCompleted': serializer.toJson<int>(breaksCompleted),
      'shieldAttemptsCount': serializer.toJson<int>(shieldAttemptsCount),
      'hourlyInterruptionsJson': serializer.toJson<String>(
        hourlyInterruptionsJson,
      ),
      'categoryCountsJson': serializer.toJson<String>(categoryCountsJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  DailyFocusRollup copyWith({
    String? userId,
    String? dateUtc,
    int? plannedFocusSec,
    int? actualFocusSec,
    int? netFocusSec,
    int? windowsStarted,
    int? windowsCompleted,
    int? windowsEndedEarly,
    int? interruptionsCount,
    int? interruptionsTotalSec,
    int? interruptionsResumed,
    int? breaksSuggested,
    int? breaksCompleted,
    int? shieldAttemptsCount,
    String? hourlyInterruptionsJson,
    String? categoryCountsJson,
    String? updatedAt,
  }) => DailyFocusRollup(
    userId: userId ?? this.userId,
    dateUtc: dateUtc ?? this.dateUtc,
    plannedFocusSec: plannedFocusSec ?? this.plannedFocusSec,
    actualFocusSec: actualFocusSec ?? this.actualFocusSec,
    netFocusSec: netFocusSec ?? this.netFocusSec,
    windowsStarted: windowsStarted ?? this.windowsStarted,
    windowsCompleted: windowsCompleted ?? this.windowsCompleted,
    windowsEndedEarly: windowsEndedEarly ?? this.windowsEndedEarly,
    interruptionsCount: interruptionsCount ?? this.interruptionsCount,
    interruptionsTotalSec: interruptionsTotalSec ?? this.interruptionsTotalSec,
    interruptionsResumed: interruptionsResumed ?? this.interruptionsResumed,
    breaksSuggested: breaksSuggested ?? this.breaksSuggested,
    breaksCompleted: breaksCompleted ?? this.breaksCompleted,
    shieldAttemptsCount: shieldAttemptsCount ?? this.shieldAttemptsCount,
    hourlyInterruptionsJson:
        hourlyInterruptionsJson ?? this.hourlyInterruptionsJson,
    categoryCountsJson: categoryCountsJson ?? this.categoryCountsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyFocusRollup copyWithCompanion(DailyFocusRollupsCompanion data) {
    return DailyFocusRollup(
      userId: data.userId.present ? data.userId.value : this.userId,
      dateUtc: data.dateUtc.present ? data.dateUtc.value : this.dateUtc,
      plannedFocusSec: data.plannedFocusSec.present
          ? data.plannedFocusSec.value
          : this.plannedFocusSec,
      actualFocusSec: data.actualFocusSec.present
          ? data.actualFocusSec.value
          : this.actualFocusSec,
      netFocusSec: data.netFocusSec.present
          ? data.netFocusSec.value
          : this.netFocusSec,
      windowsStarted: data.windowsStarted.present
          ? data.windowsStarted.value
          : this.windowsStarted,
      windowsCompleted: data.windowsCompleted.present
          ? data.windowsCompleted.value
          : this.windowsCompleted,
      windowsEndedEarly: data.windowsEndedEarly.present
          ? data.windowsEndedEarly.value
          : this.windowsEndedEarly,
      interruptionsCount: data.interruptionsCount.present
          ? data.interruptionsCount.value
          : this.interruptionsCount,
      interruptionsTotalSec: data.interruptionsTotalSec.present
          ? data.interruptionsTotalSec.value
          : this.interruptionsTotalSec,
      interruptionsResumed: data.interruptionsResumed.present
          ? data.interruptionsResumed.value
          : this.interruptionsResumed,
      breaksSuggested: data.breaksSuggested.present
          ? data.breaksSuggested.value
          : this.breaksSuggested,
      breaksCompleted: data.breaksCompleted.present
          ? data.breaksCompleted.value
          : this.breaksCompleted,
      shieldAttemptsCount: data.shieldAttemptsCount.present
          ? data.shieldAttemptsCount.value
          : this.shieldAttemptsCount,
      hourlyInterruptionsJson: data.hourlyInterruptionsJson.present
          ? data.hourlyInterruptionsJson.value
          : this.hourlyInterruptionsJson,
      categoryCountsJson: data.categoryCountsJson.present
          ? data.categoryCountsJson.value
          : this.categoryCountsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyFocusRollup(')
          ..write('userId: $userId, ')
          ..write('dateUtc: $dateUtc, ')
          ..write('plannedFocusSec: $plannedFocusSec, ')
          ..write('actualFocusSec: $actualFocusSec, ')
          ..write('netFocusSec: $netFocusSec, ')
          ..write('windowsStarted: $windowsStarted, ')
          ..write('windowsCompleted: $windowsCompleted, ')
          ..write('windowsEndedEarly: $windowsEndedEarly, ')
          ..write('interruptionsCount: $interruptionsCount, ')
          ..write('interruptionsTotalSec: $interruptionsTotalSec, ')
          ..write('interruptionsResumed: $interruptionsResumed, ')
          ..write('breaksSuggested: $breaksSuggested, ')
          ..write('breaksCompleted: $breaksCompleted, ')
          ..write('shieldAttemptsCount: $shieldAttemptsCount, ')
          ..write('hourlyInterruptionsJson: $hourlyInterruptionsJson, ')
          ..write('categoryCountsJson: $categoryCountsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    dateUtc,
    plannedFocusSec,
    actualFocusSec,
    netFocusSec,
    windowsStarted,
    windowsCompleted,
    windowsEndedEarly,
    interruptionsCount,
    interruptionsTotalSec,
    interruptionsResumed,
    breaksSuggested,
    breaksCompleted,
    shieldAttemptsCount,
    hourlyInterruptionsJson,
    categoryCountsJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyFocusRollup &&
          other.userId == this.userId &&
          other.dateUtc == this.dateUtc &&
          other.plannedFocusSec == this.plannedFocusSec &&
          other.actualFocusSec == this.actualFocusSec &&
          other.netFocusSec == this.netFocusSec &&
          other.windowsStarted == this.windowsStarted &&
          other.windowsCompleted == this.windowsCompleted &&
          other.windowsEndedEarly == this.windowsEndedEarly &&
          other.interruptionsCount == this.interruptionsCount &&
          other.interruptionsTotalSec == this.interruptionsTotalSec &&
          other.interruptionsResumed == this.interruptionsResumed &&
          other.breaksSuggested == this.breaksSuggested &&
          other.breaksCompleted == this.breaksCompleted &&
          other.shieldAttemptsCount == this.shieldAttemptsCount &&
          other.hourlyInterruptionsJson == this.hourlyInterruptionsJson &&
          other.categoryCountsJson == this.categoryCountsJson &&
          other.updatedAt == this.updatedAt);
}

class DailyFocusRollupsCompanion extends UpdateCompanion<DailyFocusRollup> {
  final Value<String> userId;
  final Value<String> dateUtc;
  final Value<int> plannedFocusSec;
  final Value<int> actualFocusSec;
  final Value<int> netFocusSec;
  final Value<int> windowsStarted;
  final Value<int> windowsCompleted;
  final Value<int> windowsEndedEarly;
  final Value<int> interruptionsCount;
  final Value<int> interruptionsTotalSec;
  final Value<int> interruptionsResumed;
  final Value<int> breaksSuggested;
  final Value<int> breaksCompleted;
  final Value<int> shieldAttemptsCount;
  final Value<String> hourlyInterruptionsJson;
  final Value<String> categoryCountsJson;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const DailyFocusRollupsCompanion({
    this.userId = const Value.absent(),
    this.dateUtc = const Value.absent(),
    this.plannedFocusSec = const Value.absent(),
    this.actualFocusSec = const Value.absent(),
    this.netFocusSec = const Value.absent(),
    this.windowsStarted = const Value.absent(),
    this.windowsCompleted = const Value.absent(),
    this.windowsEndedEarly = const Value.absent(),
    this.interruptionsCount = const Value.absent(),
    this.interruptionsTotalSec = const Value.absent(),
    this.interruptionsResumed = const Value.absent(),
    this.breaksSuggested = const Value.absent(),
    this.breaksCompleted = const Value.absent(),
    this.shieldAttemptsCount = const Value.absent(),
    this.hourlyInterruptionsJson = const Value.absent(),
    this.categoryCountsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyFocusRollupsCompanion.insert({
    required String userId,
    required String dateUtc,
    this.plannedFocusSec = const Value.absent(),
    this.actualFocusSec = const Value.absent(),
    this.netFocusSec = const Value.absent(),
    this.windowsStarted = const Value.absent(),
    this.windowsCompleted = const Value.absent(),
    this.windowsEndedEarly = const Value.absent(),
    this.interruptionsCount = const Value.absent(),
    this.interruptionsTotalSec = const Value.absent(),
    this.interruptionsResumed = const Value.absent(),
    this.breaksSuggested = const Value.absent(),
    this.breaksCompleted = const Value.absent(),
    this.shieldAttemptsCount = const Value.absent(),
    this.hourlyInterruptionsJson = const Value.absent(),
    this.categoryCountsJson = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       dateUtc = Value(dateUtc),
       updatedAt = Value(updatedAt);
  static Insertable<DailyFocusRollup> custom({
    Expression<String>? userId,
    Expression<String>? dateUtc,
    Expression<int>? plannedFocusSec,
    Expression<int>? actualFocusSec,
    Expression<int>? netFocusSec,
    Expression<int>? windowsStarted,
    Expression<int>? windowsCompleted,
    Expression<int>? windowsEndedEarly,
    Expression<int>? interruptionsCount,
    Expression<int>? interruptionsTotalSec,
    Expression<int>? interruptionsResumed,
    Expression<int>? breaksSuggested,
    Expression<int>? breaksCompleted,
    Expression<int>? shieldAttemptsCount,
    Expression<String>? hourlyInterruptionsJson,
    Expression<String>? categoryCountsJson,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (dateUtc != null) 'date_utc': dateUtc,
      if (plannedFocusSec != null) 'planned_focus_sec': plannedFocusSec,
      if (actualFocusSec != null) 'actual_focus_sec': actualFocusSec,
      if (netFocusSec != null) 'net_focus_sec': netFocusSec,
      if (windowsStarted != null) 'windows_started': windowsStarted,
      if (windowsCompleted != null) 'windows_completed': windowsCompleted,
      if (windowsEndedEarly != null) 'windows_ended_early': windowsEndedEarly,
      if (interruptionsCount != null) 'interruptions_count': interruptionsCount,
      if (interruptionsTotalSec != null)
        'interruptions_total_sec': interruptionsTotalSec,
      if (interruptionsResumed != null)
        'interruptions_resumed': interruptionsResumed,
      if (breaksSuggested != null) 'breaks_suggested': breaksSuggested,
      if (breaksCompleted != null) 'breaks_completed': breaksCompleted,
      if (shieldAttemptsCount != null)
        'shield_attempts_count': shieldAttemptsCount,
      if (hourlyInterruptionsJson != null)
        'hourly_interruptions_json': hourlyInterruptionsJson,
      if (categoryCountsJson != null)
        'category_counts_json': categoryCountsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyFocusRollupsCompanion copyWith({
    Value<String>? userId,
    Value<String>? dateUtc,
    Value<int>? plannedFocusSec,
    Value<int>? actualFocusSec,
    Value<int>? netFocusSec,
    Value<int>? windowsStarted,
    Value<int>? windowsCompleted,
    Value<int>? windowsEndedEarly,
    Value<int>? interruptionsCount,
    Value<int>? interruptionsTotalSec,
    Value<int>? interruptionsResumed,
    Value<int>? breaksSuggested,
    Value<int>? breaksCompleted,
    Value<int>? shieldAttemptsCount,
    Value<String>? hourlyInterruptionsJson,
    Value<String>? categoryCountsJson,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return DailyFocusRollupsCompanion(
      userId: userId ?? this.userId,
      dateUtc: dateUtc ?? this.dateUtc,
      plannedFocusSec: plannedFocusSec ?? this.plannedFocusSec,
      actualFocusSec: actualFocusSec ?? this.actualFocusSec,
      netFocusSec: netFocusSec ?? this.netFocusSec,
      windowsStarted: windowsStarted ?? this.windowsStarted,
      windowsCompleted: windowsCompleted ?? this.windowsCompleted,
      windowsEndedEarly: windowsEndedEarly ?? this.windowsEndedEarly,
      interruptionsCount: interruptionsCount ?? this.interruptionsCount,
      interruptionsTotalSec:
          interruptionsTotalSec ?? this.interruptionsTotalSec,
      interruptionsResumed: interruptionsResumed ?? this.interruptionsResumed,
      breaksSuggested: breaksSuggested ?? this.breaksSuggested,
      breaksCompleted: breaksCompleted ?? this.breaksCompleted,
      shieldAttemptsCount: shieldAttemptsCount ?? this.shieldAttemptsCount,
      hourlyInterruptionsJson:
          hourlyInterruptionsJson ?? this.hourlyInterruptionsJson,
      categoryCountsJson: categoryCountsJson ?? this.categoryCountsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (dateUtc.present) {
      map['date_utc'] = Variable<String>(dateUtc.value);
    }
    if (plannedFocusSec.present) {
      map['planned_focus_sec'] = Variable<int>(plannedFocusSec.value);
    }
    if (actualFocusSec.present) {
      map['actual_focus_sec'] = Variable<int>(actualFocusSec.value);
    }
    if (netFocusSec.present) {
      map['net_focus_sec'] = Variable<int>(netFocusSec.value);
    }
    if (windowsStarted.present) {
      map['windows_started'] = Variable<int>(windowsStarted.value);
    }
    if (windowsCompleted.present) {
      map['windows_completed'] = Variable<int>(windowsCompleted.value);
    }
    if (windowsEndedEarly.present) {
      map['windows_ended_early'] = Variable<int>(windowsEndedEarly.value);
    }
    if (interruptionsCount.present) {
      map['interruptions_count'] = Variable<int>(interruptionsCount.value);
    }
    if (interruptionsTotalSec.present) {
      map['interruptions_total_sec'] = Variable<int>(
        interruptionsTotalSec.value,
      );
    }
    if (interruptionsResumed.present) {
      map['interruptions_resumed'] = Variable<int>(interruptionsResumed.value);
    }
    if (breaksSuggested.present) {
      map['breaks_suggested'] = Variable<int>(breaksSuggested.value);
    }
    if (breaksCompleted.present) {
      map['breaks_completed'] = Variable<int>(breaksCompleted.value);
    }
    if (shieldAttemptsCount.present) {
      map['shield_attempts_count'] = Variable<int>(shieldAttemptsCount.value);
    }
    if (hourlyInterruptionsJson.present) {
      map['hourly_interruptions_json'] = Variable<String>(
        hourlyInterruptionsJson.value,
      );
    }
    if (categoryCountsJson.present) {
      map['category_counts_json'] = Variable<String>(categoryCountsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyFocusRollupsCompanion(')
          ..write('userId: $userId, ')
          ..write('dateUtc: $dateUtc, ')
          ..write('plannedFocusSec: $plannedFocusSec, ')
          ..write('actualFocusSec: $actualFocusSec, ')
          ..write('netFocusSec: $netFocusSec, ')
          ..write('windowsStarted: $windowsStarted, ')
          ..write('windowsCompleted: $windowsCompleted, ')
          ..write('windowsEndedEarly: $windowsEndedEarly, ')
          ..write('interruptionsCount: $interruptionsCount, ')
          ..write('interruptionsTotalSec: $interruptionsTotalSec, ')
          ..write('interruptionsResumed: $interruptionsResumed, ')
          ..write('breaksSuggested: $breaksSuggested, ')
          ..write('breaksCompleted: $breaksCompleted, ')
          ..write('shieldAttemptsCount: $shieldAttemptsCount, ')
          ..write('hourlyInterruptionsJson: $hourlyInterruptionsJson, ')
          ..write('categoryCountsJson: $categoryCountsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> clientUpdatedAt = GeneratedColumn<String>(
    'client_updated_at',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    payloadJson,
    clientUpdatedAt,
    status,
    attempts,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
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
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_updated_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String entityType;
  final String entityId;
  final String payloadJson;
  final String clientUpdatedAt;
  final String status;
  final int attempts;
  final String? lastError;
  final String createdAt;
  final String updatedAt;
  const SyncOutboxData({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.payloadJson,
    required this.clientUpdatedAt,
    required this.status,
    required this.attempts,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['client_updated_at'] = Variable<String>(clientUpdatedAt);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      payloadJson: Value(payloadJson),
      clientUpdatedAt: Value(clientUpdatedAt),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      clientUpdatedAt: serializer.fromJson<String>(json['clientUpdatedAt']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'clientUpdatedAt': serializer.toJson<String>(clientUpdatedAt),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  SyncOutboxData copyWith({
    int? id,
    String? entityType,
    String? entityId,
    String? payloadJson,
    String? clientUpdatedAt,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => SyncOutboxData(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    payloadJson: payloadJson ?? this.payloadJson,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    payloadJson,
    clientUpdatedAt,
    status,
    attempts,
    lastError,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.payloadJson == this.payloadJson &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> payloadJson;
  final Value<String> clientUpdatedAt;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityId,
    required String payloadJson,
    required String clientUpdatedAt,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       payloadJson = Value(payloadJson),
       clientUpdatedAt = Value(clientUpdatedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? payloadJson,
    Expression<String>? clientUpdatedAt,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? payloadJson,
    Value<String>? clientUpdatedAt,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payloadJson: payloadJson ?? this.payloadJson,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<String>(clientUpdatedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AudioUploadQueueTable extends AudioUploadQueue
    with TableInfo<$AudioUploadQueueTable, AudioUploadQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioUploadQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _interruptionLogIdMeta = const VerificationMeta(
    'interruptionLogId',
  );
  @override
  late final GeneratedColumn<String> interruptionLogId =
      GeneratedColumn<String>(
        'interruption_log_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    interruptionLogId,
    localFilePath,
    mimeType,
    bytes,
    status,
    attempts,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_upload_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioUploadQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('interruption_log_id')) {
      context.handle(
        _interruptionLogIdMeta,
        interruptionLogId.isAcceptableOrUnknown(
          data['interruption_log_id']!,
          _interruptionLogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interruptionLogIdMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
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
  Set<GeneratedColumn> get $primaryKey => {interruptionLogId};
  @override
  AudioUploadQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioUploadQueueData(
      interruptionLogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}interruption_log_id'],
      )!,
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AudioUploadQueueTable createAlias(String alias) {
    return $AudioUploadQueueTable(attachedDatabase, alias);
  }
}

class AudioUploadQueueData extends DataClass
    implements Insertable<AudioUploadQueueData> {
  final String interruptionLogId;
  final String localFilePath;
  final String mimeType;
  final int bytes;
  final String status;
  final int attempts;
  final String? lastError;
  final String createdAt;
  final String updatedAt;
  const AudioUploadQueueData({
    required this.interruptionLogId,
    required this.localFilePath,
    required this.mimeType,
    required this.bytes,
    required this.status,
    required this.attempts,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['interruption_log_id'] = Variable<String>(interruptionLogId);
    map['local_file_path'] = Variable<String>(localFilePath);
    map['mime_type'] = Variable<String>(mimeType);
    map['bytes'] = Variable<int>(bytes);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AudioUploadQueueCompanion toCompanion(bool nullToAbsent) {
    return AudioUploadQueueCompanion(
      interruptionLogId: Value(interruptionLogId),
      localFilePath: Value(localFilePath),
      mimeType: Value(mimeType),
      bytes: Value(bytes),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AudioUploadQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioUploadQueueData(
      interruptionLogId: serializer.fromJson<String>(json['interruptionLogId']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      bytes: serializer.fromJson<int>(json['bytes']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'interruptionLogId': serializer.toJson<String>(interruptionLogId),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'mimeType': serializer.toJson<String>(mimeType),
      'bytes': serializer.toJson<int>(bytes),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AudioUploadQueueData copyWith({
    String? interruptionLogId,
    String? localFilePath,
    String? mimeType,
    int? bytes,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => AudioUploadQueueData(
    interruptionLogId: interruptionLogId ?? this.interruptionLogId,
    localFilePath: localFilePath ?? this.localFilePath,
    mimeType: mimeType ?? this.mimeType,
    bytes: bytes ?? this.bytes,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AudioUploadQueueData copyWithCompanion(AudioUploadQueueCompanion data) {
    return AudioUploadQueueData(
      interruptionLogId: data.interruptionLogId.present
          ? data.interruptionLogId.value
          : this.interruptionLogId,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioUploadQueueData(')
          ..write('interruptionLogId: $interruptionLogId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('bytes: $bytes, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    interruptionLogId,
    localFilePath,
    mimeType,
    bytes,
    status,
    attempts,
    lastError,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioUploadQueueData &&
          other.interruptionLogId == this.interruptionLogId &&
          other.localFilePath == this.localFilePath &&
          other.mimeType == this.mimeType &&
          other.bytes == this.bytes &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AudioUploadQueueCompanion extends UpdateCompanion<AudioUploadQueueData> {
  final Value<String> interruptionLogId;
  final Value<String> localFilePath;
  final Value<String> mimeType;
  final Value<int> bytes;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AudioUploadQueueCompanion({
    this.interruptionLogId = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.bytes = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioUploadQueueCompanion.insert({
    required String interruptionLogId,
    required String localFilePath,
    required String mimeType,
    required int bytes,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : interruptionLogId = Value(interruptionLogId),
       localFilePath = Value(localFilePath),
       mimeType = Value(mimeType),
       bytes = Value(bytes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AudioUploadQueueData> custom({
    Expression<String>? interruptionLogId,
    Expression<String>? localFilePath,
    Expression<String>? mimeType,
    Expression<int>? bytes,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (interruptionLogId != null) 'interruption_log_id': interruptionLogId,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (bytes != null) 'bytes': bytes,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioUploadQueueCompanion copyWith({
    Value<String>? interruptionLogId,
    Value<String>? localFilePath,
    Value<String>? mimeType,
    Value<int>? bytes,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AudioUploadQueueCompanion(
      interruptionLogId: interruptionLogId ?? this.interruptionLogId,
      localFilePath: localFilePath ?? this.localFilePath,
      mimeType: mimeType ?? this.mimeType,
      bytes: bytes ?? this.bytes,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (interruptionLogId.present) {
      map['interruption_log_id'] = Variable<String>(interruptionLogId.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioUploadQueueCompanion(')
          ..write('interruptionLogId: $interruptionLogId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('bytes: $bytes, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataData> instance, {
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
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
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
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String key;
  final String value;
  const SyncMetadataData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(key: Value(key), value: Value(value));
  }

  factory SyncMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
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

  SyncMetadataData copyWith({String? key, String? value}) =>
      SyncMetadataData(key: key ?? this.key, value: value ?? this.value);
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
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
      (other is SyncMetadataData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SyncMetadataData> custom({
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

  SyncMetadataCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SyncMetadataCompanion(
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
    return (StringBuffer('SyncMetadataCompanion(')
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
  late final $UserRhythmProfilesTable userRhythmProfiles =
      $UserRhythmProfilesTable(this);
  late final $AppBlockRulesTable appBlockRules = $AppBlockRulesTable(this);
  late final $FocusWindowsTable focusWindows = $FocusWindowsTable(this);
  late final $InterruptionLogsTable interruptionLogs = $InterruptionLogsTable(
    this,
  );
  late final $OpenLoopsTable openLoops = $OpenLoopsTable(this);
  late final $BreakSessionsTable breakSessions = $BreakSessionsTable(this);
  late final $CoachingSuggestionsTable coachingSuggestions =
      $CoachingSuggestionsTable(this);
  late final $DailyFocusRollupsTable dailyFocusRollups =
      $DailyFocusRollupsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $AudioUploadQueueTable audioUploadQueue = $AudioUploadQueueTable(
    this,
  );
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userRhythmProfiles,
    appBlockRules,
    focusWindows,
    interruptionLogs,
    openLoops,
    breakSessions,
    coachingSuggestions,
    dailyFocusRollups,
    syncOutbox,
    audioUploadQueue,
    syncMetadata,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'focus_windows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('interruption_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'interruption_logs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('open_loops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'focus_windows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('open_loops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'focus_windows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('open_loops', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'focus_windows',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('break_sessions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UserRhythmProfilesTableCreateCompanionBuilder =
    UserRhythmProfilesCompanion Function({
      required String userId,
      Value<String> peakFocusWindowsJson,
      Value<String> highInterruptionHoursJson,
      Value<String> preferredBlockByLoadJson,
      Value<String?> defaultBlocklistId,
      Value<String> privacyMode,
      Value<int> audioRetentionDays,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$UserRhythmProfilesTableUpdateCompanionBuilder =
    UserRhythmProfilesCompanion Function({
      Value<String> userId,
      Value<String> peakFocusWindowsJson,
      Value<String> highInterruptionHoursJson,
      Value<String> preferredBlockByLoadJson,
      Value<String?> defaultBlocklistId,
      Value<String> privacyMode,
      Value<int> audioRetentionDays,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$UserRhythmProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserRhythmProfilesTable> {
  $$UserRhythmProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peakFocusWindowsJson => $composableBuilder(
    column: $table.peakFocusWindowsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get highInterruptionHoursJson => $composableBuilder(
    column: $table.highInterruptionHoursJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredBlockByLoadJson => $composableBuilder(
    column: $table.preferredBlockByLoadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultBlocklistId => $composableBuilder(
    column: $table.defaultBlocklistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get audioRetentionDays => $composableBuilder(
    column: $table.audioRetentionDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserRhythmProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserRhythmProfilesTable> {
  $$UserRhythmProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peakFocusWindowsJson => $composableBuilder(
    column: $table.peakFocusWindowsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get highInterruptionHoursJson => $composableBuilder(
    column: $table.highInterruptionHoursJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredBlockByLoadJson => $composableBuilder(
    column: $table.preferredBlockByLoadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultBlocklistId => $composableBuilder(
    column: $table.defaultBlocklistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get audioRetentionDays => $composableBuilder(
    column: $table.audioRetentionDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserRhythmProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserRhythmProfilesTable> {
  $$UserRhythmProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get peakFocusWindowsJson => $composableBuilder(
    column: $table.peakFocusWindowsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get highInterruptionHoursJson => $composableBuilder(
    column: $table.highInterruptionHoursJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredBlockByLoadJson => $composableBuilder(
    column: $table.preferredBlockByLoadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultBlocklistId => $composableBuilder(
    column: $table.defaultBlocklistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get audioRetentionDays => $composableBuilder(
    column: $table.audioRetentionDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserRhythmProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserRhythmProfilesTable,
          UserRhythmProfile,
          $$UserRhythmProfilesTableFilterComposer,
          $$UserRhythmProfilesTableOrderingComposer,
          $$UserRhythmProfilesTableAnnotationComposer,
          $$UserRhythmProfilesTableCreateCompanionBuilder,
          $$UserRhythmProfilesTableUpdateCompanionBuilder,
          (
            UserRhythmProfile,
            BaseReferences<
              _$AppDatabase,
              $UserRhythmProfilesTable,
              UserRhythmProfile
            >,
          ),
          UserRhythmProfile,
          PrefetchHooks Function()
        > {
  $$UserRhythmProfilesTableTableManager(
    _$AppDatabase db,
    $UserRhythmProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserRhythmProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserRhythmProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserRhythmProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> peakFocusWindowsJson = const Value.absent(),
                Value<String> highInterruptionHoursJson = const Value.absent(),
                Value<String> preferredBlockByLoadJson = const Value.absent(),
                Value<String?> defaultBlocklistId = const Value.absent(),
                Value<String> privacyMode = const Value.absent(),
                Value<int> audioRetentionDays = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserRhythmProfilesCompanion(
                userId: userId,
                peakFocusWindowsJson: peakFocusWindowsJson,
                highInterruptionHoursJson: highInterruptionHoursJson,
                preferredBlockByLoadJson: preferredBlockByLoadJson,
                defaultBlocklistId: defaultBlocklistId,
                privacyMode: privacyMode,
                audioRetentionDays: audioRetentionDays,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<String> peakFocusWindowsJson = const Value.absent(),
                Value<String> highInterruptionHoursJson = const Value.absent(),
                Value<String> preferredBlockByLoadJson = const Value.absent(),
                Value<String?> defaultBlocklistId = const Value.absent(),
                Value<String> privacyMode = const Value.absent(),
                Value<int> audioRetentionDays = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserRhythmProfilesCompanion.insert(
                userId: userId,
                peakFocusWindowsJson: peakFocusWindowsJson,
                highInterruptionHoursJson: highInterruptionHoursJson,
                preferredBlockByLoadJson: preferredBlockByLoadJson,
                defaultBlocklistId: defaultBlocklistId,
                privacyMode: privacyMode,
                audioRetentionDays: audioRetentionDays,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserRhythmProfilesTable, UserRhythmProfile>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $UserRhythmProfilesTable,
                    UserRhythmProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserRhythmProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserRhythmProfilesTable,
      UserRhythmProfile,
      $$UserRhythmProfilesTableFilterComposer,
      $$UserRhythmProfilesTableOrderingComposer,
      $$UserRhythmProfilesTableAnnotationComposer,
      $$UserRhythmProfilesTableCreateCompanionBuilder,
      $$UserRhythmProfilesTableUpdateCompanionBuilder,
      (
        UserRhythmProfile,
        BaseReferences<
          _$AppDatabase,
          $UserRhythmProfilesTable,
          UserRhythmProfile
        >,
      ),
      UserRhythmProfile,
      PrefetchHooks Function()
    >;
typedef $$AppBlockRulesTableCreateCompanionBuilder =
    AppBlockRulesCompanion Function({
      required String id,
      required String userId,
      required String label,
      required String platform,
      Value<String> platformAppTokensJson,
      required String mode,
      Value<String?> startsAt,
      Value<String?> endsAt,
      Value<bool> keepActiveOnBreak,
      Value<int> shieldAttemptsCount,
      Value<bool> active,
      required String createdAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });
typedef $$AppBlockRulesTableUpdateCompanionBuilder =
    AppBlockRulesCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> label,
      Value<String> platform,
      Value<String> platformAppTokensJson,
      Value<String> mode,
      Value<String?> startsAt,
      Value<String?> endsAt,
      Value<bool> keepActiveOnBreak,
      Value<int> shieldAttemptsCount,
      Value<bool> active,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });

class $$AppBlockRulesTableFilterComposer
    extends Composer<_$AppDatabase, $AppBlockRulesTable> {
  $$AppBlockRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformAppTokensJson => $composableBuilder(
    column: $table.platformAppTokensJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepActiveOnBreak => $composableBuilder(
    column: $table.keepActiveOnBreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppBlockRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppBlockRulesTable> {
  $$AppBlockRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformAppTokensJson => $composableBuilder(
    column: $table.platformAppTokensJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepActiveOnBreak => $composableBuilder(
    column: $table.keepActiveOnBreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppBlockRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppBlockRulesTable> {
  $$AppBlockRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get platformAppTokensJson => $composableBuilder(
    column: $table.platformAppTokensJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<String> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<bool> get keepActiveOnBreak => $composableBuilder(
    column: $table.keepActiveOnBreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$AppBlockRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppBlockRulesTable,
          AppBlockRule,
          $$AppBlockRulesTableFilterComposer,
          $$AppBlockRulesTableOrderingComposer,
          $$AppBlockRulesTableAnnotationComposer,
          $$AppBlockRulesTableCreateCompanionBuilder,
          $$AppBlockRulesTableUpdateCompanionBuilder,
          (
            AppBlockRule,
            BaseReferences<_$AppDatabase, $AppBlockRulesTable, AppBlockRule>,
          ),
          AppBlockRule,
          PrefetchHooks Function()
        > {
  $$AppBlockRulesTableTableManager(_$AppDatabase db, $AppBlockRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppBlockRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppBlockRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppBlockRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> platformAppTokensJson = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> startsAt = const Value.absent(),
                Value<String?> endsAt = const Value.absent(),
                Value<bool> keepActiveOnBreak = const Value.absent(),
                Value<int> shieldAttemptsCount = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppBlockRulesCompanion(
                id: id,
                userId: userId,
                label: label,
                platform: platform,
                platformAppTokensJson: platformAppTokensJson,
                mode: mode,
                startsAt: startsAt,
                endsAt: endsAt,
                keepActiveOnBreak: keepActiveOnBreak,
                shieldAttemptsCount: shieldAttemptsCount,
                active: active,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String label,
                required String platform,
                Value<String> platformAppTokensJson = const Value.absent(),
                required String mode,
                Value<String?> startsAt = const Value.absent(),
                Value<String?> endsAt = const Value.absent(),
                Value<bool> keepActiveOnBreak = const Value.absent(),
                Value<int> shieldAttemptsCount = const Value.absent(),
                Value<bool> active = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppBlockRulesCompanion.insert(
                id: id,
                userId: userId,
                label: label,
                platform: platform,
                platformAppTokensJson: platformAppTokensJson,
                mode: mode,
                startsAt: startsAt,
                endsAt: endsAt,
                keepActiveOnBreak: keepActiveOnBreak,
                shieldAttemptsCount: shieldAttemptsCount,
                active: active,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppBlockRulesTable, AppBlockRule>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppBlockRulesTable,
                    AppBlockRule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppBlockRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppBlockRulesTable,
      AppBlockRule,
      $$AppBlockRulesTableFilterComposer,
      $$AppBlockRulesTableOrderingComposer,
      $$AppBlockRulesTableAnnotationComposer,
      $$AppBlockRulesTableCreateCompanionBuilder,
      $$AppBlockRulesTableUpdateCompanionBuilder,
      (
        AppBlockRule,
        BaseReferences<_$AppDatabase, $AppBlockRulesTable, AppBlockRule>,
      ),
      AppBlockRule,
      PrefetchHooks Function()
    >;
typedef $$FocusWindowsTableCreateCompanionBuilder =
    FocusWindowsCompanion Function({
      required String id,
      required String userId,
      required String taskTitle,
      Value<String?> reentryAnchor,
      required String cognitiveLoad,
      required String energyLevel,
      required int suggestedFocusSec,
      Value<int> suggestedBreakSec,
      Value<int> actualFocusSec,
      Value<bool> blocklistEnabled,
      Value<String> selectedAppRuleIdsJson,
      Value<String> status,
      Value<String?> drainRating,
      required String startedAt,
      Value<String?> endedAt,
      Value<String?> aiSuggestedObjective,
      Value<int?> aiSuggestedFocusSec,
      Value<int?> aiSuggestedBreakSec,
      Value<bool> conflictWarningShown,
      Value<String?> syncedAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$FocusWindowsTableUpdateCompanionBuilder =
    FocusWindowsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> taskTitle,
      Value<String?> reentryAnchor,
      Value<String> cognitiveLoad,
      Value<String> energyLevel,
      Value<int> suggestedFocusSec,
      Value<int> suggestedBreakSec,
      Value<int> actualFocusSec,
      Value<bool> blocklistEnabled,
      Value<String> selectedAppRuleIdsJson,
      Value<String> status,
      Value<String?> drainRating,
      Value<String> startedAt,
      Value<String?> endedAt,
      Value<String?> aiSuggestedObjective,
      Value<int?> aiSuggestedFocusSec,
      Value<int?> aiSuggestedBreakSec,
      Value<bool> conflictWarningShown,
      Value<String?> syncedAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$FocusWindowsTableReferences
    extends BaseReferences<_$AppDatabase, $FocusWindowsTable, FocusWindow> {
  $$FocusWindowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$InterruptionLogsTable, List<InterruptionLog>>
  _interruptionLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.interruptionLogs,
    aliasName: 'focus_windows__id__interruption_logs__focus_window_id',
  );

  $$InterruptionLogsTableProcessedTableManager get interruptionLogsRefs {
    final manager = $$InterruptionLogsTableTableManager(
      $_db,
      $_db.interruptionLogs,
    ).filter((f) => f.focusWindowId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _interruptionLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BreakSessionsTable, List<BreakSession>>
  _breakSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.breakSessions,
    aliasName: 'focus_windows__id__break_sessions__focus_window_id',
  );

  $$BreakSessionsTableProcessedTableManager get breakSessionsRefs {
    final manager = $$BreakSessionsTableTableManager(
      $_db,
      $_db.breakSessions,
    ).filter((f) => f.focusWindowId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_breakSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FocusWindowsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusWindowsTable> {
  $$FocusWindowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reentryAnchor => $composableBuilder(
    column: $table.reentryAnchor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cognitiveLoad => $composableBuilder(
    column: $table.cognitiveLoad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get suggestedFocusSec => $composableBuilder(
    column: $table.suggestedFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get suggestedBreakSec => $composableBuilder(
    column: $table.suggestedBreakSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blocklistEnabled => $composableBuilder(
    column: $table.blocklistEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedAppRuleIdsJson => $composableBuilder(
    column: $table.selectedAppRuleIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drainRating => $composableBuilder(
    column: $table.drainRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiSuggestedObjective => $composableBuilder(
    column: $table.aiSuggestedObjective,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aiSuggestedFocusSec => $composableBuilder(
    column: $table.aiSuggestedFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aiSuggestedBreakSec => $composableBuilder(
    column: $table.aiSuggestedBreakSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get conflictWarningShown => $composableBuilder(
    column: $table.conflictWarningShown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> interruptionLogsRefs(
    Expression<bool> Function($$InterruptionLogsTableFilterComposer f) f,
  ) {
    final $$InterruptionLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.interruptionLogs,
      getReferencedColumn: (t) => t.focusWindowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterruptionLogsTableFilterComposer(
            $db: $db,
            $table: $db.interruptionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> breakSessionsRefs(
    Expression<bool> Function($$BreakSessionsTableFilterComposer f) f,
  ) {
    final $$BreakSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.breakSessions,
      getReferencedColumn: (t) => t.focusWindowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreakSessionsTableFilterComposer(
            $db: $db,
            $table: $db.breakSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusWindowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusWindowsTable> {
  $$FocusWindowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskTitle => $composableBuilder(
    column: $table.taskTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reentryAnchor => $composableBuilder(
    column: $table.reentryAnchor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cognitiveLoad => $composableBuilder(
    column: $table.cognitiveLoad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get suggestedFocusSec => $composableBuilder(
    column: $table.suggestedFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get suggestedBreakSec => $composableBuilder(
    column: $table.suggestedBreakSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blocklistEnabled => $composableBuilder(
    column: $table.blocklistEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedAppRuleIdsJson => $composableBuilder(
    column: $table.selectedAppRuleIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drainRating => $composableBuilder(
    column: $table.drainRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiSuggestedObjective => $composableBuilder(
    column: $table.aiSuggestedObjective,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aiSuggestedFocusSec => $composableBuilder(
    column: $table.aiSuggestedFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aiSuggestedBreakSec => $composableBuilder(
    column: $table.aiSuggestedBreakSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get conflictWarningShown => $composableBuilder(
    column: $table.conflictWarningShown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusWindowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusWindowsTable> {
  $$FocusWindowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get taskTitle =>
      $composableBuilder(column: $table.taskTitle, builder: (column) => column);

  GeneratedColumn<String> get reentryAnchor => $composableBuilder(
    column: $table.reentryAnchor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cognitiveLoad => $composableBuilder(
    column: $table.cognitiveLoad,
    builder: (column) => column,
  );

  GeneratedColumn<String> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get suggestedFocusSec => $composableBuilder(
    column: $table.suggestedFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get suggestedBreakSec => $composableBuilder(
    column: $table.suggestedBreakSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blocklistEnabled => $composableBuilder(
    column: $table.blocklistEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedAppRuleIdsJson => $composableBuilder(
    column: $table.selectedAppRuleIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get drainRating => $composableBuilder(
    column: $table.drainRating,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get aiSuggestedObjective => $composableBuilder(
    column: $table.aiSuggestedObjective,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aiSuggestedFocusSec => $composableBuilder(
    column: $table.aiSuggestedFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aiSuggestedBreakSec => $composableBuilder(
    column: $table.aiSuggestedBreakSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get conflictWarningShown => $composableBuilder(
    column: $table.conflictWarningShown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> interruptionLogsRefs<T extends Object>(
    Expression<T> Function($$InterruptionLogsTableAnnotationComposer a) f,
  ) {
    final $$InterruptionLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.interruptionLogs,
      getReferencedColumn: (t) => t.focusWindowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterruptionLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.interruptionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> breakSessionsRefs<T extends Object>(
    Expression<T> Function($$BreakSessionsTableAnnotationComposer a) f,
  ) {
    final $$BreakSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.breakSessions,
      getReferencedColumn: (t) => t.focusWindowId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BreakSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.breakSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FocusWindowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusWindowsTable,
          FocusWindow,
          $$FocusWindowsTableFilterComposer,
          $$FocusWindowsTableOrderingComposer,
          $$FocusWindowsTableAnnotationComposer,
          $$FocusWindowsTableCreateCompanionBuilder,
          $$FocusWindowsTableUpdateCompanionBuilder,
          (FocusWindow, $$FocusWindowsTableReferences),
          FocusWindow,
          PrefetchHooks Function({
            bool interruptionLogsRefs,
            bool breakSessionsRefs,
          })
        > {
  $$FocusWindowsTableTableManager(_$AppDatabase db, $FocusWindowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusWindowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusWindowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusWindowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> taskTitle = const Value.absent(),
                Value<String?> reentryAnchor = const Value.absent(),
                Value<String> cognitiveLoad = const Value.absent(),
                Value<String> energyLevel = const Value.absent(),
                Value<int> suggestedFocusSec = const Value.absent(),
                Value<int> suggestedBreakSec = const Value.absent(),
                Value<int> actualFocusSec = const Value.absent(),
                Value<bool> blocklistEnabled = const Value.absent(),
                Value<String> selectedAppRuleIdsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> drainRating = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String?> endedAt = const Value.absent(),
                Value<String?> aiSuggestedObjective = const Value.absent(),
                Value<int?> aiSuggestedFocusSec = const Value.absent(),
                Value<int?> aiSuggestedBreakSec = const Value.absent(),
                Value<bool> conflictWarningShown = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusWindowsCompanion(
                id: id,
                userId: userId,
                taskTitle: taskTitle,
                reentryAnchor: reentryAnchor,
                cognitiveLoad: cognitiveLoad,
                energyLevel: energyLevel,
                suggestedFocusSec: suggestedFocusSec,
                suggestedBreakSec: suggestedBreakSec,
                actualFocusSec: actualFocusSec,
                blocklistEnabled: blocklistEnabled,
                selectedAppRuleIdsJson: selectedAppRuleIdsJson,
                status: status,
                drainRating: drainRating,
                startedAt: startedAt,
                endedAt: endedAt,
                aiSuggestedObjective: aiSuggestedObjective,
                aiSuggestedFocusSec: aiSuggestedFocusSec,
                aiSuggestedBreakSec: aiSuggestedBreakSec,
                conflictWarningShown: conflictWarningShown,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String taskTitle,
                Value<String?> reentryAnchor = const Value.absent(),
                required String cognitiveLoad,
                required String energyLevel,
                required int suggestedFocusSec,
                Value<int> suggestedBreakSec = const Value.absent(),
                Value<int> actualFocusSec = const Value.absent(),
                Value<bool> blocklistEnabled = const Value.absent(),
                Value<String> selectedAppRuleIdsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> drainRating = const Value.absent(),
                required String startedAt,
                Value<String?> endedAt = const Value.absent(),
                Value<String?> aiSuggestedObjective = const Value.absent(),
                Value<int?> aiSuggestedFocusSec = const Value.absent(),
                Value<int?> aiSuggestedBreakSec = const Value.absent(),
                Value<bool> conflictWarningShown = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusWindowsCompanion.insert(
                id: id,
                userId: userId,
                taskTitle: taskTitle,
                reentryAnchor: reentryAnchor,
                cognitiveLoad: cognitiveLoad,
                energyLevel: energyLevel,
                suggestedFocusSec: suggestedFocusSec,
                suggestedBreakSec: suggestedBreakSec,
                actualFocusSec: actualFocusSec,
                blocklistEnabled: blocklistEnabled,
                selectedAppRuleIdsJson: selectedAppRuleIdsJson,
                status: status,
                drainRating: drainRating,
                startedAt: startedAt,
                endedAt: endedAt,
                aiSuggestedObjective: aiSuggestedObjective,
                aiSuggestedFocusSec: aiSuggestedFocusSec,
                aiSuggestedBreakSec: aiSuggestedBreakSec,
                conflictWarningShown: conflictWarningShown,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FocusWindowsTable, FocusWindow>(table),
                  $$FocusWindowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({interruptionLogsRefs = false, breakSessionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (interruptionLogsRefs) db.interruptionLogs,
                    if (breakSessionsRefs) db.breakSessions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (interruptionLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          FocusWindow,
                          $FocusWindowsTable,
                          InterruptionLog,
                          $InterruptionLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FocusWindowsTableReferences
                              ._interruptionLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FocusWindowsTableReferences(
                                db,
                                table,
                                p0,
                              ).interruptionLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'focus_window_id',
                          typedResults: items,
                        ),
                      if (breakSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          FocusWindow,
                          $FocusWindowsTable,
                          BreakSession,
                          $BreakSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FocusWindowsTableReferences
                              ._breakSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FocusWindowsTableReferences(
                                db,
                                table,
                                p0,
                              ).breakSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'focus_window_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FocusWindowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusWindowsTable,
      FocusWindow,
      $$FocusWindowsTableFilterComposer,
      $$FocusWindowsTableOrderingComposer,
      $$FocusWindowsTableAnnotationComposer,
      $$FocusWindowsTableCreateCompanionBuilder,
      $$FocusWindowsTableUpdateCompanionBuilder,
      (FocusWindow, $$FocusWindowsTableReferences),
      FocusWindow,
      PrefetchHooks Function({
        bool interruptionLogsRefs,
        bool breakSessionsRefs,
      })
    >;
typedef $$InterruptionLogsTableCreateCompanionBuilder =
    InterruptionLogsCompanion Function({
      required String id,
      required String focusWindowId,
      required String userId,
      Value<String?> audioR2Key,
      Value<String?> transcript,
      Value<String?> category,
      Value<int> durationSec,
      Value<bool> resumedSession,
      required String createdAt,
      Value<String?> aiCategory,
      Value<String?> aiSummary,
      Value<String> aiExtractedTodosJson,
      Value<String?> aiReentryBrief,
      Value<String?> syncedAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$InterruptionLogsTableUpdateCompanionBuilder =
    InterruptionLogsCompanion Function({
      Value<String> id,
      Value<String> focusWindowId,
      Value<String> userId,
      Value<String?> audioR2Key,
      Value<String?> transcript,
      Value<String?> category,
      Value<int> durationSec,
      Value<bool> resumedSession,
      Value<String> createdAt,
      Value<String?> aiCategory,
      Value<String?> aiSummary,
      Value<String> aiExtractedTodosJson,
      Value<String?> aiReentryBrief,
      Value<String?> syncedAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$InterruptionLogsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InterruptionLogsTable, InterruptionLog> {
  $$InterruptionLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FocusWindowsTable _focusWindowIdTable(_$AppDatabase db) => db
      .focusWindows
      .createAlias('interruption_logs__focus_window_id__focus_windows__id');

  $$FocusWindowsTableProcessedTableManager get focusWindowId {
    final $_column = $_itemColumn<String>('focus_window_id')!;

    final manager = $$FocusWindowsTableTableManager(
      $_db,
      $_db.focusWindows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_focusWindowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OpenLoopsTable, List<OpenLoop>>
  _openLoopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.openLoops,
    aliasName: 'interruption_logs__id__open_loops__interruption_log_id',
  );

  $$OpenLoopsTableProcessedTableManager get openLoopsRefs {
    final manager = $$OpenLoopsTableTableManager($_db, $_db.openLoops).filter(
      (f) => f.interruptionLogId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_openLoopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InterruptionLogsTableFilterComposer
    extends Composer<_$AppDatabase, $InterruptionLogsTable> {
  $$InterruptionLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioR2Key => $composableBuilder(
    column: $table.audioR2Key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resumedSession => $composableBuilder(
    column: $table.resumedSession,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiCategory => $composableBuilder(
    column: $table.aiCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiSummary => $composableBuilder(
    column: $table.aiSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiExtractedTodosJson => $composableBuilder(
    column: $table.aiExtractedTodosJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiReentryBrief => $composableBuilder(
    column: $table.aiReentryBrief,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FocusWindowsTableFilterComposer get focusWindowId {
    final $$FocusWindowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableFilterComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> openLoopsRefs(
    Expression<bool> Function($$OpenLoopsTableFilterComposer f) f,
  ) {
    final $$OpenLoopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.openLoops,
      getReferencedColumn: (t) => t.interruptionLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpenLoopsTableFilterComposer(
            $db: $db,
            $table: $db.openLoops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterruptionLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $InterruptionLogsTable> {
  $$InterruptionLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioR2Key => $composableBuilder(
    column: $table.audioR2Key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resumedSession => $composableBuilder(
    column: $table.resumedSession,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiCategory => $composableBuilder(
    column: $table.aiCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiSummary => $composableBuilder(
    column: $table.aiSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiExtractedTodosJson => $composableBuilder(
    column: $table.aiExtractedTodosJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiReentryBrief => $composableBuilder(
    column: $table.aiReentryBrief,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FocusWindowsTableOrderingComposer get focusWindowId {
    final $$FocusWindowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableOrderingComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InterruptionLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InterruptionLogsTable> {
  $$InterruptionLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get audioR2Key => $composableBuilder(
    column: $table.audioR2Key,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get resumedSession => $composableBuilder(
    column: $table.resumedSession,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get aiCategory => $composableBuilder(
    column: $table.aiCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiSummary =>
      $composableBuilder(column: $table.aiSummary, builder: (column) => column);

  GeneratedColumn<String> get aiExtractedTodosJson => $composableBuilder(
    column: $table.aiExtractedTodosJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiReentryBrief => $composableBuilder(
    column: $table.aiReentryBrief,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$FocusWindowsTableAnnotationComposer get focusWindowId {
    final $$FocusWindowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableAnnotationComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> openLoopsRefs<T extends Object>(
    Expression<T> Function($$OpenLoopsTableAnnotationComposer a) f,
  ) {
    final $$OpenLoopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.openLoops,
      getReferencedColumn: (t) => t.interruptionLogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpenLoopsTableAnnotationComposer(
            $db: $db,
            $table: $db.openLoops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InterruptionLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InterruptionLogsTable,
          InterruptionLog,
          $$InterruptionLogsTableFilterComposer,
          $$InterruptionLogsTableOrderingComposer,
          $$InterruptionLogsTableAnnotationComposer,
          $$InterruptionLogsTableCreateCompanionBuilder,
          $$InterruptionLogsTableUpdateCompanionBuilder,
          (InterruptionLog, $$InterruptionLogsTableReferences),
          InterruptionLog,
          PrefetchHooks Function({bool focusWindowId, bool openLoopsRefs})
        > {
  $$InterruptionLogsTableTableManager(
    _$AppDatabase db,
    $InterruptionLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InterruptionLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InterruptionLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InterruptionLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> focusWindowId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> audioR2Key = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<bool> resumedSession = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> aiCategory = const Value.absent(),
                Value<String?> aiSummary = const Value.absent(),
                Value<String> aiExtractedTodosJson = const Value.absent(),
                Value<String?> aiReentryBrief = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterruptionLogsCompanion(
                id: id,
                focusWindowId: focusWindowId,
                userId: userId,
                audioR2Key: audioR2Key,
                transcript: transcript,
                category: category,
                durationSec: durationSec,
                resumedSession: resumedSession,
                createdAt: createdAt,
                aiCategory: aiCategory,
                aiSummary: aiSummary,
                aiExtractedTodosJson: aiExtractedTodosJson,
                aiReentryBrief: aiReentryBrief,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String focusWindowId,
                required String userId,
                Value<String?> audioR2Key = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<bool> resumedSession = const Value.absent(),
                required String createdAt,
                Value<String?> aiCategory = const Value.absent(),
                Value<String?> aiSummary = const Value.absent(),
                Value<String> aiExtractedTodosJson = const Value.absent(),
                Value<String?> aiReentryBrief = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InterruptionLogsCompanion.insert(
                id: id,
                focusWindowId: focusWindowId,
                userId: userId,
                audioR2Key: audioR2Key,
                transcript: transcript,
                category: category,
                durationSec: durationSec,
                resumedSession: resumedSession,
                createdAt: createdAt,
                aiCategory: aiCategory,
                aiSummary: aiSummary,
                aiExtractedTodosJson: aiExtractedTodosJson,
                aiReentryBrief: aiReentryBrief,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InterruptionLogsTable, InterruptionLog>(table),
                  $$InterruptionLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({focusWindowId = false, openLoopsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (openLoopsRefs) db.openLoops],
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
                        if (focusWindowId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.focusWindowId,
                            referencedTable: $$InterruptionLogsTableReferences
                                ._focusWindowIdTable(db),
                            referencedColumn: $$InterruptionLogsTableReferences
                                ._focusWindowIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (openLoopsRefs)
                        await $_getPrefetchedDataByColumns<
                          InterruptionLog,
                          $InterruptionLogsTable,
                          OpenLoop,
                          $OpenLoopsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InterruptionLogsTableReferences
                              ._openLoopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InterruptionLogsTableReferences(
                                db,
                                table,
                                p0,
                              ).openLoopsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'interruption_log_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InterruptionLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InterruptionLogsTable,
      InterruptionLog,
      $$InterruptionLogsTableFilterComposer,
      $$InterruptionLogsTableOrderingComposer,
      $$InterruptionLogsTableAnnotationComposer,
      $$InterruptionLogsTableCreateCompanionBuilder,
      $$InterruptionLogsTableUpdateCompanionBuilder,
      (InterruptionLog, $$InterruptionLogsTableReferences),
      InterruptionLog,
      PrefetchHooks Function({bool focusWindowId, bool openLoopsRefs})
    >;
typedef $$OpenLoopsTableCreateCompanionBuilder = OpenLoopsCompanion Function({
  required String id,
  required String userId,
  required String interruptionLogId,
  required String focusWindowId,
  required String title,
  Value<String?> dueHint,
  Value<String> status,
  Value<String?> scheduledWindowId,
  required String createdAt,
  required String updatedAt,
  Value<String?> deletedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});
typedef $$OpenLoopsTableUpdateCompanionBuilder = OpenLoopsCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> interruptionLogId,
  Value<String> focusWindowId,
  Value<String> title,
  Value<String?> dueHint,
  Value<String> status,
  Value<String?> scheduledWindowId,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> deletedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});

final class $$OpenLoopsTableReferences
    extends BaseReferences<_$AppDatabase, $OpenLoopsTable, OpenLoop> {
  $$OpenLoopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InterruptionLogsTable _interruptionLogIdTable(_$AppDatabase db) => db
      .interruptionLogs
      .createAlias('open_loops__interruption_log_id__interruption_logs__id');

  $$InterruptionLogsTableProcessedTableManager get interruptionLogId {
    final $_column = $_itemColumn<String>('interruption_log_id')!;

    final manager = $$InterruptionLogsTableTableManager(
      $_db,
      $_db.interruptionLogs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_interruptionLogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FocusWindowsTable _focusWindowIdTable(_$AppDatabase db) => db
      .focusWindows
      .createAlias('open_loops__focus_window_id__focus_windows__id');

  $$FocusWindowsTableProcessedTableManager get focusWindowId {
    final $_column = $_itemColumn<String>('focus_window_id')!;

    final manager = $$FocusWindowsTableTableManager(
      $_db,
      $_db.focusWindows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_focusWindowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FocusWindowsTable _scheduledWindowIdTable(_$AppDatabase db) => db
      .focusWindows
      .createAlias('open_loops__scheduled_window_id__focus_windows__id');

  $$FocusWindowsTableProcessedTableManager? get scheduledWindowId {
    final $_column = $_itemColumn<String>('scheduled_window_id');
    if ($_column == null) return null;
    final manager = $$FocusWindowsTableTableManager(
      $_db,
      $_db.focusWindows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduledWindowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OpenLoopsTableFilterComposer
    extends Composer<_$AppDatabase, $OpenLoopsTable> {
  $$OpenLoopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueHint => $composableBuilder(
    column: $table.dueHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InterruptionLogsTableFilterComposer get interruptionLogId {
    final $$InterruptionLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interruptionLogId,
      referencedTable: $db.interruptionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterruptionLogsTableFilterComposer(
            $db: $db,
            $table: $db.interruptionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableFilterComposer get focusWindowId {
    final $$FocusWindowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableFilterComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableFilterComposer get scheduledWindowId {
    final $$FocusWindowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduledWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableFilterComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpenLoopsTableOrderingComposer
    extends Composer<_$AppDatabase, $OpenLoopsTable> {
  $$OpenLoopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueHint => $composableBuilder(
    column: $table.dueHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InterruptionLogsTableOrderingComposer get interruptionLogId {
    final $$InterruptionLogsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interruptionLogId,
      referencedTable: $db.interruptionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterruptionLogsTableOrderingComposer(
            $db: $db,
            $table: $db.interruptionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableOrderingComposer get focusWindowId {
    final $$FocusWindowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableOrderingComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableOrderingComposer get scheduledWindowId {
    final $$FocusWindowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduledWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableOrderingComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpenLoopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OpenLoopsTable> {
  $$OpenLoopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get dueHint =>
      $composableBuilder(column: $table.dueHint, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  $$InterruptionLogsTableAnnotationComposer get interruptionLogId {
    final $$InterruptionLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.interruptionLogId,
      referencedTable: $db.interruptionLogs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InterruptionLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.interruptionLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableAnnotationComposer get focusWindowId {
    final $$FocusWindowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableAnnotationComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FocusWindowsTableAnnotationComposer get scheduledWindowId {
    final $$FocusWindowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduledWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableAnnotationComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpenLoopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OpenLoopsTable,
          OpenLoop,
          $$OpenLoopsTableFilterComposer,
          $$OpenLoopsTableOrderingComposer,
          $$OpenLoopsTableAnnotationComposer,
          $$OpenLoopsTableCreateCompanionBuilder,
          $$OpenLoopsTableUpdateCompanionBuilder,
          (OpenLoop, $$OpenLoopsTableReferences),
          OpenLoop,
          PrefetchHooks Function({
            bool interruptionLogId,
            bool focusWindowId,
            bool scheduledWindowId,
          })
        > {
  $$OpenLoopsTableTableManager(_$AppDatabase db, $OpenLoopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpenLoopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpenLoopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpenLoopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> interruptionLogId = const Value.absent(),
                Value<String> focusWindowId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> dueHint = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> scheduledWindowId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpenLoopsCompanion(
                id: id,
                userId: userId,
                interruptionLogId: interruptionLogId,
                focusWindowId: focusWindowId,
                title: title,
                dueHint: dueHint,
                status: status,
                scheduledWindowId: scheduledWindowId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String interruptionLogId,
                required String focusWindowId,
                required String title,
                Value<String?> dueHint = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> scheduledWindowId = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpenLoopsCompanion.insert(
                id: id,
                userId: userId,
                interruptionLogId: interruptionLogId,
                focusWindowId: focusWindowId,
                title: title,
                dueHint: dueHint,
                status: status,
                scheduledWindowId: scheduledWindowId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OpenLoopsTable, OpenLoop>(table),
                  $$OpenLoopsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                interruptionLogId = false,
                focusWindowId = false,
                scheduledWindowId = false,
              }) {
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
                        if (interruptionLogId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.interruptionLogId,
                            referencedTable: $$OpenLoopsTableReferences
                                ._interruptionLogIdTable(db),
                            referencedColumn: $$OpenLoopsTableReferences
                                ._interruptionLogIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (focusWindowId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.focusWindowId,
                            referencedTable: $$OpenLoopsTableReferences
                                ._focusWindowIdTable(db),
                            referencedColumn: $$OpenLoopsTableReferences
                                ._focusWindowIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (scheduledWindowId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.scheduledWindowId,
                            referencedTable: $$OpenLoopsTableReferences
                                ._scheduledWindowIdTable(db),
                            referencedColumn: $$OpenLoopsTableReferences
                                ._scheduledWindowIdTable(db)
                                .id,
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

typedef $$OpenLoopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OpenLoopsTable,
      OpenLoop,
      $$OpenLoopsTableFilterComposer,
      $$OpenLoopsTableOrderingComposer,
      $$OpenLoopsTableAnnotationComposer,
      $$OpenLoopsTableCreateCompanionBuilder,
      $$OpenLoopsTableUpdateCompanionBuilder,
      (OpenLoop, $$OpenLoopsTableReferences),
      OpenLoop,
      PrefetchHooks Function({
        bool interruptionLogId,
        bool focusWindowId,
        bool scheduledWindowId,
      })
    >;
typedef $$BreakSessionsTableCreateCompanionBuilder =
    BreakSessionsCompanion Function({
      required String id,
      required String focusWindowId,
      required String userId,
      required int suggestedSec,
      Value<int> actualSec,
      Value<String?> promptSelected,
      Value<bool> completed,
      required String startedAt,
      Value<String?> endedAt,
      Value<String?> syncedAt,
      required String updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$BreakSessionsTableUpdateCompanionBuilder =
    BreakSessionsCompanion Function({
      Value<String> id,
      Value<String> focusWindowId,
      Value<String> userId,
      Value<int> suggestedSec,
      Value<int> actualSec,
      Value<String?> promptSelected,
      Value<bool> completed,
      Value<String> startedAt,
      Value<String?> endedAt,
      Value<String?> syncedAt,
      Value<String> updatedAt,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

final class $$BreakSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $BreakSessionsTable, BreakSession> {
  $$BreakSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FocusWindowsTable _focusWindowIdTable(_$AppDatabase db) => db
      .focusWindows
      .createAlias('break_sessions__focus_window_id__focus_windows__id');

  $$FocusWindowsTableProcessedTableManager get focusWindowId {
    final $_column = $_itemColumn<String>('focus_window_id')!;

    final manager = $$FocusWindowsTableTableManager(
      $_db,
      $_db.focusWindows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_focusWindowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BreakSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $BreakSessionsTable> {
  $$BreakSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get suggestedSec => $composableBuilder(
    column: $table.suggestedSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualSec => $composableBuilder(
    column: $table.actualSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptSelected => $composableBuilder(
    column: $table.promptSelected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FocusWindowsTableFilterComposer get focusWindowId {
    final $$FocusWindowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableFilterComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BreakSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BreakSessionsTable> {
  $$BreakSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get suggestedSec => $composableBuilder(
    column: $table.suggestedSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualSec => $composableBuilder(
    column: $table.actualSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptSelected => $composableBuilder(
    column: $table.promptSelected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FocusWindowsTableOrderingComposer get focusWindowId {
    final $$FocusWindowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableOrderingComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BreakSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreakSessionsTable> {
  $$BreakSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get suggestedSec => $composableBuilder(
    column: $table.suggestedSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualSec =>
      $composableBuilder(column: $table.actualSec, builder: (column) => column);

  GeneratedColumn<String> get promptSelected => $composableBuilder(
    column: $table.promptSelected,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$FocusWindowsTableAnnotationComposer get focusWindowId {
    final $$FocusWindowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.focusWindowId,
      referencedTable: $db.focusWindows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FocusWindowsTableAnnotationComposer(
            $db: $db,
            $table: $db.focusWindows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BreakSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreakSessionsTable,
          BreakSession,
          $$BreakSessionsTableFilterComposer,
          $$BreakSessionsTableOrderingComposer,
          $$BreakSessionsTableAnnotationComposer,
          $$BreakSessionsTableCreateCompanionBuilder,
          $$BreakSessionsTableUpdateCompanionBuilder,
          (BreakSession, $$BreakSessionsTableReferences),
          BreakSession,
          PrefetchHooks Function({bool focusWindowId})
        > {
  $$BreakSessionsTableTableManager(_$AppDatabase db, $BreakSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreakSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreakSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreakSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> focusWindowId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> suggestedSec = const Value.absent(),
                Value<int> actualSec = const Value.absent(),
                Value<String?> promptSelected = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String?> endedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreakSessionsCompanion(
                id: id,
                focusWindowId: focusWindowId,
                userId: userId,
                suggestedSec: suggestedSec,
                actualSec: actualSec,
                promptSelected: promptSelected,
                completed: completed,
                startedAt: startedAt,
                endedAt: endedAt,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String focusWindowId,
                required String userId,
                required int suggestedSec,
                Value<int> actualSec = const Value.absent(),
                Value<String?> promptSelected = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                required String startedAt,
                Value<String?> endedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                required String updatedAt,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreakSessionsCompanion.insert(
                id: id,
                focusWindowId: focusWindowId,
                userId: userId,
                suggestedSec: suggestedSec,
                actualSec: actualSec,
                promptSelected: promptSelected,
                completed: completed,
                startedAt: startedAt,
                endedAt: endedAt,
                syncedAt: syncedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreakSessionsTable, BreakSession>(table),
                  $$BreakSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({focusWindowId = false}) {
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
                    if (focusWindowId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.focusWindowId,
                        referencedTable: $$BreakSessionsTableReferences
                            ._focusWindowIdTable(db),
                        referencedColumn: $$BreakSessionsTableReferences
                            ._focusWindowIdTable(db)
                            .id,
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

typedef $$BreakSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreakSessionsTable,
      BreakSession,
      $$BreakSessionsTableFilterComposer,
      $$BreakSessionsTableOrderingComposer,
      $$BreakSessionsTableAnnotationComposer,
      $$BreakSessionsTableCreateCompanionBuilder,
      $$BreakSessionsTableUpdateCompanionBuilder,
      (BreakSession, $$BreakSessionsTableReferences),
      BreakSession,
      PrefetchHooks Function({bool focusWindowId})
    >;
typedef $$CoachingSuggestionsTableCreateCompanionBuilder =
    CoachingSuggestionsCompanion Function({
      required String id,
      required String userId,
      required String periodStart,
      required String periodEnd,
      required String suggestionType,
      required String title,
      required String description,
      Value<String> rationaleMetricsJson,
      Value<String> recommendedActionJson,
      Value<String> status,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$CoachingSuggestionsTableUpdateCompanionBuilder =
    CoachingSuggestionsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> periodStart,
      Value<String> periodEnd,
      Value<String> suggestionType,
      Value<String> title,
      Value<String> description,
      Value<String> rationaleMetricsJson,
      Value<String> recommendedActionJson,
      Value<String> status,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$CoachingSuggestionsTableFilterComposer
    extends Composer<_$AppDatabase, $CoachingSuggestionsTable> {
  $$CoachingSuggestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestionType => $composableBuilder(
    column: $table.suggestionType,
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

  ColumnFilters<String> get rationaleMetricsJson => $composableBuilder(
    column: $table.rationaleMetricsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendedActionJson => $composableBuilder(
    column: $table.recommendedActionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CoachingSuggestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CoachingSuggestionsTable> {
  $$CoachingSuggestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestionType => $composableBuilder(
    column: $table.suggestionType,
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

  ColumnOrderings<String> get rationaleMetricsJson => $composableBuilder(
    column: $table.rationaleMetricsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendedActionJson => $composableBuilder(
    column: $table.recommendedActionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoachingSuggestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoachingSuggestionsTable> {
  $$CoachingSuggestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<String> get suggestionType => $composableBuilder(
    column: $table.suggestionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rationaleMetricsJson => $composableBuilder(
    column: $table.rationaleMetricsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recommendedActionJson => $composableBuilder(
    column: $table.recommendedActionJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CoachingSuggestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoachingSuggestionsTable,
          CoachingSuggestion,
          $$CoachingSuggestionsTableFilterComposer,
          $$CoachingSuggestionsTableOrderingComposer,
          $$CoachingSuggestionsTableAnnotationComposer,
          $$CoachingSuggestionsTableCreateCompanionBuilder,
          $$CoachingSuggestionsTableUpdateCompanionBuilder,
          (
            CoachingSuggestion,
            BaseReferences<
              _$AppDatabase,
              $CoachingSuggestionsTable,
              CoachingSuggestion
            >,
          ),
          CoachingSuggestion,
          PrefetchHooks Function()
        > {
  $$CoachingSuggestionsTableTableManager(
    _$AppDatabase db,
    $CoachingSuggestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoachingSuggestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoachingSuggestionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CoachingSuggestionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> periodStart = const Value.absent(),
                Value<String> periodEnd = const Value.absent(),
                Value<String> suggestionType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> rationaleMetricsJson = const Value.absent(),
                Value<String> recommendedActionJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoachingSuggestionsCompanion(
                id: id,
                userId: userId,
                periodStart: periodStart,
                periodEnd: periodEnd,
                suggestionType: suggestionType,
                title: title,
                description: description,
                rationaleMetricsJson: rationaleMetricsJson,
                recommendedActionJson: recommendedActionJson,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String periodStart,
                required String periodEnd,
                required String suggestionType,
                required String title,
                required String description,
                Value<String> rationaleMetricsJson = const Value.absent(),
                Value<String> recommendedActionJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CoachingSuggestionsCompanion.insert(
                id: id,
                userId: userId,
                periodStart: periodStart,
                periodEnd: periodEnd,
                suggestionType: suggestionType,
                title: title,
                description: description,
                rationaleMetricsJson: rationaleMetricsJson,
                recommendedActionJson: recommendedActionJson,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoachingSuggestionsTable, CoachingSuggestion>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CoachingSuggestionsTable,
                    CoachingSuggestion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CoachingSuggestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoachingSuggestionsTable,
      CoachingSuggestion,
      $$CoachingSuggestionsTableFilterComposer,
      $$CoachingSuggestionsTableOrderingComposer,
      $$CoachingSuggestionsTableAnnotationComposer,
      $$CoachingSuggestionsTableCreateCompanionBuilder,
      $$CoachingSuggestionsTableUpdateCompanionBuilder,
      (
        CoachingSuggestion,
        BaseReferences<
          _$AppDatabase,
          $CoachingSuggestionsTable,
          CoachingSuggestion
        >,
      ),
      CoachingSuggestion,
      PrefetchHooks Function()
    >;
typedef $$DailyFocusRollupsTableCreateCompanionBuilder =
    DailyFocusRollupsCompanion Function({
      required String userId,
      required String dateUtc,
      Value<int> plannedFocusSec,
      Value<int> actualFocusSec,
      Value<int> netFocusSec,
      Value<int> windowsStarted,
      Value<int> windowsCompleted,
      Value<int> windowsEndedEarly,
      Value<int> interruptionsCount,
      Value<int> interruptionsTotalSec,
      Value<int> interruptionsResumed,
      Value<int> breaksSuggested,
      Value<int> breaksCompleted,
      Value<int> shieldAttemptsCount,
      Value<String> hourlyInterruptionsJson,
      Value<String> categoryCountsJson,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$DailyFocusRollupsTableUpdateCompanionBuilder =
    DailyFocusRollupsCompanion Function({
      Value<String> userId,
      Value<String> dateUtc,
      Value<int> plannedFocusSec,
      Value<int> actualFocusSec,
      Value<int> netFocusSec,
      Value<int> windowsStarted,
      Value<int> windowsCompleted,
      Value<int> windowsEndedEarly,
      Value<int> interruptionsCount,
      Value<int> interruptionsTotalSec,
      Value<int> interruptionsResumed,
      Value<int> breaksSuggested,
      Value<int> breaksCompleted,
      Value<int> shieldAttemptsCount,
      Value<String> hourlyInterruptionsJson,
      Value<String> categoryCountsJson,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$DailyFocusRollupsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyFocusRollupsTable> {
  $$DailyFocusRollupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateUtc => $composableBuilder(
    column: $table.dateUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedFocusSec => $composableBuilder(
    column: $table.plannedFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netFocusSec => $composableBuilder(
    column: $table.netFocusSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowsStarted => $composableBuilder(
    column: $table.windowsStarted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowsCompleted => $composableBuilder(
    column: $table.windowsCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowsEndedEarly => $composableBuilder(
    column: $table.windowsEndedEarly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interruptionsCount => $composableBuilder(
    column: $table.interruptionsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interruptionsTotalSec => $composableBuilder(
    column: $table.interruptionsTotalSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interruptionsResumed => $composableBuilder(
    column: $table.interruptionsResumed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get breaksSuggested => $composableBuilder(
    column: $table.breaksSuggested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get breaksCompleted => $composableBuilder(
    column: $table.breaksCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hourlyInterruptionsJson => $composableBuilder(
    column: $table.hourlyInterruptionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCountsJson => $composableBuilder(
    column: $table.categoryCountsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyFocusRollupsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyFocusRollupsTable> {
  $$DailyFocusRollupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateUtc => $composableBuilder(
    column: $table.dateUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedFocusSec => $composableBuilder(
    column: $table.plannedFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netFocusSec => $composableBuilder(
    column: $table.netFocusSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowsStarted => $composableBuilder(
    column: $table.windowsStarted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowsCompleted => $composableBuilder(
    column: $table.windowsCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowsEndedEarly => $composableBuilder(
    column: $table.windowsEndedEarly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interruptionsCount => $composableBuilder(
    column: $table.interruptionsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interruptionsTotalSec => $composableBuilder(
    column: $table.interruptionsTotalSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interruptionsResumed => $composableBuilder(
    column: $table.interruptionsResumed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get breaksSuggested => $composableBuilder(
    column: $table.breaksSuggested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get breaksCompleted => $composableBuilder(
    column: $table.breaksCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hourlyInterruptionsJson => $composableBuilder(
    column: $table.hourlyInterruptionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCountsJson => $composableBuilder(
    column: $table.categoryCountsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyFocusRollupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyFocusRollupsTable> {
  $$DailyFocusRollupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get dateUtc =>
      $composableBuilder(column: $table.dateUtc, builder: (column) => column);

  GeneratedColumn<int> get plannedFocusSec => $composableBuilder(
    column: $table.plannedFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualFocusSec => $composableBuilder(
    column: $table.actualFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netFocusSec => $composableBuilder(
    column: $table.netFocusSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowsStarted => $composableBuilder(
    column: $table.windowsStarted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowsCompleted => $composableBuilder(
    column: $table.windowsCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowsEndedEarly => $composableBuilder(
    column: $table.windowsEndedEarly,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interruptionsCount => $composableBuilder(
    column: $table.interruptionsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interruptionsTotalSec => $composableBuilder(
    column: $table.interruptionsTotalSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interruptionsResumed => $composableBuilder(
    column: $table.interruptionsResumed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get breaksSuggested => $composableBuilder(
    column: $table.breaksSuggested,
    builder: (column) => column,
  );

  GeneratedColumn<int> get breaksCompleted => $composableBuilder(
    column: $table.breaksCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get shieldAttemptsCount => $composableBuilder(
    column: $table.shieldAttemptsCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hourlyInterruptionsJson => $composableBuilder(
    column: $table.hourlyInterruptionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryCountsJson => $composableBuilder(
    column: $table.categoryCountsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyFocusRollupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyFocusRollupsTable,
          DailyFocusRollup,
          $$DailyFocusRollupsTableFilterComposer,
          $$DailyFocusRollupsTableOrderingComposer,
          $$DailyFocusRollupsTableAnnotationComposer,
          $$DailyFocusRollupsTableCreateCompanionBuilder,
          $$DailyFocusRollupsTableUpdateCompanionBuilder,
          (
            DailyFocusRollup,
            BaseReferences<
              _$AppDatabase,
              $DailyFocusRollupsTable,
              DailyFocusRollup
            >,
          ),
          DailyFocusRollup,
          PrefetchHooks Function()
        > {
  $$DailyFocusRollupsTableTableManager(
    _$AppDatabase db,
    $DailyFocusRollupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyFocusRollupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyFocusRollupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyFocusRollupsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> dateUtc = const Value.absent(),
                Value<int> plannedFocusSec = const Value.absent(),
                Value<int> actualFocusSec = const Value.absent(),
                Value<int> netFocusSec = const Value.absent(),
                Value<int> windowsStarted = const Value.absent(),
                Value<int> windowsCompleted = const Value.absent(),
                Value<int> windowsEndedEarly = const Value.absent(),
                Value<int> interruptionsCount = const Value.absent(),
                Value<int> interruptionsTotalSec = const Value.absent(),
                Value<int> interruptionsResumed = const Value.absent(),
                Value<int> breaksSuggested = const Value.absent(),
                Value<int> breaksCompleted = const Value.absent(),
                Value<int> shieldAttemptsCount = const Value.absent(),
                Value<String> hourlyInterruptionsJson = const Value.absent(),
                Value<String> categoryCountsJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyFocusRollupsCompanion(
                userId: userId,
                dateUtc: dateUtc,
                plannedFocusSec: plannedFocusSec,
                actualFocusSec: actualFocusSec,
                netFocusSec: netFocusSec,
                windowsStarted: windowsStarted,
                windowsCompleted: windowsCompleted,
                windowsEndedEarly: windowsEndedEarly,
                interruptionsCount: interruptionsCount,
                interruptionsTotalSec: interruptionsTotalSec,
                interruptionsResumed: interruptionsResumed,
                breaksSuggested: breaksSuggested,
                breaksCompleted: breaksCompleted,
                shieldAttemptsCount: shieldAttemptsCount,
                hourlyInterruptionsJson: hourlyInterruptionsJson,
                categoryCountsJson: categoryCountsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String dateUtc,
                Value<int> plannedFocusSec = const Value.absent(),
                Value<int> actualFocusSec = const Value.absent(),
                Value<int> netFocusSec = const Value.absent(),
                Value<int> windowsStarted = const Value.absent(),
                Value<int> windowsCompleted = const Value.absent(),
                Value<int> windowsEndedEarly = const Value.absent(),
                Value<int> interruptionsCount = const Value.absent(),
                Value<int> interruptionsTotalSec = const Value.absent(),
                Value<int> interruptionsResumed = const Value.absent(),
                Value<int> breaksSuggested = const Value.absent(),
                Value<int> breaksCompleted = const Value.absent(),
                Value<int> shieldAttemptsCount = const Value.absent(),
                Value<String> hourlyInterruptionsJson = const Value.absent(),
                Value<String> categoryCountsJson = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DailyFocusRollupsCompanion.insert(
                userId: userId,
                dateUtc: dateUtc,
                plannedFocusSec: plannedFocusSec,
                actualFocusSec: actualFocusSec,
                netFocusSec: netFocusSec,
                windowsStarted: windowsStarted,
                windowsCompleted: windowsCompleted,
                windowsEndedEarly: windowsEndedEarly,
                interruptionsCount: interruptionsCount,
                interruptionsTotalSec: interruptionsTotalSec,
                interruptionsResumed: interruptionsResumed,
                breaksSuggested: breaksSuggested,
                breaksCompleted: breaksCompleted,
                shieldAttemptsCount: shieldAttemptsCount,
                hourlyInterruptionsJson: hourlyInterruptionsJson,
                categoryCountsJson: categoryCountsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyFocusRollupsTable, DailyFocusRollup>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyFocusRollupsTable,
                    DailyFocusRollup
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyFocusRollupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyFocusRollupsTable,
      DailyFocusRollup,
      $$DailyFocusRollupsTableFilterComposer,
      $$DailyFocusRollupsTableOrderingComposer,
      $$DailyFocusRollupsTableAnnotationComposer,
      $$DailyFocusRollupsTableCreateCompanionBuilder,
      $$DailyFocusRollupsTableUpdateCompanionBuilder,
      (
        DailyFocusRollup,
        BaseReferences<
          _$AppDatabase,
          $DailyFocusRollupsTable,
          DailyFocusRollup
        >,
      ),
      DailyFocusRollup,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String entityType,
  required String entityId,
  required String payloadJson,
  required String clientUpdatedAt,
  Value<String> status,
  Value<int> attempts,
  Value<String?> lastError,
  required String createdAt,
  required String updatedAt,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> payloadJson,
  Value<String> clientUpdatedAt,
  Value<String> status,
  Value<int> attempts,
  Value<String?> lastError,
  Value<String> createdAt,
  Value<String> updatedAt,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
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

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> clientUpdatedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                payloadJson: payloadJson,
                clientUpdatedAt: clientUpdatedAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityType,
                required String entityId,
                required String payloadJson,
                required String clientUpdatedAt,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                payloadJson: payloadJson,
                clientUpdatedAt: clientUpdatedAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;
typedef $$AudioUploadQueueTableCreateCompanionBuilder =
    AudioUploadQueueCompanion Function({
      required String interruptionLogId,
      required String localFilePath,
      required String mimeType,
      required int bytes,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AudioUploadQueueTableUpdateCompanionBuilder =
    AudioUploadQueueCompanion Function({
      Value<String> interruptionLogId,
      Value<String> localFilePath,
      Value<String> mimeType,
      Value<int> bytes,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$AudioUploadQueueTableFilterComposer
    extends Composer<_$AppDatabase, $AudioUploadQueueTable> {
  $$AudioUploadQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get interruptionLogId => $composableBuilder(
    column: $table.interruptionLogId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioUploadQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioUploadQueueTable> {
  $$AudioUploadQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get interruptionLogId => $composableBuilder(
    column: $table.interruptionLogId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioUploadQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioUploadQueueTable> {
  $$AudioUploadQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get interruptionLogId => $composableBuilder(
    column: $table.interruptionLogId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AudioUploadQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioUploadQueueTable,
          AudioUploadQueueData,
          $$AudioUploadQueueTableFilterComposer,
          $$AudioUploadQueueTableOrderingComposer,
          $$AudioUploadQueueTableAnnotationComposer,
          $$AudioUploadQueueTableCreateCompanionBuilder,
          $$AudioUploadQueueTableUpdateCompanionBuilder,
          (
            AudioUploadQueueData,
            BaseReferences<
              _$AppDatabase,
              $AudioUploadQueueTable,
              AudioUploadQueueData
            >,
          ),
          AudioUploadQueueData,
          PrefetchHooks Function()
        > {
  $$AudioUploadQueueTableTableManager(
    _$AppDatabase db,
    $AudioUploadQueueTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioUploadQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioUploadQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioUploadQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> interruptionLogId = const Value.absent(),
                Value<String> localFilePath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioUploadQueueCompanion(
                interruptionLogId: interruptionLogId,
                localFilePath: localFilePath,
                mimeType: mimeType,
                bytes: bytes,
                status: status,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String interruptionLogId,
                required String localFilePath,
                required String mimeType,
                required int bytes,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioUploadQueueCompanion.insert(
                interruptionLogId: interruptionLogId,
                localFilePath: localFilePath,
                mimeType: mimeType,
                bytes: bytes,
                status: status,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioUploadQueueTable, AudioUploadQueueData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AudioUploadQueueTable,
                    AudioUploadQueueData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioUploadQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioUploadQueueTable,
      AudioUploadQueueData,
      $$AudioUploadQueueTableFilterComposer,
      $$AudioUploadQueueTableOrderingComposer,
      $$AudioUploadQueueTableAnnotationComposer,
      $$AudioUploadQueueTableCreateCompanionBuilder,
      $$AudioUploadQueueTableUpdateCompanionBuilder,
      (
        AudioUploadQueueData,
        BaseReferences<
          _$AppDatabase,
          $AudioUploadQueueTable,
          AudioUploadQueueData
        >,
      ),
      AudioUploadQueueData,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableCreateCompanionBuilder =
    SyncMetadataCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableUpdateCompanionBuilder =
    SyncMetadataCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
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

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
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

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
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

class $$SyncMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTable,
          SyncMetadataData,
          $$SyncMetadataTableFilterComposer,
          $$SyncMetadataTableOrderingComposer,
          $$SyncMetadataTableAnnotationComposer,
          $$SyncMetadataTableCreateCompanionBuilder,
          $$SyncMetadataTableUpdateCompanionBuilder,
          (
            SyncMetadataData,
            BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
          ),
          SyncMetadataData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncMetadataCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTable, SyncMetadataData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataTable,
                    SyncMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTable,
      SyncMetadataData,
      $$SyncMetadataTableFilterComposer,
      $$SyncMetadataTableOrderingComposer,
      $$SyncMetadataTableAnnotationComposer,
      $$SyncMetadataTableCreateCompanionBuilder,
      $$SyncMetadataTableUpdateCompanionBuilder,
      (
        SyncMetadataData,
        BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>,
      ),
      SyncMetadataData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserRhythmProfilesTableTableManager get userRhythmProfiles =>
      $$UserRhythmProfilesTableTableManager(_db, _db.userRhythmProfiles);
  $$AppBlockRulesTableTableManager get appBlockRules =>
      $$AppBlockRulesTableTableManager(_db, _db.appBlockRules);
  $$FocusWindowsTableTableManager get focusWindows =>
      $$FocusWindowsTableTableManager(_db, _db.focusWindows);
  $$InterruptionLogsTableTableManager get interruptionLogs =>
      $$InterruptionLogsTableTableManager(_db, _db.interruptionLogs);
  $$OpenLoopsTableTableManager get openLoops =>
      $$OpenLoopsTableTableManager(_db, _db.openLoops);
  $$BreakSessionsTableTableManager get breakSessions =>
      $$BreakSessionsTableTableManager(_db, _db.breakSessions);
  $$CoachingSuggestionsTableTableManager get coachingSuggestions =>
      $$CoachingSuggestionsTableTableManager(_db, _db.coachingSuggestions);
  $$DailyFocusRollupsTableTableManager get dailyFocusRollups =>
      $$DailyFocusRollupsTableTableManager(_db, _db.dailyFocusRollups);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$AudioUploadQueueTableTableManager get audioUploadQueue =>
      $$AudioUploadQueueTableTableManager(_db, _db.audioUploadQueue);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
}
