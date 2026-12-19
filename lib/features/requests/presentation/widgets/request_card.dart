import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/expiry_countdown.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/delivery_request.dart';
import '../../domain/entities/request_enums.dart';
import 'request_labels.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request, required this.onTap});
  final DeliveryRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(typeIcon(request.type), size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(request.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
              StatusChip(status: request.status),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('${typeLabel(l, request.type)} · ${l.quantityShort} ${request.quantity}', style: theme.textTheme.bodySmall),
              Text('${l.sectorLabel} ${request.sectorCode}', style: theme.textTheme.bodySmall),
              Text(urgencyLabel(l, request.urgency), style: TextStyle(color: urgencyColor(request.urgency), fontSize: 12, fontWeight: FontWeight.w600)),
              Text(formatDateTime(request.createdAt), style: theme.textTheme.bodySmall),
              if (request.status == RequestStatus.open || request.status == RequestStatus.offered) ExpiryCountdown(expiresAt: request.expiresAt),
            ]),
          ]),
        ),
      ),
    );
  }
}
