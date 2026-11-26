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

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
