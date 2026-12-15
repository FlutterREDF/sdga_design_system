// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get login => 'Login';

  @override
  String get arabicNameLabel => 'Full name (Arabic)';

  @override
  String get arabicNameHelper => 'The keyboard opens in Arabic where supported';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHelper => 'The keyboard opens in English where supported';

  @override
  String get amountLabel => 'Amount (SAR)';

  @override
  String get amountHelper => 'Focusing the field selects the whole amount';

  @override
  String get nationalIdLabel => 'National ID';

  @override
  String get nationalIdHint => '10 digits';

  @override
  String get nationalIdRequired => 'National ID is required';

  @override
  String get nationalIdInvalid => 'Enter 10 digits starting with 1 or 2';

  @override
  String get nationalIdFormatTitle => 'National ID format';

  @override
  String get nationalIdFormatBody =>
      'Citizen IDs start with 1 and resident IDs start with 2. Both have 10 digits.';

  @override
  String get learnMore => 'Learn more';

  @override
  String get validate => 'Validate';

  @override
  String get ok => 'OK';

  @override
  String get dropdownKeyboardHint =>
      'Keyboard: use the arrow keys to highlight an option, Enter to select it and Esc to close the menu. Type to filter when search is on.';

  @override
  String get radioKeyboardHint => 'Use arrow keys to move between options';

  @override
  String get cityRiyadh => 'Riyadh';

  @override
  String get cityJeddah => 'Jeddah';

  @override
  String get cityDammam => 'Dammam';

  @override
  String get tooltipWideBody =>
      'This bubble uses constraints to grow up to 320px wide before the text wraps';

  @override
  String get endDrawerHint =>
      'With an end drawer and no actions, the app bar adds a button that opens it. In Arabic it appears on the left.';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get openDialog => 'Open Dialog';

  @override
  String get deleteFileTitle => 'Delete file?';

  @override
  String get deleteFileContent =>
      'This file will be permanently deleted from your documents. This action cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';
}
