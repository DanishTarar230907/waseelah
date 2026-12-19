import 'package:flutter/material.dart';

import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/nearby.dart';
import '../flutter_map_service.dart';

/// Bottom sheet shown when a marker or list row is tapped.
Future<void> showMarkerSheet(BuildContext context, MapMarker marker) {
  final l = AppLocalizations.of(context);
  final color = markerColor(marker.kind);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: color, child: Icon(markerIcon(marker.kind), color: Colors.white)),
            const SizedBox(width: 14),
            Expanded(child: Text(marker.title, style: Theme.of(context).textTheme.titleLarge)),
            if (marker.verified) VerifiedBadge(label: l.verified),
          ]),
          const SizedBox(height: 8),
          Text(marker.subtitle),
          const SizedBox(height: 4),
          Text(l.distanceAway(formatDistance(marker.distanceMeters)), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
          if (marker.details.isNotEmpty) ...[
            const Divider(height: 28),
            for (final e in marker.details.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [SizedBox(width: 110, child: Text(e.key, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(e.value))]),
              ),
          ],
        ]),
      ),
    ),
  );
}
