import 'donation_offer.dart';

/// Which side of a donation offer is looking at it.
enum DonationViewer { donor, candidate, other }

/// Mirrors `respond_donation_offer` in Postgres: pending -> accepted/declined/cancelled, accepted -> completed/cancelled.
abstract final class DonationStateMachine {
  static const _allowed = {
    DonationStatus.pending: {DonationStatus.accepted, DonationStatus.declined, DonationStatus.cancelled},
    DonationStatus.accepted: {DonationStatus.completed, DonationStatus.cancelled},
  };

  static bool canTransition(DonationStatus from, DonationStatus to) => _allowed[from]?.contains(to) ?? false;

  /// Candidates accept / decline / complete; donors may only cancel.
  static List<DonationStatus> actionsFor(DonationStatus status, DonationViewer viewer) => [
        for (final to in _allowed[status] ?? const <DonationStatus>{})
          if (switch (viewer) {
            DonationViewer.candidate => to != DonationStatus.cancelled,
            DonationViewer.donor => to == DonationStatus.cancelled,
            DonationViewer.other => false,
          })
            to,
      ];

  static DonationViewer viewerFor({required String userId, required String donorId, required String candidateId}) =>
      userId == candidateId ? DonationViewer.candidate : (userId == donorId ? DonationViewer.donor : DonationViewer.other);
}
