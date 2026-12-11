// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_database.dart';

// ignore_for_file: type=lint
class $SurahsTable extends Surahs with TableInfo<$SurahsTable, QuranSurahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
      'number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nameArabicMeta =
      const VerificationMeta('nameArabic');
  @override
  late final GeneratedColumn<String> nameArabic = GeneratedColumn<String>(
      'name_arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameEnglishMeta =
      const VerificationMeta('nameEnglish');
  @override
  late final GeneratedColumn<String> nameEnglish = GeneratedColumn<String>(
      'name_english', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameTransliterationMeta =
      const VerificationMeta('nameTransliteration');
  @override
  late final GeneratedColumn<String> nameTransliteration =
      GeneratedColumn<String>('name_transliteration', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revelationPlaceMeta =
      const VerificationMeta('revelationPlace');
  @override
  late final GeneratedColumn<String> revelationPlace = GeneratedColumn<String>(
      'revelation_place', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ayahCountMeta =
      const VerificationMeta('ayahCount');
  @override
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
      'ayah_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageStartMeta =
      const VerificationMeta('pageStart');
  @override
  late final GeneratedColumn<int> pageStart = GeneratedColumn<int>(
      'page_start', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageEndMeta =
      const VerificationMeta('pageEnd');
  @override
  late final GeneratedColumn<int> pageEnd = GeneratedColumn<int>(
      'page_end', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        number,
        nameArabic,
        nameEnglish,
        nameTransliteration,
        revelationPlace,
        ayahCount,
        pageStart,
        pageEnd
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(Insertable<QuranSurahRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('number')) {
      context.handle(_numberMeta,
          number.isAcceptableOrUnknown(data['number']!, _numberMeta));
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('name_arabic')) {
      context.handle(
          _nameArabicMeta,
          nameArabic.isAcceptableOrUnknown(
              data['name_arabic']!, _nameArabicMeta));
    } else if (isInserting) {
      context.missing(_nameArabicMeta);
    }
    if (data.containsKey('name_english')) {
      context.handle(
          _nameEnglishMeta,
          nameEnglish.isAcceptableOrUnknown(
              data['name_english']!, _nameEnglishMeta));
    } else if (isInserting) {
      context.missing(_nameEnglishMeta);
    }
    if (data.containsKey('name_transliteration')) {
      context.handle(
          _nameTransliterationMeta,
          nameTransliteration.isAcceptableOrUnknown(
              data['name_transliteration']!, _nameTransliterationMeta));
    } else if (isInserting) {
      context.missing(_nameTransliterationMeta);
    }
    if (data.containsKey('revelation_place')) {
      context.handle(
          _revelationPlaceMeta,
          revelationPlace.isAcceptableOrUnknown(
              data['revelation_place']!, _revelationPlaceMeta));
    } else if (isInserting) {
      context.missing(_revelationPlaceMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(_ayahCountMeta,
          ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta));
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
    }
    if (data.containsKey('page_start')) {
      context.handle(_pageStartMeta,
          pageStart.isAcceptableOrUnknown(data['page_start']!, _pageStartMeta));
    } else if (isInserting) {
      context.missing(_pageStartMeta);
    }
    if (data.containsKey('page_end')) {
      context.handle(_pageEndMeta,
          pageEnd.isAcceptableOrUnknown(data['page_end']!, _pageEndMeta));
    } else if (isInserting) {
      context.missing(_pageEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuranSurahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuranSurahRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      number: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}number'])!,
      nameArabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_arabic'])!,
      nameEnglish: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_english'])!,
      nameTransliteration: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}name_transliteration'])!,
      revelationPlace: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}revelation_place'])!,
      ayahCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_count'])!,
      pageStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_start'])!,
      pageEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_end'])!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class QuranSurahRow extends DataClass implements Insertable<QuranSurahRow> {
  final int id;
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTransliteration;
  final String revelationPlace;
  final int ayahCount;
  final int pageStart;
  final int pageEnd;
  const QuranSurahRow(
      {required this.id,
      required this.number,
      required this.nameArabic,
      required this.nameEnglish,
      required this.nameTransliteration,
      required this.revelationPlace,
      required this.ayahCount,
      required this.pageStart,
      required this.pageEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['number'] = Variable<int>(number);
    map['name_arabic'] = Variable<String>(nameArabic);
    map['name_english'] = Variable<String>(nameEnglish);
    map['name_transliteration'] = Variable<String>(nameTransliteration);
    map['revelation_place'] = Variable<String>(revelationPlace);
    map['ayah_count'] = Variable<int>(ayahCount);
    map['page_start'] = Variable<int>(pageStart);
    map['page_end'] = Variable<int>(pageEnd);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      number: Value(number),
      nameArabic: Value(nameArabic),
      nameEnglish: Value(nameEnglish),
      nameTransliteration: Value(nameTransliteration),
      revelationPlace: Value(revelationPlace),
      ayahCount: Value(ayahCount),
      pageStart: Value(pageStart),
      pageEnd: Value(pageEnd),
    );
  }

  factory QuranSurahRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuranSurahRow(
      id: serializer.fromJson<int>(json['id']),
      number: serializer.fromJson<int>(json['number']),
      nameArabic: serializer.fromJson<String>(json['nameArabic']),
      nameEnglish: serializer.fromJson<String>(json['nameEnglish']),
      nameTransliteration:
          serializer.fromJson<String>(json['nameTransliteration']),
      revelationPlace: serializer.fromJson<String>(json['revelationPlace']),
      ayahCount: serializer.fromJson<int>(json['ayahCount']),
      pageStart: serializer.fromJson<int>(json['pageStart']),
      pageEnd: serializer.fromJson<int>(json['pageEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'number': serializer.toJson<int>(number),
      'nameArabic': serializer.toJson<String>(nameArabic),
      'nameEnglish': serializer.toJson<String>(nameEnglish),
      'nameTransliteration': serializer.toJson<String>(nameTransliteration),
      'revelationPlace': serializer.toJson<String>(revelationPlace),
      'ayahCount': serializer.toJson<int>(ayahCount),
      'pageStart': serializer.toJson<int>(pageStart),
      'pageEnd': serializer.toJson<int>(pageEnd),
    };
  }

  QuranSurahRow copyWith(
          {int? id,
          int? number,
          String? nameArabic,
          String? nameEnglish,
          String? nameTransliteration,
          String? revelationPlace,
          int? ayahCount,
          int? pageStart,
          int? pageEnd}) =>
      QuranSurahRow(
        id: id ?? this.id,
        number: number ?? this.number,
        nameArabic: nameArabic ?? this.nameArabic,
        nameEnglish: nameEnglish ?? this.nameEnglish,
        nameTransliteration: nameTransliteration ?? this.nameTransliteration,
        revelationPlace: revelationPlace ?? this.revelationPlace,
        ayahCount: ayahCount ?? this.ayahCount,
        pageStart: pageStart ?? this.pageStart,
        pageEnd: pageEnd ?? this.pageEnd,
      );
  QuranSurahRow copyWithCompanion(SurahsCompanion data) {
    return QuranSurahRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      nameArabic:
          data.nameArabic.present ? data.nameArabic.value : this.nameArabic,
      nameEnglish:
          data.nameEnglish.present ? data.nameEnglish.value : this.nameEnglish,
      nameTransliteration: data.nameTransliteration.present
          ? data.nameTransliteration.value
          : this.nameTransliteration,
      revelationPlace: data.revelationPlace.present
          ? data.revelationPlace.value
          : this.revelationPlace,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      pageStart: data.pageStart.present ? data.pageStart.value : this.pageStart,
      pageEnd: data.pageEnd.present ? data.pageEnd.value : this.pageEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuranSurahRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('nameTransliteration: $nameTransliteration, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, number, nameArabic, nameEnglish,
      nameTransliteration, revelationPlace, ayahCount, pageStart, pageEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuranSurahRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.nameArabic == this.nameArabic &&
          other.nameEnglish == this.nameEnglish &&
          other.nameTransliteration == this.nameTransliteration &&
          other.revelationPlace == this.revelationPlace &&
          other.ayahCount == this.ayahCount &&
          other.pageStart == this.pageStart &&
          other.pageEnd == this.pageEnd);
}

class SurahsCompanion extends UpdateCompanion<QuranSurahRow> {
  final Value<int> id;
  final Value<int> number;
  final Value<String> nameArabic;
  final Value<String> nameEnglish;
  final Value<String> nameTransliteration;
  final Value<String> revelationPlace;
  final Value<int> ayahCount;
  final Value<int> pageStart;
  final Value<int> pageEnd;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.nameArabic = const Value.absent(),
    this.nameEnglish = const Value.absent(),
    this.nameTransliteration = const Value.absent(),
    this.revelationPlace = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.pageStart = const Value.absent(),
    this.pageEnd = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required int number,
    required String nameArabic,
    required String nameEnglish,
    required String nameTransliteration,
    required String revelationPlace,
    required int ayahCount,
    required int pageStart,
    required int pageEnd,
  })  : number = Value(number),
        nameArabic = Value(nameArabic),
        nameEnglish = Value(nameEnglish),
        nameTransliteration = Value(nameTransliteration),
        revelationPlace = Value(revelationPlace),
        ayahCount = Value(ayahCount),
        pageStart = Value(pageStart),
        pageEnd = Value(pageEnd);
  static Insertable<QuranSurahRow> custom({
    Expression<int>? id,
    Expression<int>? number,
    Expression<String>? nameArabic,
    Expression<String>? nameEnglish,
    Expression<String>? nameTransliteration,
    Expression<String>? revelationPlace,
    Expression<int>? ayahCount,
    Expression<int>? pageStart,
    Expression<int>? pageEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (nameArabic != null) 'name_arabic': nameArabic,
      if (nameEnglish != null) 'name_english': nameEnglish,
      if (nameTransliteration != null)
        'name_transliteration': nameTransliteration,
      if (revelationPlace != null) 'revelation_place': revelationPlace,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (pageStart != null) 'page_start': pageStart,
      if (pageEnd != null) 'page_end': pageEnd,
    });
  }

  SurahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? number,
      Value<String>? nameArabic,
      Value<String>? nameEnglish,
      Value<String>? nameTransliteration,
      Value<String>? revelationPlace,
      Value<int>? ayahCount,
      Value<int>? pageStart,
      Value<int>? pageEnd}) {
    return SurahsCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      nameArabic: nameArabic ?? this.nameArabic,
      nameEnglish: nameEnglish ?? this.nameEnglish,
      nameTransliteration: nameTransliteration ?? this.nameTransliteration,
      revelationPlace: revelationPlace ?? this.revelationPlace,
      ayahCount: ayahCount ?? this.ayahCount,
      pageStart: pageStart ?? this.pageStart,
      pageEnd: pageEnd ?? this.pageEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (nameArabic.present) {
      map['name_arabic'] = Variable<String>(nameArabic.value);
    }
    if (nameEnglish.present) {
      map['name_english'] = Variable<String>(nameEnglish.value);
    }
    if (nameTransliteration.present) {
      map['name_transliteration'] = Variable<String>(nameTransliteration.value);
    }
    if (revelationPlace.present) {
      map['revelation_place'] = Variable<String>(revelationPlace.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (pageStart.present) {
      map['page_start'] = Variable<int>(pageStart.value);
    }
    if (pageEnd.present) {
      map['page_end'] = Variable<int>(pageEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('nameArabic: $nameArabic, ')
          ..write('nameEnglish: $nameEnglish, ')
          ..write('nameTransliteration: $nameTransliteration, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd')
          ..write(')'))
        .toString();
  }
}

class $AyahsTable extends Ayahs with TableInfo<$AyahsTable, QuranAyahRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _numberInSurahMeta =
      const VerificationMeta('numberInSurah');
  @override
  late final GeneratedColumn<int> numberInSurah = GeneratedColumn<int>(
      'number_in_surah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _globalNumberMeta =
      const VerificationMeta('globalNumber');
  @override
  late final GeneratedColumn<int> globalNumber = GeneratedColumn<int>(
      'global_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _verseKeyMeta =
      const VerificationMeta('verseKey');
  @override
  late final GeneratedColumn<String> verseKey = GeneratedColumn<String>(
      'verse_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _textUthmaniMeta =
      const VerificationMeta('textUthmani');
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
      'text_uthmani', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _juzNumberMeta =
      const VerificationMeta('juzNumber');
  @override
  late final GeneratedColumn<int> juzNumber = GeneratedColumn<int>(
      'juz_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _hizbNumberMeta =
      const VerificationMeta('hizbNumber');
  @override
  late final GeneratedColumn<int> hizbNumber = GeneratedColumn<int>(
      'hizb_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _rubElHizbNumberMeta =
      const VerificationMeta('rubElHizbNumber');
  @override
  late final GeneratedColumn<int> rubElHizbNumber = GeneratedColumn<int>(
      'rub_el_hizb_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineStartMeta =
      const VerificationMeta('lineStart');
  @override
  late final GeneratedColumn<int> lineStart = GeneratedColumn<int>(
      'line_start', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lineEndMeta =
      const VerificationMeta('lineEnd');
  @override
  late final GeneratedColumn<int> lineEnd = GeneratedColumn<int>(
      'line_end', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sajdaMeta = const VerificationMeta('sajda');
  @override
  late final GeneratedColumn<int> sajda = GeneratedColumn<int>(
      'sajda', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahId,
        numberInSurah,
        globalNumber,
        verseKey,
        textUthmani,
        juzNumber,
        hizbNumber,
        rubElHizbNumber,
        pageNumber,
        lineStart,
        lineEnd,
        sajda
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayahs';
  @override
  VerificationContext validateIntegrity(Insertable<QuranAyahRow> instance,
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
    if (data.containsKey('number_in_surah')) {
      context.handle(
          _numberInSurahMeta,
          numberInSurah.isAcceptableOrUnknown(
              data['number_in_surah']!, _numberInSurahMeta));
    } else if (isInserting) {
      context.missing(_numberInSurahMeta);
    }
    if (data.containsKey('global_number')) {
      context.handle(
          _globalNumberMeta,
          globalNumber.isAcceptableOrUnknown(
              data['global_number']!, _globalNumberMeta));
    } else if (isInserting) {
      context.missing(_globalNumberMeta);
    }
    if (data.containsKey('verse_key')) {
      context.handle(_verseKeyMeta,
          verseKey.isAcceptableOrUnknown(data['verse_key']!, _verseKeyMeta));
    } else if (isInserting) {
      context.missing(_verseKeyMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
          _textUthmaniMeta,
          textUthmani.isAcceptableOrUnknown(
              data['text_uthmani']!, _textUthmaniMeta));
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('juz_number')) {
      context.handle(_juzNumberMeta,
          juzNumber.isAcceptableOrUnknown(data['juz_number']!, _juzNumberMeta));
    } else if (isInserting) {
      context.missing(_juzNumberMeta);
    }
    if (data.containsKey('hizb_number')) {
      context.handle(
          _hizbNumberMeta,
          hizbNumber.isAcceptableOrUnknown(
              data['hizb_number']!, _hizbNumberMeta));
    } else if (isInserting) {
      context.missing(_hizbNumberMeta);
    }
    if (data.containsKey('rub_el_hizb_number')) {
      context.handle(
          _rubElHizbNumberMeta,
          rubElHizbNumber.isAcceptableOrUnknown(
              data['rub_el_hizb_number']!, _rubElHizbNumberMeta));
    } else if (isInserting) {
      context.missing(_rubElHizbNumberMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('line_start')) {
      context.handle(_lineStartMeta,
          lineStart.isAcceptableOrUnknown(data['line_start']!, _lineStartMeta));
    }
    if (data.containsKey('line_end')) {
      context.handle(_lineEndMeta,
          lineEnd.isAcceptableOrUnknown(data['line_end']!, _lineEndMeta));
    }
    if (data.containsKey('sajda')) {
      context.handle(
          _sajdaMeta, sajda.isAcceptableOrUnknown(data['sajda']!, _sajdaMeta));
    } else if (isInserting) {
      context.missing(_sajdaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuranAyahRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuranAyahRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      numberInSurah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}number_in_surah'])!,
      globalNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}global_number'])!,
      verseKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}verse_key'])!,
      textUthmani: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}text_uthmani'])!,
      juzNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}juz_number'])!,
      hizbNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hizb_number'])!,
      rubElHizbNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}rub_el_hizb_number'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      lineStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_start']),
      lineEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_end']),
      sajda: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sajda'])!,
    );
  }

  @override
  $AyahsTable createAlias(String alias) {
    return $AyahsTable(attachedDatabase, alias);
  }
}

class QuranAyahRow extends DataClass implements Insertable<QuranAyahRow> {
  final int id;
  final int surahId;
  final int numberInSurah;
  final int globalNumber;
  final String verseKey;
  final String textUthmani;
  final int juzNumber;
  final int hizbNumber;
  final int rubElHizbNumber;
  final int pageNumber;
  final int? lineStart;
  final int? lineEnd;
  final int sajda;
  const QuranAyahRow(
      {required this.id,
      required this.surahId,
      required this.numberInSurah,
      required this.globalNumber,
      required this.verseKey,
      required this.textUthmani,
      required this.juzNumber,
      required this.hizbNumber,
      required this.rubElHizbNumber,
      required this.pageNumber,
      this.lineStart,
      this.lineEnd,
      required this.sajda});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['number_in_surah'] = Variable<int>(numberInSurah);
    map['global_number'] = Variable<int>(globalNumber);
    map['verse_key'] = Variable<String>(verseKey);
    map['text_uthmani'] = Variable<String>(textUthmani);
    map['juz_number'] = Variable<int>(juzNumber);
    map['hizb_number'] = Variable<int>(hizbNumber);
    map['rub_el_hizb_number'] = Variable<int>(rubElHizbNumber);
    map['page_number'] = Variable<int>(pageNumber);
    if (!nullToAbsent || lineStart != null) {
      map['line_start'] = Variable<int>(lineStart);
    }
    if (!nullToAbsent || lineEnd != null) {
      map['line_end'] = Variable<int>(lineEnd);
    }
    map['sajda'] = Variable<int>(sajda);
    return map;
  }

  AyahsCompanion toCompanion(bool nullToAbsent) {
    return AyahsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      numberInSurah: Value(numberInSurah),
      globalNumber: Value(globalNumber),
      verseKey: Value(verseKey),
      textUthmani: Value(textUthmani),
      juzNumber: Value(juzNumber),
      hizbNumber: Value(hizbNumber),
      rubElHizbNumber: Value(rubElHizbNumber),
      pageNumber: Value(pageNumber),
      lineStart: lineStart == null && nullToAbsent
          ? const Value.absent()
          : Value(lineStart),
      lineEnd: lineEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(lineEnd),
      sajda: Value(sajda),
    );
  }

  factory QuranAyahRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuranAyahRow(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      numberInSurah: serializer.fromJson<int>(json['numberInSurah']),
      globalNumber: serializer.fromJson<int>(json['globalNumber']),
      verseKey: serializer.fromJson<String>(json['verseKey']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      juzNumber: serializer.fromJson<int>(json['juzNumber']),
      hizbNumber: serializer.fromJson<int>(json['hizbNumber']),
      rubElHizbNumber: serializer.fromJson<int>(json['rubElHizbNumber']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      lineStart: serializer.fromJson<int?>(json['lineStart']),
      lineEnd: serializer.fromJson<int?>(json['lineEnd']),
      sajda: serializer.fromJson<int>(json['sajda']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'numberInSurah': serializer.toJson<int>(numberInSurah),
      'globalNumber': serializer.toJson<int>(globalNumber),
      'verseKey': serializer.toJson<String>(verseKey),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'juzNumber': serializer.toJson<int>(juzNumber),
      'hizbNumber': serializer.toJson<int>(hizbNumber),
      'rubElHizbNumber': serializer.toJson<int>(rubElHizbNumber),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'lineStart': serializer.toJson<int?>(lineStart),
      'lineEnd': serializer.toJson<int?>(lineEnd),
      'sajda': serializer.toJson<int>(sajda),
    };
  }

  QuranAyahRow copyWith(
          {int? id,
          int? surahId,
          int? numberInSurah,
          int? globalNumber,
          String? verseKey,
          String? textUthmani,
          int? juzNumber,
          int? hizbNumber,
          int? rubElHizbNumber,
          int? pageNumber,
          Value<int?> lineStart = const Value.absent(),
          Value<int?> lineEnd = const Value.absent(),
          int? sajda}) =>
      QuranAyahRow(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        numberInSurah: numberInSurah ?? this.numberInSurah,
        globalNumber: globalNumber ?? this.globalNumber,
        verseKey: verseKey ?? this.verseKey,
        textUthmani: textUthmani ?? this.textUthmani,
        juzNumber: juzNumber ?? this.juzNumber,
        hizbNumber: hizbNumber ?? this.hizbNumber,
        rubElHizbNumber: rubElHizbNumber ?? this.rubElHizbNumber,
        pageNumber: pageNumber ?? this.pageNumber,
        lineStart: lineStart.present ? lineStart.value : this.lineStart,
        lineEnd: lineEnd.present ? lineEnd.value : this.lineEnd,
        sajda: sajda ?? this.sajda,
      );
  QuranAyahRow copyWithCompanion(AyahsCompanion data) {
    return QuranAyahRow(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      numberInSurah: data.numberInSurah.present
          ? data.numberInSurah.value
          : this.numberInSurah,
      globalNumber: data.globalNumber.present
          ? data.globalNumber.value
          : this.globalNumber,
      verseKey: data.verseKey.present ? data.verseKey.value : this.verseKey,
      textUthmani:
          data.textUthmani.present ? data.textUthmani.value : this.textUthmani,
      juzNumber: data.juzNumber.present ? data.juzNumber.value : this.juzNumber,
      hizbNumber:
          data.hizbNumber.present ? data.hizbNumber.value : this.hizbNumber,
      rubElHizbNumber: data.rubElHizbNumber.present
          ? data.rubElHizbNumber.value
          : this.rubElHizbNumber,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      lineStart: data.lineStart.present ? data.lineStart.value : this.lineStart,
      lineEnd: data.lineEnd.present ? data.lineEnd.value : this.lineEnd,
      sajda: data.sajda.present ? data.sajda.value : this.sajda,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuranAyahRow(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('numberInSurah: $numberInSurah, ')
          ..write('globalNumber: $globalNumber, ')
          ..write('verseKey: $verseKey, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubElHizbNumber: $rubElHizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineStart: $lineStart, ')
          ..write('lineEnd: $lineEnd, ')
          ..write('sajda: $sajda')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      surahId,
      numberInSurah,
      globalNumber,
      verseKey,
      textUthmani,
      juzNumber,
      hizbNumber,
      rubElHizbNumber,
      pageNumber,
      lineStart,
      lineEnd,
      sajda);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuranAyahRow &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.numberInSurah == this.numberInSurah &&
          other.globalNumber == this.globalNumber &&
          other.verseKey == this.verseKey &&
          other.textUthmani == this.textUthmani &&
          other.juzNumber == this.juzNumber &&
          other.hizbNumber == this.hizbNumber &&
          other.rubElHizbNumber == this.rubElHizbNumber &&
          other.pageNumber == this.pageNumber &&
          other.lineStart == this.lineStart &&
          other.lineEnd == this.lineEnd &&
          other.sajda == this.sajda);
}

class AyahsCompanion extends UpdateCompanion<QuranAyahRow> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> numberInSurah;
  final Value<int> globalNumber;
  final Value<String> verseKey;
  final Value<String> textUthmani;
  final Value<int> juzNumber;
  final Value<int> hizbNumber;
  final Value<int> rubElHizbNumber;
  final Value<int> pageNumber;
  final Value<int?> lineStart;
  final Value<int?> lineEnd;
  final Value<int> sajda;
  const AyahsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.numberInSurah = const Value.absent(),
    this.globalNumber = const Value.absent(),
    this.verseKey = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.juzNumber = const Value.absent(),
    this.hizbNumber = const Value.absent(),
    this.rubElHizbNumber = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.lineStart = const Value.absent(),
    this.lineEnd = const Value.absent(),
    this.sajda = const Value.absent(),
  });
  AyahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int numberInSurah,
    required int globalNumber,
    required String verseKey,
    required String textUthmani,
    required int juzNumber,
    required int hizbNumber,
    required int rubElHizbNumber,
    required int pageNumber,
    this.lineStart = const Value.absent(),
    this.lineEnd = const Value.absent(),
    required int sajda,
  })  : surahId = Value(surahId),
        numberInSurah = Value(numberInSurah),
        globalNumber = Value(globalNumber),
        verseKey = Value(verseKey),
        textUthmani = Value(textUthmani),
        juzNumber = Value(juzNumber),
        hizbNumber = Value(hizbNumber),
        rubElHizbNumber = Value(rubElHizbNumber),
        pageNumber = Value(pageNumber),
        sajda = Value(sajda);
  static Insertable<QuranAyahRow> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? numberInSurah,
    Expression<int>? globalNumber,
    Expression<String>? verseKey,
    Expression<String>? textUthmani,
    Expression<int>? juzNumber,
    Expression<int>? hizbNumber,
    Expression<int>? rubElHizbNumber,
    Expression<int>? pageNumber,
    Expression<int>? lineStart,
    Expression<int>? lineEnd,
    Expression<int>? sajda,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (numberInSurah != null) 'number_in_surah': numberInSurah,
      if (globalNumber != null) 'global_number': globalNumber,
      if (verseKey != null) 'verse_key': verseKey,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (juzNumber != null) 'juz_number': juzNumber,
      if (hizbNumber != null) 'hizb_number': hizbNumber,
      if (rubElHizbNumber != null) 'rub_el_hizb_number': rubElHizbNumber,
      if (pageNumber != null) 'page_number': pageNumber,
      if (lineStart != null) 'line_start': lineStart,
      if (lineEnd != null) 'line_end': lineEnd,
      if (sajda != null) 'sajda': sajda,
    });
  }

  AyahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<int>? numberInSurah,
      Value<int>? globalNumber,
      Value<String>? verseKey,
      Value<String>? textUthmani,
      Value<int>? juzNumber,
      Value<int>? hizbNumber,
      Value<int>? rubElHizbNumber,
      Value<int>? pageNumber,
      Value<int?>? lineStart,
      Value<int?>? lineEnd,
      Value<int>? sajda}) {
    return AyahsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      numberInSurah: numberInSurah ?? this.numberInSurah,
      globalNumber: globalNumber ?? this.globalNumber,
      verseKey: verseKey ?? this.verseKey,
      textUthmani: textUthmani ?? this.textUthmani,
      juzNumber: juzNumber ?? this.juzNumber,
      hizbNumber: hizbNumber ?? this.hizbNumber,
      rubElHizbNumber: rubElHizbNumber ?? this.rubElHizbNumber,
      pageNumber: pageNumber ?? this.pageNumber,
      lineStart: lineStart ?? this.lineStart,
      lineEnd: lineEnd ?? this.lineEnd,
      sajda: sajda ?? this.sajda,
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
    if (numberInSurah.present) {
      map['number_in_surah'] = Variable<int>(numberInSurah.value);
    }
    if (globalNumber.present) {
      map['global_number'] = Variable<int>(globalNumber.value);
    }
    if (verseKey.present) {
      map['verse_key'] = Variable<String>(verseKey.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (juzNumber.present) {
      map['juz_number'] = Variable<int>(juzNumber.value);
    }
    if (hizbNumber.present) {
      map['hizb_number'] = Variable<int>(hizbNumber.value);
    }
    if (rubElHizbNumber.present) {
      map['rub_el_hizb_number'] = Variable<int>(rubElHizbNumber.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (lineStart.present) {
      map['line_start'] = Variable<int>(lineStart.value);
    }
    if (lineEnd.present) {
      map['line_end'] = Variable<int>(lineEnd.value);
    }
    if (sajda.present) {
      map['sajda'] = Variable<int>(sajda.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('numberInSurah: $numberInSurah, ')
          ..write('globalNumber: $globalNumber, ')
          ..write('verseKey: $verseKey, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('juzNumber: $juzNumber, ')
          ..write('hizbNumber: $hizbNumber, ')
          ..write('rubElHizbNumber: $rubElHizbNumber, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineStart: $lineStart, ')
          ..write('lineEnd: $lineEnd, ')
          ..write('sajda: $sajda')
          ..write(')'))
        .toString();
  }
}

class $PortionsTable extends Portions
    with TableInfo<$PortionsTable, QuranPortionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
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
  static const VerificationMeta _lineReferenceMeta =
      const VerificationMeta('lineReference');
  @override
  late final GeneratedColumn<String> lineReference = GeneratedColumn<String>(
      'line_reference', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineCountMeta =
      const VerificationMeta('lineCount');
  @override
  late final GeneratedColumn<int> lineCount = GeneratedColumn<int>(
      'line_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sequenceOrderMeta =
      const VerificationMeta('sequenceOrder');
  @override
  late final GeneratedColumn<int> sequenceOrder = GeneratedColumn<int>(
      'sequence_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahId,
        startAyah,
        endAyah,
        lineReference,
        pageNumber,
        lineCount,
        sequenceOrder
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portions';
  @override
  VerificationContext validateIntegrity(Insertable<QuranPortionRow> instance,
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
    if (data.containsKey('line_reference')) {
      context.handle(
          _lineReferenceMeta,
          lineReference.isAcceptableOrUnknown(
              data['line_reference']!, _lineReferenceMeta));
    } else if (isInserting) {
      context.missing(_lineReferenceMeta);
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('line_count')) {
      context.handle(_lineCountMeta,
          lineCount.isAcceptableOrUnknown(data['line_count']!, _lineCountMeta));
    } else if (isInserting) {
      context.missing(_lineCountMeta);
    }
    if (data.containsKey('sequence_order')) {
      context.handle(
          _sequenceOrderMeta,
          sequenceOrder.isAcceptableOrUnknown(
              data['sequence_order']!, _sequenceOrderMeta));
    } else if (isInserting) {
      context.missing(_sequenceOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuranPortionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuranPortionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      startAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}start_ayah'])!,
      endAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}end_ayah'])!,
      lineReference: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}line_reference'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      lineCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_count'])!,
      sequenceOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sequence_order'])!,
    );
  }

  @override
  $PortionsTable createAlias(String alias) {
    return $PortionsTable(attachedDatabase, alias);
  }
}

class QuranPortionRow extends DataClass implements Insertable<QuranPortionRow> {
  final int id;
  final int surahId;
  final int startAyah;
  final int endAyah;
  final String lineReference;
  final int pageNumber;
  final int lineCount;
  final int sequenceOrder;
  const QuranPortionRow(
      {required this.id,
      required this.surahId,
      required this.startAyah,
      required this.endAyah,
      required this.lineReference,
      required this.pageNumber,
      required this.lineCount,
      required this.sequenceOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['start_ayah'] = Variable<int>(startAyah);
    map['end_ayah'] = Variable<int>(endAyah);
    map['line_reference'] = Variable<String>(lineReference);
    map['page_number'] = Variable<int>(pageNumber);
    map['line_count'] = Variable<int>(lineCount);
    map['sequence_order'] = Variable<int>(sequenceOrder);
    return map;
  }

  PortionsCompanion toCompanion(bool nullToAbsent) {
    return PortionsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      startAyah: Value(startAyah),
      endAyah: Value(endAyah),
      lineReference: Value(lineReference),
      pageNumber: Value(pageNumber),
      lineCount: Value(lineCount),
      sequenceOrder: Value(sequenceOrder),
    );
  }

  factory QuranPortionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuranPortionRow(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      startAyah: serializer.fromJson<int>(json['startAyah']),
      endAyah: serializer.fromJson<int>(json['endAyah']),
      lineReference: serializer.fromJson<String>(json['lineReference']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      lineCount: serializer.fromJson<int>(json['lineCount']),
      sequenceOrder: serializer.fromJson<int>(json['sequenceOrder']),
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
      'lineReference': serializer.toJson<String>(lineReference),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'lineCount': serializer.toJson<int>(lineCount),
      'sequenceOrder': serializer.toJson<int>(sequenceOrder),
    };
  }

  QuranPortionRow copyWith(
          {int? id,
          int? surahId,
          int? startAyah,
          int? endAyah,
          String? lineReference,
          int? pageNumber,
          int? lineCount,
          int? sequenceOrder}) =>
      QuranPortionRow(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        startAyah: startAyah ?? this.startAyah,
        endAyah: endAyah ?? this.endAyah,
        lineReference: lineReference ?? this.lineReference,
        pageNumber: pageNumber ?? this.pageNumber,
        lineCount: lineCount ?? this.lineCount,
        sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      );
  QuranPortionRow copyWithCompanion(PortionsCompanion data) {
    return QuranPortionRow(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      startAyah: data.startAyah.present ? data.startAyah.value : this.startAyah,
      endAyah: data.endAyah.present ? data.endAyah.value : this.endAyah,
      lineReference: data.lineReference.present
          ? data.lineReference.value
          : this.lineReference,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      lineCount: data.lineCount.present ? data.lineCount.value : this.lineCount,
      sequenceOrder: data.sequenceOrder.present
          ? data.sequenceOrder.value
          : this.sequenceOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuranPortionRow(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('lineReference: $lineReference, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineCount: $lineCount, ')
          ..write('sequenceOrder: $sequenceOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, surahId, startAyah, endAyah,
      lineReference, pageNumber, lineCount, sequenceOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuranPortionRow &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.startAyah == this.startAyah &&
          other.endAyah == this.endAyah &&
          other.lineReference == this.lineReference &&
          other.pageNumber == this.pageNumber &&
          other.lineCount == this.lineCount &&
          other.sequenceOrder == this.sequenceOrder);
}

class PortionsCompanion extends UpdateCompanion<QuranPortionRow> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> startAyah;
  final Value<int> endAyah;
  final Value<String> lineReference;
  final Value<int> pageNumber;
  final Value<int> lineCount;
  final Value<int> sequenceOrder;
  const PortionsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.startAyah = const Value.absent(),
    this.endAyah = const Value.absent(),
    this.lineReference = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.lineCount = const Value.absent(),
    this.sequenceOrder = const Value.absent(),
  });
  PortionsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int startAyah,
    required int endAyah,
    required String lineReference,
    required int pageNumber,
    required int lineCount,
    required int sequenceOrder,
  })  : surahId = Value(surahId),
        startAyah = Value(startAyah),
        endAyah = Value(endAyah),
        lineReference = Value(lineReference),
        pageNumber = Value(pageNumber),
        lineCount = Value(lineCount),
        sequenceOrder = Value(sequenceOrder);
  static Insertable<QuranPortionRow> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? startAyah,
    Expression<int>? endAyah,
    Expression<String>? lineReference,
    Expression<int>? pageNumber,
    Expression<int>? lineCount,
    Expression<int>? sequenceOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (startAyah != null) 'start_ayah': startAyah,
      if (endAyah != null) 'end_ayah': endAyah,
      if (lineReference != null) 'line_reference': lineReference,
      if (pageNumber != null) 'page_number': pageNumber,
      if (lineCount != null) 'line_count': lineCount,
      if (sequenceOrder != null) 'sequence_order': sequenceOrder,
    });
  }

  PortionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<int>? startAyah,
      Value<int>? endAyah,
      Value<String>? lineReference,
      Value<int>? pageNumber,
      Value<int>? lineCount,
      Value<int>? sequenceOrder}) {
    return PortionsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      startAyah: startAyah ?? this.startAyah,
      endAyah: endAyah ?? this.endAyah,
      lineReference: lineReference ?? this.lineReference,
      pageNumber: pageNumber ?? this.pageNumber,
      lineCount: lineCount ?? this.lineCount,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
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
    if (lineReference.present) {
      map['line_reference'] = Variable<String>(lineReference.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (lineCount.present) {
      map['line_count'] = Variable<int>(lineCount.value);
    }
    if (sequenceOrder.present) {
      map['sequence_order'] = Variable<int>(sequenceOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortionsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('startAyah: $startAyah, ')
          ..write('endAyah: $endAyah, ')
          ..write('lineReference: $lineReference, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineCount: $lineCount, ')
          ..write('sequenceOrder: $sequenceOrder')
          ..write(')'))
        .toString();
  }
}

class $MushafLineSegmentsTable extends MushafLineSegments
    with TableInfo<$MushafLineSegmentsTable, MushafLineSegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MushafLineSegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pageNumberMeta =
      const VerificationMeta('pageNumber');
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
      'page_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineNumberMeta =
      const VerificationMeta('lineNumber');
  @override
  late final GeneratedColumn<int> lineNumber = GeneratedColumn<int>(
      'line_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _segmentOrderMeta =
      const VerificationMeta('segmentOrder');
  @override
  late final GeneratedColumn<int> segmentOrder = GeneratedColumn<int>(
      'segment_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lineTypeMeta =
      const VerificationMeta('lineType');
  @override
  late final GeneratedColumn<String> lineType = GeneratedColumn<String>(
      'line_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _surahNumberMeta =
      const VerificationMeta('surahNumber');
  @override
  late final GeneratedColumn<int> surahNumber = GeneratedColumn<int>(
      'surah_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
      'ayah_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _numberInSurahMeta =
      const VerificationMeta('numberInSurah');
  @override
  late final GeneratedColumn<int> numberInSurah = GeneratedColumn<int>(
      'number_in_surah', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _textUthmaniMeta =
      const VerificationMeta('textUthmani');
  @override
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
      'text_uthmani', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hasAyahEndMeta =
      const VerificationMeta('hasAyahEnd');
  @override
  late final GeneratedColumn<int> hasAyahEnd = GeneratedColumn<int>(
      'has_ayah_end', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        pageNumber,
        lineNumber,
        segmentOrder,
        lineType,
        surahNumber,
        ayahId,
        numberInSurah,
        textUthmani,
        hasAyahEnd
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mushaf_line_segments';
  @override
  VerificationContext validateIntegrity(
      Insertable<MushafLineSegmentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('page_number')) {
      context.handle(
          _pageNumberMeta,
          pageNumber.isAcceptableOrUnknown(
              data['page_number']!, _pageNumberMeta));
    } else if (isInserting) {
      context.missing(_pageNumberMeta);
    }
    if (data.containsKey('line_number')) {
      context.handle(
          _lineNumberMeta,
          lineNumber.isAcceptableOrUnknown(
              data['line_number']!, _lineNumberMeta));
    } else if (isInserting) {
      context.missing(_lineNumberMeta);
    }
    if (data.containsKey('segment_order')) {
      context.handle(
          _segmentOrderMeta,
          segmentOrder.isAcceptableOrUnknown(
              data['segment_order']!, _segmentOrderMeta));
    } else if (isInserting) {
      context.missing(_segmentOrderMeta);
    }
    if (data.containsKey('line_type')) {
      context.handle(_lineTypeMeta,
          lineType.isAcceptableOrUnknown(data['line_type']!, _lineTypeMeta));
    } else if (isInserting) {
      context.missing(_lineTypeMeta);
    }
    if (data.containsKey('surah_number')) {
      context.handle(
          _surahNumberMeta,
          surahNumber.isAcceptableOrUnknown(
              data['surah_number']!, _surahNumberMeta));
    } else if (isInserting) {
      context.missing(_surahNumberMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(_ayahIdMeta,
          ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta));
    }
    if (data.containsKey('number_in_surah')) {
      context.handle(
          _numberInSurahMeta,
          numberInSurah.isAcceptableOrUnknown(
              data['number_in_surah']!, _numberInSurahMeta));
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
          _textUthmaniMeta,
          textUthmani.isAcceptableOrUnknown(
              data['text_uthmani']!, _textUthmaniMeta));
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('has_ayah_end')) {
      context.handle(
          _hasAyahEndMeta,
          hasAyahEnd.isAcceptableOrUnknown(
              data['has_ayah_end']!, _hasAyahEndMeta));
    } else if (isInserting) {
      context.missing(_hasAyahEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MushafLineSegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MushafLineSegmentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      pageNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}page_number'])!,
      lineNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_number'])!,
      segmentOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}segment_order'])!,
      lineType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}line_type'])!,
      surahNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_number'])!,
      ayahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_id']),
      numberInSurah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}number_in_surah']),
      textUthmani: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}text_uthmani'])!,
      hasAyahEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}has_ayah_end'])!,
    );
  }

  @override
  $MushafLineSegmentsTable createAlias(String alias) {
    return $MushafLineSegmentsTable(attachedDatabase, alias);
  }
}

class MushafLineSegmentRow extends DataClass
    implements Insertable<MushafLineSegmentRow> {
  final int id;
  final int pageNumber;
  final int lineNumber;
  final int segmentOrder;
  final String lineType;
  final int surahNumber;
  final int? ayahId;
  final int? numberInSurah;
  final String textUthmani;
  final int hasAyahEnd;
  const MushafLineSegmentRow(
      {required this.id,
      required this.pageNumber,
      required this.lineNumber,
      required this.segmentOrder,
      required this.lineType,
      required this.surahNumber,
      this.ayahId,
      this.numberInSurah,
      required this.textUthmani,
      required this.hasAyahEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['page_number'] = Variable<int>(pageNumber);
    map['line_number'] = Variable<int>(lineNumber);
    map['segment_order'] = Variable<int>(segmentOrder);
    map['line_type'] = Variable<String>(lineType);
    map['surah_number'] = Variable<int>(surahNumber);
    if (!nullToAbsent || ayahId != null) {
      map['ayah_id'] = Variable<int>(ayahId);
    }
    if (!nullToAbsent || numberInSurah != null) {
      map['number_in_surah'] = Variable<int>(numberInSurah);
    }
    map['text_uthmani'] = Variable<String>(textUthmani);
    map['has_ayah_end'] = Variable<int>(hasAyahEnd);
    return map;
  }

  MushafLineSegmentsCompanion toCompanion(bool nullToAbsent) {
    return MushafLineSegmentsCompanion(
      id: Value(id),
      pageNumber: Value(pageNumber),
      lineNumber: Value(lineNumber),
      segmentOrder: Value(segmentOrder),
      lineType: Value(lineType),
      surahNumber: Value(surahNumber),
      ayahId:
          ayahId == null && nullToAbsent ? const Value.absent() : Value(ayahId),
      numberInSurah: numberInSurah == null && nullToAbsent
          ? const Value.absent()
          : Value(numberInSurah),
      textUthmani: Value(textUthmani),
      hasAyahEnd: Value(hasAyahEnd),
    );
  }

  factory MushafLineSegmentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MushafLineSegmentRow(
      id: serializer.fromJson<int>(json['id']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      lineNumber: serializer.fromJson<int>(json['lineNumber']),
      segmentOrder: serializer.fromJson<int>(json['segmentOrder']),
      lineType: serializer.fromJson<String>(json['lineType']),
      surahNumber: serializer.fromJson<int>(json['surahNumber']),
      ayahId: serializer.fromJson<int?>(json['ayahId']),
      numberInSurah: serializer.fromJson<int?>(json['numberInSurah']),
      textUthmani: serializer.fromJson<String>(json['textUthmani']),
      hasAyahEnd: serializer.fromJson<int>(json['hasAyahEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'lineNumber': serializer.toJson<int>(lineNumber),
      'segmentOrder': serializer.toJson<int>(segmentOrder),
      'lineType': serializer.toJson<String>(lineType),
      'surahNumber': serializer.toJson<int>(surahNumber),
      'ayahId': serializer.toJson<int?>(ayahId),
      'numberInSurah': serializer.toJson<int?>(numberInSurah),
      'textUthmani': serializer.toJson<String>(textUthmani),
      'hasAyahEnd': serializer.toJson<int>(hasAyahEnd),
    };
  }

  MushafLineSegmentRow copyWith(
          {int? id,
          int? pageNumber,
          int? lineNumber,
          int? segmentOrder,
          String? lineType,
          int? surahNumber,
          Value<int?> ayahId = const Value.absent(),
          Value<int?> numberInSurah = const Value.absent(),
          String? textUthmani,
          int? hasAyahEnd}) =>
      MushafLineSegmentRow(
        id: id ?? this.id,
        pageNumber: pageNumber ?? this.pageNumber,
        lineNumber: lineNumber ?? this.lineNumber,
        segmentOrder: segmentOrder ?? this.segmentOrder,
        lineType: lineType ?? this.lineType,
        surahNumber: surahNumber ?? this.surahNumber,
        ayahId: ayahId.present ? ayahId.value : this.ayahId,
        numberInSurah:
            numberInSurah.present ? numberInSurah.value : this.numberInSurah,
        textUthmani: textUthmani ?? this.textUthmani,
        hasAyahEnd: hasAyahEnd ?? this.hasAyahEnd,
      );
  MushafLineSegmentRow copyWithCompanion(MushafLineSegmentsCompanion data) {
    return MushafLineSegmentRow(
      id: data.id.present ? data.id.value : this.id,
      pageNumber:
          data.pageNumber.present ? data.pageNumber.value : this.pageNumber,
      lineNumber:
          data.lineNumber.present ? data.lineNumber.value : this.lineNumber,
      segmentOrder: data.segmentOrder.present
          ? data.segmentOrder.value
          : this.segmentOrder,
      lineType: data.lineType.present ? data.lineType.value : this.lineType,
      surahNumber:
          data.surahNumber.present ? data.surahNumber.value : this.surahNumber,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      numberInSurah: data.numberInSurah.present
          ? data.numberInSurah.value
          : this.numberInSurah,
      textUthmani:
          data.textUthmani.present ? data.textUthmani.value : this.textUthmani,
      hasAyahEnd:
          data.hasAyahEnd.present ? data.hasAyahEnd.value : this.hasAyahEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MushafLineSegmentRow(')
          ..write('id: $id, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('segmentOrder: $segmentOrder, ')
          ..write('lineType: $lineType, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahId: $ayahId, ')
          ..write('numberInSurah: $numberInSurah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('hasAyahEnd: $hasAyahEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pageNumber, lineNumber, segmentOrder,
      lineType, surahNumber, ayahId, numberInSurah, textUthmani, hasAyahEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MushafLineSegmentRow &&
          other.id == this.id &&
          other.pageNumber == this.pageNumber &&
          other.lineNumber == this.lineNumber &&
          other.segmentOrder == this.segmentOrder &&
          other.lineType == this.lineType &&
          other.surahNumber == this.surahNumber &&
          other.ayahId == this.ayahId &&
          other.numberInSurah == this.numberInSurah &&
          other.textUthmani == this.textUthmani &&
          other.hasAyahEnd == this.hasAyahEnd);
}

class MushafLineSegmentsCompanion
    extends UpdateCompanion<MushafLineSegmentRow> {
  final Value<int> id;
  final Value<int> pageNumber;
  final Value<int> lineNumber;
  final Value<int> segmentOrder;
  final Value<String> lineType;
  final Value<int> surahNumber;
  final Value<int?> ayahId;
  final Value<int?> numberInSurah;
  final Value<String> textUthmani;
  final Value<int> hasAyahEnd;
  const MushafLineSegmentsCompanion({
    this.id = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.lineNumber = const Value.absent(),
    this.segmentOrder = const Value.absent(),
    this.lineType = const Value.absent(),
    this.surahNumber = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.numberInSurah = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.hasAyahEnd = const Value.absent(),
  });
  MushafLineSegmentsCompanion.insert({
    this.id = const Value.absent(),
    required int pageNumber,
    required int lineNumber,
    required int segmentOrder,
    required String lineType,
    required int surahNumber,
    this.ayahId = const Value.absent(),
    this.numberInSurah = const Value.absent(),
    required String textUthmani,
    required int hasAyahEnd,
  })  : pageNumber = Value(pageNumber),
        lineNumber = Value(lineNumber),
        segmentOrder = Value(segmentOrder),
        lineType = Value(lineType),
        surahNumber = Value(surahNumber),
        textUthmani = Value(textUthmani),
        hasAyahEnd = Value(hasAyahEnd);
  static Insertable<MushafLineSegmentRow> custom({
    Expression<int>? id,
    Expression<int>? pageNumber,
    Expression<int>? lineNumber,
    Expression<int>? segmentOrder,
    Expression<String>? lineType,
    Expression<int>? surahNumber,
    Expression<int>? ayahId,
    Expression<int>? numberInSurah,
    Expression<String>? textUthmani,
    Expression<int>? hasAyahEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pageNumber != null) 'page_number': pageNumber,
      if (lineNumber != null) 'line_number': lineNumber,
      if (segmentOrder != null) 'segment_order': segmentOrder,
      if (lineType != null) 'line_type': lineType,
      if (surahNumber != null) 'surah_number': surahNumber,
      if (ayahId != null) 'ayah_id': ayahId,
      if (numberInSurah != null) 'number_in_surah': numberInSurah,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (hasAyahEnd != null) 'has_ayah_end': hasAyahEnd,
    });
  }

  MushafLineSegmentsCompanion copyWith(
      {Value<int>? id,
      Value<int>? pageNumber,
      Value<int>? lineNumber,
      Value<int>? segmentOrder,
      Value<String>? lineType,
      Value<int>? surahNumber,
      Value<int?>? ayahId,
      Value<int?>? numberInSurah,
      Value<String>? textUthmani,
      Value<int>? hasAyahEnd}) {
    return MushafLineSegmentsCompanion(
      id: id ?? this.id,
      pageNumber: pageNumber ?? this.pageNumber,
      lineNumber: lineNumber ?? this.lineNumber,
      segmentOrder: segmentOrder ?? this.segmentOrder,
      lineType: lineType ?? this.lineType,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahId: ayahId ?? this.ayahId,
      numberInSurah: numberInSurah ?? this.numberInSurah,
      textUthmani: textUthmani ?? this.textUthmani,
      hasAyahEnd: hasAyahEnd ?? this.hasAyahEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (lineNumber.present) {
      map['line_number'] = Variable<int>(lineNumber.value);
    }
    if (segmentOrder.present) {
      map['segment_order'] = Variable<int>(segmentOrder.value);
    }
    if (lineType.present) {
      map['line_type'] = Variable<String>(lineType.value);
    }
    if (surahNumber.present) {
      map['surah_number'] = Variable<int>(surahNumber.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (numberInSurah.present) {
      map['number_in_surah'] = Variable<int>(numberInSurah.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (hasAyahEnd.present) {
      map['has_ayah_end'] = Variable<int>(hasAyahEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MushafLineSegmentsCompanion(')
          ..write('id: $id, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('lineNumber: $lineNumber, ')
          ..write('segmentOrder: $segmentOrder, ')
          ..write('lineType: $lineType, ')
          ..write('surahNumber: $surahNumber, ')
          ..write('ayahId: $ayahId, ')
          ..write('numberInSurah: $numberInSurah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('hasAyahEnd: $hasAyahEnd')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuranDatabase extends GeneratedDatabase {
  _$QuranDatabase(QueryExecutor e) : super(e);
  $QuranDatabaseManager get managers => $QuranDatabaseManager(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $AyahsTable ayahs = $AyahsTable(this);
  late final $PortionsTable portions = $PortionsTable(this);
  late final $MushafLineSegmentsTable mushafLineSegments =
      $MushafLineSegmentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [surahs, ayahs, portions, mushafLineSegments];
}

typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required int number,
  required String nameArabic,
  required String nameEnglish,
  required String nameTransliteration,
  required String revelationPlace,
  required int ayahCount,
  required int pageStart,
  required int pageEnd,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<int> number,
  Value<String> nameArabic,
  Value<String> nameEnglish,
  Value<String> nameTransliteration,
  Value<String> revelationPlace,
  Value<int> ayahCount,
  Value<int> pageStart,
  Value<int> pageEnd,
});

class $$SurahsTableFilterComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get number => $composableBuilder(
      column: $table.number, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameTransliteration => $composableBuilder(
      column: $table.nameTransliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revelationPlace => $composableBuilder(
      column: $table.revelationPlace,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahCount => $composableBuilder(
      column: $table.ayahCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageStart => $composableBuilder(
      column: $table.pageStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageEnd => $composableBuilder(
      column: $table.pageEnd, builder: (column) => ColumnFilters(column));
}

class $$SurahsTableOrderingComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get number => $composableBuilder(
      column: $table.number, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameTransliteration => $composableBuilder(
      column: $table.nameTransliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revelationPlace => $composableBuilder(
      column: $table.revelationPlace,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahCount => $composableBuilder(
      column: $table.ayahCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageStart => $composableBuilder(
      column: $table.pageStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageEnd => $composableBuilder(
      column: $table.pageEnd, builder: (column) => ColumnOrderings(column));
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get nameArabic => $composableBuilder(
      column: $table.nameArabic, builder: (column) => column);

  GeneratedColumn<String> get nameEnglish => $composableBuilder(
      column: $table.nameEnglish, builder: (column) => column);

  GeneratedColumn<String> get nameTransliteration => $composableBuilder(
      column: $table.nameTransliteration, builder: (column) => column);

  GeneratedColumn<String> get revelationPlace => $composableBuilder(
      column: $table.revelationPlace, builder: (column) => column);

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<int> get pageStart =>
      $composableBuilder(column: $table.pageStart, builder: (column) => column);

  GeneratedColumn<int> get pageEnd =>
      $composableBuilder(column: $table.pageEnd, builder: (column) => column);
}

class $$SurahsTableTableManager extends RootTableManager<
    _$QuranDatabase,
    $SurahsTable,
    QuranSurahRow,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (
      QuranSurahRow,
      BaseReferences<_$QuranDatabase, $SurahsTable, QuranSurahRow>
    ),
    QuranSurahRow,
    PrefetchHooks Function()> {
  $$SurahsTableTableManager(_$QuranDatabase db, $SurahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> number = const Value.absent(),
            Value<String> nameArabic = const Value.absent(),
            Value<String> nameEnglish = const Value.absent(),
            Value<String> nameTransliteration = const Value.absent(),
            Value<String> revelationPlace = const Value.absent(),
            Value<int> ayahCount = const Value.absent(),
            Value<int> pageStart = const Value.absent(),
            Value<int> pageEnd = const Value.absent(),
          }) =>
              SurahsCompanion(
            id: id,
            number: number,
            nameArabic: nameArabic,
            nameEnglish: nameEnglish,
            nameTransliteration: nameTransliteration,
            revelationPlace: revelationPlace,
            ayahCount: ayahCount,
            pageStart: pageStart,
            pageEnd: pageEnd,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int number,
            required String nameArabic,
            required String nameEnglish,
            required String nameTransliteration,
            required String revelationPlace,
            required int ayahCount,
            required int pageStart,
            required int pageEnd,
          }) =>
              SurahsCompanion.insert(
            id: id,
            number: number,
            nameArabic: nameArabic,
            nameEnglish: nameEnglish,
            nameTransliteration: nameTransliteration,
            revelationPlace: revelationPlace,
            ayahCount: ayahCount,
            pageStart: pageStart,
            pageEnd: pageEnd,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SurahsTableProcessedTableManager = ProcessedTableManager<
    _$QuranDatabase,
    $SurahsTable,
    QuranSurahRow,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (
      QuranSurahRow,
      BaseReferences<_$QuranDatabase, $SurahsTable, QuranSurahRow>
    ),
    QuranSurahRow,
    PrefetchHooks Function()>;
typedef $$AyahsTableCreateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  required int surahId,
  required int numberInSurah,
  required int globalNumber,
  required String verseKey,
  required String textUthmani,
  required int juzNumber,
  required int hizbNumber,
  required int rubElHizbNumber,
  required int pageNumber,
  Value<int?> lineStart,
  Value<int?> lineEnd,
  required int sajda,
});
typedef $$AyahsTableUpdateCompanionBuilder = AyahsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> numberInSurah,
  Value<int> globalNumber,
  Value<String> verseKey,
  Value<String> textUthmani,
  Value<int> juzNumber,
  Value<int> hizbNumber,
  Value<int> rubElHizbNumber,
  Value<int> pageNumber,
  Value<int?> lineStart,
  Value<int?> lineEnd,
  Value<int> sajda,
});

class $$AyahsTableFilterComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
  $$AyahsTableFilterComposer({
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

  ColumnFilters<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get globalNumber => $composableBuilder(
      column: $table.globalNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verseKey => $composableBuilder(
      column: $table.verseKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get juzNumber => $composableBuilder(
      column: $table.juzNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rubElHizbNumber => $composableBuilder(
      column: $table.rubElHizbNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineStart => $composableBuilder(
      column: $table.lineStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineEnd => $composableBuilder(
      column: $table.lineEnd, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sajda => $composableBuilder(
      column: $table.sajda, builder: (column) => ColumnFilters(column));
}

class $$AyahsTableOrderingComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
  $$AyahsTableOrderingComposer({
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

  ColumnOrderings<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get globalNumber => $composableBuilder(
      column: $table.globalNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verseKey => $composableBuilder(
      column: $table.verseKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get juzNumber => $composableBuilder(
      column: $table.juzNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rubElHizbNumber => $composableBuilder(
      column: $table.rubElHizbNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineStart => $composableBuilder(
      column: $table.lineStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineEnd => $composableBuilder(
      column: $table.lineEnd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sajda => $composableBuilder(
      column: $table.sajda, builder: (column) => ColumnOrderings(column));
}

class $$AyahsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $AyahsTable> {
  $$AyahsTableAnnotationComposer({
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

  GeneratedColumn<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah, builder: (column) => column);

  GeneratedColumn<int> get globalNumber => $composableBuilder(
      column: $table.globalNumber, builder: (column) => column);

  GeneratedColumn<String> get verseKey =>
      $composableBuilder(column: $table.verseKey, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => column);

  GeneratedColumn<int> get juzNumber =>
      $composableBuilder(column: $table.juzNumber, builder: (column) => column);

  GeneratedColumn<int> get hizbNumber => $composableBuilder(
      column: $table.hizbNumber, builder: (column) => column);

  GeneratedColumn<int> get rubElHizbNumber => $composableBuilder(
      column: $table.rubElHizbNumber, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<int> get lineStart =>
      $composableBuilder(column: $table.lineStart, builder: (column) => column);

  GeneratedColumn<int> get lineEnd =>
      $composableBuilder(column: $table.lineEnd, builder: (column) => column);

  GeneratedColumn<int> get sajda =>
      $composableBuilder(column: $table.sajda, builder: (column) => column);
}

class $$AyahsTableTableManager extends RootTableManager<
    _$QuranDatabase,
    $AyahsTable,
    QuranAyahRow,
    $$AyahsTableFilterComposer,
    $$AyahsTableOrderingComposer,
    $$AyahsTableAnnotationComposer,
    $$AyahsTableCreateCompanionBuilder,
    $$AyahsTableUpdateCompanionBuilder,
    (QuranAyahRow, BaseReferences<_$QuranDatabase, $AyahsTable, QuranAyahRow>),
    QuranAyahRow,
    PrefetchHooks Function()> {
  $$AyahsTableTableManager(_$QuranDatabase db, $AyahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int> numberInSurah = const Value.absent(),
            Value<int> globalNumber = const Value.absent(),
            Value<String> verseKey = const Value.absent(),
            Value<String> textUthmani = const Value.absent(),
            Value<int> juzNumber = const Value.absent(),
            Value<int> hizbNumber = const Value.absent(),
            Value<int> rubElHizbNumber = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<int?> lineStart = const Value.absent(),
            Value<int?> lineEnd = const Value.absent(),
            Value<int> sajda = const Value.absent(),
          }) =>
              AyahsCompanion(
            id: id,
            surahId: surahId,
            numberInSurah: numberInSurah,
            globalNumber: globalNumber,
            verseKey: verseKey,
            textUthmani: textUthmani,
            juzNumber: juzNumber,
            hizbNumber: hizbNumber,
            rubElHizbNumber: rubElHizbNumber,
            pageNumber: pageNumber,
            lineStart: lineStart,
            lineEnd: lineEnd,
            sajda: sajda,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required int numberInSurah,
            required int globalNumber,
            required String verseKey,
            required String textUthmani,
            required int juzNumber,
            required int hizbNumber,
            required int rubElHizbNumber,
            required int pageNumber,
            Value<int?> lineStart = const Value.absent(),
            Value<int?> lineEnd = const Value.absent(),
            required int sajda,
          }) =>
              AyahsCompanion.insert(
            id: id,
            surahId: surahId,
            numberInSurah: numberInSurah,
            globalNumber: globalNumber,
            verseKey: verseKey,
            textUthmani: textUthmani,
            juzNumber: juzNumber,
            hizbNumber: hizbNumber,
            rubElHizbNumber: rubElHizbNumber,
            pageNumber: pageNumber,
            lineStart: lineStart,
            lineEnd: lineEnd,
            sajda: sajda,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AyahsTableProcessedTableManager = ProcessedTableManager<
    _$QuranDatabase,
    $AyahsTable,
    QuranAyahRow,
    $$AyahsTableFilterComposer,
    $$AyahsTableOrderingComposer,
    $$AyahsTableAnnotationComposer,
    $$AyahsTableCreateCompanionBuilder,
    $$AyahsTableUpdateCompanionBuilder,
    (QuranAyahRow, BaseReferences<_$QuranDatabase, $AyahsTable, QuranAyahRow>),
    QuranAyahRow,
    PrefetchHooks Function()>;
typedef $$PortionsTableCreateCompanionBuilder = PortionsCompanion Function({
  Value<int> id,
  required int surahId,
  required int startAyah,
  required int endAyah,
  required String lineReference,
  required int pageNumber,
  required int lineCount,
  required int sequenceOrder,
});
typedef $$PortionsTableUpdateCompanionBuilder = PortionsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> startAyah,
  Value<int> endAyah,
  Value<String> lineReference,
  Value<int> pageNumber,
  Value<int> lineCount,
  Value<int> sequenceOrder,
});

class $$PortionsTableFilterComposer
    extends Composer<_$QuranDatabase, $PortionsTable> {
  $$PortionsTableFilterComposer({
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

  ColumnFilters<String> get lineReference => $composableBuilder(
      column: $table.lineReference, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineCount => $composableBuilder(
      column: $table.lineCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sequenceOrder => $composableBuilder(
      column: $table.sequenceOrder, builder: (column) => ColumnFilters(column));
}

class $$PortionsTableOrderingComposer
    extends Composer<_$QuranDatabase, $PortionsTable> {
  $$PortionsTableOrderingComposer({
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

  ColumnOrderings<String> get lineReference => $composableBuilder(
      column: $table.lineReference,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineCount => $composableBuilder(
      column: $table.lineCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sequenceOrder => $composableBuilder(
      column: $table.sequenceOrder,
      builder: (column) => ColumnOrderings(column));
}

class $$PortionsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $PortionsTable> {
  $$PortionsTableAnnotationComposer({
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

  GeneratedColumn<String> get lineReference => $composableBuilder(
      column: $table.lineReference, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<int> get lineCount =>
      $composableBuilder(column: $table.lineCount, builder: (column) => column);

  GeneratedColumn<int> get sequenceOrder => $composableBuilder(
      column: $table.sequenceOrder, builder: (column) => column);
}

class $$PortionsTableTableManager extends RootTableManager<
    _$QuranDatabase,
    $PortionsTable,
    QuranPortionRow,
    $$PortionsTableFilterComposer,
    $$PortionsTableOrderingComposer,
    $$PortionsTableAnnotationComposer,
    $$PortionsTableCreateCompanionBuilder,
    $$PortionsTableUpdateCompanionBuilder,
    (
      QuranPortionRow,
      BaseReferences<_$QuranDatabase, $PortionsTable, QuranPortionRow>
    ),
    QuranPortionRow,
    PrefetchHooks Function()> {
  $$PortionsTableTableManager(_$QuranDatabase db, $PortionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int> startAyah = const Value.absent(),
            Value<int> endAyah = const Value.absent(),
            Value<String> lineReference = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<int> lineCount = const Value.absent(),
            Value<int> sequenceOrder = const Value.absent(),
          }) =>
              PortionsCompanion(
            id: id,
            surahId: surahId,
            startAyah: startAyah,
            endAyah: endAyah,
            lineReference: lineReference,
            pageNumber: pageNumber,
            lineCount: lineCount,
            sequenceOrder: sequenceOrder,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required int startAyah,
            required int endAyah,
            required String lineReference,
            required int pageNumber,
            required int lineCount,
            required int sequenceOrder,
          }) =>
              PortionsCompanion.insert(
            id: id,
            surahId: surahId,
            startAyah: startAyah,
            endAyah: endAyah,
            lineReference: lineReference,
            pageNumber: pageNumber,
            lineCount: lineCount,
            sequenceOrder: sequenceOrder,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PortionsTableProcessedTableManager = ProcessedTableManager<
    _$QuranDatabase,
    $PortionsTable,
    QuranPortionRow,
    $$PortionsTableFilterComposer,
    $$PortionsTableOrderingComposer,
    $$PortionsTableAnnotationComposer,
    $$PortionsTableCreateCompanionBuilder,
    $$PortionsTableUpdateCompanionBuilder,
    (
      QuranPortionRow,
      BaseReferences<_$QuranDatabase, $PortionsTable, QuranPortionRow>
    ),
    QuranPortionRow,
    PrefetchHooks Function()>;
typedef $$MushafLineSegmentsTableCreateCompanionBuilder
    = MushafLineSegmentsCompanion Function({
  Value<int> id,
  required int pageNumber,
  required int lineNumber,
  required int segmentOrder,
  required String lineType,
  required int surahNumber,
  Value<int?> ayahId,
  Value<int?> numberInSurah,
  required String textUthmani,
  required int hasAyahEnd,
});
typedef $$MushafLineSegmentsTableUpdateCompanionBuilder
    = MushafLineSegmentsCompanion Function({
  Value<int> id,
  Value<int> pageNumber,
  Value<int> lineNumber,
  Value<int> segmentOrder,
  Value<String> lineType,
  Value<int> surahNumber,
  Value<int?> ayahId,
  Value<int?> numberInSurah,
  Value<String> textUthmani,
  Value<int> hasAyahEnd,
});

class $$MushafLineSegmentsTableFilterComposer
    extends Composer<_$QuranDatabase, $MushafLineSegmentsTable> {
  $$MushafLineSegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineNumber => $composableBuilder(
      column: $table.lineNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get segmentOrder => $composableBuilder(
      column: $table.segmentOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lineType => $composableBuilder(
      column: $table.lineType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahId => $composableBuilder(
      column: $table.ayahId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hasAyahEnd => $composableBuilder(
      column: $table.hasAyahEnd, builder: (column) => ColumnFilters(column));
}

class $$MushafLineSegmentsTableOrderingComposer
    extends Composer<_$QuranDatabase, $MushafLineSegmentsTable> {
  $$MushafLineSegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineNumber => $composableBuilder(
      column: $table.lineNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get segmentOrder => $composableBuilder(
      column: $table.segmentOrder,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lineType => $composableBuilder(
      column: $table.lineType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahId => $composableBuilder(
      column: $table.ayahId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hasAyahEnd => $composableBuilder(
      column: $table.hasAyahEnd, builder: (column) => ColumnOrderings(column));
}

class $$MushafLineSegmentsTableAnnotationComposer
    extends Composer<_$QuranDatabase, $MushafLineSegmentsTable> {
  $$MushafLineSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get pageNumber => $composableBuilder(
      column: $table.pageNumber, builder: (column) => column);

  GeneratedColumn<int> get lineNumber => $composableBuilder(
      column: $table.lineNumber, builder: (column) => column);

  GeneratedColumn<int> get segmentOrder => $composableBuilder(
      column: $table.segmentOrder, builder: (column) => column);

  GeneratedColumn<String> get lineType =>
      $composableBuilder(column: $table.lineType, builder: (column) => column);

  GeneratedColumn<int> get surahNumber => $composableBuilder(
      column: $table.surahNumber, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get numberInSurah => $composableBuilder(
      column: $table.numberInSurah, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
      column: $table.textUthmani, builder: (column) => column);

  GeneratedColumn<int> get hasAyahEnd => $composableBuilder(
      column: $table.hasAyahEnd, builder: (column) => column);
}

class $$MushafLineSegmentsTableTableManager extends RootTableManager<
    _$QuranDatabase,
    $MushafLineSegmentsTable,
    MushafLineSegmentRow,
    $$MushafLineSegmentsTableFilterComposer,
    $$MushafLineSegmentsTableOrderingComposer,
    $$MushafLineSegmentsTableAnnotationComposer,
    $$MushafLineSegmentsTableCreateCompanionBuilder,
    $$MushafLineSegmentsTableUpdateCompanionBuilder,
    (
      MushafLineSegmentRow,
      BaseReferences<_$QuranDatabase, $MushafLineSegmentsTable,
          MushafLineSegmentRow>
    ),
    MushafLineSegmentRow,
    PrefetchHooks Function()> {
  $$MushafLineSegmentsTableTableManager(
      _$QuranDatabase db, $MushafLineSegmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MushafLineSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MushafLineSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MushafLineSegmentsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> pageNumber = const Value.absent(),
            Value<int> lineNumber = const Value.absent(),
            Value<int> segmentOrder = const Value.absent(),
            Value<String> lineType = const Value.absent(),
            Value<int> surahNumber = const Value.absent(),
            Value<int?> ayahId = const Value.absent(),
            Value<int?> numberInSurah = const Value.absent(),
            Value<String> textUthmani = const Value.absent(),
            Value<int> hasAyahEnd = const Value.absent(),
          }) =>
              MushafLineSegmentsCompanion(
            id: id,
            pageNumber: pageNumber,
            lineNumber: lineNumber,
            segmentOrder: segmentOrder,
            lineType: lineType,
            surahNumber: surahNumber,
            ayahId: ayahId,
            numberInSurah: numberInSurah,
            textUthmani: textUthmani,
            hasAyahEnd: hasAyahEnd,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int pageNumber,
            required int lineNumber,
            required int segmentOrder,
            required String lineType,
            required int surahNumber,
            Value<int?> ayahId = const Value.absent(),
            Value<int?> numberInSurah = const Value.absent(),
            required String textUthmani,
            required int hasAyahEnd,
          }) =>
              MushafLineSegmentsCompanion.insert(
            id: id,
            pageNumber: pageNumber,
            lineNumber: lineNumber,
            segmentOrder: segmentOrder,
            lineType: lineType,
            surahNumber: surahNumber,
            ayahId: ayahId,
            numberInSurah: numberInSurah,
            textUthmani: textUthmani,
            hasAyahEnd: hasAyahEnd,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MushafLineSegmentsTableProcessedTableManager = ProcessedTableManager<
    _$QuranDatabase,
    $MushafLineSegmentsTable,
    MushafLineSegmentRow,
    $$MushafLineSegmentsTableFilterComposer,
    $$MushafLineSegmentsTableOrderingComposer,
    $$MushafLineSegmentsTableAnnotationComposer,
    $$MushafLineSegmentsTableCreateCompanionBuilder,
    $$MushafLineSegmentsTableUpdateCompanionBuilder,
    (
      MushafLineSegmentRow,
      BaseReferences<_$QuranDatabase, $MushafLineSegmentsTable,
          MushafLineSegmentRow>
    ),
    MushafLineSegmentRow,
    PrefetchHooks Function()>;

class $QuranDatabaseManager {
  final _$QuranDatabase _db;
  $QuranDatabaseManager(this._db);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$AyahsTableTableManager get ayahs =>
      $$AyahsTableTableManager(_db, _db.ayahs);
  $$PortionsTableTableManager get portions =>
      $$PortionsTableTableManager(_db, _db.portions);
  $$MushafLineSegmentsTableTableManager get mushafLineSegments =>
      $$MushafLineSegmentsTableTableManager(_db, _db.mushafLineSegments);
}
