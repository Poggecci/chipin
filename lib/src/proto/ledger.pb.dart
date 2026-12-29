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
    ReceiptAttachment? receipt,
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
    if (receipt != null) result.receipt = receipt;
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
    ..aOM<ReceiptAttachment>(15, _omitFieldNames ? '' : 'receipt',
        subBuilder: ReceiptAttachment.$_createMessage)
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

  @$pb.TagNumber(15)
  ReceiptAttachment get receipt => $_getN(14);
  @$pb.TagNumber(15)
  set receipt(ReceiptAttachment value) => $_setField(15, value);
  @$pb.TagNumber(15)
  $core.bool hasReceipt() => $_has(14);
  @$pb.TagNumber(15)
  void clearReceipt() => $_clearField(15);
  @$pb.TagNumber(15)
  ReceiptAttachment ensureReceipt() => $_ensure(14);
}

class ReceiptPoint extends $pb.GeneratedMessage {
  factory ReceiptPoint({
    $core.double? x,
    $core.double? y,
  }) {
    final result = ReceiptPoint._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    return result;
  }

  ReceiptPoint._();

  factory ReceiptPoint.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptPoint()..mergeFromBuffer(data, registry);
  factory ReceiptPoint.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptPoint()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptPoint',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptPoint.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'y', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptPoint clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptPoint copyWith(void Function(ReceiptPoint) updates) =>
      super.copyWith((message) => updates(message as ReceiptPoint))
          as ReceiptPoint;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptPoint() / ReceiptPoint.new instead')
  static ReceiptPoint create() => ReceiptPoint._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptPoint._();
  @$core.override
  ReceiptPoint createEmptyInstance() => ReceiptPoint._();
  @$core.pragma('dart2js:noInline')
  static ReceiptPoint getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptPoint>(
          ReceiptPoint.$_createMessage);
  static ReceiptPoint? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);
}

class ReceiptBox extends $pb.GeneratedMessage {
  factory ReceiptBox({
    $core.double? x,
    $core.double? y,
    $core.double? width,
    $core.double? height,
  }) {
    final result = ReceiptBox._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    return result;
  }

  ReceiptBox._();

  factory ReceiptBox.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptBox()..mergeFromBuffer(data, registry);
  factory ReceiptBox.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptBox()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptBox',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptBox.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x', fieldType: $pb.PbFieldType.OF)
    ..aD(2, _omitFieldNames ? '' : 'y', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'width', fieldType: $pb.PbFieldType.OF)
    ..aD(4, _omitFieldNames ? '' : 'height', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptBox clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptBox copyWith(void Function(ReceiptBox) updates) =>
      super.copyWith((message) => updates(message as ReceiptBox)) as ReceiptBox;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptBox() / ReceiptBox.new instead')
  static ReceiptBox create() => ReceiptBox._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptBox._();
  @$core.override
  ReceiptBox createEmptyInstance() => ReceiptBox._();
  @$core.pragma('dart2js:noInline')
  static ReceiptBox getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReceiptBox>(ReceiptBox.$_createMessage);
  static ReceiptBox? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setFloat(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get width => $_getN(2);
  @$pb.TagNumber(3)
  set width($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWidth() => $_has(2);
  @$pb.TagNumber(3)
  void clearWidth() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get height => $_getN(3);
  @$pb.TagNumber(4)
  set height($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHeight() => $_has(3);
  @$pb.TagNumber(4)
  void clearHeight() => $_clearField(4);
}

class ReceiptStroke extends $pb.GeneratedMessage {
  factory ReceiptStroke({
    $core.int? colorArgb,
    $core.Iterable<ReceiptPoint>? points,
    $core.double? widthRatio,
  }) {
    final result = ReceiptStroke._();
    if (colorArgb != null) result.colorArgb = colorArgb;
    if (points != null) result.points.addAll(points);
    if (widthRatio != null) result.widthRatio = widthRatio;
    return result;
  }

  ReceiptStroke._();

  factory ReceiptStroke.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptStroke()..mergeFromBuffer(data, registry);
  factory ReceiptStroke.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptStroke()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptStroke',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptStroke.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'colorArgb', fieldType: $pb.PbFieldType.OU3)
    ..pPM<ReceiptPoint>(2, _omitFieldNames ? '' : 'points',
        subBuilder: ReceiptPoint.$_createMessage)
    ..aD(3, _omitFieldNames ? '' : 'widthRatio', fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptStroke clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptStroke copyWith(void Function(ReceiptStroke) updates) =>
      super.copyWith((message) => updates(message as ReceiptStroke))
          as ReceiptStroke;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptStroke() / ReceiptStroke.new instead')
  static ReceiptStroke create() => ReceiptStroke._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptStroke._();
  @$core.override
  ReceiptStroke createEmptyInstance() => ReceiptStroke._();
  @$core.pragma('dart2js:noInline')
  static ReceiptStroke getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptStroke>(
          ReceiptStroke.$_createMessage);
  static ReceiptStroke? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get colorArgb => $_getIZ(0);
  @$pb.TagNumber(1)
  set colorArgb($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasColorArgb() => $_has(0);
  @$pb.TagNumber(1)
  void clearColorArgb() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<ReceiptPoint> get points => $_getList(1);

  @$pb.TagNumber(3)
  $core.double get widthRatio => $_getN(2);
  @$pb.TagNumber(3)
  set widthRatio($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasWidthRatio() => $_has(2);
  @$pb.TagNumber(3)
  void clearWidthRatio() => $_clearField(3);
}

class ReceiptShare extends $pb.GeneratedMessage {
  factory ReceiptShare({
    $core.String? personId,
    $core.double? value,
  }) {
    final result = ReceiptShare._();
    if (personId != null) result.personId = personId;
    if (value != null) result.value = value;
    return result;
  }

  ReceiptShare._();

  factory ReceiptShare.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptShare()..mergeFromBuffer(data, registry);
  factory ReceiptShare.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptShare()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptShare',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptShare.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'personId')
    ..aD(2, _omitFieldNames ? '' : 'value')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptShare clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptShare copyWith(void Function(ReceiptShare) updates) =>
      super.copyWith((message) => updates(message as ReceiptShare))
          as ReceiptShare;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptShare() / ReceiptShare.new instead')
  static ReceiptShare create() => ReceiptShare._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptShare._();
  @$core.override
  ReceiptShare createEmptyInstance() => ReceiptShare._();
  @$core.pragma('dart2js:noInline')
  static ReceiptShare getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptShare>(
          ReceiptShare.$_createMessage);
  static ReceiptShare? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get personId => $_getSZ(0);
  @$pb.TagNumber(1)
  set personId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPersonId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPersonId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get value => $_getN(1);
  @$pb.TagNumber(2)
  set value($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasValue() => $_has(1);
  @$pb.TagNumber(2)
  void clearValue() => $_clearField(2);
}

class ReceiptHighlight extends $pb.GeneratedMessage {
  factory ReceiptHighlight({
    $core.String? id,
    ReceiptHighlight_Role? role,
    $core.Iterable<ReceiptStroke>? strokes,
    ReceiptBox? box,
    $core.double? amount,
    ReceiptHighlight_OcrStatus? ocrStatus,
    $core.String? ocrRawText,
    $core.String? label,
    $core.Iterable<$core.String>? assignees,
    ReceiptHighlight_ItemSplit? splitMode,
    $core.Iterable<ReceiptShare>? shares,
  }) {
    final result = ReceiptHighlight._();
    if (id != null) result.id = id;
    if (role != null) result.role = role;
    if (strokes != null) result.strokes.addAll(strokes);
    if (box != null) result.box = box;
    if (amount != null) result.amount = amount;
    if (ocrStatus != null) result.ocrStatus = ocrStatus;
    if (ocrRawText != null) result.ocrRawText = ocrRawText;
    if (label != null) result.label = label;
    if (assignees != null) result.assignees.addAll(assignees);
    if (splitMode != null) result.splitMode = splitMode;
    if (shares != null) result.shares.addAll(shares);
    return result;
  }

  ReceiptHighlight._();

  factory ReceiptHighlight.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptHighlight()..mergeFromBuffer(data, registry);
  factory ReceiptHighlight.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptHighlight()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptHighlight',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptHighlight.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aE<ReceiptHighlight_Role>(2, _omitFieldNames ? '' : 'role',
        enumValues: ReceiptHighlight_Role.values)
    ..pPM<ReceiptStroke>(3, _omitFieldNames ? '' : 'strokes',
        subBuilder: ReceiptStroke.$_createMessage)
    ..aOM<ReceiptBox>(4, _omitFieldNames ? '' : 'box',
        subBuilder: ReceiptBox.$_createMessage)
    ..aD(5, _omitFieldNames ? '' : 'amount')
    ..aE<ReceiptHighlight_OcrStatus>(6, _omitFieldNames ? '' : 'ocrStatus',
        enumValues: ReceiptHighlight_OcrStatus.values)
    ..aOS(7, _omitFieldNames ? '' : 'ocrRawText')
    ..aOS(8, _omitFieldNames ? '' : 'label')
    ..pPS(9, _omitFieldNames ? '' : 'assignees')
    ..aE<ReceiptHighlight_ItemSplit>(10, _omitFieldNames ? '' : 'splitMode',
        enumValues: ReceiptHighlight_ItemSplit.values)
    ..pPM<ReceiptShare>(11, _omitFieldNames ? '' : 'shares',
        subBuilder: ReceiptShare.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptHighlight clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptHighlight copyWith(void Function(ReceiptHighlight) updates) =>
      super.copyWith((message) => updates(message as ReceiptHighlight))
          as ReceiptHighlight;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptHighlight() / ReceiptHighlight.new instead')
  static ReceiptHighlight create() => ReceiptHighlight._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptHighlight._();
  @$core.override
  ReceiptHighlight createEmptyInstance() => ReceiptHighlight._();
  @$core.pragma('dart2js:noInline')
  static ReceiptHighlight getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptHighlight>(
          ReceiptHighlight.$_createMessage);
  static ReceiptHighlight? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  ReceiptHighlight_Role get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(ReceiptHighlight_Role value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<ReceiptStroke> get strokes => $_getList(2);

  @$pb.TagNumber(4)
  ReceiptBox get box => $_getN(3);
  @$pb.TagNumber(4)
  set box(ReceiptBox value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasBox() => $_has(3);
  @$pb.TagNumber(4)
  void clearBox() => $_clearField(4);
  @$pb.TagNumber(4)
  ReceiptBox ensureBox() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.double get amount => $_getN(4);
  @$pb.TagNumber(5)
  set amount($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAmount() => $_has(4);
  @$pb.TagNumber(5)
  void clearAmount() => $_clearField(5);

  @$pb.TagNumber(6)
  ReceiptHighlight_OcrStatus get ocrStatus => $_getN(5);
  @$pb.TagNumber(6)
  set ocrStatus(ReceiptHighlight_OcrStatus value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasOcrStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearOcrStatus() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get ocrRawText => $_getSZ(6);
  @$pb.TagNumber(7)
  set ocrRawText($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasOcrRawText() => $_has(6);
  @$pb.TagNumber(7)
  void clearOcrRawText() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get label => $_getSZ(7);
  @$pb.TagNumber(8)
  set label($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLabel() => $_has(7);
  @$pb.TagNumber(8)
  void clearLabel() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get assignees => $_getList(8);

  @$pb.TagNumber(10)
  ReceiptHighlight_ItemSplit get splitMode => $_getN(9);
  @$pb.TagNumber(10)
  set splitMode(ReceiptHighlight_ItemSplit value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasSplitMode() => $_has(9);
  @$pb.TagNumber(10)
  void clearSplitMode() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbList<ReceiptShare> get shares => $_getList(10);
}

class ReceiptAttachment extends $pb.GeneratedMessage {
  factory ReceiptAttachment({
    $core.String? imageId,
    ReceiptAttachment_Mode? splitMode,
    $core.Iterable<ReceiptHighlight>? highlights,
    $core.double? manualTotal,
    $core.double? manualTip,
    $core.Iterable<$core.String>? evenMemberIds,
  }) {
    final result = ReceiptAttachment._();
    if (imageId != null) result.imageId = imageId;
    if (splitMode != null) result.splitMode = splitMode;
    if (highlights != null) result.highlights.addAll(highlights);
    if (manualTotal != null) result.manualTotal = manualTotal;
    if (manualTip != null) result.manualTip = manualTip;
    if (evenMemberIds != null) result.evenMemberIds.addAll(evenMemberIds);
    return result;
  }

  ReceiptAttachment._();

  factory ReceiptAttachment.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptAttachment()..mergeFromBuffer(data, registry);
  factory ReceiptAttachment.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptAttachment()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptAttachment',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptAttachment.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'imageId')
    ..aE<ReceiptAttachment_Mode>(2, _omitFieldNames ? '' : 'splitMode',
        enumValues: ReceiptAttachment_Mode.values)
    ..pPM<ReceiptHighlight>(3, _omitFieldNames ? '' : 'highlights',
        subBuilder: ReceiptHighlight.$_createMessage)
    ..aD(4, _omitFieldNames ? '' : 'manualTotal')
    ..aD(5, _omitFieldNames ? '' : 'manualTip')
    ..pPS(6, _omitFieldNames ? '' : 'evenMemberIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptAttachment clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptAttachment copyWith(void Function(ReceiptAttachment) updates) =>
      super.copyWith((message) => updates(message as ReceiptAttachment))
          as ReceiptAttachment;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptAttachment() / ReceiptAttachment.new instead')
  static ReceiptAttachment create() => ReceiptAttachment._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptAttachment._();
  @$core.override
  ReceiptAttachment createEmptyInstance() => ReceiptAttachment._();
  @$core.pragma('dart2js:noInline')
  static ReceiptAttachment getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptAttachment>(
          ReceiptAttachment.$_createMessage);
  static ReceiptAttachment? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get imageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set imageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasImageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearImageId() => $_clearField(1);

  @$pb.TagNumber(2)
  ReceiptAttachment_Mode get splitMode => $_getN(1);
  @$pb.TagNumber(2)
  set splitMode(ReceiptAttachment_Mode value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSplitMode() => $_has(1);
  @$pb.TagNumber(2)
  void clearSplitMode() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<ReceiptHighlight> get highlights => $_getList(2);

  @$pb.TagNumber(4)
  $core.double get manualTotal => $_getN(3);
  @$pb.TagNumber(4)
  set manualTotal($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasManualTotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearManualTotal() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get manualTip => $_getN(4);
  @$pb.TagNumber(5)
  set manualTip($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasManualTip() => $_has(4);
  @$pb.TagNumber(5)
  void clearManualTip() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get evenMemberIds => $_getList(5);
}

class ReceiptImage extends $pb.GeneratedMessage {
  factory ReceiptImage({
    $core.String? id,
    $core.List<$core.int>? imageData,
    $core.String? mimeType,
  }) {
    final result = ReceiptImage._();
    if (id != null) result.id = id;
    if (imageData != null) result.imageData = imageData;
    if (mimeType != null) result.mimeType = mimeType;
    return result;
  }

  ReceiptImage._();

  factory ReceiptImage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptImage()..mergeFromBuffer(data, registry);
  factory ReceiptImage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptImage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptImage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptImage.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..a<$core.List<$core.int>>(
        2, _omitFieldNames ? '' : 'imageData', $pb.PbFieldType.OY)
    ..aOS(3, _omitFieldNames ? '' : 'mimeType')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptImage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptImage copyWith(void Function(ReceiptImage) updates) =>
      super.copyWith((message) => updates(message as ReceiptImage))
          as ReceiptImage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ReceiptImage() / ReceiptImage.new instead')
  static ReceiptImage create() => ReceiptImage._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptImage._();
  @$core.override
  ReceiptImage createEmptyInstance() => ReceiptImage._();
  @$core.pragma('dart2js:noInline')
  static ReceiptImage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ReceiptImage>(
          ReceiptImage.$_createMessage);
  static ReceiptImage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get imageData => $_getN(1);
  @$pb.TagNumber(2)
  set imageData($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasImageData() => $_has(1);
  @$pb.TagNumber(2)
  void clearImageData() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get mimeType => $_getSZ(2);
  @$pb.TagNumber(3)
  set mimeType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMimeType() => $_has(2);
  @$pb.TagNumber(3)
  void clearMimeType() => $_clearField(3);
}

class ReceiptImageChanges extends $pb.GeneratedMessage {
  factory ReceiptImageChanges({
    $core.Iterable<ReceiptImage>? upsert,
    $core.Iterable<$core.String>? remove,
  }) {
    final result = ReceiptImageChanges._();
    if (upsert != null) result.upsert.addAll(upsert);
    if (remove != null) result.remove.addAll(remove);
    return result;
  }

  ReceiptImageChanges._();

  factory ReceiptImageChanges.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptImageChanges()..mergeFromBuffer(data, registry);
  factory ReceiptImageChanges.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReceiptImageChanges()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReceiptImageChanges',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'chipin'),
      createEmptyInstance: ReceiptImageChanges.$_createMessage)
    ..pPM<ReceiptImage>(1, _omitFieldNames ? '' : 'upsert',
        subBuilder: ReceiptImage.$_createMessage)
    ..pPS(2, _omitFieldNames ? '' : 'remove')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptImageChanges clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReceiptImageChanges copyWith(void Function(ReceiptImageChanges) updates) =>
      super.copyWith((message) => updates(message as ReceiptImageChanges))
          as ReceiptImageChanges;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ReceiptImageChanges() / ReceiptImageChanges.new instead')
  static ReceiptImageChanges create() => ReceiptImageChanges._();
  static $pb.GeneratedMessage $_createMessage() => ReceiptImageChanges._();
  @$core.override
  ReceiptImageChanges createEmptyInstance() => ReceiptImageChanges._();
  @$core.pragma('dart2js:noInline')
  static ReceiptImageChanges getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReceiptImageChanges>(
          ReceiptImageChanges.$_createMessage);
  static ReceiptImageChanges? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ReceiptImage> get upsert => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get remove => $_getList(1);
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
    $core.Iterable<ReceiptImage>? receiptImages,
  }) {
    final result = Group._();
    if (name != null) result.name = name;
    if (currency != null) result.currency = currency;
    if (members != null) result.members.addAll(members);
    if (entries != null) result.entries.addAll(entries);
    if (categories != null) result.categories.addAll(categories);
    if (isExample != null) result.isExample = isExample;
    if (photoPng != null) result.photoPng = photoPng;
    if (receiptImages != null) result.receiptImages.addAll(receiptImages);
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
    ..pPM<ReceiptImage>(8, _omitFieldNames ? '' : 'receiptImages',
        subBuilder: ReceiptImage.$_createMessage)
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

  @$pb.TagNumber(8)
  $pb.PbList<ReceiptImage> get receiptImages => $_getList(7);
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
    ReceiptImageChanges? receiptImages,
  }) {
    final result = GroupPatch._();
    if (name != null) result.name = name;
    if (currency != null) result.currency = currency;
    if (photoPng != null) result.photoPng = photoPng;
    if (categories != null) result.categories = categories;
    if (members != null) result.members = members;
    if (entries != null) result.entries = entries;
    if (removePhoto != null) result.removePhoto = removePhoto;
    if (receiptImages != null) result.receiptImages = receiptImages;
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
    ..aOM<ReceiptImageChanges>(8, _omitFieldNames ? '' : 'receiptImages',
        subBuilder: ReceiptImageChanges.$_createMessage)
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

  @$pb.TagNumber(8)
  ReceiptImageChanges get receiptImages => $_getN(7);
  @$pb.TagNumber(8)
  set receiptImages(ReceiptImageChanges value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasReceiptImages() => $_has(7);
  @$pb.TagNumber(8)
  void clearReceiptImages() => $_clearField(8);
  @$pb.TagNumber(8)
  ReceiptImageChanges ensureReceiptImages() => $_ensure(7);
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
