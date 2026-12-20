import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/donation_offer.dart';

String donationStatusLabel(AppLocalizations l, DonationStatus s) => switch (s) {
      DonationStatus.pending => l.donationPending,
      DonationStatus.accepted => l.donationAccepted,
      DonationStatus.declined => l.donationDeclined,
      DonationStatus.completed => l.donationCompleted,
      DonationStatus.cancelled => l.donationCancelled,
    };

String donationModeLabel(AppLocalizations l, DonationMode m) => m == DonationMode.pickup ? l.modePickup : l.modeDropoff;

String donationActionLabel(AppLocalizations l, DonationStatus to) => switch (to) {
      DonationStatus.accepted => l.actDonationAccept,
      DonationStatus.declined => l.actDonationDecline,
      DonationStatus.completed => l.actDonationComplete,
      DonationStatus.cancelled => l.actDonationCancel,
      DonationStatus.pending => l.donationPending,
    };

Color donationStatusColor(DonationStatus s) => switch (s) {
      DonationStatus.pending => Colors.orange.shade800,
      DonationStatus.accepted => Colors.indigo,
      DonationStatus.completed => Colors.green.shade700,
      DonationStatus.declined || DonationStatus.cancelled => Colors.grey.shade600,
    };
