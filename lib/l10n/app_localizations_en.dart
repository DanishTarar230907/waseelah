// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Waseelah';

  @override
  String get tagline =>
      'Connecting surplus to the people who need it, sector by sector.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone (optional)';

  @override
  String get phoneRequired => 'Phone number';

  @override
  String get noAccount => 'New here? Create an account';

  @override
  String get haveAccount => 'Already registered? Sign in';

  @override
  String get usePhone => 'Sign in with phone code';

  @override
  String get useEmail => 'Sign in with email';

  @override
  String get sendCode => 'Send code';

  @override
  String get verifyCode => 'Verify and sign in';

  @override
  String get otpCode => '6-digit code';

  @override
  String get iAmA => 'I want to join as';

  @override
  String get roleDonor => 'Donor';

  @override
  String get roleDonorHint => 'Give food or clothes to a volunteer near me';

  @override
  String get roleCandidate => 'Candidate (volunteer)';

  @override
  String get roleCandidateHint => 'I look after needy people in my sector';

  @override
  String get roleOrganization => 'Organization / NGO';

  @override
  String get roleOrganizationHint =>
      'Trust, NGO or soup kitchen that can supply';

  @override
  String get roleBusiness => 'Business';

  @override
  String get roleBusinessHint =>
      'Bakery, mart, food chain or hotel with surplus';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get sector => 'Your sector';

  @override
  String get orgName => 'Organization or business name';

  @override
  String get providerType => 'Type';

  @override
  String get typeNgo => 'NGO';

  @override
  String get typeTrust => 'Trust';

  @override
  String get typeSoupKitchen => 'Soup kitchen';

  @override
  String get typeBakery => 'Bakery';

  @override
  String get typeMart => 'Mart';

  @override
  String get typeFoodChain => 'Food chain';

  @override
  String get typeHotel => 'Hotel';

  @override
  String get typeOther => 'Other';

  @override
  String get pendingTitle => 'Waiting for approval';

  @override
  String get pendingBody =>
      'An admin must verify your account before you can post or respond. This keeps the community safe.';

  @override
  String get rejectedBody =>
      'Your registration was not approved. Please contact the Waseelah team.';

  @override
  String get bannedBody => 'This account has been suspended.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get verified => 'Verified';

  @override
  String welcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading...';

  @override
  String get emptyList => 'Nothing here yet.';

  @override
  String get confirmEmailTitle => 'Check your email';

  @override
  String get confirmEmailBody =>
      'We sent a confirmation link. Open it, then sign in.';

  @override
  String get ok => 'OK';

  @override
  String get language => 'اردو';

  @override
  String get dignityReminder =>
      'Please never photograph the faces of people in need. Protect their dignity.';

  @override
  String get setupTitle => 'Setup needed';

  @override
  String get setupBody =>
      'Add your Supabase URL and anon key to the .env file (see .env.example), then restart the app.';

  @override
  String get nearbyTitle => 'Near you';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationFromGps => 'Using your GPS location';

  @override
  String get locationFromSector => 'Showing the centre of your sector';

  @override
  String get locationDefault => 'Showing central Islamabad';

  @override
  String get radiusLabel => 'Search radius';

  @override
  String get tabCandidates => 'Candidates';

  @override
  String get tabRequests => 'Requests';

  @override
  String get tabProviders => 'Providers';

  @override
  String get searchHint => 'Search by name or title';

  @override
  String get noOneNearby =>
      'Nothing found within this distance. Try a larger radius.';

  @override
  String useThisSector(String sector) {
    return 'Use $sector';
  }

  @override
  String get setMySpot => 'Set my spot';

  @override
  String get setMySpotHint =>
      'Pin where you can be reached so people nearby can find you. Your exact address stays private until an offer is accepted.';

  @override
  String get tapMapToPlace => 'Tap the map to place your pin';

  @override
  String get addressLabel => 'House / street (private)';

  @override
  String get saveLocation => 'Save location';

  @override
  String get locationSaved => 'Location saved';

  @override
  String get legendCandidate => 'Candidate';

  @override
  String get legendRequest => 'Request';

  @override
  String get legendProvider => 'Provider';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get statusLabel => 'Status';

  @override
  String get urgencyLabel => 'Urgency';

  @override
  String get sectorLabel => 'Sector';

  @override
  String sectorSuggestion(String sector) {
    return 'You seem to be in $sector.';
  }

  @override
  String sectorSaved(String sector) {
    return 'Home sector saved: $sector';
  }

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String distanceAway(String distance) {
    return '$distance away';
  }

  @override
  String get requestsTitle => 'Requests';

  @override
  String get myRequests => 'My requests';

  @override
  String get newRequest => 'New request';

  @override
  String get openRequests => 'Request feed';

  @override
  String get feedEmpty => 'No requests match these filters.';

  @override
  String get filterType => 'Type';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterUrgency => 'Urgency';

  @override
  String get filterAll => 'All';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get typeFood => 'Food';

  @override
  String get typeClothes => 'Clothes';

  @override
  String get typeRation => 'Ration';

  @override
  String get urgencyLow => 'Low';

  @override
  String get urgencyNormal => 'Normal';

  @override
  String get urgencyHigh => 'High';

  @override
  String get urgencyCritical => 'Critical';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusOffered => 'Offered';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusOutForDelivery => 'On the way';

  @override
  String get statusReceived => 'Received';

  @override
  String get statusDistributed => 'Distributed';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusExpired => 'Expired';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fieldNote => 'Note (optional)';

  @override
  String get fieldAddressHint => 'Address hint (private)';

  @override
  String get pickDeliveryPoint => 'Tap the map to set the delivery point';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get submitRequest => 'Submit request';

  @override
  String get requestCreated => 'Request created';

  @override
  String get photoNoFaces => 'Please do not photograph faces.';

  @override
  String get detailsTitle => 'Details';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get requestedBy => 'Requested by';

  @override
  String get expiresOn => 'Expires';

  @override
  String get actionDispatch => 'Out for delivery';

  @override
  String get actionReceived => 'Mark received';

  @override
  String get actionDistributed => 'Mark distributed';

  @override
  String get actionClosed => 'Close request';

  @override
  String get actionCancelled => 'Cancel request';

  @override
  String get actionExpired => 'Expire request';

  @override
  String get proofNeeded =>
      'Add a proof photo (no faces) to mark this as distributed.';

  @override
  String get takeProof => 'Take proof photo';

  @override
  String get confirmAction => 'Are you sure?';

  @override
  String get keep => 'Keep';

  @override
  String get requestUpdated => 'Request updated';

  @override
  String get noActions => 'No actions available right now.';

  @override
  String get requestNotFound => 'This request is no longer available.';

  @override
  String get eventCreated => 'Request created';

  @override
  String get proofAttached => 'Proof photo attached';

  @override
  String get quantityShort => 'Qty';

  @override
  String get invalidField => 'Please check this field.';

  @override
  String get offersTitle => 'Offers';

  @override
  String get makeOffer => 'Make an offer';

  @override
  String get offerMessage => 'Message (optional)';

  @override
  String get offerEta => 'When can you deliver?';

  @override
  String get offerEtaNone => 'No time given';

  @override
  String inHours(int hours) {
    return 'In $hours h';
  }

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get offerFromListing => 'From my surplus listing';

  @override
  String get offerNoListing => 'None';

  @override
  String get sendOffer => 'Send offer';

  @override
  String get offerSent => 'Offer sent';

  @override
  String get acceptOffer => 'Accept';

  @override
  String get offerAccepted => 'Offer accepted';

  @override
  String get withdrawOffer => 'Withdraw';

  @override
  String get offerWithdrawn => 'Offer withdrawn';

  @override
  String get noOffers => 'No offers yet.';

  @override
  String get offerPending => 'Pending';

  @override
  String get offerAcceptedStatus => 'Accepted';

  @override
  String get offerRejected => 'Rejected';

  @override
  String get offerWithdrawnStatus => 'Withdrawn';

  @override
  String get myOffers => 'My offers';

  @override
  String get etaLabel => 'Delivery by';

  @override
  String get noMyOffers => 'You have not made any offers yet.';

  @override
  String get surplusTitle => 'Surplus food';

  @override
  String get publishSurplus => 'Publish surplus';

  @override
  String get myListings => 'My listings';

  @override
  String get listingProduct => 'Product';

  @override
  String get listingUnit => 'Unit';

  @override
  String get listingExpiry => 'Available for';

  @override
  String get listingBranchAddress => 'Branch address (optional)';

  @override
  String get foodSafeConfirm => 'I confirm this food is safe to eat';

  @override
  String get listingPublished => 'Surplus published';

  @override
  String get listingEmpty => 'No surplus food is listed right now.';

  @override
  String get takeDown => 'Take down';

  @override
  String get listingTakenDown => 'Listing taken down';

  @override
  String get listingInactive => 'Not available';

  @override
  String expiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get expiredLabel => 'Expired';

  @override
  String listedBy(String provider) {
    return 'Listed by $provider';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String get providerOverview => 'Your activity';

  @override
  String get activeListings => 'Active listings';

  @override
  String get pendingOffers => 'Pending offers';

  @override
  String get acceptedOffers => 'Accepted offers';

  @override
  String get setBranchFirst =>
      'Set your branch location on the dashboard before publishing surplus.';

  @override
  String get donationsTitle => 'Donations';

  @override
  String get offerDonation => 'Offer a donation';

  @override
  String get donationDescription => 'What would you like to donate?';

  @override
  String get donationMode => 'How will it reach them?';

  @override
  String get modePickup => 'They pick it up';

  @override
  String get modeDropoff => 'I drop it off';

  @override
  String get donationSent => 'Donation offer sent';

  @override
  String get myDonations => 'My donation offers';

  @override
  String get donationInbox => 'Donation offers';

  @override
  String get noDonations => 'No donation offers yet.';

  @override
  String donationFrom(String name) {
    return 'From $name';
  }

  @override
  String donationTo(String name) {
    return 'To $name';
  }

  @override
  String get donationPending => 'Pending';

  @override
  String get donationAccepted => 'Accepted';

  @override
  String get donationDeclined => 'Declined';

  @override
  String get donationCompleted => 'Completed';

  @override
  String get donationCancelled => 'Cancelled';

  @override
  String get actDonationAccept => 'Accept';

  @override
  String get actDonationDecline => 'Decline';

  @override
  String get actDonationComplete => 'Mark completed';

  @override
  String get actDonationCancel => 'Cancel offer';

  @override
  String get donationUpdated => 'Donation offer updated';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'You have no notifications yet.';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get reportAction => 'Report';

  @override
  String get reportTitle => 'Report a problem';

  @override
  String get reportReason => 'What is wrong?';

  @override
  String get reportSent => 'Thank you. An administrator will review this.';

  @override
  String get reportSend => 'Send report';

  @override
  String get adminTitle => 'Administration';

  @override
  String get adminOverview => 'Overview';

  @override
  String get statPending => 'Pending approvals';

  @override
  String get statOpenRequests => 'Active requests';

  @override
  String get statDistributed => 'Delivered requests';

  @override
  String get statPeopleServed => 'People served';

  @override
  String get statOpenReports => 'Open reports';

  @override
  String get statActiveListings => 'Active listings';

  @override
  String get verificationQueue => 'Approval queue';

  @override
  String get allUsers => 'Users';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get banUser => 'Ban';

  @override
  String get unbanUser => 'Lift ban';

  @override
  String get bannedLabel => 'Banned';

  @override
  String get verifApproved => 'Approved';

  @override
  String get verifPending => 'Pending';

  @override
  String get verifRejected => 'Rejected';

  @override
  String get searchUsers => 'Search by name';

  @override
  String get noPending => 'Nobody is waiting for approval.';

  @override
  String get noUsers => 'No users found.';

  @override
  String get noReports => 'No reports.';

  @override
  String get markReviewed => 'Mark reviewed';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get targetRequest => 'Request';

  @override
  String get targetCandidate => 'Candidate';

  @override
  String get targetProvider => 'Provider';

  @override
  String get targetListing => 'Listing';

  @override
  String reportBy(String name) {
    return 'Reported by $name';
  }

  @override
  String get userUpdated => 'User updated';

  @override
  String get reportUpdated => 'Report updated';

  @override
  String get reportStatusOpen => 'Open';

  @override
  String get reportStatusReviewed => 'Reviewed';

  @override
  String get reportStatusDismissed => 'Dismissed';

  @override
  String get openTarget => 'Open';
}
