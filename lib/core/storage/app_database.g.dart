// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SpeedTestRecordsTable extends SpeedTestRecords
    with TableInfo<$SpeedTestRecordsTable, SpeedTestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeedTestRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _networkTypeMeta = const VerificationMeta(
    'networkType',
  );
  @override
  late final GeneratedColumn<String> networkType = GeneratedColumn<String>(
    'network_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverNameMeta = const VerificationMeta(
    'serverName',
  );
  @override
  late final GeneratedColumn<String> serverName = GeneratedColumn<String>(
    'server_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadBpsMeta = const VerificationMeta(
    'downloadBps',
  );
  @override
  late final GeneratedColumn<double> downloadBps = GeneratedColumn<double>(
    'download_bps',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadBpsMeta = const VerificationMeta(
    'uploadBps',
  );
  @override
  late final GeneratedColumn<double> uploadBps = GeneratedColumn<double>(
    'upload_bps',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latencyMsMeta = const VerificationMeta(
    'latencyMs',
  );
  @override
  late final GeneratedColumn<double> latencyMs = GeneratedColumn<double>(
    'latency_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jitterMsMeta = const VerificationMeta(
    'jitterMs',
  );
  @override
  late final GeneratedColumn<double> jitterMs = GeneratedColumn<double>(
    'jitter_ms',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packetLossPercentMeta = const VerificationMeta(
    'packetLossPercent',
  );
  @override
  late final GeneratedColumn<double> packetLossPercent =
      GeneratedColumn<double>(
        'packet_loss_percent',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latencyMethodMeta = const VerificationMeta(
    'latencyMethod',
  );
  @override
  late final GeneratedColumn<String> latencyMethod = GeneratedColumn<String>(
    'latency_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bytesDownloadedMeta = const VerificationMeta(
    'bytesDownloaded',
  );
  @override
  late final GeneratedColumn<int> bytesDownloaded = GeneratedColumn<int>(
    'bytes_downloaded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesUploadedMeta = const VerificationMeta(
    'bytesUploaded',
  );
  @override
  late final GeneratedColumn<int> bytesUploaded = GeneratedColumn<int>(
    'bytes_uploaded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _testStatusMeta = const VerificationMeta(
    'testStatus',
  );
  @override
  late final GeneratedColumn<String> testStatus = GeneratedColumn<String>(
    'test_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverUrlMeta = const VerificationMeta(
    'serverUrl',
  );
  @override
  late final GeneratedColumn<String> serverUrl = GeneratedColumn<String>(
    'server_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    completedAt,
    networkType,
    serverName,
    downloadBps,
    uploadBps,
    latencyMs,
    jitterMs,
    packetLossPercent,
    latencyMethod,
    bytesDownloaded,
    bytesUploaded,
    testStatus,
    serverUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'speed_test_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeedTestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('network_type')) {
      context.handle(
        _networkTypeMeta,
        networkType.isAcceptableOrUnknown(
          data['network_type']!,
          _networkTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_networkTypeMeta);
    }
    if (data.containsKey('server_name')) {
      context.handle(
        _serverNameMeta,
        serverName.isAcceptableOrUnknown(data['server_name']!, _serverNameMeta),
      );
    } else if (isInserting) {
      context.missing(_serverNameMeta);
    }
    if (data.containsKey('download_bps')) {
      context.handle(
        _downloadBpsMeta,
        downloadBps.isAcceptableOrUnknown(
          data['download_bps']!,
          _downloadBpsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadBpsMeta);
    }
    if (data.containsKey('upload_bps')) {
      context.handle(
        _uploadBpsMeta,
        uploadBps.isAcceptableOrUnknown(data['upload_bps']!, _uploadBpsMeta),
      );
    } else if (isInserting) {
      context.missing(_uploadBpsMeta);
    }
    if (data.containsKey('latency_ms')) {
      context.handle(
        _latencyMsMeta,
        latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta),
      );
    }
    if (data.containsKey('jitter_ms')) {
      context.handle(
        _jitterMsMeta,
        jitterMs.isAcceptableOrUnknown(data['jitter_ms']!, _jitterMsMeta),
      );
    }
    if (data.containsKey('packet_loss_percent')) {
      context.handle(
        _packetLossPercentMeta,
        packetLossPercent.isAcceptableOrUnknown(
          data['packet_loss_percent']!,
          _packetLossPercentMeta,
        ),
      );
    }
    if (data.containsKey('latency_method')) {
      context.handle(
        _latencyMethodMeta,
        latencyMethod.isAcceptableOrUnknown(
          data['latency_method']!,
          _latencyMethodMeta,
        ),
      );
    }
    if (data.containsKey('bytes_downloaded')) {
      context.handle(
        _bytesDownloadedMeta,
        bytesDownloaded.isAcceptableOrUnknown(
          data['bytes_downloaded']!,
          _bytesDownloadedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bytesDownloadedMeta);
    }
    if (data.containsKey('bytes_uploaded')) {
      context.handle(
        _bytesUploadedMeta,
        bytesUploaded.isAcceptableOrUnknown(
          data['bytes_uploaded']!,
          _bytesUploadedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bytesUploadedMeta);
    }
    if (data.containsKey('test_status')) {
      context.handle(
        _testStatusMeta,
        testStatus.isAcceptableOrUnknown(data['test_status']!, _testStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_testStatusMeta);
    }
    if (data.containsKey('server_url')) {
      context.handle(
        _serverUrlMeta,
        serverUrl.isAcceptableOrUnknown(data['server_url']!, _serverUrlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpeedTestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeedTestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      )!,
      networkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}network_type'],
      )!,
      serverName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_name'],
      )!,
      downloadBps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}download_bps'],
      )!,
      uploadBps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}upload_bps'],
      )!,
      latencyMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latency_ms'],
      ),
      jitterMs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jitter_ms'],
      ),
      packetLossPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}packet_loss_percent'],
      ),
      latencyMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latency_method'],
      ),
      bytesDownloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_downloaded'],
      )!,
      bytesUploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes_uploaded'],
      )!,
      testStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_status'],
      )!,
      serverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_url'],
      ),
    );
  }

  @override
  $SpeedTestRecordsTable createAlias(String alias) {
    return $SpeedTestRecordsTable(attachedDatabase, alias);
  }
}

class SpeedTestRow extends DataClass implements Insertable<SpeedTestRow> {
  final int id;

  /// UTC epoch millis.
  final int startedAt;
  final int completedAt;
  final String networkType;
  final String serverName;
  final double downloadBps;
  final double uploadBps;
  final double? latencyMs;
  final double? jitterMs;
  final double? packetLossPercent;
  final String? latencyMethod;
  final int bytesDownloaded;
  final int bytesUploaded;
  final String testStatus;
  final String? serverUrl;
  const SpeedTestRow({
    required this.id,
    required this.startedAt,
    required this.completedAt,
    required this.networkType,
    required this.serverName,
    required this.downloadBps,
    required this.uploadBps,
    this.latencyMs,
    this.jitterMs,
    this.packetLossPercent,
    this.latencyMethod,
    required this.bytesDownloaded,
    required this.bytesUploaded,
    required this.testStatus,
    this.serverUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<int>(startedAt);
    map['completed_at'] = Variable<int>(completedAt);
    map['network_type'] = Variable<String>(networkType);
    map['server_name'] = Variable<String>(serverName);
    map['download_bps'] = Variable<double>(downloadBps);
    map['upload_bps'] = Variable<double>(uploadBps);
    if (!nullToAbsent || latencyMs != null) {
      map['latency_ms'] = Variable<double>(latencyMs);
    }
    if (!nullToAbsent || jitterMs != null) {
      map['jitter_ms'] = Variable<double>(jitterMs);
    }
    if (!nullToAbsent || packetLossPercent != null) {
      map['packet_loss_percent'] = Variable<double>(packetLossPercent);
    }
    if (!nullToAbsent || latencyMethod != null) {
      map['latency_method'] = Variable<String>(latencyMethod);
    }
    map['bytes_downloaded'] = Variable<int>(bytesDownloaded);
    map['bytes_uploaded'] = Variable<int>(bytesUploaded);
    map['test_status'] = Variable<String>(testStatus);
    if (!nullToAbsent || serverUrl != null) {
      map['server_url'] = Variable<String>(serverUrl);
    }
    return map;
  }

  SpeedTestRecordsCompanion toCompanion(bool nullToAbsent) {
    return SpeedTestRecordsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      completedAt: Value(completedAt),
      networkType: Value(networkType),
      serverName: Value(serverName),
      downloadBps: Value(downloadBps),
      uploadBps: Value(uploadBps),
      latencyMs: latencyMs == null && nullToAbsent
          ? const Value.absent()
          : Value(latencyMs),
      jitterMs: jitterMs == null && nullToAbsent
          ? const Value.absent()
          : Value(jitterMs),
      packetLossPercent: packetLossPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(packetLossPercent),
      latencyMethod: latencyMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(latencyMethod),
      bytesDownloaded: Value(bytesDownloaded),
      bytesUploaded: Value(bytesUploaded),
      testStatus: Value(testStatus),
      serverUrl: serverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUrl),
    );
  }

  factory SpeedTestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeedTestRow(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      completedAt: serializer.fromJson<int>(json['completedAt']),
      networkType: serializer.fromJson<String>(json['networkType']),
      serverName: serializer.fromJson<String>(json['serverName']),
      downloadBps: serializer.fromJson<double>(json['downloadBps']),
      uploadBps: serializer.fromJson<double>(json['uploadBps']),
      latencyMs: serializer.fromJson<double?>(json['latencyMs']),
      jitterMs: serializer.fromJson<double?>(json['jitterMs']),
      packetLossPercent: serializer.fromJson<double?>(
        json['packetLossPercent'],
      ),
      latencyMethod: serializer.fromJson<String?>(json['latencyMethod']),
      bytesDownloaded: serializer.fromJson<int>(json['bytesDownloaded']),
      bytesUploaded: serializer.fromJson<int>(json['bytesUploaded']),
      testStatus: serializer.fromJson<String>(json['testStatus']),
      serverUrl: serializer.fromJson<String?>(json['serverUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<int>(startedAt),
      'completedAt': serializer.toJson<int>(completedAt),
      'networkType': serializer.toJson<String>(networkType),
      'serverName': serializer.toJson<String>(serverName),
      'downloadBps': serializer.toJson<double>(downloadBps),
      'uploadBps': serializer.toJson<double>(uploadBps),
      'latencyMs': serializer.toJson<double?>(latencyMs),
      'jitterMs': serializer.toJson<double?>(jitterMs),
      'packetLossPercent': serializer.toJson<double?>(packetLossPercent),
      'latencyMethod': serializer.toJson<String?>(latencyMethod),
      'bytesDownloaded': serializer.toJson<int>(bytesDownloaded),
      'bytesUploaded': serializer.toJson<int>(bytesUploaded),
      'testStatus': serializer.toJson<String>(testStatus),
      'serverUrl': serializer.toJson<String?>(serverUrl),
    };
  }

  SpeedTestRow copyWith({
    int? id,
    int? startedAt,
    int? completedAt,
    String? networkType,
    String? serverName,
    double? downloadBps,
    double? uploadBps,
    Value<double?> latencyMs = const Value.absent(),
    Value<double?> jitterMs = const Value.absent(),
    Value<double?> packetLossPercent = const Value.absent(),
    Value<String?> latencyMethod = const Value.absent(),
    int? bytesDownloaded,
    int? bytesUploaded,
    String? testStatus,
    Value<String?> serverUrl = const Value.absent(),
  }) => SpeedTestRow(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
    networkType: networkType ?? this.networkType,
    serverName: serverName ?? this.serverName,
    downloadBps: downloadBps ?? this.downloadBps,
    uploadBps: uploadBps ?? this.uploadBps,
    latencyMs: latencyMs.present ? latencyMs.value : this.latencyMs,
    jitterMs: jitterMs.present ? jitterMs.value : this.jitterMs,
    packetLossPercent: packetLossPercent.present
        ? packetLossPercent.value
        : this.packetLossPercent,
    latencyMethod: latencyMethod.present
        ? latencyMethod.value
        : this.latencyMethod,
    bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
    bytesUploaded: bytesUploaded ?? this.bytesUploaded,
    testStatus: testStatus ?? this.testStatus,
    serverUrl: serverUrl.present ? serverUrl.value : this.serverUrl,
  );
  SpeedTestRow copyWithCompanion(SpeedTestRecordsCompanion data) {
    return SpeedTestRow(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      networkType: data.networkType.present
          ? data.networkType.value
          : this.networkType,
      serverName: data.serverName.present
          ? data.serverName.value
          : this.serverName,
      downloadBps: data.downloadBps.present
          ? data.downloadBps.value
          : this.downloadBps,
      uploadBps: data.uploadBps.present ? data.uploadBps.value : this.uploadBps,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      jitterMs: data.jitterMs.present ? data.jitterMs.value : this.jitterMs,
      packetLossPercent: data.packetLossPercent.present
          ? data.packetLossPercent.value
          : this.packetLossPercent,
      latencyMethod: data.latencyMethod.present
          ? data.latencyMethod.value
          : this.latencyMethod,
      bytesDownloaded: data.bytesDownloaded.present
          ? data.bytesDownloaded.value
          : this.bytesDownloaded,
      bytesUploaded: data.bytesUploaded.present
          ? data.bytesUploaded.value
          : this.bytesUploaded,
      testStatus: data.testStatus.present
          ? data.testStatus.value
          : this.testStatus,
      serverUrl: data.serverUrl.present ? data.serverUrl.value : this.serverUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeedTestRow(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('networkType: $networkType, ')
          ..write('serverName: $serverName, ')
          ..write('downloadBps: $downloadBps, ')
          ..write('uploadBps: $uploadBps, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('jitterMs: $jitterMs, ')
          ..write('packetLossPercent: $packetLossPercent, ')
          ..write('latencyMethod: $latencyMethod, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('bytesUploaded: $bytesUploaded, ')
          ..write('testStatus: $testStatus, ')
          ..write('serverUrl: $serverUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    completedAt,
    networkType,
    serverName,
    downloadBps,
    uploadBps,
    latencyMs,
    jitterMs,
    packetLossPercent,
    latencyMethod,
    bytesDownloaded,
    bytesUploaded,
    testStatus,
    serverUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeedTestRow &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.networkType == this.networkType &&
          other.serverName == this.serverName &&
          other.downloadBps == this.downloadBps &&
          other.uploadBps == this.uploadBps &&
          other.latencyMs == this.latencyMs &&
          other.jitterMs == this.jitterMs &&
          other.packetLossPercent == this.packetLossPercent &&
          other.latencyMethod == this.latencyMethod &&
          other.bytesDownloaded == this.bytesDownloaded &&
          other.bytesUploaded == this.bytesUploaded &&
          other.testStatus == this.testStatus &&
          other.serverUrl == this.serverUrl);
}

class SpeedTestRecordsCompanion extends UpdateCompanion<SpeedTestRow> {
  final Value<int> id;
  final Value<int> startedAt;
  final Value<int> completedAt;
  final Value<String> networkType;
  final Value<String> serverName;
  final Value<double> downloadBps;
  final Value<double> uploadBps;
  final Value<double?> latencyMs;
  final Value<double?> jitterMs;
  final Value<double?> packetLossPercent;
  final Value<String?> latencyMethod;
  final Value<int> bytesDownloaded;
  final Value<int> bytesUploaded;
  final Value<String> testStatus;
  final Value<String?> serverUrl;
  const SpeedTestRecordsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.networkType = const Value.absent(),
    this.serverName = const Value.absent(),
    this.downloadBps = const Value.absent(),
    this.uploadBps = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.jitterMs = const Value.absent(),
    this.packetLossPercent = const Value.absent(),
    this.latencyMethod = const Value.absent(),
    this.bytesDownloaded = const Value.absent(),
    this.bytesUploaded = const Value.absent(),
    this.testStatus = const Value.absent(),
    this.serverUrl = const Value.absent(),
  });
  SpeedTestRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int startedAt,
    required int completedAt,
    required String networkType,
    required String serverName,
    required double downloadBps,
    required double uploadBps,
    this.latencyMs = const Value.absent(),
    this.jitterMs = const Value.absent(),
    this.packetLossPercent = const Value.absent(),
    this.latencyMethod = const Value.absent(),
    required int bytesDownloaded,
    required int bytesUploaded,
    required String testStatus,
    this.serverUrl = const Value.absent(),
  }) : startedAt = Value(startedAt),
       completedAt = Value(completedAt),
       networkType = Value(networkType),
       serverName = Value(serverName),
       downloadBps = Value(downloadBps),
       uploadBps = Value(uploadBps),
       bytesDownloaded = Value(bytesDownloaded),
       bytesUploaded = Value(bytesUploaded),
       testStatus = Value(testStatus);
  static Insertable<SpeedTestRow> custom({
    Expression<int>? id,
    Expression<int>? startedAt,
    Expression<int>? completedAt,
    Expression<String>? networkType,
    Expression<String>? serverName,
    Expression<double>? downloadBps,
    Expression<double>? uploadBps,
    Expression<double>? latencyMs,
    Expression<double>? jitterMs,
    Expression<double>? packetLossPercent,
    Expression<String>? latencyMethod,
    Expression<int>? bytesDownloaded,
    Expression<int>? bytesUploaded,
    Expression<String>? testStatus,
    Expression<String>? serverUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (networkType != null) 'network_type': networkType,
      if (serverName != null) 'server_name': serverName,
      if (downloadBps != null) 'download_bps': downloadBps,
      if (uploadBps != null) 'upload_bps': uploadBps,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (jitterMs != null) 'jitter_ms': jitterMs,
      if (packetLossPercent != null) 'packet_loss_percent': packetLossPercent,
      if (latencyMethod != null) 'latency_method': latencyMethod,
      if (bytesDownloaded != null) 'bytes_downloaded': bytesDownloaded,
      if (bytesUploaded != null) 'bytes_uploaded': bytesUploaded,
      if (testStatus != null) 'test_status': testStatus,
      if (serverUrl != null) 'server_url': serverUrl,
    });
  }

  SpeedTestRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? startedAt,
    Value<int>? completedAt,
    Value<String>? networkType,
    Value<String>? serverName,
    Value<double>? downloadBps,
    Value<double>? uploadBps,
    Value<double?>? latencyMs,
    Value<double?>? jitterMs,
    Value<double?>? packetLossPercent,
    Value<String?>? latencyMethod,
    Value<int>? bytesDownloaded,
    Value<int>? bytesUploaded,
    Value<String>? testStatus,
    Value<String?>? serverUrl,
  }) {
    return SpeedTestRecordsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      networkType: networkType ?? this.networkType,
      serverName: serverName ?? this.serverName,
      downloadBps: downloadBps ?? this.downloadBps,
      uploadBps: uploadBps ?? this.uploadBps,
      latencyMs: latencyMs ?? this.latencyMs,
      jitterMs: jitterMs ?? this.jitterMs,
      packetLossPercent: packetLossPercent ?? this.packetLossPercent,
      latencyMethod: latencyMethod ?? this.latencyMethod,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      bytesUploaded: bytesUploaded ?? this.bytesUploaded,
      testStatus: testStatus ?? this.testStatus,
      serverUrl: serverUrl ?? this.serverUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (networkType.present) {
      map['network_type'] = Variable<String>(networkType.value);
    }
    if (serverName.present) {
      map['server_name'] = Variable<String>(serverName.value);
    }
    if (downloadBps.present) {
      map['download_bps'] = Variable<double>(downloadBps.value);
    }
    if (uploadBps.present) {
      map['upload_bps'] = Variable<double>(uploadBps.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<double>(latencyMs.value);
    }
    if (jitterMs.present) {
      map['jitter_ms'] = Variable<double>(jitterMs.value);
    }
    if (packetLossPercent.present) {
      map['packet_loss_percent'] = Variable<double>(packetLossPercent.value);
    }
    if (latencyMethod.present) {
      map['latency_method'] = Variable<String>(latencyMethod.value);
    }
    if (bytesDownloaded.present) {
      map['bytes_downloaded'] = Variable<int>(bytesDownloaded.value);
    }
    if (bytesUploaded.present) {
      map['bytes_uploaded'] = Variable<int>(bytesUploaded.value);
    }
    if (testStatus.present) {
      map['test_status'] = Variable<String>(testStatus.value);
    }
    if (serverUrl.present) {
      map['server_url'] = Variable<String>(serverUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeedTestRecordsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('networkType: $networkType, ')
          ..write('serverName: $serverName, ')
          ..write('downloadBps: $downloadBps, ')
          ..write('uploadBps: $uploadBps, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('jitterMs: $jitterMs, ')
          ..write('packetLossPercent: $packetLossPercent, ')
          ..write('latencyMethod: $latencyMethod, ')
          ..write('bytesDownloaded: $bytesDownloaded, ')
          ..write('bytesUploaded: $bytesUploaded, ')
          ..write('testStatus: $testStatus, ')
          ..write('serverUrl: $serverUrl')
          ..write(')'))
        .toString();
  }
}

class $UsageSnapshotsTable extends UsageSnapshots
    with TableInfo<$UsageSnapshotsTable, UsageSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageSnapshotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wifiReceivedBytesMeta = const VerificationMeta(
    'wifiReceivedBytes',
  );
  @override
  late final GeneratedColumn<int> wifiReceivedBytes = GeneratedColumn<int>(
    'wifi_received_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wifiSentBytesMeta = const VerificationMeta(
    'wifiSentBytes',
  );
  @override
  late final GeneratedColumn<int> wifiSentBytes = GeneratedColumn<int>(
    'wifi_sent_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mobileReceivedBytesMeta =
      const VerificationMeta('mobileReceivedBytes');
  @override
  late final GeneratedColumn<int> mobileReceivedBytes = GeneratedColumn<int>(
    'mobile_received_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mobileSentBytesMeta = const VerificationMeta(
    'mobileSentBytes',
  );
  @override
  late final GeneratedColumn<int> mobileSentBytes = GeneratedColumn<int>(
    'mobile_sent_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalReceivedBytesMeta =
      const VerificationMeta('totalReceivedBytes');
  @override
  late final GeneratedColumn<int> totalReceivedBytes = GeneratedColumn<int>(
    'total_received_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSentBytesMeta = const VerificationMeta(
    'totalSentBytes',
  );
  @override
  late final GeneratedColumn<int> totalSentBytes = GeneratedColumn<int>(
    'total_sent_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataSourceMeta = const VerificationMeta(
    'dataSource',
  );
  @override
  late final GeneratedColumn<String> dataSource = GeneratedColumn<String>(
    'data_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    wifiReceivedBytes,
    wifiSentBytes,
    mobileReceivedBytes,
    mobileSentBytes,
    totalReceivedBytes,
    totalSentBytes,
    dataSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageSnapshotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('wifi_received_bytes')) {
      context.handle(
        _wifiReceivedBytesMeta,
        wifiReceivedBytes.isAcceptableOrUnknown(
          data['wifi_received_bytes']!,
          _wifiReceivedBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wifiReceivedBytesMeta);
    }
    if (data.containsKey('wifi_sent_bytes')) {
      context.handle(
        _wifiSentBytesMeta,
        wifiSentBytes.isAcceptableOrUnknown(
          data['wifi_sent_bytes']!,
          _wifiSentBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wifiSentBytesMeta);
    }
    if (data.containsKey('mobile_received_bytes')) {
      context.handle(
        _mobileReceivedBytesMeta,
        mobileReceivedBytes.isAcceptableOrUnknown(
          data['mobile_received_bytes']!,
          _mobileReceivedBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mobileReceivedBytesMeta);
    }
    if (data.containsKey('mobile_sent_bytes')) {
      context.handle(
        _mobileSentBytesMeta,
        mobileSentBytes.isAcceptableOrUnknown(
          data['mobile_sent_bytes']!,
          _mobileSentBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mobileSentBytesMeta);
    }
    if (data.containsKey('total_received_bytes')) {
      context.handle(
        _totalReceivedBytesMeta,
        totalReceivedBytes.isAcceptableOrUnknown(
          data['total_received_bytes']!,
          _totalReceivedBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalReceivedBytesMeta);
    }
    if (data.containsKey('total_sent_bytes')) {
      context.handle(
        _totalSentBytesMeta,
        totalSentBytes.isAcceptableOrUnknown(
          data['total_sent_bytes']!,
          _totalSentBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSentBytesMeta);
    }
    if (data.containsKey('data_source')) {
      context.handle(
        _dataSourceMeta,
        dataSource.isAcceptableOrUnknown(data['data_source']!, _dataSourceMeta),
      );
    } else if (isInserting) {
      context.missing(_dataSourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsageSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageSnapshotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp'],
      )!,
      wifiReceivedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wifi_received_bytes'],
      )!,
      wifiSentBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wifi_sent_bytes'],
      )!,
      mobileReceivedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mobile_received_bytes'],
      )!,
      mobileSentBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mobile_sent_bytes'],
      )!,
      totalReceivedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_received_bytes'],
      )!,
      totalSentBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sent_bytes'],
      )!,
      dataSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_source'],
      )!,
    );
  }

  @override
  $UsageSnapshotsTable createAlias(String alias) {
    return $UsageSnapshotsTable(attachedDatabase, alias);
  }
}

class UsageSnapshotRow extends DataClass
    implements Insertable<UsageSnapshotRow> {
  final int id;

  /// UTC epoch millis.
  final int timestamp;
  final int wifiReceivedBytes;
  final int wifiSentBytes;
  final int mobileReceivedBytes;
  final int mobileSentBytes;
  final int totalReceivedBytes;
  final int totalSentBytes;
  final String dataSource;
  const UsageSnapshotRow({
    required this.id,
    required this.timestamp,
    required this.wifiReceivedBytes,
    required this.wifiSentBytes,
    required this.mobileReceivedBytes,
    required this.mobileSentBytes,
    required this.totalReceivedBytes,
    required this.totalSentBytes,
    required this.dataSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp'] = Variable<int>(timestamp);
    map['wifi_received_bytes'] = Variable<int>(wifiReceivedBytes);
    map['wifi_sent_bytes'] = Variable<int>(wifiSentBytes);
    map['mobile_received_bytes'] = Variable<int>(mobileReceivedBytes);
    map['mobile_sent_bytes'] = Variable<int>(mobileSentBytes);
    map['total_received_bytes'] = Variable<int>(totalReceivedBytes);
    map['total_sent_bytes'] = Variable<int>(totalSentBytes);
    map['data_source'] = Variable<String>(dataSource);
    return map;
  }

  UsageSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return UsageSnapshotsCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      wifiReceivedBytes: Value(wifiReceivedBytes),
      wifiSentBytes: Value(wifiSentBytes),
      mobileReceivedBytes: Value(mobileReceivedBytes),
      mobileSentBytes: Value(mobileSentBytes),
      totalReceivedBytes: Value(totalReceivedBytes),
      totalSentBytes: Value(totalSentBytes),
      dataSource: Value(dataSource),
    );
  }

  factory UsageSnapshotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageSnapshotRow(
      id: serializer.fromJson<int>(json['id']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
      wifiReceivedBytes: serializer.fromJson<int>(json['wifiReceivedBytes']),
      wifiSentBytes: serializer.fromJson<int>(json['wifiSentBytes']),
      mobileReceivedBytes: serializer.fromJson<int>(
        json['mobileReceivedBytes'],
      ),
      mobileSentBytes: serializer.fromJson<int>(json['mobileSentBytes']),
      totalReceivedBytes: serializer.fromJson<int>(json['totalReceivedBytes']),
      totalSentBytes: serializer.fromJson<int>(json['totalSentBytes']),
      dataSource: serializer.fromJson<String>(json['dataSource']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestamp': serializer.toJson<int>(timestamp),
      'wifiReceivedBytes': serializer.toJson<int>(wifiReceivedBytes),
      'wifiSentBytes': serializer.toJson<int>(wifiSentBytes),
      'mobileReceivedBytes': serializer.toJson<int>(mobileReceivedBytes),
      'mobileSentBytes': serializer.toJson<int>(mobileSentBytes),
      'totalReceivedBytes': serializer.toJson<int>(totalReceivedBytes),
      'totalSentBytes': serializer.toJson<int>(totalSentBytes),
      'dataSource': serializer.toJson<String>(dataSource),
    };
  }

  UsageSnapshotRow copyWith({
    int? id,
    int? timestamp,
    int? wifiReceivedBytes,
    int? wifiSentBytes,
    int? mobileReceivedBytes,
    int? mobileSentBytes,
    int? totalReceivedBytes,
    int? totalSentBytes,
    String? dataSource,
  }) => UsageSnapshotRow(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    wifiReceivedBytes: wifiReceivedBytes ?? this.wifiReceivedBytes,
    wifiSentBytes: wifiSentBytes ?? this.wifiSentBytes,
    mobileReceivedBytes: mobileReceivedBytes ?? this.mobileReceivedBytes,
    mobileSentBytes: mobileSentBytes ?? this.mobileSentBytes,
    totalReceivedBytes: totalReceivedBytes ?? this.totalReceivedBytes,
    totalSentBytes: totalSentBytes ?? this.totalSentBytes,
    dataSource: dataSource ?? this.dataSource,
  );
  UsageSnapshotRow copyWithCompanion(UsageSnapshotsCompanion data) {
    return UsageSnapshotRow(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      wifiReceivedBytes: data.wifiReceivedBytes.present
          ? data.wifiReceivedBytes.value
          : this.wifiReceivedBytes,
      wifiSentBytes: data.wifiSentBytes.present
          ? data.wifiSentBytes.value
          : this.wifiSentBytes,
      mobileReceivedBytes: data.mobileReceivedBytes.present
          ? data.mobileReceivedBytes.value
          : this.mobileReceivedBytes,
      mobileSentBytes: data.mobileSentBytes.present
          ? data.mobileSentBytes.value
          : this.mobileSentBytes,
      totalReceivedBytes: data.totalReceivedBytes.present
          ? data.totalReceivedBytes.value
          : this.totalReceivedBytes,
      totalSentBytes: data.totalSentBytes.present
          ? data.totalSentBytes.value
          : this.totalSentBytes,
      dataSource: data.dataSource.present
          ? data.dataSource.value
          : this.dataSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageSnapshotRow(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('wifiReceivedBytes: $wifiReceivedBytes, ')
          ..write('wifiSentBytes: $wifiSentBytes, ')
          ..write('mobileReceivedBytes: $mobileReceivedBytes, ')
          ..write('mobileSentBytes: $mobileSentBytes, ')
          ..write('totalReceivedBytes: $totalReceivedBytes, ')
          ..write('totalSentBytes: $totalSentBytes, ')
          ..write('dataSource: $dataSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    timestamp,
    wifiReceivedBytes,
    wifiSentBytes,
    mobileReceivedBytes,
    mobileSentBytes,
    totalReceivedBytes,
    totalSentBytes,
    dataSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageSnapshotRow &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.wifiReceivedBytes == this.wifiReceivedBytes &&
          other.wifiSentBytes == this.wifiSentBytes &&
          other.mobileReceivedBytes == this.mobileReceivedBytes &&
          other.mobileSentBytes == this.mobileSentBytes &&
          other.totalReceivedBytes == this.totalReceivedBytes &&
          other.totalSentBytes == this.totalSentBytes &&
          other.dataSource == this.dataSource);
}

class UsageSnapshotsCompanion extends UpdateCompanion<UsageSnapshotRow> {
  final Value<int> id;
  final Value<int> timestamp;
  final Value<int> wifiReceivedBytes;
  final Value<int> wifiSentBytes;
  final Value<int> mobileReceivedBytes;
  final Value<int> mobileSentBytes;
  final Value<int> totalReceivedBytes;
  final Value<int> totalSentBytes;
  final Value<String> dataSource;
  const UsageSnapshotsCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.wifiReceivedBytes = const Value.absent(),
    this.wifiSentBytes = const Value.absent(),
    this.mobileReceivedBytes = const Value.absent(),
    this.mobileSentBytes = const Value.absent(),
    this.totalReceivedBytes = const Value.absent(),
    this.totalSentBytes = const Value.absent(),
    this.dataSource = const Value.absent(),
  });
  UsageSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required int timestamp,
    required int wifiReceivedBytes,
    required int wifiSentBytes,
    required int mobileReceivedBytes,
    required int mobileSentBytes,
    required int totalReceivedBytes,
    required int totalSentBytes,
    required String dataSource,
  }) : timestamp = Value(timestamp),
       wifiReceivedBytes = Value(wifiReceivedBytes),
       wifiSentBytes = Value(wifiSentBytes),
       mobileReceivedBytes = Value(mobileReceivedBytes),
       mobileSentBytes = Value(mobileSentBytes),
       totalReceivedBytes = Value(totalReceivedBytes),
       totalSentBytes = Value(totalSentBytes),
       dataSource = Value(dataSource);
  static Insertable<UsageSnapshotRow> custom({
    Expression<int>? id,
    Expression<int>? timestamp,
    Expression<int>? wifiReceivedBytes,
    Expression<int>? wifiSentBytes,
    Expression<int>? mobileReceivedBytes,
    Expression<int>? mobileSentBytes,
    Expression<int>? totalReceivedBytes,
    Expression<int>? totalSentBytes,
    Expression<String>? dataSource,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (wifiReceivedBytes != null) 'wifi_received_bytes': wifiReceivedBytes,
      if (wifiSentBytes != null) 'wifi_sent_bytes': wifiSentBytes,
      if (mobileReceivedBytes != null)
        'mobile_received_bytes': mobileReceivedBytes,
      if (mobileSentBytes != null) 'mobile_sent_bytes': mobileSentBytes,
      if (totalReceivedBytes != null)
        'total_received_bytes': totalReceivedBytes,
      if (totalSentBytes != null) 'total_sent_bytes': totalSentBytes,
      if (dataSource != null) 'data_source': dataSource,
    });
  }

  UsageSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<int>? timestamp,
    Value<int>? wifiReceivedBytes,
    Value<int>? wifiSentBytes,
    Value<int>? mobileReceivedBytes,
    Value<int>? mobileSentBytes,
    Value<int>? totalReceivedBytes,
    Value<int>? totalSentBytes,
    Value<String>? dataSource,
  }) {
    return UsageSnapshotsCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      wifiReceivedBytes: wifiReceivedBytes ?? this.wifiReceivedBytes,
      wifiSentBytes: wifiSentBytes ?? this.wifiSentBytes,
      mobileReceivedBytes: mobileReceivedBytes ?? this.mobileReceivedBytes,
      mobileSentBytes: mobileSentBytes ?? this.mobileSentBytes,
      totalReceivedBytes: totalReceivedBytes ?? this.totalReceivedBytes,
      totalSentBytes: totalSentBytes ?? this.totalSentBytes,
      dataSource: dataSource ?? this.dataSource,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    if (wifiReceivedBytes.present) {
      map['wifi_received_bytes'] = Variable<int>(wifiReceivedBytes.value);
    }
    if (wifiSentBytes.present) {
      map['wifi_sent_bytes'] = Variable<int>(wifiSentBytes.value);
    }
    if (mobileReceivedBytes.present) {
      map['mobile_received_bytes'] = Variable<int>(mobileReceivedBytes.value);
    }
    if (mobileSentBytes.present) {
      map['mobile_sent_bytes'] = Variable<int>(mobileSentBytes.value);
    }
    if (totalReceivedBytes.present) {
      map['total_received_bytes'] = Variable<int>(totalReceivedBytes.value);
    }
    if (totalSentBytes.present) {
      map['total_sent_bytes'] = Variable<int>(totalSentBytes.value);
    }
    if (dataSource.present) {
      map['data_source'] = Variable<String>(dataSource.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('wifiReceivedBytes: $wifiReceivedBytes, ')
          ..write('wifiSentBytes: $wifiSentBytes, ')
          ..write('mobileReceivedBytes: $mobileReceivedBytes, ')
          ..write('mobileSentBytes: $mobileSentBytes, ')
          ..write('totalReceivedBytes: $totalReceivedBytes, ')
          ..write('totalSentBytes: $totalSentBytes, ')
          ..write('dataSource: $dataSource')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SpeedTestRecordsTable speedTestRecords = $SpeedTestRecordsTable(
    this,
  );
  late final $UsageSnapshotsTable usageSnapshots = $UsageSnapshotsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    speedTestRecords,
    usageSnapshots,
  ];
}

typedef $$SpeedTestRecordsTableCreateCompanionBuilder =
    SpeedTestRecordsCompanion Function({
      Value<int> id,
      required int startedAt,
      required int completedAt,
      required String networkType,
      required String serverName,
      required double downloadBps,
      required double uploadBps,
      Value<double?> latencyMs,
      Value<double?> jitterMs,
      Value<double?> packetLossPercent,
      Value<String?> latencyMethod,
      required int bytesDownloaded,
      required int bytesUploaded,
      required String testStatus,
      Value<String?> serverUrl,
    });
typedef $$SpeedTestRecordsTableUpdateCompanionBuilder =
    SpeedTestRecordsCompanion Function({
      Value<int> id,
      Value<int> startedAt,
      Value<int> completedAt,
      Value<String> networkType,
      Value<String> serverName,
      Value<double> downloadBps,
      Value<double> uploadBps,
      Value<double?> latencyMs,
      Value<double?> jitterMs,
      Value<double?> packetLossPercent,
      Value<String?> latencyMethod,
      Value<int> bytesDownloaded,
      Value<int> bytesUploaded,
      Value<String> testStatus,
      Value<String?> serverUrl,
    });

class $$SpeedTestRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SpeedTestRecordsTable> {
  $$SpeedTestRecordsTableFilterComposer({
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

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get networkType => $composableBuilder(
    column: $table.networkType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverName => $composableBuilder(
    column: $table.serverName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get downloadBps => $composableBuilder(
    column: $table.downloadBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get uploadBps => $composableBuilder(
    column: $table.uploadBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jitterMs => $composableBuilder(
    column: $table.jitterMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get packetLossPercent => $composableBuilder(
    column: $table.packetLossPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latencyMethod => $composableBuilder(
    column: $table.latencyMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytesUploaded => $composableBuilder(
    column: $table.bytesUploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testStatus => $composableBuilder(
    column: $table.testStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUrl => $composableBuilder(
    column: $table.serverUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpeedTestRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeedTestRecordsTable> {
  $$SpeedTestRecordsTableOrderingComposer({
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

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get networkType => $composableBuilder(
    column: $table.networkType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverName => $composableBuilder(
    column: $table.serverName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get downloadBps => $composableBuilder(
    column: $table.downloadBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get uploadBps => $composableBuilder(
    column: $table.uploadBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jitterMs => $composableBuilder(
    column: $table.jitterMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get packetLossPercent => $composableBuilder(
    column: $table.packetLossPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latencyMethod => $composableBuilder(
    column: $table.latencyMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytesUploaded => $composableBuilder(
    column: $table.bytesUploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testStatus => $composableBuilder(
    column: $table.testStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUrl => $composableBuilder(
    column: $table.serverUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpeedTestRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeedTestRecordsTable> {
  $$SpeedTestRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get networkType => $composableBuilder(
    column: $table.networkType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverName => $composableBuilder(
    column: $table.serverName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get downloadBps => $composableBuilder(
    column: $table.downloadBps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get uploadBps =>
      $composableBuilder(column: $table.uploadBps, builder: (column) => column);

  GeneratedColumn<double> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<double> get jitterMs =>
      $composableBuilder(column: $table.jitterMs, builder: (column) => column);

  GeneratedColumn<double> get packetLossPercent => $composableBuilder(
    column: $table.packetLossPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latencyMethod => $composableBuilder(
    column: $table.latencyMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bytesDownloaded => $composableBuilder(
    column: $table.bytesDownloaded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bytesUploaded => $composableBuilder(
    column: $table.bytesUploaded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get testStatus => $composableBuilder(
    column: $table.testStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverUrl =>
      $composableBuilder(column: $table.serverUrl, builder: (column) => column);
}

class $$SpeedTestRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeedTestRecordsTable,
          SpeedTestRow,
          $$SpeedTestRecordsTableFilterComposer,
          $$SpeedTestRecordsTableOrderingComposer,
          $$SpeedTestRecordsTableAnnotationComposer,
          $$SpeedTestRecordsTableCreateCompanionBuilder,
          $$SpeedTestRecordsTableUpdateCompanionBuilder,
          (
            SpeedTestRow,
            BaseReferences<_$AppDatabase, $SpeedTestRecordsTable, SpeedTestRow>,
          ),
          SpeedTestRow,
          PrefetchHooks Function()
        > {
  $$SpeedTestRecordsTableTableManager(
    _$AppDatabase db,
    $SpeedTestRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeedTestRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeedTestRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpeedTestRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> completedAt = const Value.absent(),
                Value<String> networkType = const Value.absent(),
                Value<String> serverName = const Value.absent(),
                Value<double> downloadBps = const Value.absent(),
                Value<double> uploadBps = const Value.absent(),
                Value<double?> latencyMs = const Value.absent(),
                Value<double?> jitterMs = const Value.absent(),
                Value<double?> packetLossPercent = const Value.absent(),
                Value<String?> latencyMethod = const Value.absent(),
                Value<int> bytesDownloaded = const Value.absent(),
                Value<int> bytesUploaded = const Value.absent(),
                Value<String> testStatus = const Value.absent(),
                Value<String?> serverUrl = const Value.absent(),
              }) => SpeedTestRecordsCompanion(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                networkType: networkType,
                serverName: serverName,
                downloadBps: downloadBps,
                uploadBps: uploadBps,
                latencyMs: latencyMs,
                jitterMs: jitterMs,
                packetLossPercent: packetLossPercent,
                latencyMethod: latencyMethod,
                bytesDownloaded: bytesDownloaded,
                bytesUploaded: bytesUploaded,
                testStatus: testStatus,
                serverUrl: serverUrl,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startedAt,
                required int completedAt,
                required String networkType,
                required String serverName,
                required double downloadBps,
                required double uploadBps,
                Value<double?> latencyMs = const Value.absent(),
                Value<double?> jitterMs = const Value.absent(),
                Value<double?> packetLossPercent = const Value.absent(),
                Value<String?> latencyMethod = const Value.absent(),
                required int bytesDownloaded,
                required int bytesUploaded,
                required String testStatus,
                Value<String?> serverUrl = const Value.absent(),
              }) => SpeedTestRecordsCompanion.insert(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                networkType: networkType,
                serverName: serverName,
                downloadBps: downloadBps,
                uploadBps: uploadBps,
                latencyMs: latencyMs,
                jitterMs: jitterMs,
                packetLossPercent: packetLossPercent,
                latencyMethod: latencyMethod,
                bytesDownloaded: bytesDownloaded,
                bytesUploaded: bytesUploaded,
                testStatus: testStatus,
                serverUrl: serverUrl,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpeedTestRecordsTable, SpeedTestRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SpeedTestRecordsTable,
                    SpeedTestRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpeedTestRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeedTestRecordsTable,
      SpeedTestRow,
      $$SpeedTestRecordsTableFilterComposer,
      $$SpeedTestRecordsTableOrderingComposer,
      $$SpeedTestRecordsTableAnnotationComposer,
      $$SpeedTestRecordsTableCreateCompanionBuilder,
      $$SpeedTestRecordsTableUpdateCompanionBuilder,
      (
        SpeedTestRow,
        BaseReferences<_$AppDatabase, $SpeedTestRecordsTable, SpeedTestRow>,
      ),
      SpeedTestRow,
      PrefetchHooks Function()
    >;
typedef $$UsageSnapshotsTableCreateCompanionBuilder =
    UsageSnapshotsCompanion Function({
      Value<int> id,
      required int timestamp,
      required int wifiReceivedBytes,
      required int wifiSentBytes,
      required int mobileReceivedBytes,
      required int mobileSentBytes,
      required int totalReceivedBytes,
      required int totalSentBytes,
      required String dataSource,
    });
typedef $$UsageSnapshotsTableUpdateCompanionBuilder =
    UsageSnapshotsCompanion Function({
      Value<int> id,
      Value<int> timestamp,
      Value<int> wifiReceivedBytes,
      Value<int> wifiSentBytes,
      Value<int> mobileReceivedBytes,
      Value<int> mobileSentBytes,
      Value<int> totalReceivedBytes,
      Value<int> totalSentBytes,
      Value<String> dataSource,
    });

class $$UsageSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $UsageSnapshotsTable> {
  $$UsageSnapshotsTableFilterComposer({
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

  ColumnFilters<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wifiReceivedBytes => $composableBuilder(
    column: $table.wifiReceivedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wifiSentBytes => $composableBuilder(
    column: $table.wifiSentBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mobileReceivedBytes => $composableBuilder(
    column: $table.mobileReceivedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mobileSentBytes => $composableBuilder(
    column: $table.mobileSentBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReceivedBytes => $composableBuilder(
    column: $table.totalReceivedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSentBytes => $composableBuilder(
    column: $table.totalSentBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataSource => $composableBuilder(
    column: $table.dataSource,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $UsageSnapshotsTable> {
  $$UsageSnapshotsTableOrderingComposer({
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

  ColumnOrderings<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wifiReceivedBytes => $composableBuilder(
    column: $table.wifiReceivedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wifiSentBytes => $composableBuilder(
    column: $table.wifiSentBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mobileReceivedBytes => $composableBuilder(
    column: $table.mobileReceivedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mobileSentBytes => $composableBuilder(
    column: $table.mobileSentBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReceivedBytes => $composableBuilder(
    column: $table.totalReceivedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSentBytes => $composableBuilder(
    column: $table.totalSentBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataSource => $composableBuilder(
    column: $table.dataSource,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsageSnapshotsTable> {
  $$UsageSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get wifiReceivedBytes => $composableBuilder(
    column: $table.wifiReceivedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wifiSentBytes => $composableBuilder(
    column: $table.wifiSentBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mobileReceivedBytes => $composableBuilder(
    column: $table.mobileReceivedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mobileSentBytes => $composableBuilder(
    column: $table.mobileSentBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReceivedBytes => $composableBuilder(
    column: $table.totalReceivedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSentBytes => $composableBuilder(
    column: $table.totalSentBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataSource => $composableBuilder(
    column: $table.dataSource,
    builder: (column) => column,
  );
}

class $$UsageSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsageSnapshotsTable,
          UsageSnapshotRow,
          $$UsageSnapshotsTableFilterComposer,
          $$UsageSnapshotsTableOrderingComposer,
          $$UsageSnapshotsTableAnnotationComposer,
          $$UsageSnapshotsTableCreateCompanionBuilder,
          $$UsageSnapshotsTableUpdateCompanionBuilder,
          (
            UsageSnapshotRow,
            BaseReferences<
              _$AppDatabase,
              $UsageSnapshotsTable,
              UsageSnapshotRow
            >,
          ),
          UsageSnapshotRow,
          PrefetchHooks Function()
        > {
  $$UsageSnapshotsTableTableManager(
    _$AppDatabase db,
    $UsageSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> timestamp = const Value.absent(),
                Value<int> wifiReceivedBytes = const Value.absent(),
                Value<int> wifiSentBytes = const Value.absent(),
                Value<int> mobileReceivedBytes = const Value.absent(),
                Value<int> mobileSentBytes = const Value.absent(),
                Value<int> totalReceivedBytes = const Value.absent(),
                Value<int> totalSentBytes = const Value.absent(),
                Value<String> dataSource = const Value.absent(),
              }) => UsageSnapshotsCompanion(
                id: id,
                timestamp: timestamp,
                wifiReceivedBytes: wifiReceivedBytes,
                wifiSentBytes: wifiSentBytes,
                mobileReceivedBytes: mobileReceivedBytes,
                mobileSentBytes: mobileSentBytes,
                totalReceivedBytes: totalReceivedBytes,
                totalSentBytes: totalSentBytes,
                dataSource: dataSource,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int timestamp,
                required int wifiReceivedBytes,
                required int wifiSentBytes,
                required int mobileReceivedBytes,
                required int mobileSentBytes,
                required int totalReceivedBytes,
                required int totalSentBytes,
                required String dataSource,
              }) => UsageSnapshotsCompanion.insert(
                id: id,
                timestamp: timestamp,
                wifiReceivedBytes: wifiReceivedBytes,
                wifiSentBytes: wifiSentBytes,
                mobileReceivedBytes: mobileReceivedBytes,
                mobileSentBytes: mobileSentBytes,
                totalReceivedBytes: totalReceivedBytes,
                totalSentBytes: totalSentBytes,
                dataSource: dataSource,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageSnapshotsTable, UsageSnapshotRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UsageSnapshotsTable,
                    UsageSnapshotRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsageSnapshotsTable,
      UsageSnapshotRow,
      $$UsageSnapshotsTableFilterComposer,
      $$UsageSnapshotsTableOrderingComposer,
      $$UsageSnapshotsTableAnnotationComposer,
      $$UsageSnapshotsTableCreateCompanionBuilder,
      $$UsageSnapshotsTableUpdateCompanionBuilder,
      (
        UsageSnapshotRow,
        BaseReferences<_$AppDatabase, $UsageSnapshotsTable, UsageSnapshotRow>,
      ),
      UsageSnapshotRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SpeedTestRecordsTableTableManager get speedTestRecords =>
      $$SpeedTestRecordsTableTableManager(_db, _db.speedTestRecords);
  $$UsageSnapshotsTableTableManager get usageSnapshots =>
      $$UsageSnapshotsTableTableManager(_db, _db.usageSnapshots);
}
