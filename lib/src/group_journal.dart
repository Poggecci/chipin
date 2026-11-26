import 'dart:typed_data';

import 'group_journal_memory.dart'
    if (dart.library.js_interop) 'group_journal_web.dart'
    as platform;

typedef JournalRow = ({int sequence, Uint8List data});

/// A single ordered stream. A write succeeds only against the latest sequence.
abstract interface class GroupJournal {
  static Future<GroupJournal> open() => platform.openJournal();

  Future<List<JournalRow>> readAfter(int sequence);
  Future<int?> append(int expectedSequence, Uint8List data);
  void Function() watch(void Function() onAppend);
  void close();
}
