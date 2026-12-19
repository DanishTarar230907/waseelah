import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/common_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../sectors/presentation/providers/sector_providers.dart';
import '../../domain/entities/request_enums.dart';
import '../../domain/entities/request_filter.dart';
import '../providers/request_providers.dart';
import '../widgets/request_card.dart';
import '../widgets/request_labels.dart';

/// Live, filterable list of requests. With [mine] only the signed-in candidate's own requests are shown.
class RequestsFeedPage extends ConsumerStatefulWidget {
  const RequestsFeedPage({super.key, this.mine = false});
  final bool mine;
  @override
  ConsumerState<RequestsFeedPage> createState() => _RequestsFeedPageState();
}

class _RequestsFeedPageState extends ConsumerState<RequestsFeedPage> {
  @override
  void initState() {
    super.initState();
    if (widget.mine) {
      final uid = ref.read(sessionProvider).value?.id;
      Future.microtask(() => ref.read(requestFilterProvider.notifier).set(RequestFilter(candidateId: uid)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(requestFilterProvider);
    final feed = ref.watch(requestFeedProvider);
    final role = ref.watch(sessionProvider).value?.role;
    final sectors = ref.watch(sectorsProvider).value ?? const [];

    void update(RequestFilter f) => ref.read(requestFilterProvider.notifier).set(f);

    return Scaffold(
      appBar: AppBar(title: Text(widget.mine ? l.myRequests : l.requestsTitle)),
      floatingActionButton: role == UserRole.candidate ? FloatingActionButton.extended(onPressed: () => context.push('/requests/new'), icon: const Icon(Icons.add), label: Text(l.newRequest)) : null,
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(children: [
            _Filter<RequestType>(
              label: l.filterType,
              value: filter.type,
              options: RequestType.values,
              text: (v) => typeLabel(l, v),
              allLabel: l.filterAll,
              onChanged: (v) => update(v == null ? filter.copyWith(clearType: true) : filter.copyWith(type: v)),
            ),
            _Filter<RequestStatus>(
              label: l.filterStatus,
              value: filter.status,
              options: RequestStatus.values,
              text: (v) => statusLabel(l, v),
              allLabel: l.filterAll,
              onChanged: (v) => update(v == null ? filter.copyWith(clearStatus: true) : filter.copyWith(status: v)),
            ),
            _Filter<Urgency>(
              label: l.filterUrgency,
              value: filter.urgency,
              options: Urgency.values,
              text: (v) => urgencyLabel(l, v),
              allLabel: l.filterAll,
              onChanged: (v) => update(v == null ? filter.copyWith(clearUrgency: true) : filter.copyWith(urgency: v)),
            ),
            _Filter<String>(
              label: l.sectorLabel,
              value: filter.sectorId,
              options: [for (final s in sectors) s.id],
              text: (id) => sectors.firstWhere((s) => s.id == id).code,
              allLabel: l.filterAll,
              onChanged: (v) => update(v == null ? filter.copyWith(clearSector: true) : filter.copyWith(sectorId: v)),
            ),
            if (!filter.isEmpty) TextButton(onPressed: () => ref.read(requestFilterProvider.notifier).clear(), child: Text(l.clearFilters)),
          ]),
        ),
        Expanded(
          child: feed.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(requestFeedProvider)),
            data: (items) => items.isEmpty
                ? EmptyView(message: l.feedEmpty)
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(requestFeedProvider),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: items.length,
                      itemBuilder: (_, i) => RequestCard(request: items[i], onTap: () => context.push('/requests/${items[i].id}')),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class _Filter<T> extends StatelessWidget {
  const _Filter({required this.label, required this.value, required this.options, required this.text, required this.allLabel, required this.onChanged});
  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) text;
  final String allLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: PopupMenuButton<T?>(
          onSelected: onChanged,
          itemBuilder: (_) => [
            PopupMenuItem<T?>(value: null, child: Text(allLabel)),
            for (final o in options) PopupMenuItem<T?>(value: o, child: Text(text(o))),
          ],
          child: Chip(
            label: Text('$label: ${value == null ? allLabel : text(value as T)}'),
            avatar: const Icon(Icons.filter_list, size: 18),
          ),
        ),
      );
}
