import '../../../../core/utils/format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/labels.dart';
import '../../domain/entities/nearby.dart';
import '../providers/location_providers.dart';

/// Turns search results into map-library-independent markers (also used for the list rows).
List<MapMarker> markersFor(AppLocalizations l, NearbyData data) => [
      for (final c in data.candidates)
        MapMarker(id: c.userId, kind: MarkerKind.candidate, point: c.point, title: c.fullName, subtitle: '${l.sectorLabel} ${c.sectorCode}', distanceMeters: c.distanceMeters, verified: true),
      for (final r in data.requests)
        MapMarker(
          id: r.id,
          kind: MarkerKind.request,
          point: r.point,
          title: r.title,
          subtitle: '${humanize(r.type.name)} · ${r.quantity}',
          distanceMeters: r.distanceMeters,
          details: {l.quantityLabel: '${r.quantity}', l.statusLabel: humanize(r.status.name), l.urgencyLabel: humanize(r.urgency.name), l.sectorLabel: r.sectorCode},
        ),
      for (final p in data.providers)
        MapMarker(id: p.userId, kind: MarkerKind.provider, point: p.point, title: p.orgName, subtitle: providerTypeLabel(l, p.type), distanceMeters: p.distanceMeters, verified: true),
    ];
