import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/request_enums.dart';

String typeLabel(AppLocalizations l, RequestType t) => switch (t) { RequestType.food => l.typeFood, RequestType.clothes => l.typeClothes, RequestType.ration => l.typeRation };

IconData typeIcon(RequestType t) => switch (t) { RequestType.food => Icons.restaurant, RequestType.clothes => Icons.checkroom, RequestType.ration => Icons.shopping_basket };

String urgencyLabel(AppLocalizations l, Urgency u) => switch (u) { Urgency.low => l.urgencyLow, Urgency.normal => l.urgencyNormal, Urgency.high => l.urgencyHigh, Urgency.critical => l.urgencyCritical };

Color urgencyColor(Urgency u) => switch (u) { Urgency.low => Colors.blueGrey, Urgency.normal => AppColors.teal, Urgency.high => Colors.orange.shade800, Urgency.critical => Colors.red.shade700 };

String statusLabel(AppLocalizations l, RequestStatus s) => switch (s) {
      RequestStatus.open => l.statusOpen,
      RequestStatus.offered => l.statusOffered,
      RequestStatus.accepted => l.statusAccepted,
      RequestStatus.outForDelivery => l.statusOutForDelivery,
      RequestStatus.received => l.statusReceived,
      RequestStatus.distributed => l.statusDistributed,
      RequestStatus.closed => l.statusClosed,
      RequestStatus.cancelled => l.statusCancelled,
      RequestStatus.expired => l.statusExpired,
    };

Color statusColor(RequestStatus s) => switch (s) {
      RequestStatus.open => AppColors.teal,
      RequestStatus.offered || RequestStatus.accepted => Colors.indigo,
      RequestStatus.outForDelivery => Colors.orange.shade800,
      RequestStatus.received || RequestStatus.distributed || RequestStatus.closed => AppColors.green,
      RequestStatus.cancelled || RequestStatus.expired => Colors.grey.shade600,
    };

String actionLabel(AppLocalizations l, RequestStatus to) => switch (to) {
      RequestStatus.outForDelivery => l.actionDispatch,
      RequestStatus.received => l.actionReceived,
      RequestStatus.distributed => l.actionDistributed,
      RequestStatus.closed => l.actionClosed,
      RequestStatus.cancelled => l.actionCancelled,
      RequestStatus.expired => l.actionExpired,
      _ => statusLabel(l, to),
    };

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.withValues(alpha: 0.5))),
      child: Text(statusLabel(AppLocalizations.of(context), status), style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
