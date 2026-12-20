import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/report.dart';

/// "Report a problem" bottom sheet for requests, candidates, providers and listings.
Future<void> showReportSheet(BuildContext context, {required ReportTarget target, required String targetId}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom), child: _ReportForm(target: target, targetId: targetId)),
    );

class _ReportForm extends ConsumerStatefulWidget {
  const _ReportForm({required this.target, required this.targetId});
  final ReportTarget target;
  final String targetId;
  @override
  ConsumerState<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ConsumerState<_ReportForm> {
  final _reason = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await ref.read(submitReportProvider)(NewReport(target: widget.target, targetId: widget.targetId, reason: _reason.text));
    if (!mounted) return;
    setState(() => _busy = false);
    result.when(
      success: (_) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reportSent)));
      },
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.reportTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(controller: _reason, key: const Key('report-reason'), maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: l.reportReason)),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: BusyButton(key: const Key('report-send'), label: l.reportSend, busy: _busy, onPressed: _send)),
      ]),
    );
  }
}
