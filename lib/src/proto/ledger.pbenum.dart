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

import 'package:protobuf/protobuf.dart' as $pb;

class Entry_Kind extends $pb.ProtobufEnum {
  static const Entry_Kind EXPENSE =
      Entry_Kind._(0, _omitEnumNames ? '' : 'EXPENSE');
  static const Entry_Kind PAYMENT =
      Entry_Kind._(1, _omitEnumNames ? '' : 'PAYMENT');

  static const $core.List<Entry_Kind> values = <Entry_Kind>[
    EXPENSE,
    PAYMENT,
  ];

  static final $core.List<Entry_Kind?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static Entry_Kind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Entry_Kind._(super.value, super.name);
}

class Entry_Split extends $pb.ProtobufEnum {
  static const Entry_Split SHARES =
      Entry_Split._(0, _omitEnumNames ? '' : 'SHARES');
  static const Entry_Split AMOUNTS =
      Entry_Split._(1, _omitEnumNames ? '' : 'AMOUNTS');

  static const $core.List<Entry_Split> values = <Entry_Split>[
    SHARES,
    AMOUNTS,
  ];

  static final $core.List<Entry_Split?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static Entry_Split? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Entry_Split._(super.value, super.name);
}

class ReceiptHighlight_Role extends $pb.ProtobufEnum {
  static const ReceiptHighlight_Role ITEM =
      ReceiptHighlight_Role._(0, _omitEnumNames ? '' : 'ITEM');
  static const ReceiptHighlight_Role SUBTOTAL =
      ReceiptHighlight_Role._(1, _omitEnumNames ? '' : 'SUBTOTAL');
  static const ReceiptHighlight_Role TIP =
      ReceiptHighlight_Role._(2, _omitEnumNames ? '' : 'TIP');
  static const ReceiptHighlight_Role TOTAL =
      ReceiptHighlight_Role._(3, _omitEnumNames ? '' : 'TOTAL');

  static const $core.List<ReceiptHighlight_Role> values =
      <ReceiptHighlight_Role>[
    ITEM,
    SUBTOTAL,
    TIP,
    TOTAL,
  ];

  static final $core.List<ReceiptHighlight_Role?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static ReceiptHighlight_Role? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ReceiptHighlight_Role._(super.value, super.name);
}

class ReceiptHighlight_OcrStatus extends $pb.ProtobufEnum {
  static const ReceiptHighlight_OcrStatus DONE =
      ReceiptHighlight_OcrStatus._(0, _omitEnumNames ? '' : 'DONE');
  static const ReceiptHighlight_OcrStatus MANUAL =
      ReceiptHighlight_OcrStatus._(1, _omitEnumNames ? '' : 'MANUAL');
  static const ReceiptHighlight_OcrStatus FAILED =
      ReceiptHighlight_OcrStatus._(2, _omitEnumNames ? '' : 'FAILED');

  static const $core.List<ReceiptHighlight_OcrStatus> values =
      <ReceiptHighlight_OcrStatus>[
    DONE,
    MANUAL,
    FAILED,
  ];

  static final $core.List<ReceiptHighlight_OcrStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static ReceiptHighlight_OcrStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ReceiptHighlight_OcrStatus._(super.value, super.name);
}

class ReceiptHighlight_ItemSplit extends $pb.ProtobufEnum {
  static const ReceiptHighlight_ItemSplit EQUAL =
      ReceiptHighlight_ItemSplit._(0, _omitEnumNames ? '' : 'EQUAL');
  static const ReceiptHighlight_ItemSplit RATIO =
      ReceiptHighlight_ItemSplit._(1, _omitEnumNames ? '' : 'RATIO');
  static const ReceiptHighlight_ItemSplit EXACT =
      ReceiptHighlight_ItemSplit._(2, _omitEnumNames ? '' : 'EXACT');

  static const $core.List<ReceiptHighlight_ItemSplit> values =
      <ReceiptHighlight_ItemSplit>[
    EQUAL,
    RATIO,
    EXACT,
  ];

  static final $core.List<ReceiptHighlight_ItemSplit?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static ReceiptHighlight_ItemSplit? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ReceiptHighlight_ItemSplit._(super.value, super.name);
}

class ReceiptAttachment_Mode extends $pb.ProtobufEnum {
  static const ReceiptAttachment_Mode ITEMIZED =
      ReceiptAttachment_Mode._(0, _omitEnumNames ? '' : 'ITEMIZED');
  static const ReceiptAttachment_Mode EVEN =
      ReceiptAttachment_Mode._(1, _omitEnumNames ? '' : 'EVEN');

  static const $core.List<ReceiptAttachment_Mode> values =
      <ReceiptAttachment_Mode>[
    ITEMIZED,
    EVEN,
  ];

  static final $core.List<ReceiptAttachment_Mode?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static ReceiptAttachment_Mode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ReceiptAttachment_Mode._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
