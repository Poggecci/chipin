import 'package:feedback_plus/feedback_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_ui.dart';
import 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart';

const _recipient = 'alejandro.cruzado@upr.edu';
const _subject = 'ChipIn feedback';

void openFeedback(BuildContext context) {
  final controller = BetterFeedback.of(context);
  controller.show((feedback) {
    if (context.mounted && controller.isVisible) {
      _reviewFeedback(context, feedback);
    }
  });
}

Future<void> _reviewFeedback(BuildContext context, UserFeedback feedback) {
  final message = feedback.text.trim();
  final body = message.replaceAll(RegExp(r'\r\n?|\n'), '\r\n');
  final email = Uri(
    scheme: 'mailto',
    path: _recipient,
    query:
        'subject=${Uri.encodeComponent(_subject)}'
        '&body=${Uri.encodeComponent(body)}',
  );

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Email feedback'),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SelectableText(_recipient),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 12),
            SelectableText(message),
          ],
          const SizedBox(height: 16),
          Image.memory(feedback.screenshot, height: 144, fit: BoxFit.contain),
          const SizedBox(height: 8),
          const Text('Download the screenshot if you want to attach it.'),
          TextButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Download screenshot'),
            onPressed: () async {
              try {
                await saveFile(
                  feedback.screenshot,
                  'chipin-feedback.png',
                  mimeType: 'image/png',
                  share: false,
                );
              } catch (_) {
                if (context.mounted) {
                  await chipNotice(
                    context,
                    'Could not download the screenshot.',
                  );
                }
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () async {
            try {
              if (await launchUrl(email, webOnlyWindowName: '_self')) return;
            } catch (_) {
              // A mail app may not be configured.
            }
            if (context.mounted) {
              await chipNotice(
                context,
                'Could not open your email app. You can copy the address and message from this draft.',
              );
            }
          },
          child: const Text('Open email'),
        ),
      ],
    ),
  );
}
