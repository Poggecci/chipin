import 'dart:convert';
import 'dart:typed_data';

import 'group_revision.dart';
import 'ledger.dart';
import 'proto/ledger.pb.dart';

const _header = 'ChipIn group\n';
const maxGroupFileBytes = 32 * 1024 * 1024;

// A text attachment works with more native share sheets than a custom MIME type.
Uint8List encodeGroupFile(GroupHistory group) {
  final data = group.writeToBuffer();
  if (_header.length + 4 * ((data.length + 2) ~/ 3) > maxGroupFileBytes) {
    throw const FormatException('This group is too large to export.');
  }
  return ascii.encode('$_header${base64Encode(data)}');
}

GroupHistory decodeGroupFile(Uint8List file) {
  if (file.length > maxGroupFileBytes) {
    throw const FormatException('This group file is too large.');
  }
  final text = ascii.decode(file).replaceFirst('\r\n', '\n');
  if (!text.startsWith(_header)) {
    throw const FormatException('Choose a ChipIn group file.');
  }
  return GroupHistory.fromBuffer(
    base64Decode(text.substring(_header.length).trim()),
  );
}

void validateGroupHistory(GroupHistory history) {
  if (history.id.isEmpty ||
      history.revisions.isEmpty ||
      !history.revisions.first.hasStart()) {
    throw const FormatException('The group file has no starting group.');
  }
  final state = GroupRevision(
    1,
    history.revisions.first,
  ).startGroup(history.id);
  _validateGroup(state.group);
  for (final (index, data) in history.revisions.indexed) {
    if (index > 0 && data.hasStart() ||
        data.hasRestoreBefore() &&
            (data.restoreBefore == 0 || data.restoreBefore > index)) {
      throw const FormatException('Invalid group history.');
    }
    final revision = GroupRevision(index + 1, data);
    // Parse the timestamp before committing so the history screen can render it.
    revision.recordedAt;
    if (index > 0 && data.hasPatch()) {
      revision.applyTo(state);
      _validateGroup(state.group);
    }
  }
}

void _validateGroup(ExpenseGroup group) {
  final currency = RegExp(r'^[A-Z]{3}$');
  final members = group.members.map((member) => member.id).toSet();
  final entries = group.entries.map((entry) => entry.id).toSet();
  if (group.name.trim().isEmpty ||
      !currency.hasMatch(group.currency) ||
      members.length != group.members.length ||
      members.contains('') ||
      entries.length != group.entries.length ||
      entries.contains('') ||
      group.entries.any(
        (entry) =>
            !currency.hasMatch(entry.currency) ||
            !entry.paidBy.keys.every(members.contains) ||
            !entry.beneficiaries.keys.every(members.contains),
      )) {
    throw const FormatException('The group file contains invalid ledger data.');
  }
}
