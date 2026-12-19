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
}
