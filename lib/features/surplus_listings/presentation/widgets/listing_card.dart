import 'package:flutter/material.dart';

import '../../../../core/storage/photo_storage.dart';
import '../../../../core/widgets/expiry_countdown.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../requests/presentation/widgets/storage_image.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/presentation/widgets/report_sheet.dart';
import '../../domain/entities/surplus_listing.dart';

class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, this.trailing, this.distanceText});
  final SurplusListing listing;
  final Widget? trailing;
  final String? distanceText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final available = listing.isAvailable(DateTime.now());
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (listing.photoPath != null) ...[StorageImage(bucket: PhotoBucket.listing, path: listing.photoPath!, height: 140), const SizedBox(height: 10)],
          Row(children: [
            const Icon(Icons.bakery_dining_outlined),
            const SizedBox(width: 8),
            Expanded(child: Text(listing.productName, style: theme.textTheme.titleMedium)),
            Text('${listing.quantity} ${listing.unit}', style: theme.textTheme.titleSmall),
          ]),
          const SizedBox(height: 6),
          Text(l.listedBy(listing.providerName), style: theme.textTheme.bodySmall),
          if (listing.branchAddress.isNotEmpty) Text(listing.branchAddress, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Row(children: [
            if (available) ExpiryCountdown(expiresAt: listing.expiresAt) else Text(listing.isActive ? l.expiredLabel : l.listingInactive, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w600)),
            if (distanceText != null) ...[const SizedBox(width: 12), Text(distanceText!, style: theme.textTheme.bodySmall)],
            const Spacer(),
            IconButton(tooltip: l.reportAction, icon: const Icon(Icons.flag_outlined, size: 20), onPressed: () => showReportSheet(context, target: ReportTarget.listing, targetId: listing.id)),
            ?trailing,
          ]),
        ]),
      ),
    );
  }
}
