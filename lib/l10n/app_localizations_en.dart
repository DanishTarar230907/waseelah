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
}
