import 'dart:convert';

import 'group_journal_memory.dart'
    if (dart.library.js_interop) 'group_journal_web.dart'
    as platform;

const legacyGroupKey = 'chipin.ledger.v1';
String legacyCategoriesKey(String groupId) =>
    'chipin.custom-categories.$groupId.v1';

typedef JournalRow = ({int sequence, String data});

/// A single ordered stream. A write succeeds only against the latest sequence.
abstract interface class GroupJournal {
  static Future<GroupJournal> open() => platform.openJournal();

  Future<List<JournalRow>> readAfter(int sequence);
  Future<int?> append(int expectedSequence, String data);
  void Function() watch(void Function() onAppend);
  void close();
}

Map<String, dynamic>? readLegacyGroups(String? Function(String) read) {
  final saved = read(legacyGroupKey);
  if (saved == null) return null;
  final legacy = jsonDecode(saved) as Map<String, dynamic>;
  for (final group in (legacy['groups'] as List? ?? []).cast<Map>()) {
    final categories = read(legacyCategoriesKey(group['id'] as String));
    if (categories == null) continue;
    try {
      group['categories'] = (jsonDecode(categories) as List)
          .cast<String>()
          .toList();
    } on FormatException {
      // The independent category cache can be damaged while the ledger is valid.
    } on TypeError {
      // Preserve the ledger if the old cache has an unexpected shape.
    }
  }
  return legacy;
}
