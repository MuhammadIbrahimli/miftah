// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LettersTable extends Letters with TableInfo<$LettersTable, LetterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LettersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letterMeta = const VerificationMeta('letter');
  @override
  late final GeneratedColumn<String> letter = GeneratedColumn<String>(
    'letter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameRuMeta = const VerificationMeta('nameRu');
  @override
  late final GeneratedColumn<String> nameRu = GeneratedColumn<String>(
    'name_ru',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formInitialMeta = const VerificationMeta(
    'formInitial',
  );
  @override
  late final GeneratedColumn<String> formInitial = GeneratedColumn<String>(
    'form_initial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formMedialMeta = const VerificationMeta(
    'formMedial',
  );
  @override
  late final GeneratedColumn<String> formMedial = GeneratedColumn<String>(
    'form_medial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formFinalMeta = const VerificationMeta(
    'formFinal',
  );
  @override
  late final GeneratedColumn<String> formFinal = GeneratedColumn<String>(
    'form_final',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formIsolatedMeta = const VerificationMeta(
    'formIsolated',
  );
  @override
  late final GeneratedColumn<String> formIsolated = GeneratedColumn<String>(
    'form_isolated',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioFileMeta = const VerificationMeta(
    'audioFile',
  );
  @override
  late final GeneratedColumn<String> audioFile = GeneratedColumn<String>(
    'audio_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    letter,
    nameRu,
    formInitial,
    formMedial,
    formFinal,
    formIsolated,
    audioFile,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'letters';
  @override
  VerificationContext validateIntegrity(
    Insertable<LetterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('letter')) {
      context.handle(
        _letterMeta,
        letter.isAcceptableOrUnknown(data['letter']!, _letterMeta),
      );
    } else if (isInserting) {
      context.missing(_letterMeta);
    }
    if (data.containsKey('name_ru')) {
      context.handle(
        _nameRuMeta,
        nameRu.isAcceptableOrUnknown(data['name_ru']!, _nameRuMeta),
      );
    } else if (isInserting) {
      context.missing(_nameRuMeta);
    }
    if (data.containsKey('form_initial')) {
      context.handle(
        _formInitialMeta,
        formInitial.isAcceptableOrUnknown(
          data['form_initial']!,
          _formInitialMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formInitialMeta);
    }
    if (data.containsKey('form_medial')) {
      context.handle(
        _formMedialMeta,
        formMedial.isAcceptableOrUnknown(data['form_medial']!, _formMedialMeta),
      );
    } else if (isInserting) {
      context.missing(_formMedialMeta);
    }
    if (data.containsKey('form_final')) {
      context.handle(
        _formFinalMeta,
        formFinal.isAcceptableOrUnknown(data['form_final']!, _formFinalMeta),
      );
    } else if (isInserting) {
      context.missing(_formFinalMeta);
    }
    if (data.containsKey('form_isolated')) {
      context.handle(
        _formIsolatedMeta,
        formIsolated.isAcceptableOrUnknown(
          data['form_isolated']!,
          _formIsolatedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formIsolatedMeta);
    }
    if (data.containsKey('audio_file')) {
      context.handle(
        _audioFileMeta,
        audioFile.isAcceptableOrUnknown(data['audio_file']!, _audioFileMeta),
      );
    } else if (isInserting) {
      context.missing(_audioFileMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LetterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LetterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      letter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}letter'],
      )!,
      nameRu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ru'],
      )!,
      formInitial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_initial'],
      )!,
      formMedial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_medial'],
      )!,
      formFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_final'],
      )!,
      formIsolated: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_isolated'],
      )!,
      audioFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_file'],
      )!,
    );
  }

  @override
  $LettersTable createAlias(String alias) {
    return $LettersTable(attachedDatabase, alias);
  }
}

class LetterRow extends DataClass implements Insertable<LetterRow> {
  /// Идентификатор буквы.
  final String id;

  /// ID урока, к которому относится буква.
  final String lessonId;

  /// Символ буквы.
  final String letter;

  /// Русское название.
  final String nameRu;

  /// Начальная форма.
  final String formInitial;

  /// Срединная форма.
  final String formMedial;

  /// Конечная форма.
  final String formFinal;

  /// Изолированная форма.
  final String formIsolated;

  /// Путь к аудиофайлу.
  final String audioFile;
  const LetterRow({
    required this.id,
    required this.lessonId,
    required this.letter,
    required this.nameRu,
    required this.formInitial,
    required this.formMedial,
    required this.formFinal,
    required this.formIsolated,
    required this.audioFile,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lesson_id'] = Variable<String>(lessonId);
    map['letter'] = Variable<String>(letter);
    map['name_ru'] = Variable<String>(nameRu);
    map['form_initial'] = Variable<String>(formInitial);
    map['form_medial'] = Variable<String>(formMedial);
    map['form_final'] = Variable<String>(formFinal);
    map['form_isolated'] = Variable<String>(formIsolated);
    map['audio_file'] = Variable<String>(audioFile);
    return map;
  }

  LettersCompanion toCompanion(bool nullToAbsent) {
    return LettersCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      letter: Value(letter),
      nameRu: Value(nameRu),
      formInitial: Value(formInitial),
      formMedial: Value(formMedial),
      formFinal: Value(formFinal),
      formIsolated: Value(formIsolated),
      audioFile: Value(audioFile),
    );
  }

  factory LetterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LetterRow(
      id: serializer.fromJson<String>(json['id']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      letter: serializer.fromJson<String>(json['letter']),
      nameRu: serializer.fromJson<String>(json['nameRu']),
      formInitial: serializer.fromJson<String>(json['formInitial']),
      formMedial: serializer.fromJson<String>(json['formMedial']),
      formFinal: serializer.fromJson<String>(json['formFinal']),
      formIsolated: serializer.fromJson<String>(json['formIsolated']),
      audioFile: serializer.fromJson<String>(json['audioFile']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'lessonId': serializer.toJson<String>(lessonId),
      'letter': serializer.toJson<String>(letter),
      'nameRu': serializer.toJson<String>(nameRu),
      'formInitial': serializer.toJson<String>(formInitial),
      'formMedial': serializer.toJson<String>(formMedial),
      'formFinal': serializer.toJson<String>(formFinal),
      'formIsolated': serializer.toJson<String>(formIsolated),
      'audioFile': serializer.toJson<String>(audioFile),
    };
  }

  LetterRow copyWith({
    String? id,
    String? lessonId,
    String? letter,
    String? nameRu,
    String? formInitial,
    String? formMedial,
    String? formFinal,
    String? formIsolated,
    String? audioFile,
  }) => LetterRow(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    letter: letter ?? this.letter,
    nameRu: nameRu ?? this.nameRu,
    formInitial: formInitial ?? this.formInitial,
    formMedial: formMedial ?? this.formMedial,
    formFinal: formFinal ?? this.formFinal,
    formIsolated: formIsolated ?? this.formIsolated,
    audioFile: audioFile ?? this.audioFile,
  );
  LetterRow copyWithCompanion(LettersCompanion data) {
    return LetterRow(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      letter: data.letter.present ? data.letter.value : this.letter,
      nameRu: data.nameRu.present ? data.nameRu.value : this.nameRu,
      formInitial: data.formInitial.present
          ? data.formInitial.value
          : this.formInitial,
      formMedial: data.formMedial.present
          ? data.formMedial.value
          : this.formMedial,
      formFinal: data.formFinal.present ? data.formFinal.value : this.formFinal,
      formIsolated: data.formIsolated.present
          ? data.formIsolated.value
          : this.formIsolated,
      audioFile: data.audioFile.present ? data.audioFile.value : this.audioFile,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LetterRow(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('letter: $letter, ')
          ..write('nameRu: $nameRu, ')
          ..write('formInitial: $formInitial, ')
          ..write('formMedial: $formMedial, ')
          ..write('formFinal: $formFinal, ')
          ..write('formIsolated: $formIsolated, ')
          ..write('audioFile: $audioFile')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    letter,
    nameRu,
    formInitial,
    formMedial,
    formFinal,
    formIsolated,
    audioFile,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LetterRow &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.letter == this.letter &&
          other.nameRu == this.nameRu &&
          other.formInitial == this.formInitial &&
          other.formMedial == this.formMedial &&
          other.formFinal == this.formFinal &&
          other.formIsolated == this.formIsolated &&
          other.audioFile == this.audioFile);
}

class LettersCompanion extends UpdateCompanion<LetterRow> {
  final Value<String> id;
  final Value<String> lessonId;
  final Value<String> letter;
  final Value<String> nameRu;
  final Value<String> formInitial;
  final Value<String> formMedial;
  final Value<String> formFinal;
  final Value<String> formIsolated;
  final Value<String> audioFile;
  final Value<int> rowid;
  const LettersCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.letter = const Value.absent(),
    this.nameRu = const Value.absent(),
    this.formInitial = const Value.absent(),
    this.formMedial = const Value.absent(),
    this.formFinal = const Value.absent(),
    this.formIsolated = const Value.absent(),
    this.audioFile = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LettersCompanion.insert({
    required String id,
    required String lessonId,
    required String letter,
    required String nameRu,
    required String formInitial,
    required String formMedial,
    required String formFinal,
    required String formIsolated,
    required String audioFile,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lessonId = Value(lessonId),
       letter = Value(letter),
       nameRu = Value(nameRu),
       formInitial = Value(formInitial),
       formMedial = Value(formMedial),
       formFinal = Value(formFinal),
       formIsolated = Value(formIsolated),
       audioFile = Value(audioFile);
  static Insertable<LetterRow> custom({
    Expression<String>? id,
    Expression<String>? lessonId,
    Expression<String>? letter,
    Expression<String>? nameRu,
    Expression<String>? formInitial,
    Expression<String>? formMedial,
    Expression<String>? formFinal,
    Expression<String>? formIsolated,
    Expression<String>? audioFile,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (letter != null) 'letter': letter,
      if (nameRu != null) 'name_ru': nameRu,
      if (formInitial != null) 'form_initial': formInitial,
      if (formMedial != null) 'form_medial': formMedial,
      if (formFinal != null) 'form_final': formFinal,
      if (formIsolated != null) 'form_isolated': formIsolated,
      if (audioFile != null) 'audio_file': audioFile,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LettersCompanion copyWith({
    Value<String>? id,
    Value<String>? lessonId,
    Value<String>? letter,
    Value<String>? nameRu,
    Value<String>? formInitial,
    Value<String>? formMedial,
    Value<String>? formFinal,
    Value<String>? formIsolated,
    Value<String>? audioFile,
    Value<int>? rowid,
  }) {
    return LettersCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      letter: letter ?? this.letter,
      nameRu: nameRu ?? this.nameRu,
      formInitial: formInitial ?? this.formInitial,
      formMedial: formMedial ?? this.formMedial,
      formFinal: formFinal ?? this.formFinal,
      formIsolated: formIsolated ?? this.formIsolated,
      audioFile: audioFile ?? this.audioFile,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (letter.present) {
      map['letter'] = Variable<String>(letter.value);
    }
    if (nameRu.present) {
      map['name_ru'] = Variable<String>(nameRu.value);
    }
    if (formInitial.present) {
      map['form_initial'] = Variable<String>(formInitial.value);
    }
    if (formMedial.present) {
      map['form_medial'] = Variable<String>(formMedial.value);
    }
    if (formFinal.present) {
      map['form_final'] = Variable<String>(formFinal.value);
    }
    if (formIsolated.present) {
      map['form_isolated'] = Variable<String>(formIsolated.value);
    }
    if (audioFile.present) {
      map['audio_file'] = Variable<String>(audioFile.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LettersCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('letter: $letter, ')
          ..write('nameRu: $nameRu, ')
          ..write('formInitial: $formInitial, ')
          ..write('formMedial: $formMedial, ')
          ..write('formFinal: $formFinal, ')
          ..write('formIsolated: $formIsolated, ')
          ..write('audioFile: $audioFile, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProgressEntriesTable extends ProgressEntries
    with TableInfo<$ProgressEntriesTable, ProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonTitleMeta = const VerificationMeta(
    'lessonTitle',
  );
  @override
  late final GeneratedColumn<String> lessonTitle = GeneratedColumn<String>(
    'lesson_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonModuleIdMeta = const VerificationMeta(
    'lessonModuleId',
  );
  @override
  late final GeneratedColumn<String> lessonModuleId = GeneratedColumn<String>(
    'lesson_module_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonOrderMeta = const VerificationMeta(
    'lessonOrder',
  );
  @override
  late final GeneratedColumn<int> lessonOrder = GeneratedColumn<int>(
    'lesson_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    childId,
    lessonId,
    completed,
    stars,
    completedAt,
    lessonTitle,
    lessonModuleId,
    lessonOrder,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    } else if (isInserting) {
      context.missing(_completedMeta);
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('lesson_title')) {
      context.handle(
        _lessonTitleMeta,
        lessonTitle.isAcceptableOrUnknown(
          data['lesson_title']!,
          _lessonTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonTitleMeta);
    }
    if (data.containsKey('lesson_module_id')) {
      context.handle(
        _lessonModuleIdMeta,
        lessonModuleId.isAcceptableOrUnknown(
          data['lesson_module_id']!,
          _lessonModuleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonModuleIdMeta);
    }
    if (data.containsKey('lesson_order')) {
      context.handle(
        _lessonOrderMeta,
        lessonOrder.isAcceptableOrUnknown(
          data['lesson_order']!,
          _lessonOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonOrderMeta);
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
  ProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      lessonTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_title'],
      )!,
      lessonModuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_module_id'],
      )!,
      lessonOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProgressEntriesTable createAlias(String alias) {
    return $ProgressEntriesTable(attachedDatabase, alias);
  }
}

class ProgressEntry extends DataClass implements Insertable<ProgressEntry> {
  /// Идентификатор записи прогресса.
  final String id;

  /// ID профиля ребёнка.
  final String childId;

  /// ID урока.
  final String lessonId;

  /// Урок завершён.
  final bool completed;

  /// Число звёзд (0–3).
  final int stars;

  /// Когда урок был завершён.
  final DateTime? completedAt;

  /// Название урока (из вложенного ProgressLesson).
  final String lessonTitle;

  /// module_id урока.
  final String lessonModuleId;

  /// Порядок урока в модуле.
  final int lessonOrder;

  /// Время последнего обновления на сервере.
  final DateTime updatedAt;
  const ProgressEntry({
    required this.id,
    required this.childId,
    required this.lessonId,
    required this.completed,
    required this.stars,
    this.completedAt,
    required this.lessonTitle,
    required this.lessonModuleId,
    required this.lessonOrder,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['completed'] = Variable<bool>(completed);
    map['stars'] = Variable<int>(stars);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['lesson_title'] = Variable<String>(lessonTitle);
    map['lesson_module_id'] = Variable<String>(lessonModuleId);
    map['lesson_order'] = Variable<int>(lessonOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return ProgressEntriesCompanion(
      id: Value(id),
      childId: Value(childId),
      lessonId: Value(lessonId),
      completed: Value(completed),
      stars: Value(stars),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      lessonTitle: Value(lessonTitle),
      lessonModuleId: Value(lessonModuleId),
      lessonOrder: Value(lessonOrder),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProgressEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressEntry(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      completed: serializer.fromJson<bool>(json['completed']),
      stars: serializer.fromJson<int>(json['stars']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      lessonTitle: serializer.fromJson<String>(json['lessonTitle']),
      lessonModuleId: serializer.fromJson<String>(json['lessonModuleId']),
      lessonOrder: serializer.fromJson<int>(json['lessonOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'lessonId': serializer.toJson<String>(lessonId),
      'completed': serializer.toJson<bool>(completed),
      'stars': serializer.toJson<int>(stars),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'lessonTitle': serializer.toJson<String>(lessonTitle),
      'lessonModuleId': serializer.toJson<String>(lessonModuleId),
      'lessonOrder': serializer.toJson<int>(lessonOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProgressEntry copyWith({
    String? id,
    String? childId,
    String? lessonId,
    bool? completed,
    int? stars,
    Value<DateTime?> completedAt = const Value.absent(),
    String? lessonTitle,
    String? lessonModuleId,
    int? lessonOrder,
    DateTime? updatedAt,
  }) => ProgressEntry(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    lessonId: lessonId ?? this.lessonId,
    completed: completed ?? this.completed,
    stars: stars ?? this.stars,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    lessonTitle: lessonTitle ?? this.lessonTitle,
    lessonModuleId: lessonModuleId ?? this.lessonModuleId,
    lessonOrder: lessonOrder ?? this.lessonOrder,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProgressEntry copyWithCompanion(ProgressEntriesCompanion data) {
    return ProgressEntry(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      completed: data.completed.present ? data.completed.value : this.completed,
      stars: data.stars.present ? data.stars.value : this.stars,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      lessonTitle: data.lessonTitle.present
          ? data.lessonTitle.value
          : this.lessonTitle,
      lessonModuleId: data.lessonModuleId.present
          ? data.lessonModuleId.value
          : this.lessonModuleId,
      lessonOrder: data.lessonOrder.present
          ? data.lessonOrder.value
          : this.lessonOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressEntry(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('lessonId: $lessonId, ')
          ..write('completed: $completed, ')
          ..write('stars: $stars, ')
          ..write('completedAt: $completedAt, ')
          ..write('lessonTitle: $lessonTitle, ')
          ..write('lessonModuleId: $lessonModuleId, ')
          ..write('lessonOrder: $lessonOrder, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    lessonId,
    completed,
    stars,
    completedAt,
    lessonTitle,
    lessonModuleId,
    lessonOrder,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressEntry &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.lessonId == this.lessonId &&
          other.completed == this.completed &&
          other.stars == this.stars &&
          other.completedAt == this.completedAt &&
          other.lessonTitle == this.lessonTitle &&
          other.lessonModuleId == this.lessonModuleId &&
          other.lessonOrder == this.lessonOrder &&
          other.updatedAt == this.updatedAt);
}

class ProgressEntriesCompanion extends UpdateCompanion<ProgressEntry> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> lessonId;
  final Value<bool> completed;
  final Value<int> stars;
  final Value<DateTime?> completedAt;
  final Value<String> lessonTitle;
  final Value<String> lessonModuleId;
  final Value<int> lessonOrder;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProgressEntriesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.completed = const Value.absent(),
    this.stars = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.lessonTitle = const Value.absent(),
    this.lessonModuleId = const Value.absent(),
    this.lessonOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressEntriesCompanion.insert({
    required String id,
    required String childId,
    required String lessonId,
    required bool completed,
    required int stars,
    this.completedAt = const Value.absent(),
    required String lessonTitle,
    required String lessonModuleId,
    required int lessonOrder,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       lessonId = Value(lessonId),
       completed = Value(completed),
       stars = Value(stars),
       lessonTitle = Value(lessonTitle),
       lessonModuleId = Value(lessonModuleId),
       lessonOrder = Value(lessonOrder),
       updatedAt = Value(updatedAt);
  static Insertable<ProgressEntry> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? lessonId,
    Expression<bool>? completed,
    Expression<int>? stars,
    Expression<DateTime>? completedAt,
    Expression<String>? lessonTitle,
    Expression<String>? lessonModuleId,
    Expression<int>? lessonOrder,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (completed != null) 'completed': completed,
      if (stars != null) 'stars': stars,
      if (completedAt != null) 'completed_at': completedAt,
      if (lessonTitle != null) 'lesson_title': lessonTitle,
      if (lessonModuleId != null) 'lesson_module_id': lessonModuleId,
      if (lessonOrder != null) 'lesson_order': lessonOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? lessonId,
    Value<bool>? completed,
    Value<int>? stars,
    Value<DateTime?>? completedAt,
    Value<String>? lessonTitle,
    Value<String>? lessonModuleId,
    Value<int>? lessonOrder,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProgressEntriesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      lessonId: lessonId ?? this.lessonId,
      completed: completed ?? this.completed,
      stars: stars ?? this.stars,
      completedAt: completedAt ?? this.completedAt,
      lessonTitle: lessonTitle ?? this.lessonTitle,
      lessonModuleId: lessonModuleId ?? this.lessonModuleId,
      lessonOrder: lessonOrder ?? this.lessonOrder,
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
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (lessonTitle.present) {
      map['lesson_title'] = Variable<String>(lessonTitle.value);
    }
    if (lessonModuleId.present) {
      map['lesson_module_id'] = Variable<String>(lessonModuleId.value);
    }
    if (lessonOrder.present) {
      map['lesson_order'] = Variable<int>(lessonOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressEntriesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('lessonId: $lessonId, ')
          ..write('completed: $completed, ')
          ..write('stars: $stars, ')
          ..write('completedAt: $completedAt, ')
          ..write('lessonTitle: $lessonTitle, ')
          ..write('lessonModuleId: $lessonModuleId, ')
          ..write('lessonOrder: $lessonOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingProgressSyncsTable extends PendingProgressSyncs
    with TableInfo<$PendingProgressSyncsTable, PendingProgressSync> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingProgressSyncsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    childId,
    lessonId,
    stars,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_progress_syncs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingProgressSync> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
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
  PendingProgressSync map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingProgressSync(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingProgressSyncsTable createAlias(String alias) {
    return $PendingProgressSyncsTable(attachedDatabase, alias);
  }
}

class PendingProgressSync extends DataClass
    implements Insertable<PendingProgressSync> {
  /// Автоинкрементный ID записи очереди.
  final int id;

  /// ID профиля ребёнка.
  final String childId;

  /// ID урока.
  final String lessonId;

  /// Звёзды для отправки на сервер.
  final int stars;

  /// Когда запись попала в очередь.
  final DateTime createdAt;
  const PendingProgressSync({
    required this.id,
    required this.childId,
    required this.lessonId,
    required this.stars,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['child_id'] = Variable<String>(childId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['stars'] = Variable<int>(stars);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingProgressSyncsCompanion toCompanion(bool nullToAbsent) {
    return PendingProgressSyncsCompanion(
      id: Value(id),
      childId: Value(childId),
      lessonId: Value(lessonId),
      stars: Value(stars),
      createdAt: Value(createdAt),
    );
  }

  factory PendingProgressSync.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingProgressSync(
      id: serializer.fromJson<int>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      stars: serializer.fromJson<int>(json['stars']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'childId': serializer.toJson<String>(childId),
      'lessonId': serializer.toJson<String>(lessonId),
      'stars': serializer.toJson<int>(stars),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingProgressSync copyWith({
    int? id,
    String? childId,
    String? lessonId,
    int? stars,
    DateTime? createdAt,
  }) => PendingProgressSync(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    lessonId: lessonId ?? this.lessonId,
    stars: stars ?? this.stars,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingProgressSync copyWithCompanion(PendingProgressSyncsCompanion data) {
    return PendingProgressSync(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      stars: data.stars.present ? data.stars.value : this.stars,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingProgressSync(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('lessonId: $lessonId, ')
          ..write('stars: $stars, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, childId, lessonId, stars, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingProgressSync &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.lessonId == this.lessonId &&
          other.stars == this.stars &&
          other.createdAt == this.createdAt);
}

class PendingProgressSyncsCompanion
    extends UpdateCompanion<PendingProgressSync> {
  final Value<int> id;
  final Value<String> childId;
  final Value<String> lessonId;
  final Value<int> stars;
  final Value<DateTime> createdAt;
  const PendingProgressSyncsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.stars = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PendingProgressSyncsCompanion.insert({
    this.id = const Value.absent(),
    required String childId,
    required String lessonId,
    required int stars,
    required DateTime createdAt,
  }) : childId = Value(childId),
       lessonId = Value(lessonId),
       stars = Value(stars),
       createdAt = Value(createdAt);
  static Insertable<PendingProgressSync> custom({
    Expression<int>? id,
    Expression<String>? childId,
    Expression<String>? lessonId,
    Expression<int>? stars,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (stars != null) 'stars': stars,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PendingProgressSyncsCompanion copyWith({
    Value<int>? id,
    Value<String>? childId,
    Value<String>? lessonId,
    Value<int>? stars,
    Value<DateTime>? createdAt,
  }) {
    return PendingProgressSyncsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      lessonId: lessonId ?? this.lessonId,
      stars: stars ?? this.stars,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingProgressSyncsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('lessonId: $lessonId, ')
          ..write('stars: $stars, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CachedModulesTable extends CachedModules
    with TableInfo<$CachedModulesTable, CachedModule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedModulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
    'order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageGroupMeta = const VerificationMeta(
    'ageGroup',
  );
  @override
  late final GeneratedColumn<String> ageGroup = GeneratedColumn<String>(
    'age_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, order, ageGroup, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedModule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('age_group')) {
      context.handle(
        _ageGroupMeta,
        ageGroup.isAcceptableOrUnknown(data['age_group']!, _ageGroupMeta),
      );
    } else if (isInserting) {
      context.missing(_ageGroupMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedModule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedModule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order'],
      )!,
      ageGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_group'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedModulesTable createAlias(String alias) {
    return $CachedModulesTable(attachedDatabase, alias);
  }
}

class CachedModule extends DataClass implements Insertable<CachedModule> {
  /// Идентификатор модуля.
  final String id;

  /// Название модуля.
  final String title;

  /// Порядок отображения.
  final int order;

  /// Возрастная группа.
  final String ageGroup;

  /// Когда модуль был закэширован.
  final DateTime cachedAt;
  const CachedModule({
    required this.id,
    required this.title,
    required this.order,
    required this.ageGroup,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['order'] = Variable<int>(order);
    map['age_group'] = Variable<String>(ageGroup);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedModulesCompanion toCompanion(bool nullToAbsent) {
    return CachedModulesCompanion(
      id: Value(id),
      title: Value(title),
      order: Value(order),
      ageGroup: Value(ageGroup),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedModule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedModule(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      order: serializer.fromJson<int>(json['order']),
      ageGroup: serializer.fromJson<String>(json['ageGroup']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'order': serializer.toJson<int>(order),
      'ageGroup': serializer.toJson<String>(ageGroup),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedModule copyWith({
    String? id,
    String? title,
    int? order,
    String? ageGroup,
    DateTime? cachedAt,
  }) => CachedModule(
    id: id ?? this.id,
    title: title ?? this.title,
    order: order ?? this.order,
    ageGroup: ageGroup ?? this.ageGroup,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedModule copyWithCompanion(CachedModulesCompanion data) {
    return CachedModule(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      order: data.order.present ? data.order.value : this.order,
      ageGroup: data.ageGroup.present ? data.ageGroup.value : this.ageGroup,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedModule(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('ageGroup: $ageGroup, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, order, ageGroup, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedModule &&
          other.id == this.id &&
          other.title == this.title &&
          other.order == this.order &&
          other.ageGroup == this.ageGroup &&
          other.cachedAt == this.cachedAt);
}

class CachedModulesCompanion extends UpdateCompanion<CachedModule> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> order;
  final Value<String> ageGroup;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedModulesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.order = const Value.absent(),
    this.ageGroup = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedModulesCompanion.insert({
    required String id,
    required String title,
    required int order,
    required String ageGroup,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       order = Value(order),
       ageGroup = Value(ageGroup),
       cachedAt = Value(cachedAt);
  static Insertable<CachedModule> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? order,
    Expression<String>? ageGroup,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (order != null) 'order': order,
      if (ageGroup != null) 'age_group': ageGroup,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedModulesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? order,
    Value<String>? ageGroup,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedModulesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      order: order ?? this.order,
      ageGroup: ageGroup ?? this.ageGroup,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (ageGroup.present) {
      map['age_group'] = Variable<String>(ageGroup.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedModulesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('ageGroup: $ageGroup, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedLessonsTable extends CachedLessons
    with TableInfo<$CachedLessonsTable, CachedLesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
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
  static const VerificationMeta _orderMeta = const VerificationMeta('order');
  @override
  late final GeneratedColumn<int> order = GeneratedColumn<int>(
    'order',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentJsonMeta = const VerificationMeta(
    'contentJson',
  );
  @override
  late final GeneratedColumn<String> contentJson = GeneratedColumn<String>(
    'content_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    moduleId,
    title,
    order,
    status,
    contentJson,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedLesson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('order')) {
      context.handle(
        _orderMeta,
        order.isAcceptableOrUnknown(data['order']!, _orderMeta),
      );
    } else if (isInserting) {
      context.missing(_orderMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('content_json')) {
      context.handle(
        _contentJsonMeta,
        contentJson.isAcceptableOrUnknown(
          data['content_json']!,
          _contentJsonMeta,
        ),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedLesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedLesson(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      order: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      contentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedLessonsTable createAlias(String alias) {
    return $CachedLessonsTable(attachedDatabase, alias);
  }
}

class CachedLesson extends DataClass implements Insertable<CachedLesson> {
  /// Идентификатор урока.
  final String id;

  /// ID модуля.
  final String moduleId;

  /// Название урока.
  final String title;

  /// Порядок в модуле.
  final int order;

  /// Статус модерации (`approved` и т.д.).
  final String status;

  /// JSON контента без letters (`ayahs`, `story_chapters`, `dua`, `quiz_questions`).
  final String contentJson;

  /// Когда урок был закэширован.
  final DateTime cachedAt;
  const CachedLesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.order,
    required this.status,
    required this.contentJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['module_id'] = Variable<String>(moduleId);
    map['title'] = Variable<String>(title);
    map['order'] = Variable<int>(order);
    map['status'] = Variable<String>(status);
    map['content_json'] = Variable<String>(contentJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedLessonsCompanion toCompanion(bool nullToAbsent) {
    return CachedLessonsCompanion(
      id: Value(id),
      moduleId: Value(moduleId),
      title: Value(title),
      order: Value(order),
      status: Value(status),
      contentJson: Value(contentJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedLesson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedLesson(
      id: serializer.fromJson<String>(json['id']),
      moduleId: serializer.fromJson<String>(json['moduleId']),
      title: serializer.fromJson<String>(json['title']),
      order: serializer.fromJson<int>(json['order']),
      status: serializer.fromJson<String>(json['status']),
      contentJson: serializer.fromJson<String>(json['contentJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'moduleId': serializer.toJson<String>(moduleId),
      'title': serializer.toJson<String>(title),
      'order': serializer.toJson<int>(order),
      'status': serializer.toJson<String>(status),
      'contentJson': serializer.toJson<String>(contentJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedLesson copyWith({
    String? id,
    String? moduleId,
    String? title,
    int? order,
    String? status,
    String? contentJson,
    DateTime? cachedAt,
  }) => CachedLesson(
    id: id ?? this.id,
    moduleId: moduleId ?? this.moduleId,
    title: title ?? this.title,
    order: order ?? this.order,
    status: status ?? this.status,
    contentJson: contentJson ?? this.contentJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedLesson copyWithCompanion(CachedLessonsCompanion data) {
    return CachedLesson(
      id: data.id.present ? data.id.value : this.id,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      title: data.title.present ? data.title.value : this.title,
      order: data.order.present ? data.order.value : this.order,
      status: data.status.present ? data.status.value : this.status,
      contentJson: data.contentJson.present
          ? data.contentJson.value
          : this.contentJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedLesson(')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('status: $status, ')
          ..write('contentJson: $contentJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, moduleId, title, order, status, contentJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedLesson &&
          other.id == this.id &&
          other.moduleId == this.moduleId &&
          other.title == this.title &&
          other.order == this.order &&
          other.status == this.status &&
          other.contentJson == this.contentJson &&
          other.cachedAt == this.cachedAt);
}

class CachedLessonsCompanion extends UpdateCompanion<CachedLesson> {
  final Value<String> id;
  final Value<String> moduleId;
  final Value<String> title;
  final Value<int> order;
  final Value<String> status;
  final Value<String> contentJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedLessonsCompanion({
    this.id = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.title = const Value.absent(),
    this.order = const Value.absent(),
    this.status = const Value.absent(),
    this.contentJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedLessonsCompanion.insert({
    required String id,
    required String moduleId,
    required String title,
    required int order,
    required String status,
    this.contentJson = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       moduleId = Value(moduleId),
       title = Value(title),
       order = Value(order),
       status = Value(status),
       cachedAt = Value(cachedAt);
  static Insertable<CachedLesson> custom({
    Expression<String>? id,
    Expression<String>? moduleId,
    Expression<String>? title,
    Expression<int>? order,
    Expression<String>? status,
    Expression<String>? contentJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moduleId != null) 'module_id': moduleId,
      if (title != null) 'title': title,
      if (order != null) 'order': order,
      if (status != null) 'status': status,
      if (contentJson != null) 'content_json': contentJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedLessonsCompanion copyWith({
    Value<String>? id,
    Value<String>? moduleId,
    Value<String>? title,
    Value<int>? order,
    Value<String>? status,
    Value<String>? contentJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedLessonsCompanion(
      id: id ?? this.id,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      order: order ?? this.order,
      status: status ?? this.status,
      contentJson: contentJson ?? this.contentJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (order.present) {
      map['order'] = Variable<int>(order.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (contentJson.present) {
      map['content_json'] = Variable<String>(contentJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedLessonsCompanion(')
          ..write('id: $id, ')
          ..write('moduleId: $moduleId, ')
          ..write('title: $title, ')
          ..write('order: $order, ')
          ..write('status: $status, ')
          ..write('contentJson: $contentJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPayloadsTable extends CachedPayloads
    with TableInfo<$CachedPayloadsTable, CachedPayload> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPayloadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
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
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cacheKey, payloadJson, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_payloads';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedPayload> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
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
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CachedPayload map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPayload(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedPayloadsTable createAlias(String alias) {
    return $CachedPayloadsTable(attachedDatabase, alias);
  }
}

class CachedPayload extends DataClass implements Insertable<CachedPayload> {
  /// Стабильный ключ (`children`, `badges:<childId>`).
  final String cacheKey;

  /// JSON-массив моделей.
  final String payloadJson;

  /// Время последнего успешного обновления.
  final DateTime cachedAt;
  const CachedPayload({
    required this.cacheKey,
    required this.payloadJson,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedPayloadsCompanion toCompanion(bool nullToAbsent) {
    return CachedPayloadsCompanion(
      cacheKey: Value(cacheKey),
      payloadJson: Value(payloadJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedPayload.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPayload(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedPayload copyWith({
    String? cacheKey,
    String? payloadJson,
    DateTime? cachedAt,
  }) => CachedPayload(
    cacheKey: cacheKey ?? this.cacheKey,
    payloadJson: payloadJson ?? this.payloadJson,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedPayload copyWithCompanion(CachedPayloadsCompanion data) {
    return CachedPayload(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPayload(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, payloadJson, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPayload &&
          other.cacheKey == this.cacheKey &&
          other.payloadJson == this.payloadJson &&
          other.cachedAt == this.cachedAt);
}

class CachedPayloadsCompanion extends UpdateCompanion<CachedPayload> {
  final Value<String> cacheKey;
  final Value<String> payloadJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedPayloadsCompanion({
    this.cacheKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPayloadsCompanion.insert({
    required String cacheKey,
    required String payloadJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       payloadJson = Value(payloadJson),
       cachedAt = Value(cachedAt);
  static Insertable<CachedPayload> custom({
    Expression<String>? cacheKey,
    Expression<String>? payloadJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPayloadsCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? payloadJson,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedPayloadsCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      payloadJson: payloadJson ?? this.payloadJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedPayloadsCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingUsageSessionsTable extends PendingUsageSessions
    with TableInfo<$PendingUsageSessionsTable, PendingUsageSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingUsageSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usageDateMeta = const VerificationMeta(
    'usageDate',
  );
  @override
  late final GeneratedColumn<String> usageDate = GeneratedColumn<String>(
    'usage_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    sessionId,
    childId,
    usageDate,
    startedAt,
    durationSeconds,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_usage_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingUsageSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('usage_date')) {
      context.handle(
        _usageDateMeta,
        usageDate.isAcceptableOrUnknown(data['usage_date']!, _usageDateMeta),
      );
    } else if (isInserting) {
      context.missing(_usageDateMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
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
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  PendingUsageSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingUsageSession(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      usageDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usage_date'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingUsageSessionsTable createAlias(String alias) {
    return $PendingUsageSessionsTable(attachedDatabase, alias);
  }
}

class PendingUsageSession extends DataClass
    implements Insertable<PendingUsageSession> {
  /// Стабильный клиентский ID, делающий повторную отправку идемпотентной.
  final String sessionId;

  /// ID профиля ребёнка.
  final String childId;

  /// Локальная календарная дата использования в формате YYYY-MM-DD.
  final String usageDate;

  /// Время начала сессии.
  final DateTime startedAt;

  /// Максимальная известная длительность сессии.
  final int durationSeconds;

  /// Когда запись впервые попала в очередь.
  final DateTime createdAt;
  const PendingUsageSession({
    required this.sessionId,
    required this.childId,
    required this.usageDate,
    required this.startedAt,
    required this.durationSeconds,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['child_id'] = Variable<String>(childId);
    map['usage_date'] = Variable<String>(usageDate);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingUsageSessionsCompanion toCompanion(bool nullToAbsent) {
    return PendingUsageSessionsCompanion(
      sessionId: Value(sessionId),
      childId: Value(childId),
      usageDate: Value(usageDate),
      startedAt: Value(startedAt),
      durationSeconds: Value(durationSeconds),
      createdAt: Value(createdAt),
    );
  }

  factory PendingUsageSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingUsageSession(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      childId: serializer.fromJson<String>(json['childId']),
      usageDate: serializer.fromJson<String>(json['usageDate']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'childId': serializer.toJson<String>(childId),
      'usageDate': serializer.toJson<String>(usageDate),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingUsageSession copyWith({
    String? sessionId,
    String? childId,
    String? usageDate,
    DateTime? startedAt,
    int? durationSeconds,
    DateTime? createdAt,
  }) => PendingUsageSession(
    sessionId: sessionId ?? this.sessionId,
    childId: childId ?? this.childId,
    usageDate: usageDate ?? this.usageDate,
    startedAt: startedAt ?? this.startedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingUsageSession copyWithCompanion(PendingUsageSessionsCompanion data) {
    return PendingUsageSession(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      childId: data.childId.present ? data.childId.value : this.childId,
      usageDate: data.usageDate.present ? data.usageDate.value : this.usageDate,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingUsageSession(')
          ..write('sessionId: $sessionId, ')
          ..write('childId: $childId, ')
          ..write('usageDate: $usageDate, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    childId,
    usageDate,
    startedAt,
    durationSeconds,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingUsageSession &&
          other.sessionId == this.sessionId &&
          other.childId == this.childId &&
          other.usageDate == this.usageDate &&
          other.startedAt == this.startedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.createdAt == this.createdAt);
}

class PendingUsageSessionsCompanion
    extends UpdateCompanion<PendingUsageSession> {
  final Value<String> sessionId;
  final Value<String> childId;
  final Value<String> usageDate;
  final Value<DateTime> startedAt;
  final Value<int> durationSeconds;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PendingUsageSessionsCompanion({
    this.sessionId = const Value.absent(),
    this.childId = const Value.absent(),
    this.usageDate = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingUsageSessionsCompanion.insert({
    required String sessionId,
    required String childId,
    required String usageDate,
    required DateTime startedAt,
    required int durationSeconds,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       childId = Value(childId),
       usageDate = Value(usageDate),
       startedAt = Value(startedAt),
       durationSeconds = Value(durationSeconds),
       createdAt = Value(createdAt);
  static Insertable<PendingUsageSession> custom({
    Expression<String>? sessionId,
    Expression<String>? childId,
    Expression<String>? usageDate,
    Expression<DateTime>? startedAt,
    Expression<int>? durationSeconds,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (childId != null) 'child_id': childId,
      if (usageDate != null) 'usage_date': usageDate,
      if (startedAt != null) 'started_at': startedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingUsageSessionsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? childId,
    Value<String>? usageDate,
    Value<DateTime>? startedAt,
    Value<int>? durationSeconds,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PendingUsageSessionsCompanion(
      sessionId: sessionId ?? this.sessionId,
      childId: childId ?? this.childId,
      usageDate: usageDate ?? this.usageDate,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (usageDate.present) {
      map['usage_date'] = Variable<String>(usageDate.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingUsageSessionsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('childId: $childId, ')
          ..write('usageDate: $usageDate, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LettersTable letters = $LettersTable(this);
  late final $ProgressEntriesTable progressEntries = $ProgressEntriesTable(
    this,
  );
  late final $PendingProgressSyncsTable pendingProgressSyncs =
      $PendingProgressSyncsTable(this);
  late final $CachedModulesTable cachedModules = $CachedModulesTable(this);
  late final $CachedLessonsTable cachedLessons = $CachedLessonsTable(this);
  late final $CachedPayloadsTable cachedPayloads = $CachedPayloadsTable(this);
  late final $PendingUsageSessionsTable pendingUsageSessions =
      $PendingUsageSessionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    letters,
    progressEntries,
    pendingProgressSyncs,
    cachedModules,
    cachedLessons,
    cachedPayloads,
    pendingUsageSessions,
  ];
}

typedef $$LettersTableCreateCompanionBuilder =
    LettersCompanion Function({
      required String id,
      required String lessonId,
      required String letter,
      required String nameRu,
      required String formInitial,
      required String formMedial,
      required String formFinal,
      required String formIsolated,
      required String audioFile,
      Value<int> rowid,
    });
typedef $$LettersTableUpdateCompanionBuilder =
    LettersCompanion Function({
      Value<String> id,
      Value<String> lessonId,
      Value<String> letter,
      Value<String> nameRu,
      Value<String> formInitial,
      Value<String> formMedial,
      Value<String> formFinal,
      Value<String> formIsolated,
      Value<String> audioFile,
      Value<int> rowid,
    });

class $$LettersTableFilterComposer
    extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableFilterComposer({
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

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get letter => $composableBuilder(
    column: $table.letter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameRu => $composableBuilder(
    column: $table.nameRu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formInitial => $composableBuilder(
    column: $table.formInitial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formMedial => $composableBuilder(
    column: $table.formMedial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formFinal => $composableBuilder(
    column: $table.formFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formIsolated => $composableBuilder(
    column: $table.formIsolated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFile => $composableBuilder(
    column: $table.audioFile,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LettersTableOrderingComposer
    extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableOrderingComposer({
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

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get letter => $composableBuilder(
    column: $table.letter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameRu => $composableBuilder(
    column: $table.nameRu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formInitial => $composableBuilder(
    column: $table.formInitial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formMedial => $composableBuilder(
    column: $table.formMedial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formFinal => $composableBuilder(
    column: $table.formFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formIsolated => $composableBuilder(
    column: $table.formIsolated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFile => $composableBuilder(
    column: $table.audioFile,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LettersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LettersTable> {
  $$LettersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get letter =>
      $composableBuilder(column: $table.letter, builder: (column) => column);

  GeneratedColumn<String> get nameRu =>
      $composableBuilder(column: $table.nameRu, builder: (column) => column);

  GeneratedColumn<String> get formInitial => $composableBuilder(
    column: $table.formInitial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formMedial => $composableBuilder(
    column: $table.formMedial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formFinal =>
      $composableBuilder(column: $table.formFinal, builder: (column) => column);

  GeneratedColumn<String> get formIsolated => $composableBuilder(
    column: $table.formIsolated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFile =>
      $composableBuilder(column: $table.audioFile, builder: (column) => column);
}

class $$LettersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LettersTable,
          LetterRow,
          $$LettersTableFilterComposer,
          $$LettersTableOrderingComposer,
          $$LettersTableAnnotationComposer,
          $$LettersTableCreateCompanionBuilder,
          $$LettersTableUpdateCompanionBuilder,
          (LetterRow, BaseReferences<_$AppDatabase, $LettersTable, LetterRow>),
          LetterRow,
          PrefetchHooks Function()
        > {
  $$LettersTableTableManager(_$AppDatabase db, $LettersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LettersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LettersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LettersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String> letter = const Value.absent(),
                Value<String> nameRu = const Value.absent(),
                Value<String> formInitial = const Value.absent(),
                Value<String> formMedial = const Value.absent(),
                Value<String> formFinal = const Value.absent(),
                Value<String> formIsolated = const Value.absent(),
                Value<String> audioFile = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LettersCompanion(
                id: id,
                lessonId: lessonId,
                letter: letter,
                nameRu: nameRu,
                formInitial: formInitial,
                formMedial: formMedial,
                formFinal: formFinal,
                formIsolated: formIsolated,
                audioFile: audioFile,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String lessonId,
                required String letter,
                required String nameRu,
                required String formInitial,
                required String formMedial,
                required String formFinal,
                required String formIsolated,
                required String audioFile,
                Value<int> rowid = const Value.absent(),
              }) => LettersCompanion.insert(
                id: id,
                lessonId: lessonId,
                letter: letter,
                nameRu: nameRu,
                formInitial: formInitial,
                formMedial: formMedial,
                formFinal: formFinal,
                formIsolated: formIsolated,
                audioFile: audioFile,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LettersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LettersTable,
      LetterRow,
      $$LettersTableFilterComposer,
      $$LettersTableOrderingComposer,
      $$LettersTableAnnotationComposer,
      $$LettersTableCreateCompanionBuilder,
      $$LettersTableUpdateCompanionBuilder,
      (LetterRow, BaseReferences<_$AppDatabase, $LettersTable, LetterRow>),
      LetterRow,
      PrefetchHooks Function()
    >;
typedef $$ProgressEntriesTableCreateCompanionBuilder =
    ProgressEntriesCompanion Function({
      required String id,
      required String childId,
      required String lessonId,
      required bool completed,
      required int stars,
      Value<DateTime?> completedAt,
      required String lessonTitle,
      required String lessonModuleId,
      required int lessonOrder,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProgressEntriesTableUpdateCompanionBuilder =
    ProgressEntriesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> lessonId,
      Value<bool> completed,
      Value<int> stars,
      Value<DateTime?> completedAt,
      Value<String> lessonTitle,
      Value<String> lessonModuleId,
      Value<int> lessonOrder,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableFilterComposer({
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

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonTitle => $composableBuilder(
    column: $table.lessonTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonModuleId => $composableBuilder(
    column: $table.lessonModuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonOrder => $composableBuilder(
    column: $table.lessonOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonTitle => $composableBuilder(
    column: $table.lessonTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonModuleId => $composableBuilder(
    column: $table.lessonModuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonOrder => $composableBuilder(
    column: $table.lessonOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressEntriesTable> {
  $$ProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessonTitle => $composableBuilder(
    column: $table.lessonTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lessonModuleId => $composableBuilder(
    column: $table.lessonModuleId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lessonOrder => $composableBuilder(
    column: $table.lessonOrder,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressEntriesTable,
          ProgressEntry,
          $$ProgressEntriesTableFilterComposer,
          $$ProgressEntriesTableOrderingComposer,
          $$ProgressEntriesTableAnnotationComposer,
          $$ProgressEntriesTableCreateCompanionBuilder,
          $$ProgressEntriesTableUpdateCompanionBuilder,
          (
            ProgressEntry,
            BaseReferences<_$AppDatabase, $ProgressEntriesTable, ProgressEntry>,
          ),
          ProgressEntry,
          PrefetchHooks Function()
        > {
  $$ProgressEntriesTableTableManager(
    _$AppDatabase db,
    $ProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> lessonTitle = const Value.absent(),
                Value<String> lessonModuleId = const Value.absent(),
                Value<int> lessonOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressEntriesCompanion(
                id: id,
                childId: childId,
                lessonId: lessonId,
                completed: completed,
                stars: stars,
                completedAt: completedAt,
                lessonTitle: lessonTitle,
                lessonModuleId: lessonModuleId,
                lessonOrder: lessonOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String lessonId,
                required bool completed,
                required int stars,
                Value<DateTime?> completedAt = const Value.absent(),
                required String lessonTitle,
                required String lessonModuleId,
                required int lessonOrder,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProgressEntriesCompanion.insert(
                id: id,
                childId: childId,
                lessonId: lessonId,
                completed: completed,
                stars: stars,
                completedAt: completedAt,
                lessonTitle: lessonTitle,
                lessonModuleId: lessonModuleId,
                lessonOrder: lessonOrder,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressEntriesTable,
      ProgressEntry,
      $$ProgressEntriesTableFilterComposer,
      $$ProgressEntriesTableOrderingComposer,
      $$ProgressEntriesTableAnnotationComposer,
      $$ProgressEntriesTableCreateCompanionBuilder,
      $$ProgressEntriesTableUpdateCompanionBuilder,
      (
        ProgressEntry,
        BaseReferences<_$AppDatabase, $ProgressEntriesTable, ProgressEntry>,
      ),
      ProgressEntry,
      PrefetchHooks Function()
    >;
typedef $$PendingProgressSyncsTableCreateCompanionBuilder =
    PendingProgressSyncsCompanion Function({
      Value<int> id,
      required String childId,
      required String lessonId,
      required int stars,
      required DateTime createdAt,
    });
typedef $$PendingProgressSyncsTableUpdateCompanionBuilder =
    PendingProgressSyncsCompanion Function({
      Value<int> id,
      Value<String> childId,
      Value<String> lessonId,
      Value<int> stars,
      Value<DateTime> createdAt,
    });

class $$PendingProgressSyncsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingProgressSyncsTable> {
  $$PendingProgressSyncsTableFilterComposer({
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

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingProgressSyncsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingProgressSyncsTable> {
  $$PendingProgressSyncsTableOrderingComposer({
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

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingProgressSyncsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingProgressSyncsTable> {
  $$PendingProgressSyncsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingProgressSyncsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingProgressSyncsTable,
          PendingProgressSync,
          $$PendingProgressSyncsTableFilterComposer,
          $$PendingProgressSyncsTableOrderingComposer,
          $$PendingProgressSyncsTableAnnotationComposer,
          $$PendingProgressSyncsTableCreateCompanionBuilder,
          $$PendingProgressSyncsTableUpdateCompanionBuilder,
          (
            PendingProgressSync,
            BaseReferences<
              _$AppDatabase,
              $PendingProgressSyncsTable,
              PendingProgressSync
            >,
          ),
          PendingProgressSync,
          PrefetchHooks Function()
        > {
  $$PendingProgressSyncsTableTableManager(
    _$AppDatabase db,
    $PendingProgressSyncsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingProgressSyncsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingProgressSyncsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingProgressSyncsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingProgressSyncsCompanion(
                id: id,
                childId: childId,
                lessonId: lessonId,
                stars: stars,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String childId,
                required String lessonId,
                required int stars,
                required DateTime createdAt,
              }) => PendingProgressSyncsCompanion.insert(
                id: id,
                childId: childId,
                lessonId: lessonId,
                stars: stars,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingProgressSyncsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingProgressSyncsTable,
      PendingProgressSync,
      $$PendingProgressSyncsTableFilterComposer,
      $$PendingProgressSyncsTableOrderingComposer,
      $$PendingProgressSyncsTableAnnotationComposer,
      $$PendingProgressSyncsTableCreateCompanionBuilder,
      $$PendingProgressSyncsTableUpdateCompanionBuilder,
      (
        PendingProgressSync,
        BaseReferences<
          _$AppDatabase,
          $PendingProgressSyncsTable,
          PendingProgressSync
        >,
      ),
      PendingProgressSync,
      PrefetchHooks Function()
    >;
typedef $$CachedModulesTableCreateCompanionBuilder =
    CachedModulesCompanion Function({
      required String id,
      required String title,
      required int order,
      required String ageGroup,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedModulesTableUpdateCompanionBuilder =
    CachedModulesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> order,
      Value<String> ageGroup,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedModulesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedModulesTable> {
  $$CachedModulesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageGroup => $composableBuilder(
    column: $table.ageGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedModulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedModulesTable> {
  $$CachedModulesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageGroup => $composableBuilder(
    column: $table.ageGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedModulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedModulesTable> {
  $$CachedModulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<String> get ageGroup =>
      $composableBuilder(column: $table.ageGroup, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedModulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedModulesTable,
          CachedModule,
          $$CachedModulesTableFilterComposer,
          $$CachedModulesTableOrderingComposer,
          $$CachedModulesTableAnnotationComposer,
          $$CachedModulesTableCreateCompanionBuilder,
          $$CachedModulesTableUpdateCompanionBuilder,
          (
            CachedModule,
            BaseReferences<_$AppDatabase, $CachedModulesTable, CachedModule>,
          ),
          CachedModule,
          PrefetchHooks Function()
        > {
  $$CachedModulesTableTableManager(_$AppDatabase db, $CachedModulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> order = const Value.absent(),
                Value<String> ageGroup = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedModulesCompanion(
                id: id,
                title: title,
                order: order,
                ageGroup: ageGroup,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int order,
                required String ageGroup,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedModulesCompanion.insert(
                id: id,
                title: title,
                order: order,
                ageGroup: ageGroup,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedModulesTable,
      CachedModule,
      $$CachedModulesTableFilterComposer,
      $$CachedModulesTableOrderingComposer,
      $$CachedModulesTableAnnotationComposer,
      $$CachedModulesTableCreateCompanionBuilder,
      $$CachedModulesTableUpdateCompanionBuilder,
      (
        CachedModule,
        BaseReferences<_$AppDatabase, $CachedModulesTable, CachedModule>,
      ),
      CachedModule,
      PrefetchHooks Function()
    >;
typedef $$CachedLessonsTableCreateCompanionBuilder =
    CachedLessonsCompanion Function({
      required String id,
      required String moduleId,
      required String title,
      required int order,
      required String status,
      Value<String> contentJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedLessonsTableUpdateCompanionBuilder =
    CachedLessonsCompanion Function({
      Value<String> id,
      Value<String> moduleId,
      Value<String> title,
      Value<int> order,
      Value<String> status,
      Value<String> contentJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedLessonsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedLessonsTable> {
  $$CachedLessonsTableFilterComposer({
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

  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedLessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedLessonsTable> {
  $$CachedLessonsTableOrderingComposer({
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

  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get order => $composableBuilder(
    column: $table.order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedLessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedLessonsTable> {
  $$CachedLessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get order =>
      $composableBuilder(column: $table.order, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedLessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedLessonsTable,
          CachedLesson,
          $$CachedLessonsTableFilterComposer,
          $$CachedLessonsTableOrderingComposer,
          $$CachedLessonsTableAnnotationComposer,
          $$CachedLessonsTableCreateCompanionBuilder,
          $$CachedLessonsTableUpdateCompanionBuilder,
          (
            CachedLesson,
            BaseReferences<_$AppDatabase, $CachedLessonsTable, CachedLesson>,
          ),
          CachedLesson,
          PrefetchHooks Function()
        > {
  $$CachedLessonsTableTableManager(_$AppDatabase db, $CachedLessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedLessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedLessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedLessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> moduleId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> order = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> contentJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLessonsCompanion(
                id: id,
                moduleId: moduleId,
                title: title,
                order: order,
                status: status,
                contentJson: contentJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String moduleId,
                required String title,
                required int order,
                required String status,
                Value<String> contentJson = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedLessonsCompanion.insert(
                id: id,
                moduleId: moduleId,
                title: title,
                order: order,
                status: status,
                contentJson: contentJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedLessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedLessonsTable,
      CachedLesson,
      $$CachedLessonsTableFilterComposer,
      $$CachedLessonsTableOrderingComposer,
      $$CachedLessonsTableAnnotationComposer,
      $$CachedLessonsTableCreateCompanionBuilder,
      $$CachedLessonsTableUpdateCompanionBuilder,
      (
        CachedLesson,
        BaseReferences<_$AppDatabase, $CachedLessonsTable, CachedLesson>,
      ),
      CachedLesson,
      PrefetchHooks Function()
    >;
typedef $$CachedPayloadsTableCreateCompanionBuilder =
    CachedPayloadsCompanion Function({
      required String cacheKey,
      required String payloadJson,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedPayloadsTableUpdateCompanionBuilder =
    CachedPayloadsCompanion Function({
      Value<String> cacheKey,
      Value<String> payloadJson,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedPayloadsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPayloadsTable> {
  $$CachedPayloadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedPayloadsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPayloadsTable> {
  $$CachedPayloadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedPayloadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPayloadsTable> {
  $$CachedPayloadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedPayloadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPayloadsTable,
          CachedPayload,
          $$CachedPayloadsTableFilterComposer,
          $$CachedPayloadsTableOrderingComposer,
          $$CachedPayloadsTableAnnotationComposer,
          $$CachedPayloadsTableCreateCompanionBuilder,
          $$CachedPayloadsTableUpdateCompanionBuilder,
          (
            CachedPayload,
            BaseReferences<_$AppDatabase, $CachedPayloadsTable, CachedPayload>,
          ),
          CachedPayload,
          PrefetchHooks Function()
        > {
  $$CachedPayloadsTableTableManager(
    _$AppDatabase db,
    $CachedPayloadsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPayloadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPayloadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPayloadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPayloadsCompanion(
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String payloadJson,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedPayloadsCompanion.insert(
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedPayloadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPayloadsTable,
      CachedPayload,
      $$CachedPayloadsTableFilterComposer,
      $$CachedPayloadsTableOrderingComposer,
      $$CachedPayloadsTableAnnotationComposer,
      $$CachedPayloadsTableCreateCompanionBuilder,
      $$CachedPayloadsTableUpdateCompanionBuilder,
      (
        CachedPayload,
        BaseReferences<_$AppDatabase, $CachedPayloadsTable, CachedPayload>,
      ),
      CachedPayload,
      PrefetchHooks Function()
    >;
typedef $$PendingUsageSessionsTableCreateCompanionBuilder =
    PendingUsageSessionsCompanion Function({
      required String sessionId,
      required String childId,
      required String usageDate,
      required DateTime startedAt,
      required int durationSeconds,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PendingUsageSessionsTableUpdateCompanionBuilder =
    PendingUsageSessionsCompanion Function({
      Value<String> sessionId,
      Value<String> childId,
      Value<String> usageDate,
      Value<DateTime> startedAt,
      Value<int> durationSeconds,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PendingUsageSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingUsageSessionsTable> {
  $$PendingUsageSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usageDate => $composableBuilder(
    column: $table.usageDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingUsageSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingUsageSessionsTable> {
  $$PendingUsageSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usageDate => $composableBuilder(
    column: $table.usageDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingUsageSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingUsageSessionsTable> {
  $$PendingUsageSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get usageDate =>
      $composableBuilder(column: $table.usageDate, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingUsageSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingUsageSessionsTable,
          PendingUsageSession,
          $$PendingUsageSessionsTableFilterComposer,
          $$PendingUsageSessionsTableOrderingComposer,
          $$PendingUsageSessionsTableAnnotationComposer,
          $$PendingUsageSessionsTableCreateCompanionBuilder,
          $$PendingUsageSessionsTableUpdateCompanionBuilder,
          (
            PendingUsageSession,
            BaseReferences<
              _$AppDatabase,
              $PendingUsageSessionsTable,
              PendingUsageSession
            >,
          ),
          PendingUsageSession,
          PrefetchHooks Function()
        > {
  $$PendingUsageSessionsTableTableManager(
    _$AppDatabase db,
    $PendingUsageSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingUsageSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingUsageSessionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingUsageSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> usageDate = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingUsageSessionsCompanion(
                sessionId: sessionId,
                childId: childId,
                usageDate: usageDate,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String childId,
                required String usageDate,
                required DateTime startedAt,
                required int durationSeconds,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PendingUsageSessionsCompanion.insert(
                sessionId: sessionId,
                childId: childId,
                usageDate: usageDate,
                startedAt: startedAt,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingUsageSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingUsageSessionsTable,
      PendingUsageSession,
      $$PendingUsageSessionsTableFilterComposer,
      $$PendingUsageSessionsTableOrderingComposer,
      $$PendingUsageSessionsTableAnnotationComposer,
      $$PendingUsageSessionsTableCreateCompanionBuilder,
      $$PendingUsageSessionsTableUpdateCompanionBuilder,
      (
        PendingUsageSession,
        BaseReferences<
          _$AppDatabase,
          $PendingUsageSessionsTable,
          PendingUsageSession
        >,
      ),
      PendingUsageSession,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LettersTableTableManager get letters =>
      $$LettersTableTableManager(_db, _db.letters);
  $$ProgressEntriesTableTableManager get progressEntries =>
      $$ProgressEntriesTableTableManager(_db, _db.progressEntries);
  $$PendingProgressSyncsTableTableManager get pendingProgressSyncs =>
      $$PendingProgressSyncsTableTableManager(_db, _db.pendingProgressSyncs);
  $$CachedModulesTableTableManager get cachedModules =>
      $$CachedModulesTableTableManager(_db, _db.cachedModules);
  $$CachedLessonsTableTableManager get cachedLessons =>
      $$CachedLessonsTableTableManager(_db, _db.cachedLessons);
  $$CachedPayloadsTableTableManager get cachedPayloads =>
      $$CachedPayloadsTableTableManager(_db, _db.cachedPayloads);
  $$PendingUsageSessionsTableTableManager get pendingUsageSessions =>
      $$PendingUsageSessionsTableTableManager(_db, _db.pendingUsageSessions);
}
