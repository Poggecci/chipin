import 'package:web/web.dart' as web;

String? readLocal(String key) => web.window.localStorage.getItem(key);
