import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;

import 'app_ui.dart';
import 'group_report_download_stub.dart'
    if (dart.library.js_interop) 'group_report_download_web.dart';
import 'ledger.dart';

part 'group_report_summary.dart';
part 'group_report_expenditure.dart';

Future<void> openGroupSummary(BuildContext context, ExpenseGroup group) async {
  await chipPush<void>(context, _SummaryPage(group: group));
}

Future<void> openExpenditure(BuildContext context, ExpenseGroup group) async {
  await chipPush<void>(context, _ExpenditurePage(group: group));
}

class _ReportHeader extends StatelessWidget implements PreferredSizeWidget {
  const _ReportHeader({
    required this.labels,
    required this.selected,
    required this.onSelected,
    required this.action,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget action;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => Material(
    color: chipAccent,
    child: SizedBox(
      height: 56,
      child: Row(
        children: [
          IconTheme(
            data: const IconThemeData(color: Colors.white),
            child: ChipHeaderIcon(
              icon: Icons.arrow_back,
              label: 'Back',
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    for (final (index, label) in labels.indexed)
                      Semantics(
                        selected: index == selected,
                        child: TextButton(
                          onPressed: () => onSelected(index),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: Colors.white,
                            backgroundColor: index == selected
                                ? Colors.white.withValues(alpha: .17)
                                : Colors.transparent,
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          child: Text(label),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconTheme(
            data: const IconThemeData(color: Colors.white),
            child: action,
          ),
        ],
      ),
    ),
  );
}

Future<void> _reportUnavailable(
  BuildContext context,
  String feature,
) => chipNotice(
  context,
  '$feature is available through Splid Plus on Android. ChipIn does not support purchases.',
  title: 'Splid Plus',
);
