import 'dart:js_interop';

import 'package:web/web.dart' as web;

String? readLocal(String key) => web.window.localStorage.getItem(key);

void writeLocal(String key, String value) =>
    web.window.localStorage.setItem(key, value);

void Function() watchLocal(String key, void Function() onChanged) {
  final listener = (web.StorageEvent event) {
    if (event.key == key || event.key == null) onChanged();
  }.toJS;
  web.window.addEventListener('storage', listener);
  return () => web.window.removeEventListener('storage', listener);
}
