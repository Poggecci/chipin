// This is a generated file - do not edit.
//
// Generated from ledger.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'ledger.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'ledger.pbenum.dart';

/// Keep field numbers stable. Add fields with new numbers and reserve removals.
class Person extends $pb.GeneratedMessage {
  factory Person({
    $core.String? id,
    $core.String? name,
  }) {
    final result = Person._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  Person._();

  factory Person.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Person()..mergeFromBuffer(data, registry);
  factory Person.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Person()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Person',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Person.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Person clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Person copyWith(void Function(Person) updates) =>
      super.copyWith((message) => updates(message as Person)) as Person;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Person() / Person.new instead')
  static Person create() => Person._();
  static $pb.GeneratedMessage $_createMessage() => Person._();
  @$core.override
  Person createEmptyInstance() => Person._();
  @$core.pragma('dart2js:noInline')
  static Person getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Person>(Person.$_createMessage);
  static Person? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);
}

class Allocation extends $pb.GeneratedMessage {
  factory Allocation({
    $core.String? personId,
    $fixnum.Int64? value,
  }) {
    final result = Allocation._();
    if (personId != null) result.personId = personId;
    if (value != null) result.value = value;
    return result;
  }

  Allocation._();

  factory Allocation.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Allocation()..mergeFromBuffer(data, registry);
  factory Allocation.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Allocation()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Allocation',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Allocation.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'personId')
    ..a<$fixnum.Int64>(2, _omitFieldNames ? '' : 'value', $pb.PbFieldType.OS6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Allocation clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Allocation copyWith(void Function(Allocation) updates) =>
      super.copyWith((message) => updates(message as Allocation)) as Allocation;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Allocation() / Allocation.new instead')
  static Allocation create() => Allocation._();
  static $pb.GeneratedMessage $_createMessage() => Allocation._();
  @$core.override
  Allocation createEmptyInstance() => Allocation._();
  @$core.pragma('dart2js:noInline')
  static Allocation getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Allocation>(Allocation.$_createMessage);
  static Allocation? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get personId => $_getSZ(0);
  @$pb.TagNumber(1)
  set personId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPersonId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPersonId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get value => $_getI64(1);
  @$pb.TagNumber(2)
  set value($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class Entry extends $pb.GeneratedMessage {
  factory Entry({
    $core.String? id,
    Entry_Kind? kind,
    $core.String? title,
    $core.String? date,
    $core.String? currency,
    $fixnum.Int64? amount,
    $fixnum.Int64? baseAmount,
    $core.Iterable<Allocation>? paidBy,
    $core.Iterable<Allocation>? beneficiaries,
    Entry_Split? split,
    $core.String? exchangeRate,
    $core.String? category,
    $core.String? note,
    $core.String? createdAt,
  }) {
    final result = Entry._();
    if (id != null) result.id = id;
    if (kind != null) result.kind = kind;
    if (title != null) result.title = title;
    if (date != null) result.date = date;
    if (currency != null) result.currency = currency;
    if (amount != null) result.amount = amount;
    if (baseAmount != null) result.baseAmount = baseAmount;
    if (paidBy != null) result.paidBy.addAll(paidBy);
    if (beneficiaries != null) result.beneficiaries.addAll(beneficiaries);
    if (split != null) result.split = split;
    if (exchangeRate != null) result.exchangeRate = exchangeRate;
    if (category != null) result.category = category;
    if (note != null) result.note = note;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  Entry._();

  factory Entry.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Entry()..mergeFromBuffer(data, registry);
  factory Entry.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Entry()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Entry',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Entry.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<Entry_Kind>(2, _omitFieldNames ? '' : 'kind',
        enumValues: Entry_Kind.values)
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aOS(4, _omitFieldNames ? '' : 'date')
    ..aOS(5, _omitFieldNames ? '' : 'currency')
    ..a<$fixnum.Int64>(6, _omitFieldNames ? '' : 'amount', $pb.PbFieldType.OS6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..a<$fixnum.Int64>(
        7, _omitFieldNames ? '' : 'baseAmount', $pb.PbFieldType.OS6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..pPM<Allocation>(8, _omitFieldNames ? '' : 'paidBy',
        subBuilder: Allocation.$_createMessage)
    ..pPM<Allocation>(9, _omitFieldNames ? '' : 'beneficiaries',
        subBuilder: Allocation.$_createMessage)
    ..aE<Entry_Split>(10, _omitFieldNames ? '' : 'split',
        enumValues: Entry_Split.values)
    ..a<$core.String>(
        11, _omitFieldNames ? '' : 'exchangeRate', $pb.PbFieldType.OS,
        defaultOrMaker: '1')
    ..aOS(12, _omitFieldNames ? '' : 'category')
    ..aOS(13, _omitFieldNames ? '' : 'note')
    ..aOS(14, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Entry clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Entry copyWith(void Function(Entry) updates) =>
      super.copyWith((message) => updates(message as Entry)) as Entry;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Entry() / Entry.new instead')
  static Entry create() => Entry._();
  static $pb.GeneratedMessage $_createMessage() => Entry._();
  @$core.override
  Entry createEmptyInstance() => Entry._();
  @$core.pragma('dart2js:noInline')
  static Entry getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Entry>(Entry.$_createMessage);
  static Entry? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  Entry_Kind get kind => $_getN(1);
  @$pb.TagNumber(2)
  set kind(Entry_Kind value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasKind() => $_has(1);
  @$pb.TagNumber(2)
  void clearKind() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get date => $_getSZ(3);
  @$pb.TagNumber(4)
  set date($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDate() => $_has(3);
  @$pb.TagNumber(4)
  void clearDate() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get currency => $_getSZ(4);
  @$pb.TagNumber(5)
  set currency($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCurrency() => $_has(4);
  @$pb.TagNumber(5)
  void clearCurrency() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get amount => $_getI64(5);
  @$pb.TagNumber(6)
  set amount($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasAmount() => $_has(5);
  @$pb.TagNumber(6)
  void clearAmount() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get baseAmount => $_getI64(6);
  @$pb.TagNumber(7)
  set baseAmount($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasBaseAmount() => $_has(6);
  @$pb.TagNumber(7)
  void clearBaseAmount() => $_clearField(7);

  /// Order affects how rounding remainders are assigned.
  @$pb.TagNumber(8)
  $pb.PbList<Allocation> get paidBy => $_getList(7);

  @$pb.TagNumber(9)
  $pb.PbList<Allocation> get beneficiaries => $_getList(8);

  @$pb.TagNumber(10)
  Entry_Split get split => $_getN(9);
  @$pb.TagNumber(10)
  set split(Entry_Split value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasSplit() => $_has(9);
  @$pb.TagNumber(10)
  void clearSplit() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get exchangeRate => $_getS(10, '1');
  @$pb.TagNumber(11)
  set exchangeRate($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasExchangeRate() => $_has(10);
  @$pb.TagNumber(11)
  void clearExchangeRate() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get category => $_getSZ(11);
  @$pb.TagNumber(12)
  set category($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCategory() => $_has(11);
  @$pb.TagNumber(12)
  void clearCategory() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get note => $_getSZ(12);
  @$pb.TagNumber(13)
  set note($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasNote() => $_has(12);
  @$pb.TagNumber(13)
  void clearNote() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get createdAt => $_getSZ(13);
  @$pb.TagNumber(14)
  set createdAt($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCreatedAt() => $_has(13);
  @$pb.TagNumber(14)
  void clearCreatedAt() => $_clearField(14);
}

class Group extends $pb.GeneratedMessage {
  factory Group({
    $core.String? name,
    $core.String? currency,
    $core.Iterable<Person>? members,
    $core.Iterable<Entry>? entries,
    $core.Iterable<$core.String>? categories,
    $core.bool? isExample,
    $core.List<$core.int>? photoPng,
  }) {
    final result = Group._();
    if (name != null) result.name = name;
    if (currency != null) result.currency = currency;
    if (members != null) result.members.addAll(members);
    if (entries != null) result.entries.addAll(entries);
    if (categories != null) result.categories.addAll(categories);
    if (isExample != null) result.isExample = isExample;
    if (photoPng != null) result.photoPng = photoPng;
    return result;
  }

  Group._();

  factory Group.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Group()..mergeFromBuffer(data, registry);
  factory Group.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Group()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Group',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Group.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'currency')
    ..pPM<Person>(3, _omitFieldNames ? '' : 'members',
        subBuilder: Person.$_createMessage)
    ..pPM<Entry>(4, _omitFieldNames ? '' : 'entries',
        subBuilder: Entry.$_createMessage)
    ..pPS(5, _omitFieldNames ? '' : 'categories')
    ..aOB(6, _omitFieldNames ? '' : 'isExample')
    ..a<$core.List<$core.int>>(
        7, _omitFieldNames ? '' : 'photoPng', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Group clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Group copyWith(void Function(Group) updates) =>
      super.copyWith((message) => updates(message as Group)) as Group;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Group() / Group.new instead')
  static Group create() => Group._();
  static $pb.GeneratedMessage $_createMessage() => Group._();
  @$core.override
  Group createEmptyInstance() => Group._();
  @$core.pragma('dart2js:noInline')
  static Group getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Group>(Group.$_createMessage);
  static Group? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get currency => $_getSZ(1);
  @$pb.TagNumber(2)
  set currency($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrency() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrency() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Person> get members => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<Entry> get entries => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get categories => $_getList(4);

  @$pb.TagNumber(6)
  $core.bool get isExample => $_getBF(5);
  @$pb.TagNumber(6)
  set isExample($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsExample() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsExample() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.List<$core.int> get photoPng => $_getN(6);
  @$pb.TagNumber(7)
  set photoPng($core.List<$core.int> value) => $_setBytes(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPhotoPng() => $_has(6);
  @$pb.TagNumber(7)
  void clearPhotoPng() => $_clearField(7);
}

class StringList extends $pb.GeneratedMessage {
  factory StringList({
    $core.Iterable<$core.String>? values,
  }) {
    final result = StringList._();
    if (values != null) result.values.addAll(values);
    return result;
  }

  StringList._();

  factory StringList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StringList()..mergeFromBuffer(data, registry);
  factory StringList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StringList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StringList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: StringList.$_createMessage)
    ..pPS(1, _omitFieldNames ? '' : 'values')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StringList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StringList copyWith(void Function(StringList) updates) =>
      super.copyWith((message) => updates(message as StringList)) as StringList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StringList() / StringList.new instead')
  static StringList create() => StringList._();
  static $pb.GeneratedMessage $_createMessage() => StringList._();
  @$core.override
  StringList createEmptyInstance() => StringList._();
  @$core.pragma('dart2js:noInline')
  static StringList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StringList>(StringList.$_createMessage);
  static StringList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.String> get values => $_getList(0);
}

class MemberChanges extends $pb.GeneratedMessage {
  factory MemberChanges({
    $core.Iterable<Person>? upsert,
    $core.Iterable<$core.String>? remove,
    StringList? order,
  }) {
    final result = MemberChanges._();
    if (upsert != null) result.upsert.addAll(upsert);
    if (remove != null) result.remove.addAll(remove);
    if (order != null) result.order = order;
    return result;
  }

  MemberChanges._();

  factory MemberChanges.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MemberChanges()..mergeFromBuffer(data, registry);
  factory MemberChanges.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MemberChanges()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MemberChanges',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: MemberChanges.$_createMessage)
    ..pPM<Person>(1, _omitFieldNames ? '' : 'upsert',
        subBuilder: Person.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'remove')
    ..aOM<StringList>(3, _omitFieldNames ? '' : 'order',
        subBuilder: StringList.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MemberChanges clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MemberChanges copyWith(void Function(MemberChanges) updates) =>
      super.copyWith((message) => updates(message as MemberChanges))
          as MemberChanges;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MemberChanges() / MemberChanges.new instead')
  static MemberChanges create() => MemberChanges._();
  static $pb.GeneratedMessage $_createMessage() => MemberChanges._();
  @$core.override
  MemberChanges createEmptyInstance() => MemberChanges._();
  @$core.pragma('dart2js:noInline')
  static MemberChanges getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<MemberChanges>(
          MemberChanges.$_createMessage);
  static MemberChanges? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Person> get upsert => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get remove => $_getList(1);

  @$pb.TagNumber(3)
  StringList get order => $_getN(2);
  @$pb.TagNumber(3)
  set order(StringList value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasOrder() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrder() => $_clearField(3);
  @$pb.TagNumber(3)
  StringList ensureOrder() => $_ensure(2);
}

class EntryChanges extends $pb.GeneratedMessage {
  factory EntryChanges({
    $core.Iterable<Entry>? upsert,
    $core.Iterable<$core.String>? remove,
    StringList? order,
  }) {
    final result = EntryChanges._();
    if (upsert != null) result.upsert.addAll(upsert);
    if (remove != null) result.remove.addAll(remove);
    if (order != null) result.order = order;
    return result;
  }

  EntryChanges._();

  factory EntryChanges.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EntryChanges()..mergeFromBuffer(data, registry);
  factory EntryChanges.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EntryChanges()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EntryChanges',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: EntryChanges.$_createMessage)
    ..pPM<Entry>(1, _omitFieldNames ? '' : 'upsert',
        subBuilder: Entry.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'remove')
    ..aOM<StringList>(3, _omitFieldNames ? '' : 'order',
        subBuilder: StringList.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EntryChanges clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EntryChanges copyWith(void Function(EntryChanges) updates) =>
      super.copyWith((message) => updates(message as EntryChanges))
          as EntryChanges;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EntryChanges() / EntryChanges.new instead')
  static EntryChanges create() => EntryChanges._();
  static $pb.GeneratedMessage $_createMessage() => EntryChanges._();
  @$core.override
  EntryChanges createEmptyInstance() => EntryChanges._();
  @$core.pragma('dart2js:noInline')
  static EntryChanges getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EntryChanges>(
          EntryChanges.$_createMessage);
  static EntryChanges? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Entry> get upsert => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get remove => $_getList(1);

  @$pb.TagNumber(3)
  StringList get order => $_getN(2);
  @$pb.TagNumber(3)
  set order(StringList value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasOrder() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrder() => $_clearField(3);
  @$pb.TagNumber(3)
  StringList ensureOrder() => $_ensure(2);
}

enum GroupPatch_PhotoChange { photoPng, removePhoto, notSet }

class GroupPatch extends $pb.GeneratedMessage {
  factory GroupPatch({
    $core.String? name,
    $core.String? currency,
    $core.List<$core.int>? photoPng,
    StringList? categories,
    MemberChanges? members,
    EntryChanges? entries,
    $core.bool? removePhoto,
  }) {
    final result = GroupPatch._();
    if (name != null) result.name = name;
    if (currency != null) result.currency = currency;
    if (photoPng != null) result.photoPng = photoPng;
    if (categories != null) result.categories = categories;
    if (members != null) result.members = members;
    if (entries != null) result.entries = entries;
    if (removePhoto != null) result.removePhoto = removePhoto;
    return result;
  }

  GroupPatch._();

  factory GroupPatch.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GroupPatch()..mergeFromBuffer(data, registry);
  factory GroupPatch.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GroupPatch()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GroupPatch_PhotoChange>
      _GroupPatch_PhotoChangeByTag = {
    3: GroupPatch_PhotoChange.photoPng,
    7: GroupPatch_PhotoChange.removePhoto,
    0: GroupPatch_PhotoChange.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GroupPatch',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: GroupPatch.$_createMessage)
    ..oo(0, [3, 7])
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOS(2, _omitFieldNames ? '' : 'currency')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'photoPng', $pb.PbFieldType.OY)
    ..aOM<StringList>(4, _omitFieldNames ? '' : 'categories',
        subBuilder: StringList.$_createMessage)
    ..aOM<MemberChanges>(5, _omitFieldNames ? '' : 'members',
        subBuilder: MemberChanges.$_createMessage)
    ..aOM<EntryChanges>(6, _omitFieldNames ? '' : 'entries',
        subBuilder: EntryChanges.$_createMessage)
    ..aOB(7, _omitFieldNames ? '' : 'removePhoto')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GroupPatch clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GroupPatch copyWith(void Function(GroupPatch) updates) =>
      super.copyWith((message) => updates(message as GroupPatch)) as GroupPatch;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GroupPatch() / GroupPatch.new instead')
  static GroupPatch create() => GroupPatch._();
  static $pb.GeneratedMessage $_createMessage() => GroupPatch._();
  @$core.override
  GroupPatch createEmptyInstance() => GroupPatch._();
  @$core.pragma('dart2js:noInline')
  static GroupPatch getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GroupPatch>(GroupPatch.$_createMessage);
  static GroupPatch? _defaultInstance;

  @$pb.TagNumber(3)
  @$pb.TagNumber(7)
  GroupPatch_PhotoChange whichPhotoChange() =>
      _GroupPatch_PhotoChangeByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(3)
  @$pb.TagNumber(7)
  void clearPhotoChange() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get currency => $_getSZ(1);
  @$pb.TagNumber(2)
  set currency($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrency() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrency() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get photoPng => $_getN(2);
  @$pb.TagNumber(3)
  set photoPng($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPhotoPng() => $_has(2);
  @$pb.TagNumber(3)
  void clearPhotoPng() => $_clearField(3);

  @$pb.TagNumber(4)
  StringList get categories => $_getN(3);
  @$pb.TagNumber(4)
  set categories(StringList value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCategories() => $_has(3);
  @$pb.TagNumber(4)
  void clearCategories() => $_clearField(4);
  @$pb.TagNumber(4)
  StringList ensureCategories() => $_ensure(3);

  @$pb.TagNumber(5)
  MemberChanges get members => $_getN(4);
  @$pb.TagNumber(5)
  set members(MemberChanges value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasMembers() => $_has(4);
  @$pb.TagNumber(5)
  void clearMembers() => $_clearField(5);
  @$pb.TagNumber(5)
  MemberChanges ensureMembers() => $_ensure(4);

  @$pb.TagNumber(6)
  EntryChanges get entries => $_getN(5);
  @$pb.TagNumber(6)
  set entries(EntryChanges value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasEntries() => $_has(5);
  @$pb.TagNumber(6)
  void clearEntries() => $_clearField(6);
  @$pb.TagNumber(6)
  EntryChanges ensureEntries() => $_ensure(5);

  @$pb.TagNumber(7)
  $core.bool get removePhoto => $_getBF(6);
  @$pb.TagNumber(7)
  set removePhoto($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRemovePhoto() => $_has(6);
  @$pb.TagNumber(7)
  void clearRemovePhoto() => $_clearField(7);
}

enum Revision_Change { start, patch, notSet }

class Revision extends $pb.GeneratedMessage {
  factory Revision({
    $core.String? title,
    $core.String? recordedAt,
    $core.Iterable<$core.String>? details,
    $core.bool? payments,
    $core.bool? archived,
    $core.int? restoreBefore,
    Group? start,
    GroupPatch? patch,
  }) {
    final result = Revision._();
    if (title != null) result.title = title;
    if (recordedAt != null) result.recordedAt = recordedAt;
    if (details != null) result.details.addAll(details);
    if (payments != null) result.payments = payments;
    if (archived != null) result.archived = archived;
    if (restoreBefore != null) result.restoreBefore = restoreBefore;
    if (start != null) result.start = start;
    if (patch != null) result.patch = patch;
    return result;
  }

  Revision._();

  factory Revision.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Revision()..mergeFromBuffer(data, registry);
  factory Revision.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Revision()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, Revision_Change> _Revision_ChangeByTag = {
    7: Revision_Change.start,
    8: Revision_Change.patch,
    0: Revision_Change.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Revision',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Revision.$_createMessage)
    ..oo(0, [7, 8])
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'recordedAt')
    ..pPS(3, _omitFieldNames ? '' : 'details')
    ..aOB(4, _omitFieldNames ? '' : 'payments')
    ..aOB(5, _omitFieldNames ? '' : 'archived')
    ..aI(6, _omitFieldNames ? '' : 'restoreBefore',
        fieldType: $pb.PbFieldType.OU3)
    ..aOM<Group>(7, _omitFieldNames ? '' : 'start',
        subBuilder: Group.$_createMessage)
    ..aOM<GroupPatch>(8, _omitFieldNames ? '' : 'patch',
        subBuilder: GroupPatch.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Revision clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Revision copyWith(void Function(Revision) updates) =>
      super.copyWith((message) => updates(message as Revision)) as Revision;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Revision() / Revision.new instead')
  static Revision create() => Revision._();
  static $pb.GeneratedMessage $_createMessage() => Revision._();
  @$core.override
  Revision createEmptyInstance() => Revision._();
  @$core.pragma('dart2js:noInline')
  static Revision getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Revision>(Revision.$_createMessage);
  static Revision? _defaultInstance;

  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  Revision_Change whichChange() => _Revision_ChangeByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  void clearChange() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recordedAt => $_getSZ(1);
  @$pb.TagNumber(2)
  set recordedAt($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecordedAt() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecordedAt() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get details => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get payments => $_getBF(3);
  @$pb.TagNumber(4)
  set payments($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPayments() => $_has(3);
  @$pb.TagNumber(4)
  void clearPayments() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get archived => $_getBF(4);
  @$pb.TagNumber(5)
  set archived($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasArchived() => $_has(4);
  @$pb.TagNumber(5)
  void clearArchived() => $_clearField(5);

  /// One-based index in this group's history, independent of the journal.
  @$pb.TagNumber(6)
  $core.int get restoreBefore => $_getIZ(5);
  @$pb.TagNumber(6)
  set restoreBefore($core.int value) => $_setUnsignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRestoreBefore() => $_has(5);
  @$pb.TagNumber(6)
  void clearRestoreBefore() => $_clearField(6);

  @$pb.TagNumber(7)
  Group get start => $_getN(6);
  @$pb.TagNumber(7)
  set start(Group value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasStart() => $_has(6);
  @$pb.TagNumber(7)
  void clearStart() => $_clearField(7);
  @$pb.TagNumber(7)
  Group ensureStart() => $_ensure(6);

  @$pb.TagNumber(8)
  GroupPatch get patch => $_getN(7);
  @$pb.TagNumber(8)
  set patch(GroupPatch value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasPatch() => $_has(7);
  @$pb.TagNumber(8)
  void clearPatch() => $_clearField(8);
  @$pb.TagNumber(8)
  GroupPatch ensurePatch() => $_ensure(7);
}

class GroupHistory extends $pb.GeneratedMessage {
  factory GroupHistory({
    $core.String? id,
    $core.Iterable<Revision>? revisions,
  }) {
    final result = GroupHistory._();
    if (id != null) result.id = id;
    if (revisions != null) result.revisions.addAll(revisions);
    return result;
  }

  GroupHistory._();

  factory GroupHistory.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GroupHistory()..mergeFromBuffer(data, registry);
  factory GroupHistory.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GroupHistory()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GroupHistory',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: GroupHistory.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..pPM<Revision>(2, _omitFieldNames ? '' : 'revisions',
        subBuilder: Revision.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GroupHistory clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GroupHistory copyWith(void Function(GroupHistory) updates) =>
      super.copyWith((message) => updates(message as GroupHistory))
          as GroupHistory;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GroupHistory() / GroupHistory.new instead')
  static GroupHistory create() => GroupHistory._();
  static $pb.GeneratedMessage $_createMessage() => GroupHistory._();
  @$core.override
  GroupHistory createEmptyInstance() => GroupHistory._();
  @$core.pragma('dart2js:noInline')
  static GroupHistory getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GroupHistory>(
          GroupHistory.$_createMessage);
  static GroupHistory? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Revision> get revisions => $_getList(1);
}

class Navigation extends $pb.GeneratedMessage {
  factory Navigation({
    $core.String? activeId,
    StringList? order,
  }) {
    final result = Navigation._();
    if (activeId != null) result.activeId = activeId;
    if (order != null) result.order = order;
    return result;
  }

  Navigation._();

  factory Navigation.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Navigation()..mergeFromBuffer(data, registry);
  factory Navigation.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Navigation()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Navigation',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: Navigation.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'activeId')
    ..aOM<StringList>(2, _omitFieldNames ? '' : 'order',
        subBuilder: StringList.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Navigation clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Navigation copyWith(void Function(Navigation) updates) =>
      super.copyWith((message) => updates(message as Navigation)) as Navigation;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Navigation() / Navigation.new instead')
  static Navigation create() => Navigation._();
  static $pb.GeneratedMessage $_createMessage() => Navigation._();
  @$core.override
  Navigation createEmptyInstance() => Navigation._();
  @$core.pragma('dart2js:noInline')
  static Navigation getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Navigation>(Navigation.$_createMessage);
  static Navigation? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get activeId => $_getSZ(0);
  @$pb.TagNumber(1)
  set activeId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasActiveId() => $_has(0);
  @$pb.TagNumber(1)
  void clearActiveId() => $_clearField(1);

  @$pb.TagNumber(2)
  StringList get order => $_getN(1);
  @$pb.TagNumber(2)
  set order(StringList value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOrder() => $_has(1);
  @$pb.TagNumber(2)
  void clearOrder() => $_clearField(2);
  @$pb.TagNumber(2)
  StringList ensureOrder() => $_ensure(1);
}

enum JournalEvent_Event { group, navigation, notSet }

class JournalEvent extends $pb.GeneratedMessage {
  factory JournalEvent({
    GroupHistory? group,
    Navigation? navigation,
  }) {
    final result = JournalEvent._();
    if (group != null) result.group = group;
    if (navigation != null) result.navigation = navigation;
    return result;
  }

  JournalEvent._();

  factory JournalEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JournalEvent()..mergeFromBuffer(data, registry);
  factory JournalEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JournalEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, JournalEvent_Event>
      _JournalEvent_EventByTag = {
    1: JournalEvent_Event.group,
    2: JournalEvent_Event.navigation,
    0: JournalEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'JournalEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: JournalEvent.$_createMessage)
    ..oo(0, [1, 2])
    ..aOM<GroupHistory>(1, _omitFieldNames ? '' : 'group',
        subBuilder: GroupHistory.$_createMessage)
    ..aOM<Navigation>(2, _omitFieldNames ? '' : 'navigation',
        subBuilder: Navigation.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JournalEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JournalEvent copyWith(void Function(JournalEvent) updates) =>
      super.copyWith((message) => updates(message as JournalEvent))
          as JournalEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use JournalEvent() / JournalEvent.new instead')
  static JournalEvent create() => JournalEvent._();
  static $pb.GeneratedMessage $_createMessage() => JournalEvent._();
  @$core.override
  JournalEvent createEmptyInstance() => JournalEvent._();
  @$core.pragma('dart2js:noInline')
  static JournalEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<JournalEvent>(
          JournalEvent.$_createMessage);
  static JournalEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  JournalEvent_Event whichEvent() => _JournalEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  GroupHistory get group => $_getN(0);
  @$pb.TagNumber(1)
  set group(GroupHistory value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGroup() => $_has(0);
  @$pb.TagNumber(1)
  void clearGroup() => $_clearField(1);
  @$pb.TagNumber(1)
  GroupHistory ensureGroup() => $_ensure(0);

  @$pb.TagNumber(2)
  Navigation get navigation => $_getN(1);
  @$pb.TagNumber(2)
  set navigation(Navigation value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasNavigation() => $_has(1);
  @$pb.TagNumber(2)
  void clearNavigation() => $_clearField(2);
  @$pb.TagNumber(2)
  Navigation ensureNavigation() => $_ensure(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
