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
          ..write('validUntil: $validUntil')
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
          other.validUntil == this.validUntil);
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
          ..write('kategoriId: $kategoriId')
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
          other.kategoriId == this.kategoriId);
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    namaLengkap,
    username,
    pin,
    kelasId,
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
  const SiswaOfflineTableData({
    required this.id,
    required this.sesiId,
    required this.namaLengkap,
    required this.username,
    required this.pin,
    required this.kelasId,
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
    };
  }

  SiswaOfflineTableData copyWith({
    String? id,
    String? sesiId,
    String? namaLengkap,
    String? username,
    String? pin,
    String? kelasId,
  }) => SiswaOfflineTableData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    namaLengkap: namaLengkap ?? this.namaLengkap,
    username: username ?? this.username,
    pin: pin ?? this.pin,
    kelasId: kelasId ?? this.kelasId,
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
          ..write('kelasId: $kelasId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sesiId, namaLengkap, username, pin, kelasId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SiswaOfflineTableData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.namaLengkap == this.namaLengkap &&
          other.username == this.username &&
          other.pin == this.pin &&
          other.kelasId == this.kelasId);
}

class SiswaOfflineTableCompanion
    extends UpdateCompanion<SiswaOfflineTableData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> namaLengkap;
  final Value<String> username;
  final Value<String> pin;
  final Value<String> kelasId;
  final Value<int> rowid;
  const SiswaOfflineTableCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.namaLengkap = const Value.absent(),
    this.username = const Value.absent(),
    this.pin = const Value.absent(),
    this.kelasId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SiswaOfflineTableCompanion.insert({
    required String id,
    required String sesiId,
    required String namaLengkap,
    required String username,
    required String pin,
    required String kelasId,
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
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (namaLengkap != null) 'nama_lengkap': namaLengkap,
      if (username != null) 'username': username,
      if (pin != null) 'pin': pin,
      if (kelasId != null) 'kelas_id': kelasId,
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
    Value<int>? rowid,
  }) {
    return SiswaOfflineTableCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      username: username ?? this.username,
      pin: pin ?? this.pin,
      kelasId: kelasId ?? this.kelasId,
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
                Value<int> rowid = const Value.absent(),
              }) => SiswaOfflineTableCompanion(
                id: id,
                sesiId: sesiId,
                namaLengkap: namaLengkap,
                username: username,
                pin: pin,
                kelasId: kelasId,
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
                Value<int> rowid = const Value.absent(),
              }) => SiswaOfflineTableCompanion.insert(
                id: id,
                sesiId: sesiId,
                namaLengkap: namaLengkap,
                username: username,
                pin: pin,
                kelasId: kelasId,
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
}
