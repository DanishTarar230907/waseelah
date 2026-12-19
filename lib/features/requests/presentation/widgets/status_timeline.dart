import 'package:flutter/material.dart';

import '../../../../core/storage/photo_storage.dart';
import '../../../../core/utils/format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/delivery_request.dart';
import 'request_labels.dart';
import 'storage_image.dart';

/// Vertical history of a request, oldest first.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.events});
  final List<DeliveryEvent> events;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(children: [
      for (var i = 0; i < events.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 28,
              child: Column(children: [
                Container(margin: const EdgeInsets.only(top: 4), width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: statusColor(events[i].toStatus))),
                if (i < events.length - 1) Expanded(child: Container(width: 2, color: theme.dividerColor)),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18, left: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(events[i].fromStatus == null ? l.eventCreated : statusLabel(l, events[i].toStatus), style: theme.textTheme.titleSmall),
                  Text(formatDateTime(events[i].createdAt), style: theme.textTheme.bodySmall),
                  if (events[i].note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(events[i].note)),
                  if (events[i].proofPath != null) ...[
                    const SizedBox(height: 6),
                    Text(l.proofAttached, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    StorageImage(bucket: PhotoBucket.proof, path: events[i].proofPath!, height: 140),
                  ],
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }
}
