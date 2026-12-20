import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Waseelah'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Connecting surplus to the people who need it, sector by sector.'**
  String get tagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phone;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneRequired;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Sign in'**
  String get haveAccount;

  /// No description provided for @usePhone.
  ///
  /// In en, this message translates to:
  /// **'Sign in with phone code'**
  String get usePhone;

  /// No description provided for @useEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get useEmail;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify and sign in'**
  String get verifyCode;

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpCode;

  /// No description provided for @iAmA.
  ///
  /// In en, this message translates to:
  /// **'I want to join as'**
  String get iAmA;

  /// No description provided for @roleDonor.
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get roleDonor;

  /// No description provided for @roleDonorHint.
  ///
  /// In en, this message translates to:
  /// **'Give food or clothes to a volunteer near me'**
  String get roleDonorHint;

  /// No description provided for @roleCandidate.
  ///
  /// In en, this message translates to:
  /// **'Candidate (volunteer)'**
  String get roleCandidate;

  /// No description provided for @roleCandidateHint.
  ///
  /// In en, this message translates to:
  /// **'I look after needy people in my sector'**
  String get roleCandidateHint;

  /// No description provided for @roleOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization / NGO'**
  String get roleOrganization;

  /// No description provided for @roleOrganizationHint.
  ///
  /// In en, this message translates to:
  /// **'Trust, NGO or soup kitchen that can supply'**
  String get roleOrganizationHint;

  /// No description provided for @roleBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get roleBusiness;

  /// No description provided for @roleBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Bakery, mart, food chain or hotel with surplus'**
  String get roleBusinessHint;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @sector.
  ///
  /// In en, this message translates to:
  /// **'Your sector'**
  String get sector;

  /// No description provided for @orgName.
  ///
  /// In en, this message translates to:
  /// **'Organization or business name'**
  String get orgName;

  /// No description provided for @providerType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get providerType;

  /// No description provided for @typeNgo.
  ///
  /// In en, this message translates to:
  /// **'NGO'**
  String get typeNgo;

  /// No description provided for @typeTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get typeTrust;

  /// No description provided for @typeSoupKitchen.
  ///
  /// In en, this message translates to:
  /// **'Soup kitchen'**
  String get typeSoupKitchen;

  /// No description provided for @typeBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get typeBakery;

  /// No description provided for @typeMart.
  ///
  /// In en, this message translates to:
  /// **'Mart'**
  String get typeMart;

  /// No description provided for @typeFoodChain.
  ///
  /// In en, this message translates to:
  /// **'Food chain'**
  String get typeFoodChain;

  /// No description provided for @typeHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get typeHotel;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get pendingTitle;

  /// No description provided for @pendingBody.
  ///
  /// In en, this message translates to:
  /// **'An admin must verify your account before you can post or respond. This keeps the community safe.'**
  String get pendingBody;

  /// No description provided for @rejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your registration was not approved. Please contact the Waseelah team.'**
  String get rejectedBody;

  /// No description provided for @bannedBody.
  ///
  /// In en, this message translates to:
  /// **'This account has been suspended.'**
  String get bannedBody;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcome(String name);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get emptyList;

  /// No description provided for @confirmEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get confirmEmailTitle;

  /// No description provided for @confirmEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link. Open it, then sign in.'**
  String get confirmEmailBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get language;

  /// No description provided for @dignityReminder.
  ///
  /// In en, this message translates to:
  /// **'Please never photograph the faces of people in need. Protect their dignity.'**
  String get dignityReminder;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup needed'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'Add your Supabase URL and anon key to the .env file (see .env.example), then restart the app.'**
  String get setupBody;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearbyTitle;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @locationFromGps.
  ///
  /// In en, this message translates to:
  /// **'Using your GPS location'**
  String get locationFromGps;

  /// No description provided for @locationFromSector.
  ///
  /// In en, this message translates to:
  /// **'Showing the centre of your sector'**
  String get locationFromSector;

  /// No description provided for @locationDefault.
  ///
  /// In en, this message translates to:
  /// **'Showing central Islamabad'**
  String get locationDefault;

  /// No description provided for @radiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Search radius'**
  String get radiusLabel;

  /// No description provided for @tabCandidates.
  ///
  /// In en, this message translates to:
  /// **'Candidates'**
  String get tabCandidates;

  /// No description provided for @tabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tabRequests;

  /// No description provided for @tabProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get tabProviders;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or title'**
  String get searchHint;

  /// No description provided for @noOneNearby.
  ///
  /// In en, this message translates to:
  /// **'Nothing found within this distance. Try a larger radius.'**
  String get noOneNearby;

  /// No description provided for @useThisSector.
  ///
  /// In en, this message translates to:
  /// **'Use {sector}'**
  String useThisSector(String sector);

  /// No description provided for @setMySpot.
  ///
  /// In en, this message translates to:
  /// **'Set my spot'**
  String get setMySpot;

  /// No description provided for @setMySpotHint.
  ///
  /// In en, this message translates to:
  /// **'Pin where you can be reached so people nearby can find you. Your exact address stays private until an offer is accepted.'**
  String get setMySpotHint;

  /// No description provided for @tapMapToPlace.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to place your pin'**
  String get tapMapToPlace;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'House / street (private)'**
  String get addressLabel;

  /// No description provided for @saveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get saveLocation;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved'**
  String get locationSaved;

  /// No description provided for @legendCandidate.
  ///
  /// In en, this message translates to:
  /// **'Candidate'**
  String get legendCandidate;

  /// No description provided for @legendRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get legendRequest;

  /// No description provided for @legendProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get legendProvider;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @urgencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get urgencyLabel;

  /// No description provided for @sectorLabel.
  ///
  /// In en, this message translates to:
  /// **'Sector'**
  String get sectorLabel;

  /// No description provided for @sectorSuggestion.
  ///
  /// In en, this message translates to:
  /// **'You seem to be in {sector}.'**
  String sectorSuggestion(String sector);

  /// No description provided for @sectorSaved.
  ///
  /// In en, this message translates to:
  /// **'Home sector saved: {sector}'**
  String sectorSaved(String sector);

  /// No description provided for @kmValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// No description provided for @distanceAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String distanceAway(String distance);

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsTitle;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequests;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @openRequests.
  ///
  /// In en, this message translates to:
  /// **'Request feed'**
  String get openRequests;

  /// No description provided for @feedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests match these filters.'**
  String get feedEmpty;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get filterUrgency;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @typeFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get typeFood;

  /// No description provided for @typeClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get typeClothes;

  /// No description provided for @typeRation.
  ///
  /// In en, this message translates to:
  /// **'Ration'**
  String get typeRation;

  /// No description provided for @urgencyLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get urgencyLow;

  /// No description provided for @urgencyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get urgencyNormal;

  /// No description provided for @urgencyHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get urgencyHigh;

  /// No description provided for @urgencyCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get urgencyCritical;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusOffered.
  ///
  /// In en, this message translates to:
  /// **'Offered'**
  String get statusOffered;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusOutForDelivery;

  /// No description provided for @statusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get statusReceived;

  /// No description provided for @statusDistributed.
  ///
  /// In en, this message translates to:
  /// **'Distributed'**
  String get statusDistributed;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get fieldNote;

  /// No description provided for @fieldAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Address hint (private)'**
  String get fieldAddressHint;

  /// No description provided for @pickDeliveryPoint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the delivery point'**
  String get pickDeliveryPoint;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitRequest;

  /// No description provided for @requestCreated.
  ///
  /// In en, this message translates to:
  /// **'Request created'**
  String get requestCreated;

  /// No description provided for @photoNoFaces.
  ///
  /// In en, this message translates to:
  /// **'Please do not photograph faces.'**
  String get photoNoFaces;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @requestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get requestedBy;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expiresOn;

  /// No description provided for @actionDispatch.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get actionDispatch;

  /// No description provided for @actionReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark received'**
  String get actionReceived;

  /// No description provided for @actionDistributed.
  ///
  /// In en, this message translates to:
  /// **'Mark distributed'**
  String get actionDistributed;

  /// No description provided for @actionClosed.
  ///
  /// In en, this message translates to:
  /// **'Close request'**
  String get actionClosed;

  /// No description provided for @actionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get actionCancelled;

  /// No description provided for @actionExpired.
  ///
  /// In en, this message translates to:
  /// **'Expire request'**
  String get actionExpired;

  /// No description provided for @proofNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add a proof photo (no faces) to mark this as distributed.'**
  String get proofNeeded;

  /// No description provided for @takeProof.
  ///
  /// In en, this message translates to:
  /// **'Take proof photo'**
  String get takeProof;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get confirmAction;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @requestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Request updated'**
  String get requestUpdated;

  /// No description provided for @noActions.
  ///
  /// In en, this message translates to:
  /// **'No actions available right now.'**
  String get noActions;

  /// No description provided for @requestNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get requestNotFound;

  /// No description provided for @eventCreated.
  ///
  /// In en, this message translates to:
  /// **'Request created'**
  String get eventCreated;

  /// No description provided for @proofAttached.
  ///
  /// In en, this message translates to:
  /// **'Proof photo attached'**
  String get proofAttached;

  /// No description provided for @quantityShort.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantityShort;

  /// No description provided for @invalidField.
  ///
  /// In en, this message translates to:
  /// **'Please check this field.'**
  String get invalidField;

  /// No description provided for @offersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offersTitle;

  /// No description provided for @makeOffer.
  ///
  /// In en, this message translates to:
  /// **'Make an offer'**
  String get makeOffer;

  /// No description provided for @offerMessage.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get offerMessage;

  /// No description provided for @offerEta.
  ///
  /// In en, this message translates to:
  /// **'When can you deliver?'**
  String get offerEta;

  /// No description provided for @offerEtaNone.
  ///
  /// In en, this message translates to:
  /// **'No time given'**
  String get offerEtaNone;

  /// No description provided for @inHours.
  ///
  /// In en, this message translates to:
  /// **'In {hours} h'**
  String inHours(int hours);

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @offerFromListing.
  ///
  /// In en, this message translates to:
  /// **'From my surplus listing'**
  String get offerFromListing;

  /// No description provided for @offerNoListing.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get offerNoListing;

  /// No description provided for @sendOffer.
  ///
  /// In en, this message translates to:
  /// **'Send offer'**
  String get sendOffer;

  /// No description provided for @offerSent.
  ///
  /// In en, this message translates to:
  /// **'Offer sent'**
  String get offerSent;

  /// No description provided for @acceptOffer.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptOffer;

  /// No description provided for @offerAccepted.
  ///
  /// In en, this message translates to:
  /// **'Offer accepted'**
  String get offerAccepted;

  /// No description provided for @withdrawOffer.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawOffer;

  /// No description provided for @offerWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Offer withdrawn'**
  String get offerWithdrawn;

  /// No description provided for @noOffers.
  ///
  /// In en, this message translates to:
  /// **'No offers yet.'**
  String get noOffers;

  /// No description provided for @offerPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get offerPending;

  /// No description provided for @offerAcceptedStatus.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get offerAcceptedStatus;

  /// No description provided for @offerRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get offerRejected;

  /// No description provided for @offerWithdrawnStatus.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get offerWithdrawnStatus;

  /// No description provided for @myOffers.
  ///
  /// In en, this message translates to:
  /// **'My offers'**
  String get myOffers;

  /// No description provided for @etaLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery by'**
  String get etaLabel;

  /// No description provided for @noMyOffers.
  ///
  /// In en, this message translates to:
  /// **'You have not made any offers yet.'**
  String get noMyOffers;

  /// No description provided for @surplusTitle.
  ///
  /// In en, this message translates to:
  /// **'Surplus food'**
  String get surplusTitle;

  /// No description provided for @publishSurplus.
  ///
  /// In en, this message translates to:
  /// **'Publish surplus'**
  String get publishSurplus;

  /// No description provided for @myListings.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get myListings;

  /// No description provided for @listingProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get listingProduct;

  /// No description provided for @listingUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get listingUnit;

  /// No description provided for @listingExpiry.
  ///
  /// In en, this message translates to:
  /// **'Available for'**
  String get listingExpiry;

  /// No description provided for @listingBranchAddress.
  ///
  /// In en, this message translates to:
  /// **'Branch address (optional)'**
  String get listingBranchAddress;

  /// No description provided for @foodSafeConfirm.
  ///
  /// In en, this message translates to:
  /// **'I confirm this food is safe to eat'**
  String get foodSafeConfirm;

  /// No description provided for @listingPublished.
  ///
  /// In en, this message translates to:
  /// **'Surplus published'**
  String get listingPublished;

  /// No description provided for @listingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No surplus food is listed right now.'**
  String get listingEmpty;

  /// No description provided for @takeDown.
  ///
  /// In en, this message translates to:
  /// **'Take down'**
  String get takeDown;

  /// No description provided for @listingTakenDown.
  ///
  /// In en, this message translates to:
  /// **'Listing taken down'**
  String get listingTakenDown;

  /// No description provided for @listingInactive.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get listingInactive;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String expiresIn(String time);

  /// No description provided for @expiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredLabel;

  /// No description provided for @listedBy.
  ///
  /// In en, this message translates to:
  /// **'Listed by {provider}'**
  String listedBy(String provider);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String hoursShort(int hours);

  /// No description provided for @providerOverview.
  ///
  /// In en, this message translates to:
  /// **'Your activity'**
  String get providerOverview;

  /// No description provided for @activeListings.
  ///
  /// In en, this message translates to:
  /// **'Active listings'**
  String get activeListings;

  /// No description provided for @pendingOffers.
  ///
  /// In en, this message translates to:
  /// **'Pending offers'**
  String get pendingOffers;

  /// No description provided for @acceptedOffers.
  ///
  /// In en, this message translates to:
  /// **'Accepted offers'**
  String get acceptedOffers;

  /// No description provided for @setBranchFirst.
  ///
  /// In en, this message translates to:
  /// **'Set your branch location on the dashboard before publishing surplus.'**
  String get setBranchFirst;

  /// No description provided for @donationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get donationsTitle;

  /// No description provided for @offerDonation.
  ///
  /// In en, this message translates to:
  /// **'Offer a donation'**
  String get offerDonation;

  /// No description provided for @donationDescription.
  ///
  /// In en, this message translates to:
  /// **'What would you like to donate?'**
  String get donationDescription;

  /// No description provided for @donationMode.
  ///
  /// In en, this message translates to:
  /// **'How will it reach them?'**
  String get donationMode;

  /// No description provided for @modePickup.
  ///
  /// In en, this message translates to:
  /// **'They pick it up'**
  String get modePickup;

  /// No description provided for @modeDropoff.
  ///
  /// In en, this message translates to:
  /// **'I drop it off'**
  String get modeDropoff;

  /// No description provided for @donationSent.
  ///
  /// In en, this message translates to:
  /// **'Donation offer sent'**
  String get donationSent;

  /// No description provided for @myDonations.
  ///
  /// In en, this message translates to:
  /// **'My donation offers'**
  String get myDonations;

  /// No description provided for @donationInbox.
  ///
  /// In en, this message translates to:
  /// **'Donation offers'**
  String get donationInbox;

  /// No description provided for @noDonations.
  ///
  /// In en, this message translates to:
  /// **'No donation offers yet.'**
  String get noDonations;

  /// No description provided for @donationFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String donationFrom(String name);

  /// No description provided for @donationTo.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String donationTo(String name);

  /// No description provided for @donationPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get donationPending;

  /// No description provided for @donationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get donationAccepted;

  /// No description provided for @donationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get donationDeclined;

  /// No description provided for @donationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get donationCompleted;

  /// No description provided for @donationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get donationCancelled;

  /// No description provided for @actDonationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get actDonationAccept;

  /// No description provided for @actDonationDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get actDonationDecline;

  /// No description provided for @actDonationComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get actDonationComplete;

  /// No description provided for @actDonationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel offer'**
  String get actDonationCancel;

  /// No description provided for @donationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Donation offer updated'**
  String get donationUpdated;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications yet.'**
  String get noNotifications;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @reportAction.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportAction;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportTitle;

  /// No description provided for @reportReason.
  ///
  /// In en, this message translates to:
  /// **'What is wrong?'**
  String get reportReason;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. An administrator will review this.'**
  String get reportSent;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get adminTitle;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @statPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get statPending;

  /// No description provided for @statOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Active requests'**
  String get statOpenRequests;

  /// No description provided for @statDistributed.
  ///
  /// In en, this message translates to:
  /// **'Delivered requests'**
  String get statDistributed;

  /// No description provided for @statPeopleServed.
  ///
  /// In en, this message translates to:
  /// **'People served'**
  String get statPeopleServed;

  /// No description provided for @statOpenReports.
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get statOpenReports;

  /// No description provided for @statActiveListings.
  ///
  /// In en, this message translates to:
  /// **'Active listings'**
  String get statActiveListings;

  /// No description provided for @verificationQueue.
  ///
  /// In en, this message translates to:
  /// **'Approval queue'**
  String get verificationQueue;

  /// No description provided for @allUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get allUsers;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @banUser.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get banUser;

  /// No description provided for @unbanUser.
  ///
  /// In en, this message translates to:
  /// **'Lift ban'**
  String get unbanUser;

  /// No description provided for @bannedLabel.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get bannedLabel;

  /// No description provided for @verifApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get verifApproved;

  /// No description provided for @verifPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get verifPending;

  /// No description provided for @verifRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get verifRejected;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchUsers;

  /// No description provided for @noPending.
  ///
  /// In en, this message translates to:
  /// **'Nobody is waiting for approval.'**
  String get noPending;

  /// No description provided for @noUsers.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsers;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No reports.'**
  String get noReports;

  /// No description provided for @markReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get markReviewed;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @targetRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get targetRequest;

  /// No description provided for @targetCandidate.
  ///
  /// In en, this message translates to:
  /// **'Candidate'**
  String get targetCandidate;

  /// No description provided for @targetProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get targetProvider;

  /// No description provided for @targetListing.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get targetListing;

  /// No description provided for @reportBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}'**
  String reportBy(String name);

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'User updated'**
  String get userUpdated;

  /// No description provided for @reportUpdated.
  ///
  /// In en, this message translates to:
  /// **'Report updated'**
  String get reportUpdated;

  /// No description provided for @reportStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportStatusOpen;

  /// No description provided for @reportStatusReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reportStatusReviewed;

  /// No description provided for @reportStatusDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get reportStatusDismissed;

  /// No description provided for @openTarget.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openTarget;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
