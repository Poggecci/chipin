String? readLocal(String key) => null;

void writeLocal(String key, String value) {}

void Function() watchLocal(String key, VoidCallback onChanged) => () {};

typedef VoidCallback = void Function();
