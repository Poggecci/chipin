import 'package:material_ui/material_ui.dart';

import 'app_ui.dart';
import 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart';
import 'group_file_picker_stub.dart'
    if (dart.library.js_interop) 'group_file_picker_web.dart';
import 'group_navigation.dart' show showActions;
import 'group_store.dart';
import 'group_transfer.dart';

Future<void> importGroupFile(BuildContext context, GroupStore store) async {
  try {
    final file = await pickGroupFile();
    if (file == null || !context.mounted) return;
    final group = decodeGroupFile(file);
    await store.importGroup(group);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Group imported')));
    }
  } on StateError catch (error) {
    if (context.mounted) await chipNotice(context, error.message);
  } on FormatException catch (error) {
    if (context.mounted) await chipNotice(context, error.message);
  } catch (_) {
    if (context.mounted) {
      await chipNotice(
        context,
        'ChipIn could not import this file. Choose a valid ChipIn group export.',
      );
    }
  }
}

enum _ExportAction { share, download }

Future<void> exportGroupFile(
  BuildContext context,
  GroupStore store,
  String id,
) async {
  final action = await showActions<_ExportAction>(context, const [
    (value: _ExportAction.share, icon: Icons.share, label: 'Share group file'),
    (
      value: _ExportAction.download,
      icon: Icons.download,
      label: 'Download group file',
    ),
  ]);
  if (action == null || !context.mounted) return;
  final group = store.includingArchived(id);
  if (group == null) return;
  try {
    final file = encodeGroupFile(store.exportGroup(id));
    final name = group.name
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '_')
        .trim();
    await saveFile(
      file,
      '${name.isEmpty ? 'Group' : name}.chipin.txt',
      mimeType: 'text/plain',
      share: action == _ExportAction.share,
    );
  } on FormatException catch (error) {
    if (context.mounted) await chipNotice(context, error.message);
  } catch (_) {
    if (context.mounted) {
      await chipNotice(context, 'ChipIn could not export this group.');
    }
  }
}
