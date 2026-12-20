import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/storage/photo_storage.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/expiry_countdown.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/request_enums.dart';
import '../../domain/entities/request_state_machine.dart';
import '../../../offers/presentation/widgets/offers_section.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/presentation/widgets/report_sheet.dart';
import '../providers/request_providers.dart';
import '../widgets/request_labels.dart';
import '../widgets/status_timeline.dart';
import '../widgets/storage_image.dart';

class RequestDetailPage extends ConsumerWidget {
  const RequestDetailPage({super.key, required this.requestId});
  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final request = ref.watch(requestDetailProvider(requestId));
    return Scaffold(
      appBar: AppBar(title: Text(l.detailsTitle), actions: [IconButton(tooltip: l.reportAction, icon: const Icon(Icons.flag_outlined), onPressed: () => showReportSheet(context, target: ReportTarget.request, targetId: requestId))]),
      body: request.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(requestDetailProvider(requestId))),
        data: (r) => r == null ? EmptyView(message: l.requestNotFound) : _Body(request: r),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.request});
  final DeliveryRequest request;

  Future<void> _run(BuildContext context, WidgetRef ref, RequestAction action) async {
    final l = AppLocalizations.of(context);
    Uint8List? proof;
    if (action.requiresProof) {
      proof = await ref.read(photoPickerProvider).pick(camera: true);
      if (proof == null) return;
    }
    if (action.destructive && context.mounted) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(actionLabel(l, action.to)),
          content: Text(l.confirmAction),
          actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.keep)), FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(actionLabel(l, action.to)))],
        ),
      );
      if (ok != true) return;
    }
    final result = await ref.read(advanceRequestControllerProvider.notifier).advance(request, action.to, proofBytes: proof);
    if (!context.mounted) return;
    result.when(
      success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.requestUpdated))),
      failure: (f) => showFailure(context, f),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(sessionProvider).value;
    final events = ref.watch(requestEventsProvider(request.id));
    final busy = ref.watch(advanceRequestControllerProvider).isLoading;

    final actor = profile == null
        ? RequestActor.other
        : RequestStateMachine.actorFor(userId: profile.id, role: profile.role, candidateId: request.candidateId, acceptedProviderId: request.acceptedProviderId);
    final actions = RequestStateMachine.actionsFor(request.status, actor);

    return ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [
        Icon(typeIcon(request.type), color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(request.title, style: theme.textTheme.headlineSmall)),
        StatusChip(status: request.status),
      ]),
      const SizedBox(height: 16),
      if (request.photoPath != null) ...[StorageImage(bucket: PhotoBucket.request, path: request.photoPath!), const SizedBox(height: 16)],
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Row(l.filterType, typeLabel(l, request.type)),
            _Row(l.fieldQuantity, '${request.quantity}'),
            _Row(l.filterUrgency, urgencyLabel(l, request.urgency)),
            _Row(l.sectorLabel, request.sectorCode),
            _Row(l.requestedBy, request.candidateName),
            _Row(l.expiresOn, formatDateTime(request.expiresAt)),
            if (!RequestStateMachine.isTerminal(request.status) && request.status.index <= RequestStatus.offered.index) Padding(padding: const EdgeInsets.only(top: 4), child: ExpiryCountdown(expiresAt: request.expiresAt)),
            if (request.note.isNotEmpty) ...[const Divider(height: 24), Text(request.note)],
          ]),
        ),
      ),
      const SizedBox(height: 20),
      if (actions.isNotEmpty)
        Wrap(spacing: 12, runSpacing: 8, children: [
          for (final a in actions)
            a.destructive
                ? OutlinedButton(onPressed: busy ? null : () => _run(context, ref, a), child: Text(actionLabel(l, a.to)))
                : FilledButton.icon(onPressed: busy ? null : () => _run(context, ref, a), icon: Icon(a.requiresProof ? Icons.photo_camera_outlined : Icons.check), label: Text(a.requiresProof ? l.takeProof : actionLabel(l, a.to))),
        ])
      else if (!RequestStateMachine.isTerminal(request.status))
        Text(l.noActions, style: theme.textTheme.bodySmall),
      if (actions.any((a) => a.requiresProof)) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.proofNeeded, style: theme.textTheme.bodySmall)),
      OffersSection(request: request),
      const SizedBox(height: 24),
      Text(l.timelineTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: 12),
      events.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(requestEventsProvider(request.id))),
        data: (list) => StatusTimeline(events: list),
      ),
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(value))]),
      );
}
