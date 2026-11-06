// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Guardimal';

  @override
  String get welcome => 'Welcome to the farm';

  @override
  String get places => 'Places';

  @override
  String get hutches => 'Hutches';

  @override
  String get animalKinds => 'Animal kinds';

  @override
  String get today => 'Today';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get orWithEmail => 'or with email';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccountYet => 'No account yet? Create one';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorFieldRequired => 'Please fill in this field';

  @override
  String get errorPasswordShort => 'At least 6 characters';

  @override
  String get onboardingTitle => 'Welcome! Who are you?';

  @override
  String get createHouseholdTitle => 'New household';

  @override
  String get householdName => 'Household name';

  @override
  String get createHousehold => 'Create household';

  @override
  String get joinHouseholdTitle => 'I have an invite code';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get join => 'Join';

  @override
  String get invalidCode => 'This code does not exist';

  @override
  String get ownerInviteCode => 'Code for owners';

  @override
  String get ownerInviteHint =>
      'Share this code with family who want to manage too.';

  @override
  String get createSitterInvite => 'Invite a sitter';

  @override
  String get sitterInviteHint => 'Choose the period the sitter has access.';

  @override
  String get from => 'From';

  @override
  String get until => 'Until';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get sitterCode => 'Code for the sitter';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleSitter => 'Sitter';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get copied => 'Copied';

  @override
  String get copy => 'Copy';
}
