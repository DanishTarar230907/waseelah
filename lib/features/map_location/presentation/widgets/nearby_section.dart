import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/composition_root.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/nearby.dart';
import '../flutter_map_service.dart';
import '../providers/location_providers.dart';
import 'marker_mapper.dart';
import 'marker_sheet.dart';

/// "Near you": map + radius + search + lists of candidates, requests and providers around the user.
class NearbySection extends ConsumerStatefulWidget {
  const NearbySection({super.key});
  @override
  ConsumerState<NearbySection> createState() => _NearbySectionState();
}

class _NearbySectionState extends ConsumerState<NearbySection> {
  static const _radii = [1.0, 3.0, 5.0, 10.0, 20.0];
  String _search = '';
  MarkerKind _tab = MarkerKind.candidate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final location = ref.watch(userLocationProvider);
    final radius = ref.watch(radiusKmProvider);

    return location.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(userLocationProvider)),
      data: (loc) {
        final query = NearbyQuery(center: loc.point, radiusKm: radius);
        final nearby = ref.watch(nearbyProvider(query));
        final suggestion = ref.watch(sectorSuggestionProvider).value;
        final profileSector = ref.watch(sessionProvider).value?.sectorId;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(l.nearbyTitle, style: Theme.of(context).textTheme.titleLarge)),
            BusyButton(
              busy: loc.locating,
              onPressed: () => ref.read(userLocationProvider.notifier).useDeviceLocation(),
              label: l.useMyLocation,
            ),
          ]),
          const SizedBox(height: 4),
          Text(switch (loc.source) { LocationSource.gps => l.locationFromGps, LocationSource.sector => l.locationFromSector, LocationSource.fallback => l.locationDefault }, style: Theme.of(context).textTheme.bodySmall),
          if (loc.message != null) Text(loc.message!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
          if (suggestion != null && suggestion.sector.id != profileSector) ...[
            const SizedBox(height: 8),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              Text(l.sectorSuggestion(suggestion.sector.code)),
              ActionChip(
                label: Text(l.useThisSector(suggestion.sector.code)),
                onPressed: () async {
                  final result = await ref.read(homeSectorProvider.notifier).save(suggestion.sector.id);
                  if (!context.mounted) return;
                  result.when(
                    success: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.sectorSaved(suggestion.sector.code)))),
                    failure: (f) => showFailure(context, f),
                  );
                },
              ),
            ]),
          ],
          const SizedBox(height: 12),
          Text(l.radiusLabel, style: Theme.of(context).textTheme.labelLarge),
          Wrap(spacing: 8, children: [
            for (final r in _radii)
              ChoiceChip(label: Text(l.kmValue(r.toStringAsFixed(0))), selected: r == radius, onSelected: (_) => ref.read(radiusKmProvider.notifier).set(r)),
          ]),
          const SizedBox(height: 12),
          nearby.when(
            loading: () => const SizedBox(height: 260, child: LoadingView()),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(nearbyProvider(query))),
            data: (data) => _Results(
              l: l,
              center: loc.point,
              data: data,
              search: _search,
              tab: _tab,
              onSearch: (v) => setState(() => _search = v),
              onTab: (k) => setState(() => _tab = k),
            ),
          ),
        ]);
      },
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.l, required this.center, required this.data, required this.search, required this.tab, required this.onSearch, required this.onTab});
  final AppLocalizations l;
  final GeoPoint center;
  final NearbyData data;
  final String search;
  final MarkerKind tab;
  final ValueChanged<String> onSearch;
  final ValueChanged<MarkerKind> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = markersFor(l, data);
    final q = search.trim().toLowerCase();
    final filtered = [for (final m in all) if (q.isEmpty || m.title.toLowerCase().contains(q) || m.subtitle.toLowerCase().contains(q)) m];
    final shown = filtered.where((m) => m.kind == tab).toList()..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    final mapService = ref.watch(mapServiceProvider);

    int count(MarkerKind k) => filtered.where((m) => m.kind == k).length;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 260,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: mapService.buildMap(center: center, markers: filtered, onMarkerTap: (m) => showMarkerSheet(context, m)),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 14, children: [
        for (final k in MarkerKind.values)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(markerIcon(k), size: 16, color: markerColor(k)),
            const SizedBox(width: 4),
            Text(_kindLabel(k), style: Theme.of(context).textTheme.bodySmall),
          ]),
      ]),
      const SizedBox(height: 12),
      TextField(decoration: InputDecoration(hintText: l.searchHint, prefixIcon: const Icon(Icons.search)), onChanged: onSearch),
      const SizedBox(height: 12),
      SegmentedButton<MarkerKind>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: MarkerKind.candidate, label: Text('${l.tabCandidates} (${count(MarkerKind.candidate)})')),
          ButtonSegment(value: MarkerKind.request, label: Text('${l.tabRequests} (${count(MarkerKind.request)})')),
          ButtonSegment(value: MarkerKind.provider, label: Text('${l.tabProviders} (${count(MarkerKind.provider)})')),
        ],
        selected: {tab},
        onSelectionChanged: (s) => onTab(s.first),
      ),
      const SizedBox(height: 8),
      if (shown.isEmpty)
        EmptyView(message: l.noOneNearby)
      else
        for (final m in shown)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(backgroundColor: markerColor(m.kind), child: Icon(markerIcon(m.kind), color: Colors.white, size: 20)),
            title: Text(m.title),
            subtitle: Text(m.subtitle),
            trailing: Text(formatDistance(m.distanceMeters)),
            onTap: () => showMarkerSheet(context, m),
          ),
    ]);
  }

  String _kindLabel(MarkerKind k) => switch (k) { MarkerKind.candidate => l.legendCandidate, MarkerKind.request => l.legendRequest, MarkerKind.provider => l.legendProvider };
}
