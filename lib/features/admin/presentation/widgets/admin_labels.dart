import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/app_profile.dart';
import '../../../reports/domain/entities/report.dart';

String verificationLabel(AppLocalizations l, VerificationStatus s) => switch (s) {
      VerificationStatus.approved => l.verifApproved,
      VerificationStatus.pending => l.verifPending,
      VerificationStatus.rejected => l.verifRejected,
    };

String reportTargetLabel(AppLocalizations l, ReportTarget t) => switch (t) {
      ReportTarget.request => l.targetRequest,
      ReportTarget.candidate => l.targetCandidate,
      ReportTarget.provider => l.targetProvider,
      ReportTarget.listing => l.targetListing,
    };

String reportStatusLabel(AppLocalizations l, ReportStatus s) => switch (s) {
      ReportStatus.open => l.reportStatusOpen,
      ReportStatus.reviewed => l.reportStatusReviewed,
      ReportStatus.dismissed => l.reportStatusDismissed,
    };
