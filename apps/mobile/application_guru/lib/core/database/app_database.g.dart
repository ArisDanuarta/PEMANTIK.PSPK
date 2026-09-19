// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SesiTableTable extends SesiTable
    with TableInfo<$SesiTableTable, SesiTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SesiTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasIdMeta = const VerificationMeta(
    'kelasId',
  );
  @override
  late final GeneratedColumn<String> kelasId = GeneratedColumn<String>(
    'kelas_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasNamaMeta = const VerificationMeta(
    'kelasNama',
  );
  @override
  late final GeneratedColumn<String> kelasNama = GeneratedColumn<String>(
    'kelas_nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paketIdMeta = const VerificationMeta(
    'paketId',
  );
  @override
  late final GeneratedColumn<String> paketId = GeneratedColumn<String>(
    'paket_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paketNamaMeta = const VerificationMeta(
    'paketNama',
  );
  @override
  late final GeneratedColumn<String> paketNama = GeneratedColumn<String>(
    'paket_nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faseUjianMeta = const VerificationMeta(
    'faseUjian',
  );
  @override
  late final GeneratedColumn<String> faseUjian = GeneratedColumn<String>(
    'fase_ujian',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dimulaiPadaMeta = const VerificationMeta(
    'dimulaiPada',
  );
  @override
  late final GeneratedColumn<DateTime> dimulaiPada = GeneratedColumn<DateTime>(
    'dimulai_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diakhiriPadaMeta = const VerificationMeta(
    'diakhiriPada',
  );
  @override
  late final GeneratedColumn<DateTime> diakhiriPada = GeneratedColumn<DateTime>(
    'diakhiri_pada',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aktif'),
  );
  static const VerificationMeta _accessIdMeta = const VerificationMeta(
    'accessId',
  );
  @override
  late final GeneratedColumn<String> accessId = GeneratedColumn<String>(
    'access_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phaseRequestIdMeta = const VerificationMeta(
    'phaseRequestId',
  );
  @override
  late final GeneratedColumn<String> phaseRequestId = GeneratedColumn<String>(
    'phase_request_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validUntilMeta = const VerificationMeta(
    'validUntil',
  );
  @override
  late final GeneratedColumn<DateTime> validUntil = GeneratedColumn<DateTime>(
    'valid_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schoolIdMeta = const VerificationMeta(
    'schoolId',
  );
  @override
  late final GeneratedColumn<String> schoolId = GeneratedColumn<String>(
    'school_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kelasId,
    kelasNama,
    paketId,
    paketNama,
    faseUjian,
    dimulaiPada,
    diakhiriPada,
    isSynced,
    status,
    accessId,
    phaseRequestId,
    validUntil,
    schoolId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesi';
  @override
  VerificationContext validateIntegrity(
    Insertable<SesiTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kelas_id')) {
      context.handle(
        _kelasIdMeta,
        kelasId.isAcceptableOrUnknown(data['kelas_id']!, _kelasIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasIdMeta);
    }
    if (data.containsKey('kelas_nama')) {
      context.handle(
        _kelasNamaMeta,
        kelasNama.isAcceptableOrUnknown(data['kelas_nama']!, _kelasNamaMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasNamaMeta);
    }
    if (data.containsKey('paket_id')) {
      context.handle(
        _paketIdMeta,
        paketId.isAcceptableOrUnknown(data['paket_id']!, _paketIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paketIdMeta);
    }
    if (data.containsKey('paket_nama')) {
      context.handle(
        _paketNamaMeta,
        paketNama.isAcceptableOrUnknown(data['paket_nama']!, _paketNamaMeta),
      );
    } else if (isInserting) {
      context.missing(_paketNamaMeta);
    }
    if (data.containsKey('fase_ujian')) {
      context.handle(
        _faseUjianMeta,
        faseUjian.isAcceptableOrUnknown(data['fase_ujian']!, _faseUjianMeta),
      );
    } else if (isInserting) {
      context.missing(_faseUjianMeta);
    }
    if (data.containsKey('dimulai_pada')) {
      context.handle(
        _dimulaiPadaMeta,
        dimulaiPada.isAcceptableOrUnknown(
          data['dimulai_pada']!,
          _dimulaiPadaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dimulaiPadaMeta);
    }
    if (data.containsKey('diakhiri_pada')) {
      context.handle(
        _diakhiriPadaMeta,
        diakhiriPada.isAcceptableOrUnknown(
          data['diakhiri_pada']!,
          _diakhiriPadaMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('access_id')) {
      context.handle(
        _accessIdMeta,
        accessId.isAcceptableOrUnknown(data['access_id']!, _accessIdMeta),
      );
    }
    if (data.containsKey('phase_request_id')) {
      context.handle(
        _phaseRequestIdMeta,
        phaseRequestId.isAcceptableOrUnknown(
          data['phase_request_id']!,
          _phaseRequestIdMeta,
        ),
      );
    }
    if (data.containsKey('valid_until')) {
      context.handle(
        _validUntilMeta,
        validUntil.isAcceptableOrUnknown(data['valid_until']!, _validUntilMeta),
      );
    }
    if (data.containsKey('school_id')) {
      context.handle(
        _schoolIdMeta,
        schoolId.isAcceptableOrUnknown(data['school_id']!, _schoolIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SesiTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SesiTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kelasId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelas_id'],
      )!,
      kelasNama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelas_nama'],
      )!,
      paketId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paket_id'],
      )!,
      paketNama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paket_nama'],
      )!,
      faseUjian: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fase_ujian'],
      )!,
      dimulaiPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dimulai_pada'],
      )!,
      diakhiriPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}diakhiri_pada'],
      ),
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      accessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_id'],
      ),
      phaseRequestId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase_request_id'],
      ),
      validUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}valid_until'],
      ),
      schoolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_id'],
      ),
    );
  }

  @override
  $SesiTableTable createAlias(String alias) {
    return $SesiTableTable(attachedDatabase, alias);
  }
}

class SesiTableData extends DataClass implements Insertable<SesiTableData> {
  final String id;
  final String kelasId;
  final String kelasNama;
  final String paketId;
  final String paketNama;
  final String faseUjian;
  final DateTime dimulaiPada;
  final DateTime? diakhiriPada;
  final bool isSynced;
  final String status;

  /// ID dari assessment_access di Supabase — pengikat sesi ke fase resmi.
  /// Nullable agar kompatibel dengan data sesi lama (schema v1).
  final String? accessId;

  /// ID dari assessment_phase_requests — untuk referensi laporan.
  final String? phaseRequestId;

  /// Cache waktu berakhir fase dari Supabase (valid_until).
  /// Dipakai untuk countdown dan auto-close tanpa perlu query ulang.
  final DateTime? validUntil;

  /// ID sekolah dari Supabase untuk keperluan relasi assessment_sessions
  final String? schoolId;
  const SesiTableData({
    required this.id,
    required this.kelasId,
    required this.kelasNama,
    required this.paketId,
    required this.paketNama,
    required this.faseUjian,
    required this.dimulaiPada,
    this.diakhiriPada,
    required this.isSynced,
    required this.status,
    this.accessId,
    this.phaseRequestId,
    this.validUntil,
    this.schoolId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kelas_id'] = Variable<String>(kelasId);
    map['kelas_nama'] = Variable<String>(kelasNama);
    map['paket_id'] = Variable<String>(paketId);
    map['paket_nama'] = Variable<String>(paketNama);
    map['fase_ujian'] = Variable<String>(faseUjian);
    map['dimulai_pada'] = Variable<DateTime>(dimulaiPada);
    if (!nullToAbsent || diakhiriPada != null) {
      map['diakhiri_pada'] = Variable<DateTime>(diakhiriPada);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || accessId != null) {
      map['access_id'] = Variable<String>(accessId);
    }
    if (!nullToAbsent || phaseRequestId != null) {
      map['phase_request_id'] = Variable<String>(phaseRequestId);
    }
    if (!nullToAbsent || validUntil != null) {
      map['valid_until'] = Variable<DateTime>(validUntil);
    }
    if (!nullToAbsent || schoolId != null) {
      map['school_id'] = Variable<String>(schoolId);
    }
    return map;
  }

  SesiTableCompanion toCompanion(bool nullToAbsent) {
    return SesiTableCompanion(
      id: Value(id),
      kelasId: Value(kelasId),
      kelasNama: Value(kelasNama),
      paketId: Value(paketId),
      paketNama: Value(paketNama),
      faseUjian: Value(faseUjian),
      dimulaiPada: Value(dimulaiPada),
      diakhiriPada: diakhiriPada == null && nullToAbsent
          ? const Value.absent()
          : Value(diakhiriPada),
      isSynced: Value(isSynced),
      status: Value(status),
      accessId: accessId == null && nullToAbsent
          ? const Value.absent()
          : Value(accessId),
      phaseRequestId: phaseRequestId == null && nullToAbsent
          ? const Value.absent()
          : Value(phaseRequestId),
      validUntil: validUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(validUntil),
      schoolId: schoolId == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolId),
    );
  }

  factory SesiTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SesiTableData(
      id: serializer.fromJson<String>(json['id']),
      kelasId: serializer.fromJson<String>(json['kelasId']),
      kelasNama: serializer.fromJson<String>(json['kelasNama']),
      paketId: serializer.fromJson<String>(json['paketId']),
      paketNama: serializer.fromJson<String>(json['paketNama']),
      faseUjian: serializer.fromJson<String>(json['faseUjian']),
      dimulaiPada: serializer.fromJson<DateTime>(json['dimulaiPada']),
      diakhiriPada: serializer.fromJson<DateTime?>(json['diakhiriPada']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      status: serializer.fromJson<String>(json['status']),
      accessId: serializer.fromJson<String?>(json['accessId']),
      phaseRequestId: serializer.fromJson<String?>(json['phaseRequestId']),
      validUntil: serializer.fromJson<DateTime?>(json['validUntil']),
      schoolId: serializer.fromJson<String?>(json['schoolId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kelasId': serializer.toJson<String>(kelasId),
      'kelasNama': serializer.toJson<String>(kelasNama),
      'paketId': serializer.toJson<String>(paketId),
      'paketNama': serializer.toJson<String>(paketNama),
      'faseUjian': serializer.toJson<String>(faseUjian),
      'dimulaiPada': serializer.toJson<DateTime>(dimulaiPada),
      'diakhiriPada': serializer.toJson<DateTime?>(diakhiriPada),
      'isSynced': serializer.toJson<bool>(isSynced),
      'status': serializer.toJson<String>(status),
      'accessId': serializer.toJson<String?>(accessId),
      'phaseRequestId': serializer.toJson<String?>(phaseRequestId),
      'validUntil': serializer.toJson<DateTime?>(validUntil),
      'schoolId': serializer.toJson<String?>(schoolId),
    };
  }

  SesiTableData copyWith({
    String? id,
    String? kelasId,
    String? kelasNama,
    String? paketId,
    String? paketNama,
    String? faseUjian,
    DateTime? dimulaiPada,
    Value<DateTime?> diakhiriPada = const Value.absent(),
    bool? isSynced,
    String? status,
    Value<String?> accessId = const Value.absent(),
    Value<String?> phaseRequestId = const Value.absent(),
    Value<DateTime?> validUntil = const Value.absent(),
    Value<String?> schoolId = const Value.absent(),
  }) => SesiTableData(
    id: id ?? this.id,
    kelasId: kelasId ?? this.kelasId,
    kelasNama: kelasNama ?? this.kelasNama,
    paketId: paketId ?? this.paketId,
    paketNama: paketNama ?? this.paketNama,
    faseUjian: faseUjian ?? this.faseUjian,
    dimulaiPada: dimulaiPada ?? this.dimulaiPada,
    diakhiriPada: diakhiriPada.present ? diakhiriPada.value : this.diakhiriPada,
    isSynced: isSynced ?? this.isSynced,
    status: status ?? this.status,
    accessId: accessId.present ? accessId.value : this.accessId,
    phaseRequestId: phaseRequestId.present
        ? phaseRequestId.value
        : this.phaseRequestId,
    validUntil: validUntil.present ? validUntil.value : this.validUntil,
    schoolId: schoolId.present ? schoolId.value : this.schoolId,
  );
  SesiTableData copyWithCompanion(SesiTableCompanion data) {
    return SesiTableData(
      id: data.id.present ? data.id.value : this.id,
      kelasId: data.kelasId.present ? data.kelasId.value : this.kelasId,
      kelasNama: data.kelasNama.present ? data.kelasNama.value : this.kelasNama,
      paketId: data.paketId.present ? data.paketId.value : this.paketId,
      paketNama: data.paketNama.present ? data.paketNama.value : this.paketNama,
      faseUjian: data.faseUjian.present ? data.faseUjian.value : this.faseUjian,
      dimulaiPada: data.dimulaiPada.present
          ? data.dimulaiPada.value
          : this.dimulaiPada,
      diakhiriPada: data.diakhiriPada.present
          ? data.diakhiriPada.value
          : this.diakhiriPada,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      status: data.status.present ? data.status.value : this.status,
      accessId: data.accessId.present ? data.accessId.value : this.accessId,
      phaseRequestId: data.phaseRequestId.present
          ? data.phaseRequestId.value
          : this.phaseRequestId,
      validUntil: data.validUntil.present
          ? data.validUntil.value
          : this.validUntil,
      schoolId: data.schoolId.present ? data.schoolId.value : this.schoolId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SesiTableData(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('kelasNama: $kelasNama, ')
          ..write('paketId: $paketId, ')
          ..write('paketNama: $paketNama, ')
          ..write('faseUjian: $faseUjian, ')
          ..write('dimulaiPada: $dimulaiPada, ')
          ..write('diakhiriPada: $diakhiriPada, ')
          ..write('isSynced: $isSynced, ')
          ..write('status: $status, ')
          ..write('accessId: $accessId, ')
          ..write('phaseRequestId: $phaseRequestId, ')
          ..write('validUntil: $validUntil, ')
          ..write('schoolId: $schoolId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kelasId,
    kelasNama,
    paketId,
    paketNama,
    faseUjian,
    dimulaiPada,
    diakhiriPada,
    isSynced,
    status,
    accessId,
    phaseRequestId,
    validUntil,
    schoolId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SesiTableData &&
          other.id == this.id &&
          other.kelasId == this.kelasId &&
          other.kelasNama == this.kelasNama &&
          other.paketId == this.paketId &&
          other.paketNama == this.paketNama &&
          other.faseUjian == this.faseUjian &&
          other.dimulaiPada == this.dimulaiPada &&
          other.diakhiriPada == this.diakhiriPada &&
          other.isSynced == this.isSynced &&
          other.status == this.status &&
          other.accessId == this.accessId &&
          other.phaseRequestId == this.phaseRequestId &&
          other.validUntil == this.validUntil &&
          other.schoolId == this.schoolId);
}

class SesiTableCompanion extends UpdateCompanion<SesiTableData> {
  final Value<String> id;
  final Value<String> kelasId;
  final Value<String> kelasNama;
  final Value<String> paketId;
  final Value<String> paketNama;
  final Value<String> faseUjian;
  final Value<DateTime> dimulaiPada;
  final Value<DateTime?> diakhiriPada;
  final Value<bool> isSynced;
  final Value<String> status;
  final Value<String?> accessId;
  final Value<String?> phaseRequestId;
  final Value<DateTime?> validUntil;
  final Value<String?> schoolId;
  final Value<int> rowid;
  const SesiTableCompanion({
    this.id = const Value.absent(),
    this.kelasId = const Value.absent(),
    this.kelasNama = const Value.absent(),
    this.paketId = const Value.absent(),
    this.paketNama = const Value.absent(),
    this.faseUjian = const Value.absent(),
    this.dimulaiPada = const Value.absent(),
    this.diakhiriPada = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.status = const Value.absent(),
    this.accessId = const Value.absent(),
    this.phaseRequestId = const Value.absent(),
    this.validUntil = const Value.absent(),
    this.schoolId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SesiTableCompanion.insert({
    required String id,
    required String kelasId,
    required String kelasNama,
    required String paketId,
    required String paketNama,
    required String faseUjian,
    required DateTime dimulaiPada,
    this.diakhiriPada = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.status = const Value.absent(),
    this.accessId = const Value.absent(),
    this.phaseRequestId = const Value.absent(),
    this.validUntil = const Value.absent(),
    this.schoolId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kelasId = Value(kelasId),
       kelasNama = Value(kelasNama),
       paketId = Value(paketId),
       paketNama = Value(paketNama),
       faseUjian = Value(faseUjian),
       dimulaiPada = Value(dimulaiPada);
  static Insertable<SesiTableData> custom({
    Expression<String>? id,
    Expression<String>? kelasId,
    Expression<String>? kelasNama,
    Expression<String>? paketId,
    Expression<String>? paketNama,
    Expression<String>? faseUjian,
    Expression<DateTime>? dimulaiPada,
    Expression<DateTime>? diakhiriPada,
    Expression<bool>? isSynced,
    Expression<String>? status,
    Expression<String>? accessId,
    Expression<String>? phaseRequestId,
    Expression<DateTime>? validUntil,
    Expression<String>? schoolId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kelasId != null) 'kelas_id': kelasId,
      if (kelasNama != null) 'kelas_nama': kelasNama,
      if (paketId != null) 'paket_id': paketId,
      if (paketNama != null) 'paket_nama': paketNama,
      if (faseUjian != null) 'fase_ujian': faseUjian,
      if (dimulaiPada != null) 'dimulai_pada': dimulaiPada,
      if (diakhiriPada != null) 'diakhiri_pada': diakhiriPada,
      if (isSynced != null) 'is_synced': isSynced,
      if (status != null) 'status': status,
      if (accessId != null) 'access_id': accessId,
      if (phaseRequestId != null) 'phase_request_id': phaseRequestId,
      if (validUntil != null) 'valid_until': validUntil,
      if (schoolId != null) 'school_id': schoolId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SesiTableCompanion copyWith({
    Value<String>? id,
    Value<String>? kelasId,
    Value<String>? kelasNama,
    Value<String>? paketId,
    Value<String>? paketNama,
    Value<String>? faseUjian,
    Value<DateTime>? dimulaiPada,
    Value<DateTime?>? diakhiriPada,
    Value<bool>? isSynced,
    Value<String>? status,
    Value<String?>? accessId,
    Value<String?>? phaseRequestId,
    Value<DateTime?>? validUntil,
    Value<String?>? schoolId,
    Value<int>? rowid,
  }) {
    return SesiTableCompanion(
      id: id ?? this.id,
      kelasId: kelasId ?? this.kelasId,
      kelasNama: kelasNama ?? this.kelasNama,
      paketId: paketId ?? this.paketId,
      paketNama: paketNama ?? this.paketNama,
      faseUjian: faseUjian ?? this.faseUjian,
      dimulaiPada: dimulaiPada ?? this.dimulaiPada,
      diakhiriPada: diakhiriPada ?? this.diakhiriPada,
      isSynced: isSynced ?? this.isSynced,
      status: status ?? this.status,
      accessId: accessId ?? this.accessId,
      phaseRequestId: phaseRequestId ?? this.phaseRequestId,
      validUntil: validUntil ?? this.validUntil,
      schoolId: schoolId ?? this.schoolId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kelasId.present) {
      map['kelas_id'] = Variable<String>(kelasId.value);
    }
    if (kelasNama.present) {
      map['kelas_nama'] = Variable<String>(kelasNama.value);
    }
    if (paketId.present) {
      map['paket_id'] = Variable<String>(paketId.value);
    }
    if (paketNama.present) {
      map['paket_nama'] = Variable<String>(paketNama.value);
    }
    if (faseUjian.present) {
      map['fase_ujian'] = Variable<String>(faseUjian.value);
    }
    if (dimulaiPada.present) {
      map['dimulai_pada'] = Variable<DateTime>(dimulaiPada.value);
    }
    if (diakhiriPada.present) {
      map['diakhiri_pada'] = Variable<DateTime>(diakhiriPada.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (accessId.present) {
      map['access_id'] = Variable<String>(accessId.value);
    }
    if (phaseRequestId.present) {
      map['phase_request_id'] = Variable<String>(phaseRequestId.value);
    }
    if (validUntil.present) {
      map['valid_until'] = Variable<DateTime>(validUntil.value);
    }
    if (schoolId.present) {
      map['school_id'] = Variable<String>(schoolId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SesiTableCompanion(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('kelasNama: $kelasNama, ')
          ..write('paketId: $paketId, ')
          ..write('paketNama: $paketNama, ')
          ..write('faseUjian: $faseUjian, ')
          ..write('dimulaiPada: $dimulaiPada, ')
          ..write('diakhiriPada: $diakhiriPada, ')
          ..write('isSynced: $isSynced, ')
          ..write('status: $status, ')
          ..write('accessId: $accessId, ')
          ..write('phaseRequestId: $phaseRequestId, ')
          ..write('validUntil: $validUntil, ')
          ..write('schoolId: $schoolId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SoalOfflineTableTable extends SoalOfflineTable
    with TableInfo<$SoalOfflineTableTable, SoalOfflineTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoalOfflineTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pertanyaanMeta = const VerificationMeta(
    'pertanyaan',
  );
  @override
  late final GeneratedColumn<String> pertanyaan = GeneratedColumn<String>(
    'pertanyaan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opsiAMeta = const VerificationMeta('opsiA');
  @override
  late final GeneratedColumn<String> opsiA = GeneratedColumn<String>(
    'opsi_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opsiBMeta = const VerificationMeta('opsiB');
  @override
  late final GeneratedColumn<String> opsiB = GeneratedColumn<String>(
    'opsi_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opsiCMeta = const VerificationMeta('opsiC');
  @override
  late final GeneratedColumn<String> opsiC = GeneratedColumn<String>(
    'opsi_c',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opsiDMeta = const VerificationMeta('opsiD');
  @override
  late final GeneratedColumn<String> opsiD = GeneratedColumn<String>(
    'opsi_d',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jawabanBenarMeta = const VerificationMeta(
    'jawabanBenar',
  );
  @override
  late final GeneratedColumn<String> jawabanBenar = GeneratedColumn<String>(
    'jawaban_benar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorUrutMeta = const VerificationMeta(
    'nomorUrut',
  );
  @override
  late final GeneratedColumn<int> nomorUrut = GeneratedColumn<int>(
    'nomor_urut',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<String> kategoriId = GeneratedColumn<String>(
    'kategori_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionTypeMeta = const VerificationMeta(
    'questionType',
  );
  @override
  late final GeneratedColumn<String> questionType = GeneratedColumn<String>(
    'question_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('multiple_choice'),
  );
  static const VerificationMeta _instructionMeta = const VerificationMeta(
    'instruction',
  );
  @override
  late final GeneratedColumn<String> instruction = GeneratedColumn<String>(
    'instruction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionImageUrlMeta = const VerificationMeta(
    'questionImageUrl',
  );
  @override
  late final GeneratedColumn<String> questionImageUrl = GeneratedColumn<String>(
    'question_image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionAudioUrlMeta = const VerificationMeta(
    'questionAudioUrl',
  );
  @override
  late final GeneratedColumn<String> questionAudioUrl = GeneratedColumn<String>(
    'question_audio_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionVideoUrlMeta = const VerificationMeta(
    'questionVideoUrl',
  );
  @override
  late final GeneratedColumn<String> questionVideoUrl = GeneratedColumn<String>(
    'question_video_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localMediaFilenamesMeta =
      const VerificationMeta('localMediaFilenames');
  @override
  late final GeneratedColumn<String> localMediaFilenames =
      GeneratedColumn<String>(
        'local_media_filenames',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    pertanyaan,
    opsiA,
    opsiB,
    opsiC,
    opsiD,
    jawabanBenar,
    nomorUrut,
    levelId,
    kategoriId,
    questionType,
    instruction,
    questionImageUrl,
    questionAudioUrl,
    questionVideoUrl,
    optionsJson,
    localMediaFilenames,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'soal_offline';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoalOfflineTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('pertanyaan')) {
      context.handle(
        _pertanyaanMeta,
        pertanyaan.isAcceptableOrUnknown(data['pertanyaan']!, _pertanyaanMeta),
      );
    } else if (isInserting) {
      context.missing(_pertanyaanMeta);
    }
    if (data.containsKey('opsi_a')) {
      context.handle(
        _opsiAMeta,
        opsiA.isAcceptableOrUnknown(data['opsi_a']!, _opsiAMeta),
      );
    } else if (isInserting) {
      context.missing(_opsiAMeta);
    }
    if (data.containsKey('opsi_b')) {
      context.handle(
        _opsiBMeta,
        opsiB.isAcceptableOrUnknown(data['opsi_b']!, _opsiBMeta),
      );
    } else if (isInserting) {
      context.missing(_opsiBMeta);
    }
    if (data.containsKey('opsi_c')) {
      context.handle(
        _opsiCMeta,
        opsiC.isAcceptableOrUnknown(data['opsi_c']!, _opsiCMeta),
      );
    } else if (isInserting) {
      context.missing(_opsiCMeta);
    }
    if (data.containsKey('opsi_d')) {
      context.handle(
        _opsiDMeta,
        opsiD.isAcceptableOrUnknown(data['opsi_d']!, _opsiDMeta),
      );
    }
    if (data.containsKey('jawaban_benar')) {
      context.handle(
        _jawabanBenarMeta,
        jawabanBenar.isAcceptableOrUnknown(
          data['jawaban_benar']!,
          _jawabanBenarMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jawabanBenarMeta);
    }
    if (data.containsKey('nomor_urut')) {
      context.handle(
        _nomorUrutMeta,
        nomorUrut.isAcceptableOrUnknown(data['nomor_urut']!, _nomorUrutMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorUrutMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    }
    if (data.containsKey('question_type')) {
      context.handle(
        _questionTypeMeta,
        questionType.isAcceptableOrUnknown(
          data['question_type']!,
          _questionTypeMeta,
        ),
      );
    }
    if (data.containsKey('instruction')) {
      context.handle(
        _instructionMeta,
        instruction.isAcceptableOrUnknown(
          data['instruction']!,
          _instructionMeta,
        ),
      );
    }
    if (data.containsKey('question_image_url')) {
      context.handle(
        _questionImageUrlMeta,
        questionImageUrl.isAcceptableOrUnknown(
          data['question_image_url']!,
          _questionImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('question_audio_url')) {
      context.handle(
        _questionAudioUrlMeta,
        questionAudioUrl.isAcceptableOrUnknown(
          data['question_audio_url']!,
          _questionAudioUrlMeta,
        ),
      );
    }
    if (data.containsKey('question_video_url')) {
      context.handle(
        _questionVideoUrlMeta,
        questionVideoUrl.isAcceptableOrUnknown(
          data['question_video_url']!,
          _questionVideoUrlMeta,
        ),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('local_media_filenames')) {
      context.handle(
        _localMediaFilenamesMeta,
        localMediaFilenames.isAcceptableOrUnknown(
          data['local_media_filenames']!,
          _localMediaFilenamesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, sesiId};
  @override
  SoalOfflineTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoalOfflineTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      pertanyaan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pertanyaan'],
      )!,
      opsiA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opsi_a'],
      )!,
      opsiB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opsi_b'],
      )!,
      opsiC: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opsi_c'],
      )!,
      opsiD: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opsi_d'],
      ),
      jawabanBenar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jawaban_benar'],
      )!,
      nomorUrut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nomor_urut'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      ),
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori_id'],
      ),
      questionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_type'],
      )!,
      instruction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instruction'],
      ),
      questionImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_image_url'],
      ),
      questionAudioUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_audio_url'],
      ),
      questionVideoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_video_url'],
      ),
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
      localMediaFilenames: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_media_filenames'],
      ),
    );
  }

  @override
  $SoalOfflineTableTable createAlias(String alias) {
    return $SoalOfflineTableTable(attachedDatabase, alias);
  }
}

class SoalOfflineTableData extends DataClass
    implements Insertable<SoalOfflineTableData> {
  final String id;
  final String sesiId;
  final String pertanyaan;
  final String opsiA;
  final String opsiB;
  final String opsiC;
  final String? opsiD;
  final String jawabanBenar;
  final int nomorUrut;
  final String? levelId;
  final String? kategoriId;
  final String questionType;
  final String? instruction;
  final String? questionImageUrl;
  final String? questionAudioUrl;
  final String? questionVideoUrl;
  final String? optionsJson;
  final String? localMediaFilenames;
  const SoalOfflineTableData({
    required this.id,
    required this.sesiId,
    required this.pertanyaan,
    required this.opsiA,
    required this.opsiB,
    required this.opsiC,
    this.opsiD,
    required this.jawabanBenar,
    required this.nomorUrut,
    this.levelId,
    this.kategoriId,
    required this.questionType,
    this.instruction,
    this.questionImageUrl,
    this.questionAudioUrl,
    this.questionVideoUrl,
    this.optionsJson,
    this.localMediaFilenames,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['pertanyaan'] = Variable<String>(pertanyaan);
    map['opsi_a'] = Variable<String>(opsiA);
    map['opsi_b'] = Variable<String>(opsiB);
    map['opsi_c'] = Variable<String>(opsiC);
    if (!nullToAbsent || opsiD != null) {
      map['opsi_d'] = Variable<String>(opsiD);
    }
    map['jawaban_benar'] = Variable<String>(jawabanBenar);
    map['nomor_urut'] = Variable<int>(nomorUrut);
    if (!nullToAbsent || levelId != null) {
      map['level_id'] = Variable<String>(levelId);
    }
    if (!nullToAbsent || kategoriId != null) {
      map['kategori_id'] = Variable<String>(kategoriId);
    }
    map['question_type'] = Variable<String>(questionType);
    if (!nullToAbsent || instruction != null) {
      map['instruction'] = Variable<String>(instruction);
    }
    if (!nullToAbsent || questionImageUrl != null) {
      map['question_image_url'] = Variable<String>(questionImageUrl);
    }
    if (!nullToAbsent || questionAudioUrl != null) {
      map['question_audio_url'] = Variable<String>(questionAudioUrl);
    }
    if (!nullToAbsent || questionVideoUrl != null) {
      map['question_video_url'] = Variable<String>(questionVideoUrl);
    }
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    if (!nullToAbsent || localMediaFilenames != null) {
      map['local_media_filenames'] = Variable<String>(localMediaFilenames);
    }
    return map;
  }

  SoalOfflineTableCompanion toCompanion(bool nullToAbsent) {
    return SoalOfflineTableCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      pertanyaan: Value(pertanyaan),
      opsiA: Value(opsiA),
      opsiB: Value(opsiB),
      opsiC: Value(opsiC),
      opsiD: opsiD == null && nullToAbsent
          ? const Value.absent()
          : Value(opsiD),
      jawabanBenar: Value(jawabanBenar),
      nomorUrut: Value(nomorUrut),
      levelId: levelId == null && nullToAbsent
          ? const Value.absent()
          : Value(levelId),
      kategoriId: kategoriId == null && nullToAbsent
          ? const Value.absent()
          : Value(kategoriId),
      questionType: Value(questionType),
      instruction: instruction == null && nullToAbsent
          ? const Value.absent()
          : Value(instruction),
      questionImageUrl: questionImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(questionImageUrl),
      questionAudioUrl: questionAudioUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(questionAudioUrl),
      questionVideoUrl: questionVideoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(questionVideoUrl),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
      localMediaFilenames: localMediaFilenames == null && nullToAbsent
          ? const Value.absent()
          : Value(localMediaFilenames),
    );
  }

  factory SoalOfflineTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoalOfflineTableData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      pertanyaan: serializer.fromJson<String>(json['pertanyaan']),
      opsiA: serializer.fromJson<String>(json['opsiA']),
      opsiB: serializer.fromJson<String>(json['opsiB']),
      opsiC: serializer.fromJson<String>(json['opsiC']),
      opsiD: serializer.fromJson<String?>(json['opsiD']),
      jawabanBenar: serializer.fromJson<String>(json['jawabanBenar']),
      nomorUrut: serializer.fromJson<int>(json['nomorUrut']),
      levelId: serializer.fromJson<String?>(json['levelId']),
      kategoriId: serializer.fromJson<String?>(json['kategoriId']),
      questionType: serializer.fromJson<String>(json['questionType']),
      instruction: serializer.fromJson<String?>(json['instruction']),
      questionImageUrl: serializer.fromJson<String?>(json['questionImageUrl']),
      questionAudioUrl: serializer.fromJson<String?>(json['questionAudioUrl']),
      questionVideoUrl: serializer.fromJson<String?>(json['questionVideoUrl']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
      localMediaFilenames: serializer.fromJson<String?>(
        json['localMediaFilenames'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'pertanyaan': serializer.toJson<String>(pertanyaan),
      'opsiA': serializer.toJson<String>(opsiA),
      'opsiB': serializer.toJson<String>(opsiB),
      'opsiC': serializer.toJson<String>(opsiC),
      'opsiD': serializer.toJson<String?>(opsiD),
      'jawabanBenar': serializer.toJson<String>(jawabanBenar),
      'nomorUrut': serializer.toJson<int>(nomorUrut),
      'levelId': serializer.toJson<String?>(levelId),
      'kategoriId': serializer.toJson<String?>(kategoriId),
      'questionType': serializer.toJson<String>(questionType),
      'instruction': serializer.toJson<String?>(instruction),
      'questionImageUrl': serializer.toJson<String?>(questionImageUrl),
      'questionAudioUrl': serializer.toJson<String?>(questionAudioUrl),
      'questionVideoUrl': serializer.toJson<String?>(questionVideoUrl),
      'optionsJson': serializer.toJson<String?>(optionsJson),
      'localMediaFilenames': serializer.toJson<String?>(localMediaFilenames),
    };
  }

  SoalOfflineTableData copyWith({
    String? id,
    String? sesiId,
    String? pertanyaan,
    String? opsiA,
    String? opsiB,
    String? opsiC,
    Value<String?> opsiD = const Value.absent(),
    String? jawabanBenar,
    int? nomorUrut,
    Value<String?> levelId = const Value.absent(),
    Value<String?> kategoriId = const Value.absent(),
    String? questionType,
    Value<String?> instruction = const Value.absent(),
    Value<String?> questionImageUrl = const Value.absent(),
    Value<String?> questionAudioUrl = const Value.absent(),
    Value<String?> questionVideoUrl = const Value.absent(),
    Value<String?> optionsJson = const Value.absent(),
    Value<String?> localMediaFilenames = const Value.absent(),
  }) => SoalOfflineTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    pertanyaan: pertanyaan ?? this.pertanyaan,
    opsiA: opsiA ?? this.opsiA,
    opsiB: opsiB ?? this.opsiB,
    opsiC: opsiC ?? this.opsiC,
    opsiD: opsiD.present ? opsiD.value : this.opsiD,
    jawabanBenar: jawabanBenar ?? this.jawabanBenar,
    nomorUrut: nomorUrut ?? this.nomorUrut,
    levelId: levelId.present ? levelId.value : this.levelId,
    kategoriId: kategoriId.present ? kategoriId.value : this.kategoriId,
    questionType: questionType ?? this.questionType,
    instruction: instruction.present ? instruction.value : this.instruction,
    questionImageUrl: questionImageUrl.present
        ? questionImageUrl.value
        : this.questionImageUrl,
    questionAudioUrl: questionAudioUrl.present
        ? questionAudioUrl.value
        : this.questionAudioUrl,
    questionVideoUrl: questionVideoUrl.present
        ? questionVideoUrl.value
        : this.questionVideoUrl,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
    localMediaFilenames: localMediaFilenames.present
        ? localMediaFilenames.value
        : this.localMediaFilenames,
  );
  SoalOfflineTableData copyWithCompanion(SoalOfflineTableCompanion data) {
    return SoalOfflineTableData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      pertanyaan: data.pertanyaan.present
          ? data.pertanyaan.value
          : this.pertanyaan,
      opsiA: data.opsiA.present ? data.opsiA.value : this.opsiA,
      opsiB: data.opsiB.present ? data.opsiB.value : this.opsiB,
      opsiC: data.opsiC.present ? data.opsiC.value : this.opsiC,
      opsiD: data.opsiD.present ? data.opsiD.value : this.opsiD,
      jawabanBenar: data.jawabanBenar.present
          ? data.jawabanBenar.value
          : this.jawabanBenar,
      nomorUrut: data.nomorUrut.present ? data.nomorUrut.value : this.nomorUrut,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      questionType: data.questionType.present
          ? data.questionType.value
          : this.questionType,
      instruction: data.instruction.present
          ? data.instruction.value
          : this.instruction,
      questionImageUrl: data.questionImageUrl.present
          ? data.questionImageUrl.value
          : this.questionImageUrl,
      questionAudioUrl: data.questionAudioUrl.present
          ? data.questionAudioUrl.value
          : this.questionAudioUrl,
      questionVideoUrl: data.questionVideoUrl.present
          ? data.questionVideoUrl.value
          : this.questionVideoUrl,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      localMediaFilenames: data.localMediaFilenames.present
          ? data.localMediaFilenames.value
          : this.localMediaFilenames,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoalOfflineTableData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('pertanyaan: $pertanyaan, ')
          ..write('opsiA: $opsiA, ')
          ..write('opsiB: $opsiB, ')
          ..write('opsiC: $opsiC, ')
          ..write('opsiD: $opsiD, ')
          ..write('jawabanBenar: $jawabanBenar, ')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('levelId: $levelId, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('questionType: $questionType, ')
          ..write('instruction: $instruction, ')
          ..write('questionImageUrl: $questionImageUrl, ')
          ..write('questionAudioUrl: $questionAudioUrl, ')
          ..write('questionVideoUrl: $questionVideoUrl, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('localMediaFilenames: $localMediaFilenames')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sesiId,
    pertanyaan,
    opsiA,
    opsiB,
    opsiC,
    opsiD,
    jawabanBenar,
    nomorUrut,
    levelId,
    kategoriId,
    questionType,
    instruction,
    questionImageUrl,
    questionAudioUrl,
    questionVideoUrl,
    optionsJson,
    localMediaFilenames,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoalOfflineTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.pertanyaan == this.pertanyaan &&
          other.opsiA == this.opsiA &&
          other.opsiB == this.opsiB &&
          other.opsiC == this.opsiC &&
          other.opsiD == this.opsiD &&
          other.jawabanBenar == this.jawabanBenar &&
          other.nomorUrut == this.nomorUrut &&
          other.levelId == this.levelId &&
          other.kategoriId == this.kategoriId &&
          other.questionType == this.questionType &&
          other.instruction == this.instruction &&
          other.questionImageUrl == this.questionImageUrl &&
          other.questionAudioUrl == this.questionAudioUrl &&
          other.questionVideoUrl == this.questionVideoUrl &&
          other.optionsJson == this.optionsJson &&
          other.localMediaFilenames == this.localMediaFilenames);
}

class SoalOfflineTableCompanion extends UpdateCompanion<SoalOfflineTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> pertanyaan;
  final Value<String> opsiA;
  final Value<String> opsiB;
  final Value<String> opsiC;
  final Value<String?> opsiD;
  final Value<String> jawabanBenar;
  final Value<int> nomorUrut;
  final Value<String?> levelId;
  final Value<String?> kategoriId;
  final Value<String> questionType;
  final Value<String?> instruction;
  final Value<String?> questionImageUrl;
  final Value<String?> questionAudioUrl;
  final Value<String?> questionVideoUrl;
  final Value<String?> optionsJson;
  final Value<String?> localMediaFilenames;
  final Value<int> rowid;
  const SoalOfflineTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.pertanyaan = const Value.absent(),
    this.opsiA = const Value.absent(),
    this.opsiB = const Value.absent(),
    this.opsiC = const Value.absent(),
    this.opsiD = const Value.absent(),
    this.jawabanBenar = const Value.absent(),
    this.nomorUrut = const Value.absent(),
    this.levelId = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.questionType = const Value.absent(),
    this.instruction = const Value.absent(),
    this.questionImageUrl = const Value.absent(),
    this.questionAudioUrl = const Value.absent(),
    this.questionVideoUrl = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.localMediaFilenames = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoalOfflineTableCompanion.insert({
    required String id,
    required String sesiId,
    required String pertanyaan,
    required String opsiA,
    required String opsiB,
    required String opsiC,
    this.opsiD = const Value.absent(),
    required String jawabanBenar,
    required int nomorUrut,
    this.levelId = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.questionType = const Value.absent(),
    this.instruction = const Value.absent(),
    this.questionImageUrl = const Value.absent(),
    this.questionAudioUrl = const Value.absent(),
    this.questionVideoUrl = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.localMediaFilenames = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       pertanyaan = Value(pertanyaan),
       opsiA = Value(opsiA),
       opsiB = Value(opsiB),
       opsiC = Value(opsiC),
       jawabanBenar = Value(jawabanBenar),
       nomorUrut = Value(nomorUrut);
  static Insertable<SoalOfflineTableData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? pertanyaan,
    Expression<String>? opsiA,
    Expression<String>? opsiB,
    Expression<String>? opsiC,
    Expression<String>? opsiD,
    Expression<String>? jawabanBenar,
    Expression<int>? nomorUrut,
    Expression<String>? levelId,
    Expression<String>? kategoriId,
    Expression<String>? questionType,
    Expression<String>? instruction,
    Expression<String>? questionImageUrl,
    Expression<String>? questionAudioUrl,
    Expression<String>? questionVideoUrl,
    Expression<String>? optionsJson,
    Expression<String>? localMediaFilenames,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (pertanyaan != null) 'pertanyaan': pertanyaan,
      if (opsiA != null) 'opsi_a': opsiA,
      if (opsiB != null) 'opsi_b': opsiB,
      if (opsiC != null) 'opsi_c': opsiC,
      if (opsiD != null) 'opsi_d': opsiD,
      if (jawabanBenar != null) 'jawaban_benar': jawabanBenar,
      if (nomorUrut != null) 'nomor_urut': nomorUrut,
      if (levelId != null) 'level_id': levelId,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (questionType != null) 'question_type': questionType,
      if (instruction != null) 'instruction': instruction,
      if (questionImageUrl != null) 'question_image_url': questionImageUrl,
      if (questionAudioUrl != null) 'question_audio_url': questionAudioUrl,
      if (questionVideoUrl != null) 'question_video_url': questionVideoUrl,
      if (optionsJson != null) 'options_json': optionsJson,
      if (localMediaFilenames != null)
        'local_media_filenames': localMediaFilenames,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoalOfflineTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? pertanyaan,
    Value<String>? opsiA,
    Value<String>? opsiB,
    Value<String>? opsiC,
    Value<String?>? opsiD,
    Value<String>? jawabanBenar,
    Value<int>? nomorUrut,
    Value<String?>? levelId,
    Value<String?>? kategoriId,
    Value<String>? questionType,
    Value<String?>? instruction,
    Value<String?>? questionImageUrl,
    Value<String?>? questionAudioUrl,
    Value<String?>? questionVideoUrl,
    Value<String?>? optionsJson,
    Value<String?>? localMediaFilenames,
    Value<int>? rowid,
  }) {
    return SoalOfflineTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      pertanyaan: pertanyaan ?? this.pertanyaan,
      opsiA: opsiA ?? this.opsiA,
      opsiB: opsiB ?? this.opsiB,
      opsiC: opsiC ?? this.opsiC,
      opsiD: opsiD ?? this.opsiD,
      jawabanBenar: jawabanBenar ?? this.jawabanBenar,
      nomorUrut: nomorUrut ?? this.nomorUrut,
      levelId: levelId ?? this.levelId,
      kategoriId: kategoriId ?? this.kategoriId,
      questionType: questionType ?? this.questionType,
      instruction: instruction ?? this.instruction,
      questionImageUrl: questionImageUrl ?? this.questionImageUrl,
      questionAudioUrl: questionAudioUrl ?? this.questionAudioUrl,
      questionVideoUrl: questionVideoUrl ?? this.questionVideoUrl,
      optionsJson: optionsJson ?? this.optionsJson,
      localMediaFilenames: localMediaFilenames ?? this.localMediaFilenames,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (pertanyaan.present) {
      map['pertanyaan'] = Variable<String>(pertanyaan.value);
    }
    if (opsiA.present) {
      map['opsi_a'] = Variable<String>(opsiA.value);
    }
    if (opsiB.present) {
      map['opsi_b'] = Variable<String>(opsiB.value);
    }
    if (opsiC.present) {
      map['opsi_c'] = Variable<String>(opsiC.value);
    }
    if (opsiD.present) {
      map['opsi_d'] = Variable<String>(opsiD.value);
    }
    if (jawabanBenar.present) {
      map['jawaban_benar'] = Variable<String>(jawabanBenar.value);
    }
    if (nomorUrut.present) {
      map['nomor_urut'] = Variable<int>(nomorUrut.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<String>(kategoriId.value);
    }
    if (questionType.present) {
      map['question_type'] = Variable<String>(questionType.value);
    }
    if (instruction.present) {
      map['instruction'] = Variable<String>(instruction.value);
    }
    if (questionImageUrl.present) {
      map['question_image_url'] = Variable<String>(questionImageUrl.value);
    }
    if (questionAudioUrl.present) {
      map['question_audio_url'] = Variable<String>(questionAudioUrl.value);
    }
    if (questionVideoUrl.present) {
      map['question_video_url'] = Variable<String>(questionVideoUrl.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (localMediaFilenames.present) {
      map['local_media_filenames'] = Variable<String>(
        localMediaFilenames.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoalOfflineTableCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('pertanyaan: $pertanyaan, ')
          ..write('opsiA: $opsiA, ')
          ..write('opsiB: $opsiB, ')
          ..write('opsiC: $opsiC, ')
          ..write('opsiD: $opsiD, ')
          ..write('jawabanBenar: $jawabanBenar, ')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('levelId: $levelId, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('questionType: $questionType, ')
          ..write('instruction: $instruction, ')
          ..write('questionImageUrl: $questionImageUrl, ')
          ..write('questionAudioUrl: $questionAudioUrl, ')
          ..write('questionVideoUrl: $questionVideoUrl, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('localMediaFilenames: $localMediaFilenames, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SiswaOfflineTableTable extends SiswaOfflineTable
    with TableInfo<$SiswaOfflineTableTable, SiswaOfflineTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SiswaOfflineTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaLengkapMeta = const VerificationMeta(
    'namaLengkap',
  );
  @override
  late final GeneratedColumn<String> namaLengkap = GeneratedColumn<String>(
    'nama_lengkap',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinMeta = const VerificationMeta('pin');
  @override
  late final GeneratedColumn<String> pin = GeneratedColumn<String>(
    'pin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasIdMeta = const VerificationMeta(
    'kelasId',
  );
  @override
  late final GeneratedColumn<String> kelasId = GeneratedColumn<String>(
    'kelas_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schoolIdMeta = const VerificationMeta(
    'schoolId',
  );
  @override
  late final GeneratedColumn<String> schoolId = GeneratedColumn<String>(
    'school_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    namaLengkap,
    username,
    pin,
    kelasId,
    schoolId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'siswa_offline';
  @override
  VerificationContext validateIntegrity(
    Insertable<SiswaOfflineTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('nama_lengkap')) {
      context.handle(
        _namaLengkapMeta,
        namaLengkap.isAcceptableOrUnknown(
          data['nama_lengkap']!,
          _namaLengkapMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaLengkapMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('pin')) {
      context.handle(
        _pinMeta,
        pin.isAcceptableOrUnknown(data['pin']!, _pinMeta),
      );
    } else if (isInserting) {
      context.missing(_pinMeta);
    }
    if (data.containsKey('kelas_id')) {
      context.handle(
        _kelasIdMeta,
        kelasId.isAcceptableOrUnknown(data['kelas_id']!, _kelasIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasIdMeta);
    }
    if (data.containsKey('school_id')) {
      context.handle(
        _schoolIdMeta,
        schoolId.isAcceptableOrUnknown(data['school_id']!, _schoolIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, sesiId};
  @override
  SiswaOfflineTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SiswaOfflineTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      namaLengkap: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_lengkap'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      pin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin'],
      )!,
      kelasId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelas_id'],
      )!,
      schoolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_id'],
      ),
    );
  }

  @override
  $SiswaOfflineTableTable createAlias(String alias) {
    return $SiswaOfflineTableTable(attachedDatabase, alias);
  }
}

class SiswaOfflineTableData extends DataClass
    implements Insertable<SiswaOfflineTableData> {
  final String id;
  final String sesiId;
  final String namaLengkap;
  final String username;
  final String pin;
  final String kelasId;
  final String? schoolId;
  const SiswaOfflineTableData({
    required this.id,
    required this.sesiId,
    required this.namaLengkap,
    required this.username,
    required this.pin,
    required this.kelasId,
    this.schoolId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['nama_lengkap'] = Variable<String>(namaLengkap);
    map['username'] = Variable<String>(username);
    map['pin'] = Variable<String>(pin);
    map['kelas_id'] = Variable<String>(kelasId);
    if (!nullToAbsent || schoolId != null) {
      map['school_id'] = Variable<String>(schoolId);
    }
    return map;
  }

  SiswaOfflineTableCompanion toCompanion(bool nullToAbsent) {
    return SiswaOfflineTableCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      namaLengkap: Value(namaLengkap),
      username: Value(username),
      pin: Value(pin),
      kelasId: Value(kelasId),
      schoolId: schoolId == null && nullToAbsent
          ? const Value.absent()
          : Value(schoolId),
    );
  }

  factory SiswaOfflineTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SiswaOfflineTableData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      namaLengkap: serializer.fromJson<String>(json['namaLengkap']),
      username: serializer.fromJson<String>(json['username']),
      pin: serializer.fromJson<String>(json['pin']),
      kelasId: serializer.fromJson<String>(json['kelasId']),
      schoolId: serializer.fromJson<String?>(json['schoolId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'namaLengkap': serializer.toJson<String>(namaLengkap),
      'username': serializer.toJson<String>(username),
      'pin': serializer.toJson<String>(pin),
      'kelasId': serializer.toJson<String>(kelasId),
      'schoolId': serializer.toJson<String?>(schoolId),
    };
  }

  SiswaOfflineTableData copyWith({
    String? id,
    String? sesiId,
    String? namaLengkap,
    String? username,
    String? pin,
    String? kelasId,
    Value<String?> schoolId = const Value.absent(),
  }) => SiswaOfflineTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    namaLengkap: namaLengkap ?? this.namaLengkap,
    username: username ?? this.username,
    pin: pin ?? this.pin,
    kelasId: kelasId ?? this.kelasId,
    schoolId: schoolId.present ? schoolId.value : this.schoolId,
  );
  SiswaOfflineTableData copyWithCompanion(SiswaOfflineTableCompanion data) {
    return SiswaOfflineTableData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      namaLengkap: data.namaLengkap.present
          ? data.namaLengkap.value
          : this.namaLengkap,
      username: data.username.present ? data.username.value : this.username,
      pin: data.pin.present ? data.pin.value : this.pin,
      kelasId: data.kelasId.present ? data.kelasId.value : this.kelasId,
      schoolId: data.schoolId.present ? data.schoolId.value : this.schoolId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SiswaOfflineTableData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('namaLengkap: $namaLengkap, ')
          ..write('username: $username, ')
          ..write('pin: $pin, ')
          ..write('kelasId: $kelasId, ')
          ..write('schoolId: $schoolId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sesiId, namaLengkap, username, pin, kelasId, schoolId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SiswaOfflineTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.namaLengkap == this.namaLengkap &&
          other.username == this.username &&
          other.pin == this.pin &&
          other.kelasId == this.kelasId &&
          other.schoolId == this.schoolId);
}

class SiswaOfflineTableCompanion
    extends UpdateCompanion<SiswaOfflineTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> namaLengkap;
  final Value<String> username;
  final Value<String> pin;
  final Value<String> kelasId;
  final Value<String?> schoolId;
  final Value<int> rowid;
  const SiswaOfflineTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.namaLengkap = const Value.absent(),
    this.username = const Value.absent(),
    this.pin = const Value.absent(),
    this.kelasId = const Value.absent(),
    this.schoolId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SiswaOfflineTableCompanion.insert({
    required String id,
    required String sesiId,
    required String namaLengkap,
    required String username,
    required String pin,
    required String kelasId,
    this.schoolId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       namaLengkap = Value(namaLengkap),
       username = Value(username),
       pin = Value(pin),
       kelasId = Value(kelasId);
  static Insertable<SiswaOfflineTableData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? namaLengkap,
    Expression<String>? username,
    Expression<String>? pin,
    Expression<String>? kelasId,
    Expression<String>? schoolId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (namaLengkap != null) 'nama_lengkap': namaLengkap,
      if (username != null) 'username': username,
      if (pin != null) 'pin': pin,
      if (kelasId != null) 'kelas_id': kelasId,
      if (schoolId != null) 'school_id': schoolId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SiswaOfflineTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? namaLengkap,
    Value<String>? username,
    Value<String>? pin,
    Value<String>? kelasId,
    Value<String?>? schoolId,
    Value<int>? rowid,
  }) {
    return SiswaOfflineTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      username: username ?? this.username,
      pin: pin ?? this.pin,
      kelasId: kelasId ?? this.kelasId,
      schoolId: schoolId ?? this.schoolId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (namaLengkap.present) {
      map['nama_lengkap'] = Variable<String>(namaLengkap.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (pin.present) {
      map['pin'] = Variable<String>(pin.value);
    }
    if (kelasId.present) {
      map['kelas_id'] = Variable<String>(kelasId.value);
    }
    if (schoolId.present) {
      map['school_id'] = Variable<String>(schoolId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SiswaOfflineTableCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('namaLengkap: $namaLengkap, ')
          ..write('username: $username, ')
          ..write('pin: $pin, ')
          ..write('kelasId: $kelasId, ')
          ..write('schoolId: $schoolId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubmissionTableTable extends SubmissionTable
    with TableInfo<$SubmissionTableTable, SubmissionTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubmissionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siswaIdMeta = const VerificationMeta(
    'siswaId',
  );
  @override
  late final GeneratedColumn<String> siswaId = GeneratedColumn<String>(
    'siswa_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jawabanMeta = const VerificationMeta(
    'jawaban',
  );
  @override
  late final GeneratedColumn<String> jawaban = GeneratedColumn<String>(
    'jawaban',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _submittedAtMeta = const VerificationMeta(
    'submittedAt',
  );
  @override
  late final GeneratedColumn<DateTime> submittedAt = GeneratedColumn<DateTime>(
    'submitted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    siswaId,
    jawaban,
    submittedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'submission';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubmissionTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('siswa_id')) {
      context.handle(
        _siswaIdMeta,
        siswaId.isAcceptableOrUnknown(data['siswa_id']!, _siswaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_siswaIdMeta);
    }
    if (data.containsKey('jawaban')) {
      context.handle(
        _jawabanMeta,
        jawaban.isAcceptableOrUnknown(data['jawaban']!, _jawabanMeta),
      );
    } else if (isInserting) {
      context.missing(_jawabanMeta);
    }
    if (data.containsKey('submitted_at')) {
      context.handle(
        _submittedAtMeta,
        submittedAt.isAcceptableOrUnknown(
          data['submitted_at']!,
          _submittedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_submittedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {siswaId, sesiId};
  @override
  SubmissionTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubmissionTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      siswaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}siswa_id'],
      )!,
      jawaban: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jawaban'],
      )!,
      submittedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}submitted_at'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $SubmissionTableTable createAlias(String alias) {
    return $SubmissionTableTable(attachedDatabase, alias);
  }
}

class SubmissionTableData extends DataClass
    implements Insertable<SubmissionTableData> {
  final String id;
  final String sesiId;
  final String siswaId;
  final String jawaban;
  final DateTime submittedAt;
  final bool isSynced;
  const SubmissionTableData({
    required this.id,
    required this.sesiId,
    required this.siswaId,
    required this.jawaban,
    required this.submittedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['siswa_id'] = Variable<String>(siswaId);
    map['jawaban'] = Variable<String>(jawaban);
    map['submitted_at'] = Variable<DateTime>(submittedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  SubmissionTableCompanion toCompanion(bool nullToAbsent) {
    return SubmissionTableCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      siswaId: Value(siswaId),
      jawaban: Value(jawaban),
      submittedAt: Value(submittedAt),
      isSynced: Value(isSynced),
    );
  }

  factory SubmissionTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubmissionTableData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      siswaId: serializer.fromJson<String>(json['siswaId']),
      jawaban: serializer.fromJson<String>(json['jawaban']),
      submittedAt: serializer.fromJson<DateTime>(json['submittedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'siswaId': serializer.toJson<String>(siswaId),
      'jawaban': serializer.toJson<String>(jawaban),
      'submittedAt': serializer.toJson<DateTime>(submittedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  SubmissionTableData copyWith({
    String? id,
    String? sesiId,
    String? siswaId,
    String? jawaban,
    DateTime? submittedAt,
    bool? isSynced,
  }) => SubmissionTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    siswaId: siswaId ?? this.siswaId,
    jawaban: jawaban ?? this.jawaban,
    submittedAt: submittedAt ?? this.submittedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  SubmissionTableData copyWithCompanion(SubmissionTableCompanion data) {
    return SubmissionTableData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      siswaId: data.siswaId.present ? data.siswaId.value : this.siswaId,
      jawaban: data.jawaban.present ? data.jawaban.value : this.jawaban,
      submittedAt: data.submittedAt.present
          ? data.submittedAt.value
          : this.submittedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubmissionTableData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('siswaId: $siswaId, ')
          ..write('jawaban: $jawaban, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sesiId, siswaId, jawaban, submittedAt, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubmissionTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.siswaId == this.siswaId &&
          other.jawaban == this.jawaban &&
          other.submittedAt == this.submittedAt &&
          other.isSynced == this.isSynced);
}

class SubmissionTableCompanion extends UpdateCompanion<SubmissionTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> siswaId;
  final Value<String> jawaban;
  final Value<DateTime> submittedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const SubmissionTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.siswaId = const Value.absent(),
    this.jawaban = const Value.absent(),
    this.submittedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubmissionTableCompanion.insert({
    required String id,
    required String sesiId,
    required String siswaId,
    required String jawaban,
    required DateTime submittedAt,
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       siswaId = Value(siswaId),
       jawaban = Value(jawaban),
       submittedAt = Value(submittedAt);
  static Insertable<SubmissionTableData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? siswaId,
    Expression<String>? jawaban,
    Expression<DateTime>? submittedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (siswaId != null) 'siswa_id': siswaId,
      if (jawaban != null) 'jawaban': jawaban,
      if (submittedAt != null) 'submitted_at': submittedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubmissionTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? siswaId,
    Value<String>? jawaban,
    Value<DateTime>? submittedAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return SubmissionTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      siswaId: siswaId ?? this.siswaId,
      jawaban: jawaban ?? this.jawaban,
      submittedAt: submittedAt ?? this.submittedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (siswaId.present) {
      map['siswa_id'] = Variable<String>(siswaId.value);
    }
    if (jawaban.present) {
      map['jawaban'] = Variable<String>(jawaban.value);
    }
    if (submittedAt.present) {
      map['submitted_at'] = Variable<DateTime>(submittedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubmissionTableCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('siswaId: $siswaId, ')
          ..write('jawaban: $jawaban, ')
          ..write('submittedAt: $submittedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaketOfflineTableTable extends PaketOfflineTable
    with TableInfo<$PaketOfflineTableTable, PaketOfflineTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaketOfflineTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectAreaMeta = const VerificationMeta(
    'subjectArea',
  );
  @override
  late final GeneratedColumn<String> subjectArea = GeneratedColumn<String>(
    'subject_area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalLevelMeta = const VerificationMeta(
    'totalLevel',
  );
  @override
  late final GeneratedColumn<int> totalLevel = GeneratedColumn<int>(
    'total_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSoalMeta = const VerificationMeta(
    'totalSoal',
  );
  @override
  late final GeneratedColumn<int> totalSoal = GeneratedColumn<int>(
    'total_soal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelsJsonMeta = const VerificationMeta(
    'levelsJson',
  );
  @override
  late final GeneratedColumn<String> levelsJson = GeneratedColumn<String>(
    'levels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    nama,
    subjectArea,
    totalLevel,
    totalSoal,
    levelsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paket_offline';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaketOfflineTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('subject_area')) {
      context.handle(
        _subjectAreaMeta,
        subjectArea.isAcceptableOrUnknown(
          data['subject_area']!,
          _subjectAreaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectAreaMeta);
    }
    if (data.containsKey('total_level')) {
      context.handle(
        _totalLevelMeta,
        totalLevel.isAcceptableOrUnknown(data['total_level']!, _totalLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_totalLevelMeta);
    }
    if (data.containsKey('total_soal')) {
      context.handle(
        _totalSoalMeta,
        totalSoal.isAcceptableOrUnknown(data['total_soal']!, _totalSoalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalSoalMeta);
    }
    if (data.containsKey('levels_json')) {
      context.handle(
        _levelsJsonMeta,
        levelsJson.isAcceptableOrUnknown(data['levels_json']!, _levelsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_levelsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id, sesiId};
  @override
  PaketOfflineTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaketOfflineTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      subjectArea: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_area'],
      )!,
      totalLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_level'],
      )!,
      totalSoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_soal'],
      )!,
      levelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}levels_json'],
      )!,
    );
  }

  @override
  $PaketOfflineTableTable createAlias(String alias) {
    return $PaketOfflineTableTable(attachedDatabase, alias);
  }
}

class PaketOfflineTableData extends DataClass
    implements Insertable<PaketOfflineTableData> {
  final String id;
  final String sesiId;
  final String nama;
  final String subjectArea;
  final int totalLevel;
  final int totalSoal;
  final String levelsJson;
  const PaketOfflineTableData({
    required this.id,
    required this.sesiId,
    required this.nama,
    required this.subjectArea,
    required this.totalLevel,
    required this.totalSoal,
    required this.levelsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['nama'] = Variable<String>(nama);
    map['subject_area'] = Variable<String>(subjectArea);
    map['total_level'] = Variable<int>(totalLevel);
    map['total_soal'] = Variable<int>(totalSoal);
    map['levels_json'] = Variable<String>(levelsJson);
    return map;
  }

  PaketOfflineTableCompanion toCompanion(bool nullToAbsent) {
    return PaketOfflineTableCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      nama: Value(nama),
      subjectArea: Value(subjectArea),
      totalLevel: Value(totalLevel),
      totalSoal: Value(totalSoal),
      levelsJson: Value(levelsJson),
    );
  }

  factory PaketOfflineTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaketOfflineTableData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      nama: serializer.fromJson<String>(json['nama']),
      subjectArea: serializer.fromJson<String>(json['subjectArea']),
      totalLevel: serializer.fromJson<int>(json['totalLevel']),
      totalSoal: serializer.fromJson<int>(json['totalSoal']),
      levelsJson: serializer.fromJson<String>(json['levelsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'nama': serializer.toJson<String>(nama),
      'subjectArea': serializer.toJson<String>(subjectArea),
      'totalLevel': serializer.toJson<int>(totalLevel),
      'totalSoal': serializer.toJson<int>(totalSoal),
      'levelsJson': serializer.toJson<String>(levelsJson),
    };
  }

  PaketOfflineTableData copyWith({
    String? id,
    String? sesiId,
    String? nama,
    String? subjectArea,
    int? totalLevel,
    int? totalSoal,
    String? levelsJson,
  }) => PaketOfflineTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    nama: nama ?? this.nama,
    subjectArea: subjectArea ?? this.subjectArea,
    totalLevel: totalLevel ?? this.totalLevel,
    totalSoal: totalSoal ?? this.totalSoal,
    levelsJson: levelsJson ?? this.levelsJson,
  );
  PaketOfflineTableData copyWithCompanion(PaketOfflineTableCompanion data) {
    return PaketOfflineTableData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      nama: data.nama.present ? data.nama.value : this.nama,
      subjectArea: data.subjectArea.present
          ? data.subjectArea.value
          : this.subjectArea,
      totalLevel: data.totalLevel.present
          ? data.totalLevel.value
          : this.totalLevel,
      totalSoal: data.totalSoal.present ? data.totalSoal.value : this.totalSoal,
      levelsJson: data.levelsJson.present
          ? data.levelsJson.value
          : this.levelsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaketOfflineTableData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('nama: $nama, ')
          ..write('subjectArea: $subjectArea, ')
          ..write('totalLevel: $totalLevel, ')
          ..write('totalSoal: $totalSoal, ')
          ..write('levelsJson: $levelsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sesiId,
    nama,
    subjectArea,
    totalLevel,
    totalSoal,
    levelsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaketOfflineTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.nama == this.nama &&
          other.subjectArea == this.subjectArea &&
          other.totalLevel == this.totalLevel &&
          other.totalSoal == this.totalSoal &&
          other.levelsJson == this.levelsJson);
}

class PaketOfflineTableCompanion
    extends UpdateCompanion<PaketOfflineTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> nama;
  final Value<String> subjectArea;
  final Value<int> totalLevel;
  final Value<int> totalSoal;
  final Value<String> levelsJson;
  final Value<int> rowid;
  const PaketOfflineTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.nama = const Value.absent(),
    this.subjectArea = const Value.absent(),
    this.totalLevel = const Value.absent(),
    this.totalSoal = const Value.absent(),
    this.levelsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaketOfflineTableCompanion.insert({
    required String id,
    required String sesiId,
    required String nama,
    required String subjectArea,
    required int totalLevel,
    required int totalSoal,
    required String levelsJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       nama = Value(nama),
       subjectArea = Value(subjectArea),
       totalLevel = Value(totalLevel),
       totalSoal = Value(totalSoal),
       levelsJson = Value(levelsJson);
  static Insertable<PaketOfflineTableData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? nama,
    Expression<String>? subjectArea,
    Expression<int>? totalLevel,
    Expression<int>? totalSoal,
    Expression<String>? levelsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (nama != null) 'nama': nama,
      if (subjectArea != null) 'subject_area': subjectArea,
      if (totalLevel != null) 'total_level': totalLevel,
      if (totalSoal != null) 'total_soal': totalSoal,
      if (levelsJson != null) 'levels_json': levelsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaketOfflineTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? nama,
    Value<String>? subjectArea,
    Value<int>? totalLevel,
    Value<int>? totalSoal,
    Value<String>? levelsJson,
    Value<int>? rowid,
  }) {
    return PaketOfflineTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      nama: nama ?? this.nama,
      subjectArea: subjectArea ?? this.subjectArea,
      totalLevel: totalLevel ?? this.totalLevel,
      totalSoal: totalSoal ?? this.totalSoal,
      levelsJson: levelsJson ?? this.levelsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (subjectArea.present) {
      map['subject_area'] = Variable<String>(subjectArea.value);
    }
    if (totalLevel.present) {
      map['total_level'] = Variable<int>(totalLevel.value);
    }
    if (totalSoal.present) {
      map['total_soal'] = Variable<int>(totalSoal.value);
    }
    if (levelsJson.present) {
      map['levels_json'] = Variable<String>(levelsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaketOfflineTableCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('nama: $nama, ')
          ..write('subjectArea: $subjectArea, ')
          ..write('totalLevel: $totalLevel, ')
          ..write('totalSoal: $totalSoal, ')
          ..write('levelsJson: $levelsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineAssessmentSessionTableTable extends OfflineAssessmentSessionTable
    with
        TableInfo<
          $OfflineAssessmentSessionTableTable,
          OfflineAssessmentSessionTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineAssessmentSessionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schoolIdMeta = const VerificationMeta(
    'schoolId',
  );
  @override
  late final GeneratedColumn<String> schoolId = GeneratedColumn<String>(
    'school_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelIdMeta = const VerificationMeta(
    'levelId',
  );
  @override
  late final GeneratedColumn<String> levelId = GeneratedColumn<String>(
    'level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentLevelIdMeta = const VerificationMeta(
    'currentLevelId',
  );
  @override
  late final GeneratedColumn<String> currentLevelId = GeneratedColumn<String>(
    'current_level_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessIdMeta = const VerificationMeta(
    'accessId',
  );
  @override
  late final GeneratedColumn<String> accessId = GeneratedColumn<String>(
    'access_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Tahap 1'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _timeSpentSecMeta = const VerificationMeta(
    'timeSpentSec',
  );
  @override
  late final GeneratedColumn<int> timeSpentSec = GeneratedColumn<int>(
    'time_spent_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptNumberMeta = const VerificationMeta(
    'attemptNumber',
  );
  @override
  late final GeneratedColumn<int> attemptNumber = GeneratedColumn<int>(
    'attempt_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isVoidMeta = const VerificationMeta('isVoid');
  @override
  late final GeneratedColumn<bool> isVoid = GeneratedColumn<bool>(
    'is_void',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_void" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cheatStrikesMeta = const VerificationMeta(
    'cheatStrikes',
  );
  @override
  late final GeneratedColumn<int> cheatStrikes = GeneratedColumn<int>(
    'cheat_strikes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isPassedMeta = const VerificationMeta(
    'isPassed',
  );
  @override
  late final GeneratedColumn<bool> isPassed = GeneratedColumn<bool>(
    'is_passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_passed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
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
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    studentId,
    schoolId,
    categoryId,
    levelId,
    currentLevelId,
    accessId,
    phase,
    status,
    score,
    timeSpentSec,
    attemptNumber,
    isVoid,
    cheatStrikes,
    isPassed,
    startedAt,
    completedAt,
    syncStatus,
    isSynced,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_assessment_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineAssessmentSessionTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('school_id')) {
      context.handle(
        _schoolIdMeta,
        schoolId.isAcceptableOrUnknown(data['school_id']!, _schoolIdMeta),
      );
    } else if (isInserting) {
      context.missing(_schoolIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('level_id')) {
      context.handle(
        _levelIdMeta,
        levelId.isAcceptableOrUnknown(data['level_id']!, _levelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_levelIdMeta);
    }
    if (data.containsKey('current_level_id')) {
      context.handle(
        _currentLevelIdMeta,
        currentLevelId.isAcceptableOrUnknown(
          data['current_level_id']!,
          _currentLevelIdMeta,
        ),
      );
    }
    if (data.containsKey('access_id')) {
      context.handle(
        _accessIdMeta,
        accessId.isAcceptableOrUnknown(data['access_id']!, _accessIdMeta),
      );
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('time_spent_sec')) {
      context.handle(
        _timeSpentSecMeta,
        timeSpentSec.isAcceptableOrUnknown(
          data['time_spent_sec']!,
          _timeSpentSecMeta,
        ),
      );
    }
    if (data.containsKey('attempt_number')) {
      context.handle(
        _attemptNumberMeta,
        attemptNumber.isAcceptableOrUnknown(
          data['attempt_number']!,
          _attemptNumberMeta,
        ),
      );
    }
    if (data.containsKey('is_void')) {
      context.handle(
        _isVoidMeta,
        isVoid.isAcceptableOrUnknown(data['is_void']!, _isVoidMeta),
      );
    }
    if (data.containsKey('cheat_strikes')) {
      context.handle(
        _cheatStrikesMeta,
        cheatStrikes.isAcceptableOrUnknown(
          data['cheat_strikes']!,
          _cheatStrikesMeta,
        ),
      );
    }
    if (data.containsKey('is_passed')) {
      context.handle(
        _isPassedMeta,
        isPassed.isAcceptableOrUnknown(data['is_passed']!, _isPassedMeta),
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
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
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
  OfflineAssessmentSessionTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineAssessmentSessionTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_id'],
      )!,
      schoolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}school_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      levelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_id'],
      )!,
      currentLevelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_level_id'],
      ),
      accessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_id'],
      ),
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
      timeSpentSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_spent_sec'],
      )!,
      attemptNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_number'],
      )!,
      isVoid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_void'],
      )!,
      cheatStrikes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cheat_strikes'],
      )!,
      isPassed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_passed'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $OfflineAssessmentSessionTableTable createAlias(String alias) {
    return $OfflineAssessmentSessionTableTable(attachedDatabase, alias);
  }
}

class OfflineAssessmentSessionTableData extends DataClass
    implements Insertable<OfflineAssessmentSessionTableData> {
  final String id;
  final String sesiId;
  final String studentId;
  final String schoolId;
  final String categoryId;
  final String levelId;
  final String? currentLevelId;
  final String? accessId;
  final String phase;
  final String status;
  final double score;
  final int timeSpentSec;
  final int attemptNumber;
  final bool isVoid;
  final int cheatStrikes;
  final bool isPassed;
  final DateTime startedAt;
  final DateTime completedAt;
  final String syncStatus;
  final bool isSynced;
  final DateTime? syncedAt;
  const OfflineAssessmentSessionTableData({
    required this.id,
    required this.sesiId,
    required this.studentId,
    required this.schoolId,
    required this.categoryId,
    required this.levelId,
    this.currentLevelId,
    this.accessId,
    required this.phase,
    required this.status,
    required this.score,
    required this.timeSpentSec,
    required this.attemptNumber,
    required this.isVoid,
    required this.cheatStrikes,
    required this.isPassed,
    required this.startedAt,
    required this.completedAt,
    required this.syncStatus,
    required this.isSynced,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['student_id'] = Variable<String>(studentId);
    map['school_id'] = Variable<String>(schoolId);
    map['category_id'] = Variable<String>(categoryId);
    map['level_id'] = Variable<String>(levelId);
    if (!nullToAbsent || currentLevelId != null) {
      map['current_level_id'] = Variable<String>(currentLevelId);
    }
    if (!nullToAbsent || accessId != null) {
      map['access_id'] = Variable<String>(accessId);
    }
    map['phase'] = Variable<String>(phase);
    map['status'] = Variable<String>(status);
    map['score'] = Variable<double>(score);
    map['time_spent_sec'] = Variable<int>(timeSpentSec);
    map['attempt_number'] = Variable<int>(attemptNumber);
    map['is_void'] = Variable<bool>(isVoid);
    map['cheat_strikes'] = Variable<int>(cheatStrikes);
    map['is_passed'] = Variable<bool>(isPassed);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  OfflineAssessmentSessionTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineAssessmentSessionTableCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      studentId: Value(studentId),
      schoolId: Value(schoolId),
      categoryId: Value(categoryId),
      levelId: Value(levelId),
      currentLevelId: currentLevelId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentLevelId),
      accessId: accessId == null && nullToAbsent
          ? const Value.absent()
          : Value(accessId),
      phase: Value(phase),
      status: Value(status),
      score: Value(score),
      timeSpentSec: Value(timeSpentSec),
      attemptNumber: Value(attemptNumber),
      isVoid: Value(isVoid),
      cheatStrikes: Value(cheatStrikes),
      isPassed: Value(isPassed),
      startedAt: Value(startedAt),
      completedAt: Value(completedAt),
      syncStatus: Value(syncStatus),
      isSynced: Value(isSynced),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory OfflineAssessmentSessionTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineAssessmentSessionTableData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      studentId: serializer.fromJson<String>(json['studentId']),
      schoolId: serializer.fromJson<String>(json['schoolId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      levelId: serializer.fromJson<String>(json['levelId']),
      currentLevelId: serializer.fromJson<String?>(json['currentLevelId']),
      accessId: serializer.fromJson<String?>(json['accessId']),
      phase: serializer.fromJson<String>(json['phase']),
      status: serializer.fromJson<String>(json['status']),
      score: serializer.fromJson<double>(json['score']),
      timeSpentSec: serializer.fromJson<int>(json['timeSpentSec']),
      attemptNumber: serializer.fromJson<int>(json['attemptNumber']),
      isVoid: serializer.fromJson<bool>(json['isVoid']),
      cheatStrikes: serializer.fromJson<int>(json['cheatStrikes']),
      isPassed: serializer.fromJson<bool>(json['isPassed']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'studentId': serializer.toJson<String>(studentId),
      'schoolId': serializer.toJson<String>(schoolId),
      'categoryId': serializer.toJson<String>(categoryId),
      'levelId': serializer.toJson<String>(levelId),
      'currentLevelId': serializer.toJson<String?>(currentLevelId),
      'accessId': serializer.toJson<String?>(accessId),
      'phase': serializer.toJson<String>(phase),
      'status': serializer.toJson<String>(status),
      'score': serializer.toJson<double>(score),
      'timeSpentSec': serializer.toJson<int>(timeSpentSec),
      'attemptNumber': serializer.toJson<int>(attemptNumber),
      'isVoid': serializer.toJson<bool>(isVoid),
      'cheatStrikes': serializer.toJson<int>(cheatStrikes),
      'isPassed': serializer.toJson<bool>(isPassed),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'isSynced': serializer.toJson<bool>(isSynced),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  OfflineAssessmentSessionTableData copyWith({
    String? id,
    String? sesiId,
    String? studentId,
    String? schoolId,
    String? categoryId,
    String? levelId,
    Value<String?> currentLevelId = const Value.absent(),
    Value<String?> accessId = const Value.absent(),
    String? phase,
    String? status,
    double? score,
    int? timeSpentSec,
    int? attemptNumber,
    bool? isVoid,
    int? cheatStrikes,
    bool? isPassed,
    DateTime? startedAt,
    DateTime? completedAt,
    String? syncStatus,
    bool? isSynced,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => OfflineAssessmentSessionTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    studentId: studentId ?? this.studentId,
    schoolId: schoolId ?? this.schoolId,
    categoryId: categoryId ?? this.categoryId,
    levelId: levelId ?? this.levelId,
    currentLevelId: currentLevelId.present
        ? currentLevelId.value
        : this.currentLevelId,
    accessId: accessId.present ? accessId.value : this.accessId,
    phase: phase ?? this.phase,
    status: status ?? this.status,
    score: score ?? this.score,
    timeSpentSec: timeSpentSec ?? this.timeSpentSec,
    attemptNumber: attemptNumber ?? this.attemptNumber,
    isVoid: isVoid ?? this.isVoid,
    cheatStrikes: cheatStrikes ?? this.cheatStrikes,
    isPassed: isPassed ?? this.isPassed,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
    syncStatus: syncStatus ?? this.syncStatus,
    isSynced: isSynced ?? this.isSynced,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  OfflineAssessmentSessionTableData copyWithCompanion(
    OfflineAssessmentSessionTableCompanion data,
  ) {
    return OfflineAssessmentSessionTableData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      schoolId: data.schoolId.present ? data.schoolId.value : this.schoolId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      levelId: data.levelId.present ? data.levelId.value : this.levelId,
      currentLevelId: data.currentLevelId.present
          ? data.currentLevelId.value
          : this.currentLevelId,
      accessId: data.accessId.present ? data.accessId.value : this.accessId,
      phase: data.phase.present ? data.phase.value : this.phase,
      status: data.status.present ? data.status.value : this.status,
      score: data.score.present ? data.score.value : this.score,
      timeSpentSec: data.timeSpentSec.present
          ? data.timeSpentSec.value
          : this.timeSpentSec,
      attemptNumber: data.attemptNumber.present
          ? data.attemptNumber.value
          : this.attemptNumber,
      isVoid: data.isVoid.present ? data.isVoid.value : this.isVoid,
      cheatStrikes: data.cheatStrikes.present
          ? data.cheatStrikes.value
          : this.cheatStrikes,
      isPassed: data.isPassed.present ? data.isPassed.value : this.isPassed,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineAssessmentSessionTableData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('studentId: $studentId, ')
          ..write('schoolId: $schoolId, ')
          ..write('categoryId: $categoryId, ')
          ..write('levelId: $levelId, ')
          ..write('currentLevelId: $currentLevelId, ')
          ..write('accessId: $accessId, ')
          ..write('phase: $phase, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('timeSpentSec: $timeSpentSec, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('isVoid: $isVoid, ')
          ..write('cheatStrikes: $cheatStrikes, ')
          ..write('isPassed: $isPassed, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    sesiId,
    studentId,
    schoolId,
    categoryId,
    levelId,
    currentLevelId,
    accessId,
    phase,
    status,
    score,
    timeSpentSec,
    attemptNumber,
    isVoid,
    cheatStrikes,
    isPassed,
    startedAt,
    completedAt,
    syncStatus,
    isSynced,
    syncedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineAssessmentSessionTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.studentId == this.studentId &&
          other.schoolId == this.schoolId &&
          other.categoryId == this.categoryId &&
          other.levelId == this.levelId &&
          other.currentLevelId == this.currentLevelId &&
          other.accessId == this.accessId &&
          other.phase == this.phase &&
          other.status == this.status &&
          other.score == this.score &&
          other.timeSpentSec == this.timeSpentSec &&
          other.attemptNumber == this.attemptNumber &&
          other.isVoid == this.isVoid &&
          other.cheatStrikes == this.cheatStrikes &&
          other.isPassed == this.isPassed &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.syncStatus == this.syncStatus &&
          other.isSynced == this.isSynced &&
          other.syncedAt == this.syncedAt);
}

class OfflineAssessmentSessionTableCompanion
    extends UpdateCompanion<OfflineAssessmentSessionTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> studentId;
  final Value<String> schoolId;
  final Value<String> categoryId;
  final Value<String> levelId;
  final Value<String?> currentLevelId;
  final Value<String?> accessId;
  final Value<String> phase;
  final Value<String> status;
  final Value<double> score;
  final Value<int> timeSpentSec;
  final Value<int> attemptNumber;
  final Value<bool> isVoid;
  final Value<int> cheatStrikes;
  final Value<bool> isPassed;
  final Value<DateTime> startedAt;
  final Value<DateTime> completedAt;
  final Value<String> syncStatus;
  final Value<bool> isSynced;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const OfflineAssessmentSessionTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.schoolId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.levelId = const Value.absent(),
    this.currentLevelId = const Value.absent(),
    this.accessId = const Value.absent(),
    this.phase = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.timeSpentSec = const Value.absent(),
    this.attemptNumber = const Value.absent(),
    this.isVoid = const Value.absent(),
    this.cheatStrikes = const Value.absent(),
    this.isPassed = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineAssessmentSessionTableCompanion.insert({
    required String id,
    required String sesiId,
    required String studentId,
    required String schoolId,
    required String categoryId,
    required String levelId,
    this.currentLevelId = const Value.absent(),
    this.accessId = const Value.absent(),
    this.phase = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.timeSpentSec = const Value.absent(),
    this.attemptNumber = const Value.absent(),
    this.isVoid = const Value.absent(),
    this.cheatStrikes = const Value.absent(),
    this.isPassed = const Value.absent(),
    required DateTime startedAt,
    required DateTime completedAt,
    this.syncStatus = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       studentId = Value(studentId),
       schoolId = Value(schoolId),
       categoryId = Value(categoryId),
       levelId = Value(levelId),
       startedAt = Value(startedAt),
       completedAt = Value(completedAt);
  static Insertable<OfflineAssessmentSessionTableData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? studentId,
    Expression<String>? schoolId,
    Expression<String>? categoryId,
    Expression<String>? levelId,
    Expression<String>? currentLevelId,
    Expression<String>? accessId,
    Expression<String>? phase,
    Expression<String>? status,
    Expression<double>? score,
    Expression<int>? timeSpentSec,
    Expression<int>? attemptNumber,
    Expression<bool>? isVoid,
    Expression<int>? cheatStrikes,
    Expression<bool>? isPassed,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? syncStatus,
    Expression<bool>? isSynced,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (studentId != null) 'student_id': studentId,
      if (schoolId != null) 'school_id': schoolId,
      if (categoryId != null) 'category_id': categoryId,
      if (levelId != null) 'level_id': levelId,
      if (currentLevelId != null) 'current_level_id': currentLevelId,
      if (accessId != null) 'access_id': accessId,
      if (phase != null) 'phase': phase,
      if (status != null) 'status': status,
      if (score != null) 'score': score,
      if (timeSpentSec != null) 'time_spent_sec': timeSpentSec,
      if (attemptNumber != null) 'attempt_number': attemptNumber,
      if (isVoid != null) 'is_void': isVoid,
      if (cheatStrikes != null) 'cheat_strikes': cheatStrikes,
      if (isPassed != null) 'is_passed': isPassed,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isSynced != null) 'is_synced': isSynced,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineAssessmentSessionTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? studentId,
    Value<String>? schoolId,
    Value<String>? categoryId,
    Value<String>? levelId,
    Value<String?>? currentLevelId,
    Value<String?>? accessId,
    Value<String>? phase,
    Value<String>? status,
    Value<double>? score,
    Value<int>? timeSpentSec,
    Value<int>? attemptNumber,
    Value<bool>? isVoid,
    Value<int>? cheatStrikes,
    Value<bool>? isPassed,
    Value<DateTime>? startedAt,
    Value<DateTime>? completedAt,
    Value<String>? syncStatus,
    Value<bool>? isSynced,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return OfflineAssessmentSessionTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      studentId: studentId ?? this.studentId,
      schoolId: schoolId ?? this.schoolId,
      categoryId: categoryId ?? this.categoryId,
      levelId: levelId ?? this.levelId,
      currentLevelId: currentLevelId ?? this.currentLevelId,
      accessId: accessId ?? this.accessId,
      phase: phase ?? this.phase,
      status: status ?? this.status,
      score: score ?? this.score,
      timeSpentSec: timeSpentSec ?? this.timeSpentSec,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      isVoid: isVoid ?? this.isVoid,
      cheatStrikes: cheatStrikes ?? this.cheatStrikes,
      isPassed: isPassed ?? this.isPassed,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isSynced: isSynced ?? this.isSynced,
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
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (schoolId.present) {
      map['school_id'] = Variable<String>(schoolId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (levelId.present) {
      map['level_id'] = Variable<String>(levelId.value);
    }
    if (currentLevelId.present) {
      map['current_level_id'] = Variable<String>(currentLevelId.value);
    }
    if (accessId.present) {
      map['access_id'] = Variable<String>(accessId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (timeSpentSec.present) {
      map['time_spent_sec'] = Variable<int>(timeSpentSec.value);
    }
    if (attemptNumber.present) {
      map['attempt_number'] = Variable<int>(attemptNumber.value);
    }
    if (isVoid.present) {
      map['is_void'] = Variable<bool>(isVoid.value);
    }
    if (cheatStrikes.present) {
      map['cheat_strikes'] = Variable<int>(cheatStrikes.value);
    }
    if (isPassed.present) {
      map['is_passed'] = Variable<bool>(isPassed.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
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
    return (StringBuffer('OfflineAssessmentSessionTableCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('studentId: $studentId, ')
          ..write('schoolId: $schoolId, ')
          ..write('categoryId: $categoryId, ')
          ..write('levelId: $levelId, ')
          ..write('currentLevelId: $currentLevelId, ')
          ..write('accessId: $accessId, ')
          ..write('phase: $phase, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('timeSpentSec: $timeSpentSec, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('isVoid: $isVoid, ')
          ..write('cheatStrikes: $cheatStrikes, ')
          ..write('isPassed: $isPassed, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineStudentAnswerTableTable extends OfflineStudentAnswerTable
    with
        TableInfo<
          $OfflineStudentAnswerTableTable,
          OfflineStudentAnswerTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineStudentAnswerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerDataMeta = const VerificationMeta(
    'answerData',
  );
  @override
  late final GeneratedColumn<String> answerData = GeneratedColumn<String>(
    'answer_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeSpentSecMeta = const VerificationMeta(
    'timeSpentSec',
  );
  @override
  late final GeneratedColumn<int> timeSpentSec = GeneratedColumn<int>(
    'time_spent_sec',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('answered'),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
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
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    questionId,
    answerData,
    isCorrect,
    score,
    timeSpentSec,
    status,
    answeredAt,
    syncStatus,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_student_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineStudentAnswerTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('answer_data')) {
      context.handle(
        _answerDataMeta,
        answerData.isAcceptableOrUnknown(data['answer_data']!, _answerDataMeta),
      );
    } else if (isInserting) {
      context.missing(_answerDataMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('time_spent_sec')) {
      context.handle(
        _timeSpentSecMeta,
        timeSpentSec.isAcceptableOrUnknown(
          data['time_spent_sec']!,
          _timeSpentSecMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineStudentAnswerTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineStudentAnswerTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      answerData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer_data'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
      timeSpentSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_spent_sec'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $OfflineStudentAnswerTableTable createAlias(String alias) {
    return $OfflineStudentAnswerTableTable(attachedDatabase, alias);
  }
}

class OfflineStudentAnswerTableData extends DataClass
    implements Insertable<OfflineStudentAnswerTableData> {
  final String id;
  final String sessionId;
  final String questionId;
  final String answerData;
  final bool? isCorrect;
  final double? score;
  final int? timeSpentSec;
  final String status;
  final DateTime answeredAt;
  final String syncStatus;
  final bool isSynced;
  const OfflineStudentAnswerTableData({
    required this.id,
    required this.sessionId,
    required this.questionId,
    required this.answerData,
    this.isCorrect,
    this.score,
    this.timeSpentSec,
    required this.status,
    required this.answeredAt,
    required this.syncStatus,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['question_id'] = Variable<String>(questionId);
    map['answer_data'] = Variable<String>(answerData);
    if (!nullToAbsent || isCorrect != null) {
      map['is_correct'] = Variable<bool>(isCorrect);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    if (!nullToAbsent || timeSpentSec != null) {
      map['time_spent_sec'] = Variable<int>(timeSpentSec);
    }
    map['status'] = Variable<String>(status);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    map['sync_status'] = Variable<String>(syncStatus);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  OfflineStudentAnswerTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineStudentAnswerTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      questionId: Value(questionId),
      answerData: Value(answerData),
      isCorrect: isCorrect == null && nullToAbsent
          ? const Value.absent()
          : Value(isCorrect),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      timeSpentSec: timeSpentSec == null && nullToAbsent
          ? const Value.absent()
          : Value(timeSpentSec),
      status: Value(status),
      answeredAt: Value(answeredAt),
      syncStatus: Value(syncStatus),
      isSynced: Value(isSynced),
    );
  }

  factory OfflineStudentAnswerTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineStudentAnswerTableData(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      answerData: serializer.fromJson<String>(json['answerData']),
      isCorrect: serializer.fromJson<bool?>(json['isCorrect']),
      score: serializer.fromJson<double?>(json['score']),
      timeSpentSec: serializer.fromJson<int?>(json['timeSpentSec']),
      status: serializer.fromJson<String>(json['status']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'questionId': serializer.toJson<String>(questionId),
      'answerData': serializer.toJson<String>(answerData),
      'isCorrect': serializer.toJson<bool?>(isCorrect),
      'score': serializer.toJson<double?>(score),
      'timeSpentSec': serializer.toJson<int?>(timeSpentSec),
      'status': serializer.toJson<String>(status),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  OfflineStudentAnswerTableData copyWith({
    String? id,
    String? sessionId,
    String? questionId,
    String? answerData,
    Value<bool?> isCorrect = const Value.absent(),
    Value<double?> score = const Value.absent(),
    Value<int?> timeSpentSec = const Value.absent(),
    String? status,
    DateTime? answeredAt,
    String? syncStatus,
    bool? isSynced,
  }) => OfflineStudentAnswerTableData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    questionId: questionId ?? this.questionId,
    answerData: answerData ?? this.answerData,
    isCorrect: isCorrect.present ? isCorrect.value : this.isCorrect,
    score: score.present ? score.value : this.score,
    timeSpentSec: timeSpentSec.present ? timeSpentSec.value : this.timeSpentSec,
    status: status ?? this.status,
    answeredAt: answeredAt ?? this.answeredAt,
    syncStatus: syncStatus ?? this.syncStatus,
    isSynced: isSynced ?? this.isSynced,
  );
  OfflineStudentAnswerTableData copyWithCompanion(
    OfflineStudentAnswerTableCompanion data,
  ) {
    return OfflineStudentAnswerTableData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      answerData: data.answerData.present
          ? data.answerData.value
          : this.answerData,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      score: data.score.present ? data.score.value : this.score,
      timeSpentSec: data.timeSpentSec.present
          ? data.timeSpentSec.value
          : this.timeSpentSec,
      status: data.status.present ? data.status.value : this.status,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineStudentAnswerTableData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('answerData: $answerData, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('timeSpentSec: $timeSpentSec, ')
          ..write('status: $status, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    questionId,
    answerData,
    isCorrect,
    score,
    timeSpentSec,
    status,
    answeredAt,
    syncStatus,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineStudentAnswerTableData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.questionId == this.questionId &&
          other.answerData == this.answerData &&
          other.isCorrect == this.isCorrect &&
          other.score == this.score &&
          other.timeSpentSec == this.timeSpentSec &&
          other.status == this.status &&
          other.answeredAt == this.answeredAt &&
          other.syncStatus == this.syncStatus &&
          other.isSynced == this.isSynced);
}

class OfflineStudentAnswerTableCompanion
    extends UpdateCompanion<OfflineStudentAnswerTableData> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> questionId;
  final Value<String> answerData;
  final Value<bool?> isCorrect;
  final Value<double?> score;
  final Value<int?> timeSpentSec;
  final Value<String> status;
  final Value<DateTime> answeredAt;
  final Value<String> syncStatus;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const OfflineStudentAnswerTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.answerData = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.score = const Value.absent(),
    this.timeSpentSec = const Value.absent(),
    this.status = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineStudentAnswerTableCompanion.insert({
    required String id,
    required String sessionId,
    required String questionId,
    required String answerData,
    this.isCorrect = const Value.absent(),
    this.score = const Value.absent(),
    this.timeSpentSec = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime answeredAt,
    this.syncStatus = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       questionId = Value(questionId),
       answerData = Value(answerData),
       answeredAt = Value(answeredAt);
  static Insertable<OfflineStudentAnswerTableData> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? questionId,
    Expression<String>? answerData,
    Expression<bool>? isCorrect,
    Expression<double>? score,
    Expression<int>? timeSpentSec,
    Expression<String>? status,
    Expression<DateTime>? answeredAt,
    Expression<String>? syncStatus,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (questionId != null) 'question_id': questionId,
      if (answerData != null) 'answer_data': answerData,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (score != null) 'score': score,
      if (timeSpentSec != null) 'time_spent_sec': timeSpentSec,
      if (status != null) 'status': status,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineStudentAnswerTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? questionId,
    Value<String>? answerData,
    Value<bool?>? isCorrect,
    Value<double?>? score,
    Value<int?>? timeSpentSec,
    Value<String>? status,
    Value<DateTime>? answeredAt,
    Value<String>? syncStatus,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return OfflineStudentAnswerTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      questionId: questionId ?? this.questionId,
      answerData: answerData ?? this.answerData,
      isCorrect: isCorrect ?? this.isCorrect,
      score: score ?? this.score,
      timeSpentSec: timeSpentSec ?? this.timeSpentSec,
      status: status ?? this.status,
      answeredAt: answeredAt ?? this.answeredAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (answerData.present) {
      map['answer_data'] = Variable<String>(answerData.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (timeSpentSec.present) {
      map['time_spent_sec'] = Variable<int>(timeSpentSec.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineStudentAnswerTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('questionId: $questionId, ')
          ..write('answerData: $answerData, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('score: $score, ')
          ..write('timeSpentSec: $timeSpentSec, ')
          ..write('status: $status, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SesiTableTable sesiTable = $SesiTableTable(this);
  late final $SoalOfflineTableTable soalOfflineTable = $SoalOfflineTableTable(
    this,
  );
  late final $SiswaOfflineTableTable siswaOfflineTable =
      $SiswaOfflineTableTable(this);
  late final $SubmissionTableTable submissionTable = $SubmissionTableTable(
    this,
  );
  late final $PaketOfflineTableTable paketOfflineTable =
      $PaketOfflineTableTable(this);
  late final $OfflineAssessmentSessionTableTable offlineAssessmentSessionTable =
      $OfflineAssessmentSessionTableTable(this);
  late final $OfflineStudentAnswerTableTable offlineStudentAnswerTable =
      $OfflineStudentAnswerTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sesiTable,
    soalOfflineTable,
    siswaOfflineTable,
    submissionTable,
    paketOfflineTable,
    offlineAssessmentSessionTable,
    offlineStudentAnswerTable,
  ];
}

typedef $$SesiTableTableCreateCompanionBuilder =
    SesiTableCompanion Function({
      required String id,
      required String kelasId,
      required String kelasNama,
      required String paketId,
      required String paketNama,
      required String faseUjian,
      required DateTime dimulaiPada,
      Value<DateTime?> diakhiriPada,
      Value<bool> isSynced,
      Value<String> status,
      Value<String?> accessId,
      Value<String?> phaseRequestId,
      Value<DateTime?> validUntil,
      Value<String?> schoolId,
      Value<int> rowid,
    });
typedef $$SesiTableTableUpdateCompanionBuilder =
    SesiTableCompanion Function({
      Value<String> id,
      Value<String> kelasId,
      Value<String> kelasNama,
      Value<String> paketId,
      Value<String> paketNama,
      Value<String> faseUjian,
      Value<DateTime> dimulaiPada,
      Value<DateTime?> diakhiriPada,
      Value<bool> isSynced,
      Value<String> status,
      Value<String?> accessId,
      Value<String?> phaseRequestId,
      Value<DateTime?> validUntil,
      Value<String?> schoolId,
      Value<int> rowid,
    });

class $$SesiTableTableFilterComposer
    extends Composer<_$AppDatabase, $SesiTableTable> {
  $$SesiTableTableFilterComposer({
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

  ColumnFilters<String> get kelasId => $composableBuilder(
    column: $table.kelasId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelasNama => $composableBuilder(
    column: $table.kelasNama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paketId => $composableBuilder(
    column: $table.paketId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paketNama => $composableBuilder(
    column: $table.paketNama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faseUjian => $composableBuilder(
    column: $table.faseUjian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dimulaiPada => $composableBuilder(
    column: $table.dimulaiPada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get diakhiriPada => $composableBuilder(
    column: $table.diakhiriPada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessId => $composableBuilder(
    column: $table.accessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phaseRequestId => $composableBuilder(
    column: $table.phaseRequestId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SesiTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SesiTableTable> {
  $$SesiTableTableOrderingComposer({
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

  ColumnOrderings<String> get kelasId => $composableBuilder(
    column: $table.kelasId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelasNama => $composableBuilder(
    column: $table.kelasNama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paketId => $composableBuilder(
    column: $table.paketId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paketNama => $composableBuilder(
    column: $table.paketNama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faseUjian => $composableBuilder(
    column: $table.faseUjian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dimulaiPada => $composableBuilder(
    column: $table.dimulaiPada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get diakhiriPada => $composableBuilder(
    column: $table.diakhiriPada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessId => $composableBuilder(
    column: $table.accessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phaseRequestId => $composableBuilder(
    column: $table.phaseRequestId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SesiTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SesiTableTable> {
  $$SesiTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kelasId =>
      $composableBuilder(column: $table.kelasId, builder: (column) => column);

  GeneratedColumn<String> get kelasNama =>
      $composableBuilder(column: $table.kelasNama, builder: (column) => column);

  GeneratedColumn<String> get paketId =>
      $composableBuilder(column: $table.paketId, builder: (column) => column);

  GeneratedColumn<String> get paketNama =>
      $composableBuilder(column: $table.paketNama, builder: (column) => column);

  GeneratedColumn<String> get faseUjian =>
      $composableBuilder(column: $table.faseUjian, builder: (column) => column);

  GeneratedColumn<DateTime> get dimulaiPada => $composableBuilder(
    column: $table.dimulaiPada,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get diakhiriPada => $composableBuilder(
    column: $table.diakhiriPada,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get accessId =>
      $composableBuilder(column: $table.accessId, builder: (column) => column);

  GeneratedColumn<String> get phaseRequestId => $composableBuilder(
    column: $table.phaseRequestId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get validUntil => $composableBuilder(
    column: $table.validUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schoolId =>
      $composableBuilder(column: $table.schoolId, builder: (column) => column);
}

class $$SesiTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SesiTableTable,
          SesiTableData,
          $$SesiTableTableFilterComposer,
          $$SesiTableTableOrderingComposer,
          $$SesiTableTableAnnotationComposer,
          $$SesiTableTableCreateCompanionBuilder,
          $$SesiTableTableUpdateCompanionBuilder,
          (
            SesiTableData,
            BaseReferences<_$AppDatabase, $SesiTableTable, SesiTableData>,
          ),
          SesiTableData,
          PrefetchHooks Function()
        > {
  $$SesiTableTableTableManager(_$AppDatabase db, $SesiTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SesiTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SesiTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SesiTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kelasId = const Value.absent(),
                Value<String> kelasNama = const Value.absent(),
                Value<String> paketId = const Value.absent(),
                Value<String> paketNama = const Value.absent(),
                Value<String> faseUjian = const Value.absent(),
                Value<DateTime> dimulaiPada = const Value.absent(),
                Value<DateTime?> diakhiriPada = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> accessId = const Value.absent(),
                Value<String?> phaseRequestId = const Value.absent(),
                Value<DateTime?> validUntil = const Value.absent(),
                Value<String?> schoolId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SesiTableCompanion(
                id: id,
                kelasId: kelasId,
                kelasNama: kelasNama,
                paketId: paketId,
                paketNama: paketNama,
                faseUjian: faseUjian,
                dimulaiPada: dimulaiPada,
                diakhiriPada: diakhiriPada,
                isSynced: isSynced,
                status: status,
                accessId: accessId,
                phaseRequestId: phaseRequestId,
                validUntil: validUntil,
                schoolId: schoolId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kelasId,
                required String kelasNama,
                required String paketId,
                required String paketNama,
                required String faseUjian,
                required DateTime dimulaiPada,
                Value<DateTime?> diakhiriPada = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> accessId = const Value.absent(),
                Value<String?> phaseRequestId = const Value.absent(),
                Value<DateTime?> validUntil = const Value.absent(),
                Value<String?> schoolId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SesiTableCompanion.insert(
                id: id,
                kelasId: kelasId,
                kelasNama: kelasNama,
                paketId: paketId,
                paketNama: paketNama,
                faseUjian: faseUjian,
                dimulaiPada: dimulaiPada,
                diakhiriPada: diakhiriPada,
                isSynced: isSynced,
                status: status,
                accessId: accessId,
                phaseRequestId: phaseRequestId,
                validUntil: validUntil,
                schoolId: schoolId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SesiTableTable, SesiTableData>(table),
                  BaseReferences<_$AppDatabase, $SesiTableTable, SesiTableData>(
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

typedef $$SesiTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SesiTableTable,
      SesiTableData,
      $$SesiTableTableFilterComposer,
      $$SesiTableTableOrderingComposer,
      $$SesiTableTableAnnotationComposer,
      $$SesiTableTableCreateCompanionBuilder,
      $$SesiTableTableUpdateCompanionBuilder,
      (
        SesiTableData,
        BaseReferences<_$AppDatabase, $SesiTableTable, SesiTableData>,
      ),
      SesiTableData,
      PrefetchHooks Function()
    >;
typedef $$SoalOfflineTableTableCreateCompanionBuilder =
    SoalOfflineTableCompanion Function({
      required String id,
      required String sesiId,
      required String pertanyaan,
      required String opsiA,
      required String opsiB,
      required String opsiC,
      Value<String?> opsiD,
      required String jawabanBenar,
      required int nomorUrut,
      Value<String?> levelId,
      Value<String?> kategoriId,
      Value<String> questionType,
      Value<String?> instruction,
      Value<String?> questionImageUrl,
      Value<String?> questionAudioUrl,
      Value<String?> questionVideoUrl,
      Value<String?> optionsJson,
      Value<String?> localMediaFilenames,
      Value<int> rowid,
    });
typedef $$SoalOfflineTableTableUpdateCompanionBuilder =
    SoalOfflineTableCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> pertanyaan,
      Value<String> opsiA,
      Value<String> opsiB,
      Value<String> opsiC,
      Value<String?> opsiD,
      Value<String> jawabanBenar,
      Value<int> nomorUrut,
      Value<String?> levelId,
      Value<String?> kategoriId,
      Value<String> questionType,
      Value<String?> instruction,
      Value<String?> questionImageUrl,
      Value<String?> questionAudioUrl,
      Value<String?> questionVideoUrl,
      Value<String?> optionsJson,
      Value<String?> localMediaFilenames,
      Value<int> rowid,
    });

class $$SoalOfflineTableTableFilterComposer
    extends Composer<_$AppDatabase, $SoalOfflineTableTable> {
  $$SoalOfflineTableTableFilterComposer({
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

  ColumnFilters<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pertanyaan => $composableBuilder(
    column: $table.pertanyaan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opsiA => $composableBuilder(
    column: $table.opsiA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opsiB => $composableBuilder(
    column: $table.opsiB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opsiC => $composableBuilder(
    column: $table.opsiC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opsiD => $composableBuilder(
    column: $table.opsiD,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jawabanBenar => $composableBuilder(
    column: $table.jawabanBenar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nomorUrut => $composableBuilder(
    column: $table.nomorUrut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionImageUrl => $composableBuilder(
    column: $table.questionImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionAudioUrl => $composableBuilder(
    column: $table.questionAudioUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionVideoUrl => $composableBuilder(
    column: $table.questionVideoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localMediaFilenames => $composableBuilder(
    column: $table.localMediaFilenames,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SoalOfflineTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SoalOfflineTableTable> {
  $$SoalOfflineTableTableOrderingComposer({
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

  ColumnOrderings<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pertanyaan => $composableBuilder(
    column: $table.pertanyaan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opsiA => $composableBuilder(
    column: $table.opsiA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opsiB => $composableBuilder(
    column: $table.opsiB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opsiC => $composableBuilder(
    column: $table.opsiC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opsiD => $composableBuilder(
    column: $table.opsiD,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jawabanBenar => $composableBuilder(
    column: $table.jawabanBenar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nomorUrut => $composableBuilder(
    column: $table.nomorUrut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionImageUrl => $composableBuilder(
    column: $table.questionImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionAudioUrl => $composableBuilder(
    column: $table.questionAudioUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionVideoUrl => $composableBuilder(
    column: $table.questionVideoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localMediaFilenames => $composableBuilder(
    column: $table.localMediaFilenames,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SoalOfflineTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoalOfflineTableTable> {
  $$SoalOfflineTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sesiId =>
      $composableBuilder(column: $table.sesiId, builder: (column) => column);

  GeneratedColumn<String> get pertanyaan => $composableBuilder(
    column: $table.pertanyaan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opsiA =>
      $composableBuilder(column: $table.opsiA, builder: (column) => column);

  GeneratedColumn<String> get opsiB =>
      $composableBuilder(column: $table.opsiB, builder: (column) => column);

  GeneratedColumn<String> get opsiC =>
      $composableBuilder(column: $table.opsiC, builder: (column) => column);

  GeneratedColumn<String> get opsiD =>
      $composableBuilder(column: $table.opsiD, builder: (column) => column);

  GeneratedColumn<String> get jawabanBenar => $composableBuilder(
    column: $table.jawabanBenar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nomorUrut =>
      $composableBuilder(column: $table.nomorUrut, builder: (column) => column);

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<String> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionType => $composableBuilder(
    column: $table.questionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionImageUrl => $composableBuilder(
    column: $table.questionImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionAudioUrl => $composableBuilder(
    column: $table.questionAudioUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionVideoUrl => $composableBuilder(
    column: $table.questionVideoUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localMediaFilenames => $composableBuilder(
    column: $table.localMediaFilenames,
    builder: (column) => column,
  );
}

class $$SoalOfflineTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoalOfflineTableTable,
          SoalOfflineTableData,
          $$SoalOfflineTableTableFilterComposer,
          $$SoalOfflineTableTableOrderingComposer,
          $$SoalOfflineTableTableAnnotationComposer,
          $$SoalOfflineTableTableCreateCompanionBuilder,
          $$SoalOfflineTableTableUpdateCompanionBuilder,
          (
            SoalOfflineTableData,
            BaseReferences<
              _$AppDatabase,
              $SoalOfflineTableTable,
              SoalOfflineTableData
            >,
          ),
          SoalOfflineTableData,
          PrefetchHooks Function()
        > {
  $$SoalOfflineTableTableTableManager(
    _$AppDatabase db,
    $SoalOfflineTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoalOfflineTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoalOfflineTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoalOfflineTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> pertanyaan = const Value.absent(),
                Value<String> opsiA = const Value.absent(),
                Value<String> opsiB = const Value.absent(),
                Value<String> opsiC = const Value.absent(),
                Value<String?> opsiD = const Value.absent(),
                Value<String> jawabanBenar = const Value.absent(),
                Value<int> nomorUrut = const Value.absent(),
                Value<String?> levelId = const Value.absent(),
                Value<String?> kategoriId = const Value.absent(),
                Value<String> questionType = const Value.absent(),
                Value<String?> instruction = const Value.absent(),
                Value<String?> questionImageUrl = const Value.absent(),
                Value<String?> questionAudioUrl = const Value.absent(),
                Value<String?> questionVideoUrl = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<String?> localMediaFilenames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoalOfflineTableCompanion(
                id: id,
                sesiId: sesiId,
                pertanyaan: pertanyaan,
                opsiA: opsiA,
                opsiB: opsiB,
                opsiC: opsiC,
                opsiD: opsiD,
                jawabanBenar: jawabanBenar,
                nomorUrut: nomorUrut,
                levelId: levelId,
                kategoriId: kategoriId,
                questionType: questionType,
                instruction: instruction,
                questionImageUrl: questionImageUrl,
                questionAudioUrl: questionAudioUrl,
                questionVideoUrl: questionVideoUrl,
                optionsJson: optionsJson,
                localMediaFilenames: localMediaFilenames,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String pertanyaan,
                required String opsiA,
                required String opsiB,
                required String opsiC,
                Value<String?> opsiD = const Value.absent(),
                required String jawabanBenar,
                required int nomorUrut,
                Value<String?> levelId = const Value.absent(),
                Value<String?> kategoriId = const Value.absent(),
                Value<String> questionType = const Value.absent(),
                Value<String?> instruction = const Value.absent(),
                Value<String?> questionImageUrl = const Value.absent(),
                Value<String?> questionAudioUrl = const Value.absent(),
                Value<String?> questionVideoUrl = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<String?> localMediaFilenames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoalOfflineTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                pertanyaan: pertanyaan,
                opsiA: opsiA,
                opsiB: opsiB,
                opsiC: opsiC,
                opsiD: opsiD,
                jawabanBenar: jawabanBenar,
                nomorUrut: nomorUrut,
                levelId: levelId,
                kategoriId: kategoriId,
                questionType: questionType,
                instruction: instruction,
                questionImageUrl: questionImageUrl,
                questionAudioUrl: questionAudioUrl,
                questionVideoUrl: questionVideoUrl,
                optionsJson: optionsJson,
                localMediaFilenames: localMediaFilenames,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoalOfflineTableTable, SoalOfflineTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SoalOfflineTableTable,
                    SoalOfflineTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SoalOfflineTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoalOfflineTableTable,
      SoalOfflineTableData,
      $$SoalOfflineTableTableFilterComposer,
      $$SoalOfflineTableTableOrderingComposer,
      $$SoalOfflineTableTableAnnotationComposer,
      $$SoalOfflineTableTableCreateCompanionBuilder,
      $$SoalOfflineTableTableUpdateCompanionBuilder,
      (
        SoalOfflineTableData,
        BaseReferences<
          _$AppDatabase,
          $SoalOfflineTableTable,
          SoalOfflineTableData
        >,
      ),
      SoalOfflineTableData,
      PrefetchHooks Function()
    >;
typedef $$SiswaOfflineTableTableCreateCompanionBuilder =
    SiswaOfflineTableCompanion Function({
      required String id,
      required String sesiId,
      required String namaLengkap,
      required String username,
      required String pin,
      required String kelasId,
      Value<String?> schoolId,
      Value<int> rowid,
    });
typedef $$SiswaOfflineTableTableUpdateCompanionBuilder =
    SiswaOfflineTableCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> namaLengkap,
      Value<String> username,
      Value<String> pin,
      Value<String> kelasId,
      Value<String?> schoolId,
      Value<int> rowid,
    });

class $$SiswaOfflineTableTableFilterComposer
    extends Composer<_$AppDatabase, $SiswaOfflineTableTable> {
  $$SiswaOfflineTableTableFilterComposer({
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

  ColumnFilters<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaLengkap => $composableBuilder(
    column: $table.namaLengkap,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pin => $composableBuilder(
    column: $table.pin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelasId => $composableBuilder(
    column: $table.kelasId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SiswaOfflineTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SiswaOfflineTableTable> {
  $$SiswaOfflineTableTableOrderingComposer({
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

  ColumnOrderings<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaLengkap => $composableBuilder(
    column: $table.namaLengkap,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pin => $composableBuilder(
    column: $table.pin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelasId => $composableBuilder(
    column: $table.kelasId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SiswaOfflineTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SiswaOfflineTableTable> {
  $$SiswaOfflineTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sesiId =>
      $composableBuilder(column: $table.sesiId, builder: (column) => column);

  GeneratedColumn<String> get namaLengkap => $composableBuilder(
    column: $table.namaLengkap,
    builder: (column) => column,
  );

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get pin =>
      $composableBuilder(column: $table.pin, builder: (column) => column);

  GeneratedColumn<String> get kelasId =>
      $composableBuilder(column: $table.kelasId, builder: (column) => column);

  GeneratedColumn<String> get schoolId =>
      $composableBuilder(column: $table.schoolId, builder: (column) => column);
}

class $$SiswaOfflineTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SiswaOfflineTableTable,
          SiswaOfflineTableData,
          $$SiswaOfflineTableTableFilterComposer,
          $$SiswaOfflineTableTableOrderingComposer,
          $$SiswaOfflineTableTableAnnotationComposer,
          $$SiswaOfflineTableTableCreateCompanionBuilder,
          $$SiswaOfflineTableTableUpdateCompanionBuilder,
          (
            SiswaOfflineTableData,
            BaseReferences<
              _$AppDatabase,
              $SiswaOfflineTableTable,
              SiswaOfflineTableData
            >,
          ),
          SiswaOfflineTableData,
          PrefetchHooks Function()
        > {
  $$SiswaOfflineTableTableTableManager(
    _$AppDatabase db,
    $SiswaOfflineTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SiswaOfflineTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SiswaOfflineTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SiswaOfflineTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> namaLengkap = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> pin = const Value.absent(),
                Value<String> kelasId = const Value.absent(),
                Value<String?> schoolId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SiswaOfflineTableCompanion(
                id: id,
                sesiId: sesiId,
                namaLengkap: namaLengkap,
                username: username,
                pin: pin,
                kelasId: kelasId,
                schoolId: schoolId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String namaLengkap,
                required String username,
                required String pin,
                required String kelasId,
                Value<String?> schoolId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SiswaOfflineTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                namaLengkap: namaLengkap,
                username: username,
                pin: pin,
                kelasId: kelasId,
                schoolId: schoolId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SiswaOfflineTableTable, SiswaOfflineTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SiswaOfflineTableTable,
                    SiswaOfflineTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SiswaOfflineTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SiswaOfflineTableTable,
      SiswaOfflineTableData,
      $$SiswaOfflineTableTableFilterComposer,
      $$SiswaOfflineTableTableOrderingComposer,
      $$SiswaOfflineTableTableAnnotationComposer,
      $$SiswaOfflineTableTableCreateCompanionBuilder,
      $$SiswaOfflineTableTableUpdateCompanionBuilder,
      (
        SiswaOfflineTableData,
        BaseReferences<
          _$AppDatabase,
          $SiswaOfflineTableTable,
          SiswaOfflineTableData
        >,
      ),
      SiswaOfflineTableData,
      PrefetchHooks Function()
    >;
typedef $$SubmissionTableTableCreateCompanionBuilder =
    SubmissionTableCompanion Function({
      required String id,
      required String sesiId,
      required String siswaId,
      required String jawaban,
      required DateTime submittedAt,
      Value<bool> isSynced,
      Value<int> rowid,
    });
typedef $$SubmissionTableTableUpdateCompanionBuilder =
    SubmissionTableCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> siswaId,
      Value<String> jawaban,
      Value<DateTime> submittedAt,
      Value<bool> isSynced,
      Value<int> rowid,
    });

class $$SubmissionTableTableFilterComposer
    extends Composer<_$AppDatabase, $SubmissionTableTable> {
  $$SubmissionTableTableFilterComposer({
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

  ColumnFilters<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siswaId => $composableBuilder(
    column: $table.siswaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jawaban => $composableBuilder(
    column: $table.jawaban,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubmissionTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SubmissionTableTable> {
  $$SubmissionTableTableOrderingComposer({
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

  ColumnOrderings<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siswaId => $composableBuilder(
    column: $table.siswaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jawaban => $composableBuilder(
    column: $table.jawaban,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubmissionTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubmissionTableTable> {
  $$SubmissionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sesiId =>
      $composableBuilder(column: $table.sesiId, builder: (column) => column);

  GeneratedColumn<String> get siswaId =>
      $composableBuilder(column: $table.siswaId, builder: (column) => column);

  GeneratedColumn<String> get jawaban =>
      $composableBuilder(column: $table.jawaban, builder: (column) => column);

  GeneratedColumn<DateTime> get submittedAt => $composableBuilder(
    column: $table.submittedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$SubmissionTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubmissionTableTable,
          SubmissionTableData,
          $$SubmissionTableTableFilterComposer,
          $$SubmissionTableTableOrderingComposer,
          $$SubmissionTableTableAnnotationComposer,
          $$SubmissionTableTableCreateCompanionBuilder,
          $$SubmissionTableTableUpdateCompanionBuilder,
          (
            SubmissionTableData,
            BaseReferences<
              _$AppDatabase,
              $SubmissionTableTable,
              SubmissionTableData
            >,
          ),
          SubmissionTableData,
          PrefetchHooks Function()
        > {
  $$SubmissionTableTableTableManager(
    _$AppDatabase db,
    $SubmissionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubmissionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubmissionTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubmissionTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> siswaId = const Value.absent(),
                Value<String> jawaban = const Value.absent(),
                Value<DateTime> submittedAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmissionTableCompanion(
                id: id,
                sesiId: sesiId,
                siswaId: siswaId,
                jawaban: jawaban,
                submittedAt: submittedAt,
                isSynced: isSynced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String siswaId,
                required String jawaban,
                required DateTime submittedAt,
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmissionTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                siswaId: siswaId,
                jawaban: jawaban,
                submittedAt: submittedAt,
                isSynced: isSynced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubmissionTableTable, SubmissionTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SubmissionTableTable,
                    SubmissionTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubmissionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubmissionTableTable,
      SubmissionTableData,
      $$SubmissionTableTableFilterComposer,
      $$SubmissionTableTableOrderingComposer,
      $$SubmissionTableTableAnnotationComposer,
      $$SubmissionTableTableCreateCompanionBuilder,
      $$SubmissionTableTableUpdateCompanionBuilder,
      (
        SubmissionTableData,
        BaseReferences<
          _$AppDatabase,
          $SubmissionTableTable,
          SubmissionTableData
        >,
      ),
      SubmissionTableData,
      PrefetchHooks Function()
    >;
typedef $$PaketOfflineTableTableCreateCompanionBuilder =
    PaketOfflineTableCompanion Function({
      required String id,
      required String sesiId,
      required String nama,
      required String subjectArea,
      required int totalLevel,
      required int totalSoal,
      required String levelsJson,
      Value<int> rowid,
    });
typedef $$PaketOfflineTableTableUpdateCompanionBuilder =
    PaketOfflineTableCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> nama,
      Value<String> subjectArea,
      Value<int> totalLevel,
      Value<int> totalSoal,
      Value<String> levelsJson,
      Value<int> rowid,
    });

class $$PaketOfflineTableTableFilterComposer
    extends Composer<_$AppDatabase, $PaketOfflineTableTable> {
  $$PaketOfflineTableTableFilterComposer({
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

  ColumnFilters<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectArea => $composableBuilder(
    column: $table.subjectArea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLevel => $composableBuilder(
    column: $table.totalLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSoal => $composableBuilder(
    column: $table.totalSoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelsJson => $composableBuilder(
    column: $table.levelsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaketOfflineTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PaketOfflineTableTable> {
  $$PaketOfflineTableTableOrderingComposer({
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

  ColumnOrderings<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectArea => $composableBuilder(
    column: $table.subjectArea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLevel => $composableBuilder(
    column: $table.totalLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSoal => $composableBuilder(
    column: $table.totalSoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelsJson => $composableBuilder(
    column: $table.levelsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaketOfflineTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaketOfflineTableTable> {
  $$PaketOfflineTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sesiId =>
      $composableBuilder(column: $table.sesiId, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get subjectArea => $composableBuilder(
    column: $table.subjectArea,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalLevel => $composableBuilder(
    column: $table.totalLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSoal =>
      $composableBuilder(column: $table.totalSoal, builder: (column) => column);

  GeneratedColumn<String> get levelsJson => $composableBuilder(
    column: $table.levelsJson,
    builder: (column) => column,
  );
}

class $$PaketOfflineTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaketOfflineTableTable,
          PaketOfflineTableData,
          $$PaketOfflineTableTableFilterComposer,
          $$PaketOfflineTableTableOrderingComposer,
          $$PaketOfflineTableTableAnnotationComposer,
          $$PaketOfflineTableTableCreateCompanionBuilder,
          $$PaketOfflineTableTableUpdateCompanionBuilder,
          (
            PaketOfflineTableData,
            BaseReferences<
              _$AppDatabase,
              $PaketOfflineTableTable,
              PaketOfflineTableData
            >,
          ),
          PaketOfflineTableData,
          PrefetchHooks Function()
        > {
  $$PaketOfflineTableTableTableManager(
    _$AppDatabase db,
    $PaketOfflineTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaketOfflineTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaketOfflineTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaketOfflineTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> subjectArea = const Value.absent(),
                Value<int> totalLevel = const Value.absent(),
                Value<int> totalSoal = const Value.absent(),
                Value<String> levelsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaketOfflineTableCompanion(
                id: id,
                sesiId: sesiId,
                nama: nama,
                subjectArea: subjectArea,
                totalLevel: totalLevel,
                totalSoal: totalSoal,
                levelsJson: levelsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String nama,
                required String subjectArea,
                required int totalLevel,
                required int totalSoal,
                required String levelsJson,
                Value<int> rowid = const Value.absent(),
              }) => PaketOfflineTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                nama: nama,
                subjectArea: subjectArea,
                totalLevel: totalLevel,
                totalSoal: totalSoal,
                levelsJson: levelsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaketOfflineTableTable, PaketOfflineTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PaketOfflineTableTable,
                    PaketOfflineTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaketOfflineTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaketOfflineTableTable,
      PaketOfflineTableData,
      $$PaketOfflineTableTableFilterComposer,
      $$PaketOfflineTableTableOrderingComposer,
      $$PaketOfflineTableTableAnnotationComposer,
      $$PaketOfflineTableTableCreateCompanionBuilder,
      $$PaketOfflineTableTableUpdateCompanionBuilder,
      (
        PaketOfflineTableData,
        BaseReferences<
          _$AppDatabase,
          $PaketOfflineTableTable,
          PaketOfflineTableData
        >,
      ),
      PaketOfflineTableData,
      PrefetchHooks Function()
    >;
typedef $$OfflineAssessmentSessionTableTableCreateCompanionBuilder =
    OfflineAssessmentSessionTableCompanion Function({
      required String id,
      required String sesiId,
      required String studentId,
      required String schoolId,
      required String categoryId,
      required String levelId,
      Value<String?> currentLevelId,
      Value<String?> accessId,
      Value<String> phase,
      Value<String> status,
      Value<double> score,
      Value<int> timeSpentSec,
      Value<int> attemptNumber,
      Value<bool> isVoid,
      Value<int> cheatStrikes,
      Value<bool> isPassed,
      required DateTime startedAt,
      required DateTime completedAt,
      Value<String> syncStatus,
      Value<bool> isSynced,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });
typedef $$OfflineAssessmentSessionTableTableUpdateCompanionBuilder =
    OfflineAssessmentSessionTableCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> studentId,
      Value<String> schoolId,
      Value<String> categoryId,
      Value<String> levelId,
      Value<String?> currentLevelId,
      Value<String?> accessId,
      Value<String> phase,
      Value<String> status,
      Value<double> score,
      Value<int> timeSpentSec,
      Value<int> attemptNumber,
      Value<bool> isVoid,
      Value<int> cheatStrikes,
      Value<bool> isPassed,
      Value<DateTime> startedAt,
      Value<DateTime> completedAt,
      Value<String> syncStatus,
      Value<bool> isSynced,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });

class $$OfflineAssessmentSessionTableTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineAssessmentSessionTableTable> {
  $$OfflineAssessmentSessionTableTableFilterComposer({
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

  ColumnFilters<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentLevelId => $composableBuilder(
    column: $table.currentLevelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessId => $composableBuilder(
    column: $table.accessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVoid => $composableBuilder(
    column: $table.isVoid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cheatStrikes => $composableBuilder(
    column: $table.cheatStrikes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineAssessmentSessionTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineAssessmentSessionTableTable> {
  $$OfflineAssessmentSessionTableTableOrderingComposer({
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

  ColumnOrderings<String> get sesiId => $composableBuilder(
    column: $table.sesiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schoolId => $composableBuilder(
    column: $table.schoolId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get levelId => $composableBuilder(
    column: $table.levelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentLevelId => $composableBuilder(
    column: $table.currentLevelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessId => $composableBuilder(
    column: $table.accessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVoid => $composableBuilder(
    column: $table.isVoid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cheatStrikes => $composableBuilder(
    column: $table.cheatStrikes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPassed => $composableBuilder(
    column: $table.isPassed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineAssessmentSessionTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineAssessmentSessionTableTable> {
  $$OfflineAssessmentSessionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sesiId =>
      $composableBuilder(column: $table.sesiId, builder: (column) => column);

  GeneratedColumn<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get schoolId =>
      $composableBuilder(column: $table.schoolId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get levelId =>
      $composableBuilder(column: $table.levelId, builder: (column) => column);

  GeneratedColumn<String> get currentLevelId => $composableBuilder(
    column: $table.currentLevelId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessId =>
      $composableBuilder(column: $table.accessId, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVoid =>
      $composableBuilder(column: $table.isVoid, builder: (column) => column);

  GeneratedColumn<int> get cheatStrikes => $composableBuilder(
    column: $table.cheatStrikes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPassed =>
      $composableBuilder(column: $table.isPassed, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$OfflineAssessmentSessionTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineAssessmentSessionTableTable,
          OfflineAssessmentSessionTableData,
          $$OfflineAssessmentSessionTableTableFilterComposer,
          $$OfflineAssessmentSessionTableTableOrderingComposer,
          $$OfflineAssessmentSessionTableTableAnnotationComposer,
          $$OfflineAssessmentSessionTableTableCreateCompanionBuilder,
          $$OfflineAssessmentSessionTableTableUpdateCompanionBuilder,
          (
            OfflineAssessmentSessionTableData,
            BaseReferences<
              _$AppDatabase,
              $OfflineAssessmentSessionTableTable,
              OfflineAssessmentSessionTableData
            >,
          ),
          OfflineAssessmentSessionTableData,
          PrefetchHooks Function()
        > {
  $$OfflineAssessmentSessionTableTableTableManager(
    _$AppDatabase db,
    $OfflineAssessmentSessionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineAssessmentSessionTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineAssessmentSessionTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineAssessmentSessionTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> studentId = const Value.absent(),
                Value<String> schoolId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> levelId = const Value.absent(),
                Value<String?> currentLevelId = const Value.absent(),
                Value<String?> accessId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> timeSpentSec = const Value.absent(),
                Value<int> attemptNumber = const Value.absent(),
                Value<bool> isVoid = const Value.absent(),
                Value<int> cheatStrikes = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineAssessmentSessionTableCompanion(
                id: id,
                sesiId: sesiId,
                studentId: studentId,
                schoolId: schoolId,
                categoryId: categoryId,
                levelId: levelId,
                currentLevelId: currentLevelId,
                accessId: accessId,
                phase: phase,
                status: status,
                score: score,
                timeSpentSec: timeSpentSec,
                attemptNumber: attemptNumber,
                isVoid: isVoid,
                cheatStrikes: cheatStrikes,
                isPassed: isPassed,
                startedAt: startedAt,
                completedAt: completedAt,
                syncStatus: syncStatus,
                isSynced: isSynced,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String studentId,
                required String schoolId,
                required String categoryId,
                required String levelId,
                Value<String?> currentLevelId = const Value.absent(),
                Value<String?> accessId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> timeSpentSec = const Value.absent(),
                Value<int> attemptNumber = const Value.absent(),
                Value<bool> isVoid = const Value.absent(),
                Value<int> cheatStrikes = const Value.absent(),
                Value<bool> isPassed = const Value.absent(),
                required DateTime startedAt,
                required DateTime completedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineAssessmentSessionTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                studentId: studentId,
                schoolId: schoolId,
                categoryId: categoryId,
                levelId: levelId,
                currentLevelId: currentLevelId,
                accessId: accessId,
                phase: phase,
                status: status,
                score: score,
                timeSpentSec: timeSpentSec,
                attemptNumber: attemptNumber,
                isVoid: isVoid,
                cheatStrikes: cheatStrikes,
                isPassed: isPassed,
                startedAt: startedAt,
                completedAt: completedAt,
                syncStatus: syncStatus,
                isSynced: isSynced,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $OfflineAssessmentSessionTableTable,
                    OfflineAssessmentSessionTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineAssessmentSessionTableTable,
                    OfflineAssessmentSessionTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineAssessmentSessionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineAssessmentSessionTableTable,
      OfflineAssessmentSessionTableData,
      $$OfflineAssessmentSessionTableTableFilterComposer,
      $$OfflineAssessmentSessionTableTableOrderingComposer,
      $$OfflineAssessmentSessionTableTableAnnotationComposer,
      $$OfflineAssessmentSessionTableTableCreateCompanionBuilder,
      $$OfflineAssessmentSessionTableTableUpdateCompanionBuilder,
      (
        OfflineAssessmentSessionTableData,
        BaseReferences<
          _$AppDatabase,
          $OfflineAssessmentSessionTableTable,
          OfflineAssessmentSessionTableData
        >,
      ),
      OfflineAssessmentSessionTableData,
      PrefetchHooks Function()
    >;
typedef $$OfflineStudentAnswerTableTableCreateCompanionBuilder =
    OfflineStudentAnswerTableCompanion Function({
      required String id,
      required String sessionId,
      required String questionId,
      required String answerData,
      Value<bool?> isCorrect,
      Value<double?> score,
      Value<int?> timeSpentSec,
      Value<String> status,
      required DateTime answeredAt,
      Value<String> syncStatus,
      Value<bool> isSynced,
      Value<int> rowid,
    });
typedef $$OfflineStudentAnswerTableTableUpdateCompanionBuilder =
    OfflineStudentAnswerTableCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> questionId,
      Value<String> answerData,
      Value<bool?> isCorrect,
      Value<double?> score,
      Value<int?> timeSpentSec,
      Value<String> status,
      Value<DateTime> answeredAt,
      Value<String> syncStatus,
      Value<bool> isSynced,
      Value<int> rowid,
    });

class $$OfflineStudentAnswerTableTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineStudentAnswerTableTable> {
  $$OfflineStudentAnswerTableTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answerData => $composableBuilder(
    column: $table.answerData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineStudentAnswerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineStudentAnswerTableTable> {
  $$OfflineStudentAnswerTableTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answerData => $composableBuilder(
    column: $table.answerData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineStudentAnswerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineStudentAnswerTableTable> {
  $$OfflineStudentAnswerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answerData => $composableBuilder(
    column: $table.answerData,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get timeSpentSec => $composableBuilder(
    column: $table.timeSpentSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$OfflineStudentAnswerTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineStudentAnswerTableTable,
          OfflineStudentAnswerTableData,
          $$OfflineStudentAnswerTableTableFilterComposer,
          $$OfflineStudentAnswerTableTableOrderingComposer,
          $$OfflineStudentAnswerTableTableAnnotationComposer,
          $$OfflineStudentAnswerTableTableCreateCompanionBuilder,
          $$OfflineStudentAnswerTableTableUpdateCompanionBuilder,
          (
            OfflineStudentAnswerTableData,
            BaseReferences<
              _$AppDatabase,
              $OfflineStudentAnswerTableTable,
              OfflineStudentAnswerTableData
            >,
          ),
          OfflineStudentAnswerTableData,
          PrefetchHooks Function()
        > {
  $$OfflineStudentAnswerTableTableTableManager(
    _$AppDatabase db,
    $OfflineStudentAnswerTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineStudentAnswerTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineStudentAnswerTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineStudentAnswerTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> answerData = const Value.absent(),
                Value<bool?> isCorrect = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<int?> timeSpentSec = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineStudentAnswerTableCompanion(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                answerData: answerData,
                isCorrect: isCorrect,
                score: score,
                timeSpentSec: timeSpentSec,
                status: status,
                answeredAt: answeredAt,
                syncStatus: syncStatus,
                isSynced: isSynced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String questionId,
                required String answerData,
                Value<bool?> isCorrect = const Value.absent(),
                Value<double?> score = const Value.absent(),
                Value<int?> timeSpentSec = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime answeredAt,
                Value<String> syncStatus = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineStudentAnswerTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                questionId: questionId,
                answerData: answerData,
                isCorrect: isCorrect,
                score: score,
                timeSpentSec: timeSpentSec,
                status: status,
                answeredAt: answeredAt,
                syncStatus: syncStatus,
                isSynced: isSynced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $OfflineStudentAnswerTableTable,
                    OfflineStudentAnswerTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineStudentAnswerTableTable,
                    OfflineStudentAnswerTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineStudentAnswerTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineStudentAnswerTableTable,
      OfflineStudentAnswerTableData,
      $$OfflineStudentAnswerTableTableFilterComposer,
      $$OfflineStudentAnswerTableTableOrderingComposer,
      $$OfflineStudentAnswerTableTableAnnotationComposer,
      $$OfflineStudentAnswerTableTableCreateCompanionBuilder,
      $$OfflineStudentAnswerTableTableUpdateCompanionBuilder,
      (
        OfflineStudentAnswerTableData,
        BaseReferences<
          _$AppDatabase,
          $OfflineStudentAnswerTableTable,
          OfflineStudentAnswerTableData
        >,
      ),
      OfflineStudentAnswerTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SesiTableTableTableManager get sesiTable =>
      $$SesiTableTableTableManager(_db, _db.sesiTable);
  $$SoalOfflineTableTableTableManager get soalOfflineTable =>
      $$SoalOfflineTableTableTableManager(_db, _db.soalOfflineTable);
  $$SiswaOfflineTableTableTableManager get siswaOfflineTable =>
      $$SiswaOfflineTableTableTableManager(_db, _db.siswaOfflineTable);
  $$SubmissionTableTableTableManager get submissionTable =>
      $$SubmissionTableTableTableManager(_db, _db.submissionTable);
  $$PaketOfflineTableTableTableManager get paketOfflineTable =>
      $$PaketOfflineTableTableTableManager(_db, _db.paketOfflineTable);
  $$OfflineAssessmentSessionTableTableTableManager
  get offlineAssessmentSessionTable =>
      $$OfflineAssessmentSessionTableTableTableManager(
        _db,
        _db.offlineAssessmentSessionTable,
      );
  $$OfflineStudentAnswerTableTableTableManager get offlineStudentAnswerTable =>
      $$OfflineStudentAnswerTableTableTableManager(
        _db,
        _db.offlineStudentAnswerTable,
      );
}
