// This is a generated file - do not edit.
//
// Generated from ledger.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use personDescriptor instead')
const Person$json = {
  '1': 'Person',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `Person`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List personDescriptor = $convert.base64Decode(
    'CgZQZXJzb24SDgoCaWQYASABKAlSAmlkEhIKBG5hbWUYAiABKAlSBG5hbWU=');

@$core.Deprecated('Use allocationDescriptor instead')
const Allocation$json = {
  '1': 'Allocation',
  '2': [
    {'1': 'person_id', '3': 1, '4': 1, '5': 9, '10': 'personId'},
    {'1': 'value', '3': 2, '4': 1, '5': 18, '10': 'value'},
  ],
};

/// Descriptor for `Allocation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List allocationDescriptor = $convert.base64Decode(
    'CgpBbGxvY2F0aW9uEhsKCXBlcnNvbl9pZBgBIAEoCVIIcGVyc29uSWQSFAoFdmFsdWUYAiABKB'
    'JSBXZhbHVl');

@$core.Deprecated('Use entryDescriptor instead')
const Entry$json = {
  '1': 'Entry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'kind',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.chipin.Entry.Kind',
      '10': 'kind'
    },
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'date', '3': 4, '4': 1, '5': 9, '10': 'date'},
    {'1': 'currency', '3': 5, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'amount', '3': 6, '4': 1, '5': 18, '10': 'amount'},
    {'1': 'base_amount', '3': 7, '4': 1, '5': 18, '10': 'baseAmount'},
    {
      '1': 'paid_by',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.chipin.Allocation',
      '10': 'paidBy'
    },
    {
      '1': 'beneficiaries',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.chipin.Allocation',
      '10': 'beneficiaries'
    },
    {
      '1': 'split',
      '3': 10,
      '4': 1,
      '5': 14,
      '6': '.chipin.Entry.Split',
      '10': 'split'
    },
    {
      '1': 'exchange_rate',
      '3': 11,
      '4': 1,
      '5': 9,
      '7': '1',
      '10': 'exchangeRate'
    },
    {'1': 'category', '3': 12, '4': 1, '5': 9, '10': 'category'},
    {'1': 'note', '3': 13, '4': 1, '5': 9, '10': 'note'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
  ],
  '4': [Entry_Kind$json, Entry_Split$json],
};

@$core.Deprecated('Use entryDescriptor instead')
const Entry_Kind$json = {
  '1': 'Kind',
  '2': [
    {'1': 'EXPENSE', '2': 0},
    {'1': 'PAYMENT', '2': 1},
  ],
};

@$core.Deprecated('Use entryDescriptor instead')
const Entry_Split$json = {
  '1': 'Split',
  '2': [
    {'1': 'SHARES', '2': 0},
    {'1': 'AMOUNTS', '2': 1},
  ],
};

/// Descriptor for `Entry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List entryDescriptor = $convert.base64Decode(
    'CgVFbnRyeRIOCgJpZBgBIAEoCVICaWQSJgoEa2luZBgCIAEoDjISLmNoaXBpbi5FbnRyeS5LaW'
    '5kUgRraW5kEhQKBXRpdGxlGAMgASgJUgV0aXRsZRISCgRkYXRlGAQgASgJUgRkYXRlEhoKCGN1'
    'cnJlbmN5GAUgASgJUghjdXJyZW5jeRIWCgZhbW91bnQYBiABKBJSBmFtb3VudBIfCgtiYXNlX2'
    'Ftb3VudBgHIAEoElIKYmFzZUFtb3VudBIrCgdwYWlkX2J5GAggAygLMhIuY2hpcGluLkFsbG9j'
    'YXRpb25SBnBhaWRCeRI4Cg1iZW5lZmljaWFyaWVzGAkgAygLMhIuY2hpcGluLkFsbG9jYXRpb2'
    '5SDWJlbmVmaWNpYXJpZXMSKQoFc3BsaXQYCiABKA4yEy5jaGlwaW4uRW50cnkuU3BsaXRSBXNw'
    'bGl0EiYKDWV4Y2hhbmdlX3JhdGUYCyABKAk6ATFSDGV4Y2hhbmdlUmF0ZRIaCghjYXRlZ29yeR'
    'gMIAEoCVIIY2F0ZWdvcnkSEgoEbm90ZRgNIAEoCVIEbm90ZRIdCgpjcmVhdGVkX2F0GA4gASgJ'
    'UgljcmVhdGVkQXQiIAoES2luZBILCgdFWFBFTlNFEAASCwoHUEFZTUVOVBABIiAKBVNwbGl0Eg'
    'oKBlNIQVJFUxAAEgsKB0FNT1VOVFMQAQ==');

@$core.Deprecated('Use groupDescriptor instead')
const Group$json = {
  '1': 'Group',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'members',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.chipin.Person',
      '10': 'members'
    },
    {
      '1': 'entries',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.chipin.Entry',
      '10': 'entries'
    },
    {'1': 'categories', '3': 5, '4': 3, '5': 9, '10': 'categories'},
    {'1': 'is_example', '3': 6, '4': 1, '5': 8, '10': 'isExample'},
    {'1': 'photo_png', '3': 7, '4': 1, '5': 12, '10': 'photoPng'},
  ],
};

/// Descriptor for `Group`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List groupDescriptor = $convert.base64Decode(
    'CgVHcm91cBISCgRuYW1lGAEgASgJUgRuYW1lEhoKCGN1cnJlbmN5GAIgASgJUghjdXJyZW5jeR'
    'IoCgdtZW1iZXJzGAMgAygLMg4uY2hpcGluLlBlcnNvblIHbWVtYmVycxInCgdlbnRyaWVzGAQg'
    'AygLMg0uY2hpcGluLkVudHJ5UgdlbnRyaWVzEh4KCmNhdGVnb3JpZXMYBSADKAlSCmNhdGVnb3'
    'JpZXMSHQoKaXNfZXhhbXBsZRgGIAEoCFIJaXNFeGFtcGxlEhsKCXBob3RvX3BuZxgHIAEoDFII'
    'cGhvdG9Qbmc=');

@$core.Deprecated('Use stringListDescriptor instead')
const StringList$json = {
  '1': 'StringList',
  '2': [
    {'1': 'values', '3': 1, '4': 3, '5': 9, '10': 'values'},
  ],
};

/// Descriptor for `StringList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stringListDescriptor =
    $convert.base64Decode('CgpTdHJpbmdMaXN0EhYKBnZhbHVlcxgBIAMoCVIGdmFsdWVz');

@$core.Deprecated('Use memberChangesDescriptor instead')
const MemberChanges$json = {
  '1': 'MemberChanges',
  '2': [
    {
      '1': 'upsert',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.chipin.Person',
      '10': 'upsert'
    },
    {'1': 'remove', '3': 2, '4': 3, '5': 9, '10': 'remove'},
    {
      '1': 'order',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.chipin.StringList',
      '10': 'order'
    },
  ],
};

/// Descriptor for `MemberChanges`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List memberChangesDescriptor = $convert.base64Decode(
    'Cg1NZW1iZXJDaGFuZ2VzEiYKBnVwc2VydBgBIAMoCzIOLmNoaXBpbi5QZXJzb25SBnVwc2VydB'
    'IWCgZyZW1vdmUYAiADKAlSBnJlbW92ZRIoCgVvcmRlchgDIAEoCzISLmNoaXBpbi5TdHJpbmdM'
    'aXN0UgVvcmRlcg==');

@$core.Deprecated('Use entryChangesDescriptor instead')
const EntryChanges$json = {
  '1': 'EntryChanges',
  '2': [
    {
      '1': 'upsert',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.chipin.Entry',
      '10': 'upsert'
    },
    {'1': 'remove', '3': 2, '4': 3, '5': 9, '10': 'remove'},
    {
      '1': 'order',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.chipin.StringList',
      '10': 'order'
    },
  ],
};

/// Descriptor for `EntryChanges`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List entryChangesDescriptor = $convert.base64Decode(
    'CgxFbnRyeUNoYW5nZXMSJQoGdXBzZXJ0GAEgAygLMg0uY2hpcGluLkVudHJ5UgZ1cHNlcnQSFg'
    'oGcmVtb3ZlGAIgAygJUgZyZW1vdmUSKAoFb3JkZXIYAyABKAsyEi5jaGlwaW4uU3RyaW5nTGlz'
    'dFIFb3JkZXI=');

@$core.Deprecated('Use groupPatchDescriptor instead')
const GroupPatch$json = {
  '1': 'GroupPatch',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'photo_png', '3': 3, '4': 1, '5': 12, '9': 0, '10': 'photoPng'},
    {'1': 'remove_photo', '3': 7, '4': 1, '5': 8, '9': 0, '10': 'removePhoto'},
    {
      '1': 'categories',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.chipin.StringList',
      '10': 'categories'
    },
    {
      '1': 'members',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.chipin.MemberChanges',
      '10': 'members'
    },
    {
      '1': 'entries',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.chipin.EntryChanges',
      '10': 'entries'
    },
  ],
  '8': [
    {'1': 'photo_change'},
  ],
};

/// Descriptor for `GroupPatch`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List groupPatchDescriptor = $convert.base64Decode(
    'CgpHcm91cFBhdGNoEhIKBG5hbWUYASABKAlSBG5hbWUSGgoIY3VycmVuY3kYAiABKAlSCGN1cn'
    'JlbmN5Eh0KCXBob3RvX3BuZxgDIAEoDEgAUghwaG90b1BuZxIjCgxyZW1vdmVfcGhvdG8YByAB'
    'KAhIAFILcmVtb3ZlUGhvdG8SMgoKY2F0ZWdvcmllcxgEIAEoCzISLmNoaXBpbi5TdHJpbmdMaX'
    'N0UgpjYXRlZ29yaWVzEi8KB21lbWJlcnMYBSABKAsyFS5jaGlwaW4uTWVtYmVyQ2hhbmdlc1IH'
    'bWVtYmVycxIuCgdlbnRyaWVzGAYgASgLMhQuY2hpcGluLkVudHJ5Q2hhbmdlc1IHZW50cmllc0'
    'IOCgxwaG90b19jaGFuZ2U=');

@$core.Deprecated('Use revisionDescriptor instead')
const Revision$json = {
  '1': 'Revision',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'recorded_at', '3': 2, '4': 1, '5': 9, '10': 'recordedAt'},
    {'1': 'details', '3': 3, '4': 3, '5': 9, '10': 'details'},
    {'1': 'payments', '3': 4, '4': 1, '5': 8, '10': 'payments'},
    {'1': 'archived', '3': 5, '4': 1, '5': 8, '10': 'archived'},
    {'1': 'restore_before', '3': 6, '4': 1, '5': 13, '10': 'restoreBefore'},
    {
      '1': 'start',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.chipin.Group',
      '9': 0,
      '10': 'start'
    },
    {
      '1': 'patch',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.chipin.GroupPatch',
      '9': 0,
      '10': 'patch'
    },
  ],
  '8': [
    {'1': 'change'},
  ],
};

/// Descriptor for `Revision`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List revisionDescriptor = $convert.base64Decode(
    'CghSZXZpc2lvbhIUCgV0aXRsZRgBIAEoCVIFdGl0bGUSHwoLcmVjb3JkZWRfYXQYAiABKAlSCn'
    'JlY29yZGVkQXQSGAoHZGV0YWlscxgDIAMoCVIHZGV0YWlscxIaCghwYXltZW50cxgEIAEoCFII'
    'cGF5bWVudHMSGgoIYXJjaGl2ZWQYBSABKAhSCGFyY2hpdmVkEiUKDnJlc3RvcmVfYmVmb3JlGA'
    'YgASgNUg1yZXN0b3JlQmVmb3JlEiUKBXN0YXJ0GAcgASgLMg0uY2hpcGluLkdyb3VwSABSBXN0'
    'YXJ0EioKBXBhdGNoGAggASgLMhIuY2hpcGluLkdyb3VwUGF0Y2hIAFIFcGF0Y2hCCAoGY2hhbm'
    'dl');

@$core.Deprecated('Use groupHistoryDescriptor instead')
const GroupHistory$json = {
  '1': 'GroupHistory',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'revisions',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.chipin.Revision',
      '10': 'revisions'
    },
  ],
};

/// Descriptor for `GroupHistory`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List groupHistoryDescriptor = $convert.base64Decode(
    'CgxHcm91cEhpc3RvcnkSDgoCaWQYASABKAlSAmlkEi4KCXJldmlzaW9ucxgCIAMoCzIQLmNoaX'
    'Bpbi5SZXZpc2lvblIJcmV2aXNpb25z');

@$core.Deprecated('Use navigationDescriptor instead')
const Navigation$json = {
  '1': 'Navigation',
  '2': [
    {'1': 'active_id', '3': 1, '4': 1, '5': 9, '10': 'activeId'},
    {
      '1': 'order',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.chipin.StringList',
      '10': 'order'
    },
  ],
};

/// Descriptor for `Navigation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List navigationDescriptor = $convert.base64Decode(
    'CgpOYXZpZ2F0aW9uEhsKCWFjdGl2ZV9pZBgBIAEoCVIIYWN0aXZlSWQSKAoFb3JkZXIYAiABKA'
    'syEi5jaGlwaW4uU3RyaW5nTGlzdFIFb3JkZXI=');

@$core.Deprecated('Use journalEventDescriptor instead')
const JournalEvent$json = {
  '1': 'JournalEvent',
  '2': [
    {
      '1': 'group',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.chipin.GroupHistory',
      '9': 0,
      '10': 'group'
    },
    {
      '1': 'navigation',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.chipin.Navigation',
      '9': 0,
      '10': 'navigation'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `JournalEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List journalEventDescriptor = $convert.base64Decode(
    'CgxKb3VybmFsRXZlbnQSLAoFZ3JvdXAYASABKAsyFC5jaGlwaW4uR3JvdXBIaXN0b3J5SABSBW'
    'dyb3VwEjQKCm5hdmlnYXRpb24YAiABKAsyEi5jaGlwaW4uTmF2aWdhdGlvbkgAUgpuYXZpZ2F0'
    'aW9uQgcKBWV2ZW50');
