import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/offer.dart';

String offerStatusLabel(AppLocalizations l, OfferStatus s) => switch (s) {
      OfferStatus.pending => l.offerPending,
      OfferStatus.accepted => l.offerAcceptedStatus,
      OfferStatus.rejected => l.offerRejected,
      OfferStatus.withdrawn => l.offerWithdrawnStatus,
    };
