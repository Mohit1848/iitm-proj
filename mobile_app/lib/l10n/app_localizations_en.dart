// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plant Whisperer Lite';

  @override
  String get fields => 'Fields';

  @override
  String get alerts => 'Alerts';

  @override
  String get welcomeMessage =>
      'Welcome to the Multimodal Agricultural Advisory App';

  @override
  String get loginButton => 'Login';

  @override
  String get logoutButton => 'Logout';

  @override
  String get settings => 'Settings';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get noFields => 'No fields available';

  @override
  String get noAlertsYet => 'No alerts yet';

  @override
  String get language => 'Language';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get loading => 'Loading...';

  @override
  String get errorOccurred => 'An error occurred. Please try again.';

  @override
  String get noNetwork => 'No internet connection.';

  @override
  String get submit => 'Submit';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get success => 'Success';

  @override
  String get failure => 'Failure';
}
