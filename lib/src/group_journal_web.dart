import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'group_journal.dart';

const _databaseName = 'chipin.ledger';
const _events = 'events';

Future<GroupJournal> openJournal() async {
  final request = web.window.indexedDB.open(_databaseName, 1);
  request.onupgradeneeded = ((web.Event _) {
    (request.result as web.IDBDatabase).createObjectStore(_events);
  }).toJS;
  final opening = _result(request);
  final database = await opening as web.IDBDatabase;
  return _BrowserJournal(database);
}

Future<JSAny?> _result(web.IDBRequest request) {
  final result = Completer<JSAny?>();
  request.onsuccess = ((web.Event _) => result.complete(request.result)).toJS;
  request.onerror = ((web.Event _) {
    result.completeError(Exception(request.error?.message));
  }).toJS;
  return result.future;
}

final class _BrowserJournal implements GroupJournal {
  _BrowserJournal(this._database);

  final web.IDBDatabase _database;
  final _channel = web.BroadcastChannel(_databaseName);

  @override
  Future<List<JournalRow>> readAfter(int sequence) async {
    final events = _database.transaction(_events.toJS).objectStore(_events);
    final request = events.getAll(
      web.IDBKeyRange.lowerBound(sequence.toJS, true),
    );
    final values = (await _result(request) as JSArray<JSUint8Array>).toDart;
    return [
      for (final (index, value) in values.indexed)
        (sequence: sequence + index + 1, data: value.toDart),
    ];
  }

  @override
  Future<int?> append(int expectedSequence, Uint8List data) async {
    final transaction = _database.transaction(_events.toJS, 'readwrite');
    final events = transaction.objectStore(_events);
    final latest = events.openKeyCursor(null, 'prev');
    final committed = Completer<int?>();
    int? sequence;
    transaction.onabort = ((web.Event _) {
      committed.completeError(Exception(transaction.error?.message));
    }).toJS;
    transaction.oncomplete = ((web.Event _) {
      committed.complete(sequence);
    }).toJS;
    latest.onsuccess = ((web.Event _) {
      final cursor = latest.result as web.IDBCursor?;
      final key = (cursor?.key as JSNumber?)?.toDartInt ?? 0;
      if (key == expectedSequence) {
        sequence = key + 1;
        // Queue the add in the request callback while the transaction is active.
        events.add(data.toJS, sequence!.toJS);
      }
    }).toJS;
    final written = await committed.future;
    if (written != null) _channel.postMessage(written.toJS);
    return written;
  }

  @override
  void Function() watch(void Function() onAppend) {
    final listener = ((web.Event _) => onAppend()).toJS;
    _channel.addEventListener('message', listener);
    web.window.addEventListener('focus', listener);
    return () {
      _channel.removeEventListener('message', listener);
      web.window.removeEventListener('focus', listener);
    };
  }

  @override
  void close() {
    _channel.close();
    _database.close();
  }
}
