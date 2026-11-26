import 'dart:typed_data';

import 'group_journal.dart';

Future<GroupJournal> openJournal() async => MemoryGroupJournal();

final class MemoryGroupJournal implements GroupJournal {
  final _rows = <JournalRow>[];
  final _listeners = <void Function()>{};

  @override
  Future<List<JournalRow>> readAfter(int sequence) async =>
      _rows.skip(sequence).toList();

  @override
  Future<int?> append(int expectedSequence, Uint8List data) async {
    if (expectedSequence != _rows.length) return null;
    _rows.add((sequence: expectedSequence + 1, data: data));
    for (final listener in _listeners.toList()) {
      listener();
    }
    return expectedSequence + 1;
  }

  @override
  void Function() watch(void Function() onAppend) {
    _listeners.add(onAppend);
    return () => _listeners.remove(onAppend);
  }

  @override
  void close() {}
}
