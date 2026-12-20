// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appName => 'وسیلہ';

  @override
  String get tagline =>
      'سیکٹر بہ سیکٹر، ضرورت مندوں تک بچی ہوئی نعمتیں پہنچائیں۔';

  @override
  String get signIn => 'لاگ اِن';

  @override
  String get signUp => 'اکاؤنٹ بنائیں';

  @override
  String get signOut => 'لاگ آؤٹ';

  @override
  String get email => 'ای میل';

  @override
  String get password => 'پاس ورڈ';

  @override
  String get fullName => 'پورا نام';

  @override
  String get phone => 'فون (اختیاری)';

  @override
  String get phoneRequired => 'فون نمبر';

  @override
  String get noAccount => 'نئے ہیں؟ اکاؤنٹ بنائیں';

  @override
  String get haveAccount => 'پہلے سے رجسٹرڈ ہیں؟ لاگ اِن کریں';

  @override
  String get usePhone => 'فون کوڈ سے لاگ اِن';

  @override
  String get useEmail => 'ای میل سے لاگ اِن';

  @override
  String get sendCode => 'کوڈ بھیجیں';

  @override
  String get verifyCode => 'تصدیق کریں اور لاگ اِن کریں';

  @override
  String get otpCode => '6 ہندسوں کا کوڈ';

  @override
  String get iAmA => 'میں شامل ہونا چاہتا/چاہتی ہوں بطور';

  @override
  String get roleDonor => 'عطیہ دہندہ';

  @override
  String get roleDonorHint => 'اپنے قریبی رضاکار کو کھانا یا کپڑے دیں';

  @override
  String get roleCandidate => 'امیدوار (رضاکار)';

  @override
  String get roleCandidateHint =>
      'میں اپنے سیکٹر کے ضرورت مندوں کا خیال رکھتا/رکھتی ہوں';

  @override
  String get roleOrganization => 'تنظیم / این جی او';

  @override
  String get roleOrganizationHint =>
      'ٹرسٹ، این جی او یا لنگر خانہ جو مدد فراہم کر سکے';

  @override
  String get roleBusiness => 'کاروبار';

  @override
  String get roleBusinessHint =>
      'بیکری، مارٹ، فوڈ چین یا ہوٹل جس کے پاس اضافی سامان ہو';

  @override
  String get roleAdmin => 'ایڈمن';

  @override
  String get sector => 'آپ کا سیکٹر';

  @override
  String get orgName => 'تنظیم یا کاروبار کا نام';

  @override
  String get providerType => 'قسم';

  @override
  String get typeNgo => 'این جی او';

  @override
  String get typeTrust => 'ٹرسٹ';

  @override
  String get typeSoupKitchen => 'لنگر خانہ';

  @override
  String get typeBakery => 'بیکری';

  @override
  String get typeMart => 'مارٹ';

  @override
  String get typeFoodChain => 'فوڈ چین';

  @override
  String get typeHotel => 'ہوٹل';

  @override
  String get typeOther => 'دیگر';

  @override
  String get pendingTitle => 'منظوری کا انتظار';

  @override
  String get pendingBody =>
      'پوسٹ کرنے یا جواب دینے سے پہلے ایڈمن آپ کے اکاؤنٹ کی تصدیق کرے گا۔ اس سے کمیونٹی محفوظ رہتی ہے۔';

  @override
  String get rejectedBody =>
      'آپ کی رجسٹریشن منظور نہیں ہوئی۔ براہِ کرم وسیلہ ٹیم سے رابطہ کریں۔';

  @override
  String get bannedBody => 'یہ اکاؤنٹ معطل کر دیا گیا ہے۔';

  @override
  String get checkAgain => 'دوبارہ دیکھیں';

  @override
  String get verified => 'تصدیق شدہ';

  @override
  String welcome(String name) {
    return 'خوش آمدید، $name';
  }

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get loading => 'لوڈ ہو رہا ہے...';

  @override
  String get emptyList => 'ابھی یہاں کچھ نہیں ہے۔';

  @override
  String get confirmEmailTitle => 'اپنا ای میل دیکھیں';

  @override
  String get confirmEmailBody =>
      'ہم نے تصدیقی لنک بھیجا ہے۔ اسے کھولیں، پھر لاگ اِن کریں۔';

  @override
  String get ok => 'ٹھیک ہے';

  @override
  String get language => 'English';

  @override
  String get dignityReminder =>
      'براہِ کرم ضرورت مند افراد کے چہروں کی تصویر کبھی نہ لیں۔ ان کی عزت کا خیال رکھیں۔';

  @override
  String get setupTitle => 'سیٹ اپ درکار ہے';

  @override
  String get setupBody =>
      'اپنا Supabase URL اور anon key فائل .env میں ڈالیں (دیکھیں .env.example)، پھر ایپ دوبارہ چلائیں۔';

  @override
  String get nearbyTitle => 'آپ کے قریب';

  @override
  String get useMyLocation => 'میری لوکیشن استعمال کریں';

  @override
  String get locationFromGps => 'آپ کی جی پی ایس لوکیشن استعمال ہو رہی ہے';

  @override
  String get locationFromSector => 'آپ کے سیکٹر کا مرکز دکھایا جا رہا ہے';

  @override
  String get locationDefault => 'وسطی اسلام آباد دکھایا جا رہا ہے';

  @override
  String get radiusLabel => 'تلاش کا دائرہ';

  @override
  String get tabCandidates => 'امیدوار';

  @override
  String get tabRequests => 'درخواستیں';

  @override
  String get tabProviders => 'فراہم کنندگان';

  @override
  String get searchHint => 'نام یا عنوان سے تلاش کریں';

  @override
  String get noOneNearby => 'اس فاصلے میں کچھ نہیں ملا۔ بڑا دائرہ آزمائیں۔';

  @override
  String useThisSector(String sector) {
    return '$sector استعمال کریں';
  }

  @override
  String get setMySpot => 'میری جگہ مقرر کریں';

  @override
  String get setMySpotHint =>
      'وہ جگہ نشان زد کریں جہاں آپ مل سکتے ہیں تاکہ قریبی لوگ آپ کو ڈھونڈ سکیں۔ آپ کا درست پتہ پیشکش قبول ہونے تک پوشیدہ رہتا ہے۔';

  @override
  String get tapMapToPlace => 'پن لگانے کے لیے نقشے پر ٹیپ کریں';

  @override
  String get addressLabel => 'مکان / گلی (پوشیدہ)';

  @override
  String get saveLocation => 'لوکیشن محفوظ کریں';

  @override
  String get locationSaved => 'لوکیشن محفوظ ہو گئی';

  @override
  String get legendCandidate => 'امیدوار';

  @override
  String get legendRequest => 'درخواست';

  @override
  String get legendProvider => 'فراہم کنندہ';

  @override
  String get quantityLabel => 'مقدار';

  @override
  String get statusLabel => 'حالت';

  @override
  String get urgencyLabel => 'فوری ضرورت';

  @override
  String get sectorLabel => 'سیکٹر';

  @override
  String sectorSuggestion(String sector) {
    return 'آپ شاید $sector میں ہیں۔';
  }

  @override
  String sectorSaved(String sector) {
    return 'گھر کا سیکٹر محفوظ: $sector';
  }

  @override
  String kmValue(String km) {
    return '$km کلومیٹر';
  }

  @override
  String distanceAway(String distance) {
    return '$distance دور';
  }

  @override
  String get requestsTitle => 'درخواستیں';

  @override
  String get myRequests => 'میری درخواستیں';

  @override
  String get newRequest => 'نئی درخواست';

  @override
  String get openRequests => 'درخواستوں کی فہرست';

  @override
  String get feedEmpty => 'ان فلٹرز سے کوئی درخواست نہیں ملی۔';

  @override
  String get filterType => 'قسم';

  @override
  String get filterStatus => 'حالت';

  @override
  String get filterUrgency => 'فوری ضرورت';

  @override
  String get filterAll => 'سب';

  @override
  String get clearFilters => 'فلٹر ہٹائیں';

  @override
  String get typeFood => 'کھانا';

  @override
  String get typeClothes => 'کپڑے';

  @override
  String get typeRation => 'راشن';

  @override
  String get urgencyLow => 'کم';

  @override
  String get urgencyNormal => 'عام';

  @override
  String get urgencyHigh => 'زیادہ';

  @override
  String get urgencyCritical => 'انتہائی';

  @override
  String get statusOpen => 'کھلی';

  @override
  String get statusOffered => 'پیشکش آئی';

  @override
  String get statusAccepted => 'قبول شدہ';

  @override
  String get statusOutForDelivery => 'راستے میں';

  @override
  String get statusReceived => 'موصول';

  @override
  String get statusDistributed => 'تقسیم ہو گیا';

  @override
  String get statusClosed => 'بند';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get statusExpired => 'میعاد ختم';

  @override
  String get fieldTitle => 'عنوان';

  @override
  String get fieldQuantity => 'مقدار';

  @override
  String get fieldNote => 'نوٹ (اختیاری)';

  @override
  String get fieldAddressHint => 'پتے کا اشارہ (نجی)';

  @override
  String get pickDeliveryPoint =>
      'ڈیلیوری کی جگہ مقرر کرنے کے لیے نقشے پر ٹیپ کریں';

  @override
  String get addPhoto => 'تصویر شامل کریں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get submitRequest => 'درخواست جمع کرائیں';

  @override
  String get requestCreated => 'درخواست بن گئی';

  @override
  String get photoNoFaces => 'براہ کرم چہروں کی تصویر نہ لیں۔';

  @override
  String get detailsTitle => 'تفصیلات';

  @override
  String get timelineTitle => 'ٹائم لائن';

  @override
  String get requestedBy => 'درخواست گزار';

  @override
  String get expiresOn => 'میعاد';

  @override
  String get actionDispatch => 'ڈیلیوری کے لیے روانہ';

  @override
  String get actionReceived => 'موصول نشان زد کریں';

  @override
  String get actionDistributed => 'تقسیم نشان زد کریں';

  @override
  String get actionClosed => 'درخواست بند کریں';

  @override
  String get actionCancelled => 'درخواست منسوخ کریں';

  @override
  String get actionExpired => 'درخواست کی میعاد ختم کریں';

  @override
  String get proofNeeded =>
      'تقسیم نشان زد کرنے کے لیے ثبوت کی تصویر (بغیر چہرے) شامل کریں۔';

  @override
  String get takeProof => 'ثبوت کی تصویر لیں';

  @override
  String get confirmAction => 'کیا آپ واقعی ایسا کرنا چاہتے ہیں؟';

  @override
  String get keep => 'رہنے دیں';

  @override
  String get requestUpdated => 'درخواست اپ ڈیٹ ہو گئی';

  @override
  String get noActions => 'فی الحال کوئی کارروائی دستیاب نہیں۔';

  @override
  String get requestNotFound => 'یہ درخواست اب دستیاب نہیں۔';

  @override
  String get eventCreated => 'درخواست بنائی گئی';

  @override
  String get proofAttached => 'ثبوت کی تصویر منسلک ہے';

  @override
  String get quantityShort => 'مقدار';

  @override
  String get invalidField => 'براہ کرم یہ خانہ چیک کریں۔';

  @override
  String get offersTitle => 'پیشکشیں';

  @override
  String get makeOffer => 'پیشکش کریں';

  @override
  String get offerMessage => 'پیغام (اختیاری)';

  @override
  String get offerEta => 'آپ کب پہنچا سکتے ہیں؟';

  @override
  String get offerEtaNone => 'وقت نہیں بتایا';

  @override
  String inHours(int hours) {
    return '$hours گھنٹے میں';
  }

  @override
  String get tomorrow => 'کل';

  @override
  String get offerFromListing => 'میری فاضل خوراک کی فہرست سے';

  @override
  String get offerNoListing => 'کوئی نہیں';

  @override
  String get sendOffer => 'پیشکش بھیجیں';

  @override
  String get offerSent => 'پیشکش بھیج دی گئی';

  @override
  String get acceptOffer => 'قبول کریں';

  @override
  String get offerAccepted => 'پیشکش قبول ہو گئی';

  @override
  String get withdrawOffer => 'واپس لیں';

  @override
  String get offerWithdrawn => 'پیشکش واپس لے لی گئی';

  @override
  String get noOffers => 'ابھی کوئی پیشکش نہیں۔';

  @override
  String get offerPending => 'زیر غور';

  @override
  String get offerAcceptedStatus => 'قبول شدہ';

  @override
  String get offerRejected => 'مسترد';

  @override
  String get offerWithdrawnStatus => 'واپس لی گئی';

  @override
  String get myOffers => 'میری پیشکشیں';

  @override
  String get etaLabel => 'ڈیلیوری تک';

  @override
  String get noMyOffers => 'آپ نے ابھی تک کوئی پیشکش نہیں کی۔';

  @override
  String get surplusTitle => 'فاضل خوراک';

  @override
  String get publishSurplus => 'فاضل خوراک شائع کریں';

  @override
  String get myListings => 'میری فہرستیں';

  @override
  String get listingProduct => 'چیز';

  @override
  String get listingUnit => 'اکائی';

  @override
  String get listingExpiry => 'دستیاب رہے گی';

  @override
  String get listingBranchAddress => 'برانچ کا پتہ (اختیاری)';

  @override
  String get foodSafeConfirm =>
      'میں تصدیق کرتا ہوں کہ یہ خوراک کھانے کے لیے محفوظ ہے';

  @override
  String get listingPublished => 'فاضل خوراک شائع ہو گئی';

  @override
  String get listingEmpty => 'فی الحال کوئی فاضل خوراک درج نہیں۔';

  @override
  String get takeDown => 'ہٹا دیں';

  @override
  String get listingTakenDown => 'فہرست ہٹا دی گئی';

  @override
  String get listingInactive => 'دستیاب نہیں';

  @override
  String expiresIn(String time) {
    return '$time میں ختم';
  }

  @override
  String get expiredLabel => 'میعاد ختم';

  @override
  String listedBy(String provider) {
    return '$provider کی طرف سے';
  }

  @override
  String hoursShort(int hours) {
    return '$hours گھنٹے';
  }

  @override
  String get providerOverview => 'آپ کی سرگرمی';

  @override
  String get activeListings => 'فعال فہرستیں';

  @override
  String get pendingOffers => 'زیر غور پیشکشیں';

  @override
  String get acceptedOffers => 'قبول شدہ پیشکشیں';

  @override
  String get setBranchFirst =>
      'فاضل خوراک شائع کرنے سے پہلے ڈیش بورڈ پر اپنی برانچ کی جگہ مقرر کریں۔';

  @override
  String get donationsTitle => 'عطیات';

  @override
  String get offerDonation => 'عطیہ پیش کریں';

  @override
  String get donationDescription => 'آپ کیا عطیہ کرنا چاہتے ہیں؟';

  @override
  String get donationMode => 'یہ ان تک کیسے پہنچے گا؟';

  @override
  String get modePickup => 'وہ خود لے جائیں';

  @override
  String get modeDropoff => 'میں پہنچا دوں گا';

  @override
  String get donationSent => 'عطیے کی پیشکش بھیج دی گئی';

  @override
  String get myDonations => 'میری عطیہ پیشکشیں';

  @override
  String get donationInbox => 'عطیہ پیشکشیں';

  @override
  String get noDonations => 'ابھی کوئی عطیہ پیشکش نہیں۔';

  @override
  String donationFrom(String name) {
    return '$name کی طرف سے';
  }

  @override
  String donationTo(String name) {
    return '$name کے لیے';
  }

  @override
  String get donationPending => 'زیر غور';

  @override
  String get donationAccepted => 'قبول شدہ';

  @override
  String get donationDeclined => 'مسترد';

  @override
  String get donationCompleted => 'مکمل';

  @override
  String get donationCancelled => 'منسوخ';

  @override
  String get actDonationAccept => 'قبول کریں';

  @override
  String get actDonationDecline => 'مسترد کریں';

  @override
  String get actDonationComplete => 'مکمل نشان زد کریں';

  @override
  String get actDonationCancel => 'پیشکش منسوخ کریں';

  @override
  String get donationUpdated => 'عطیہ پیشکش اپ ڈیٹ ہو گئی';

  @override
  String get notificationsTitle => 'اطلاعات';

  @override
  String get markAllRead => 'سب پڑھے ہوئے نشان زد کریں';

  @override
  String get noNotifications => 'ابھی کوئی اطلاع نہیں۔';

  @override
  String get today => 'آج';

  @override
  String get yesterday => 'کل';

  @override
  String get reportAction => 'رپورٹ کریں';

  @override
  String get reportTitle => 'مسئلے کی رپورٹ کریں';

  @override
  String get reportReason => 'کیا مسئلہ ہے؟';

  @override
  String get reportSent => 'شکریہ۔ ایک منتظم اس کا جائزہ لے گا۔';

  @override
  String get reportSend => 'رپورٹ بھیجیں';

  @override
  String get adminTitle => 'انتظامیہ';

  @override
  String get adminOverview => 'جائزہ';

  @override
  String get statPending => 'زیر التوا منظوریاں';

  @override
  String get statOpenRequests => 'فعال درخواستیں';

  @override
  String get statDistributed => 'پہنچائی گئی درخواستیں';

  @override
  String get statPeopleServed => 'مستفید افراد';

  @override
  String get statOpenReports => 'کھلی رپورٹیں';

  @override
  String get statActiveListings => 'فعال فہرستیں';

  @override
  String get verificationQueue => 'منظوری کی قطار';

  @override
  String get allUsers => 'صارفین';

  @override
  String get reportsTitle => 'رپورٹیں';

  @override
  String get approve => 'منظور کریں';

  @override
  String get reject => 'مسترد کریں';

  @override
  String get banUser => 'پابندی لگائیں';

  @override
  String get unbanUser => 'پابندی ہٹائیں';

  @override
  String get bannedLabel => 'پابندی شدہ';

  @override
  String get verifApproved => 'منظور شدہ';

  @override
  String get verifPending => 'زیر غور';

  @override
  String get verifRejected => 'مسترد';

  @override
  String get searchUsers => 'نام سے تلاش کریں';

  @override
  String get noPending => 'کوئی منظوری کا منتظر نہیں۔';

  @override
  String get noUsers => 'کوئی صارف نہیں ملا۔';

  @override
  String get noReports => 'کوئی رپورٹ نہیں۔';

  @override
  String get markReviewed => 'جائزہ مکمل';

  @override
  String get dismiss => 'خارج کریں';

  @override
  String get targetRequest => 'درخواست';

  @override
  String get targetCandidate => 'امیدوار';

  @override
  String get targetProvider => 'فراہم کنندہ';

  @override
  String get targetListing => 'فہرست';

  @override
  String reportBy(String name) {
    return '$name نے رپورٹ کیا';
  }

  @override
  String get userUpdated => 'صارف اپ ڈیٹ ہو گیا';

  @override
  String get reportUpdated => 'رپورٹ اپ ڈیٹ ہو گئی';

  @override
  String get reportStatusOpen => 'کھلی';

  @override
  String get reportStatusReviewed => 'جائزہ لیا گیا';

  @override
  String get reportStatusDismissed => 'خارج';

  @override
  String get openTarget => 'کھولیں';
}
