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
  String get places => 'Locations';

  @override
  String get hutches => 'Specific locations';

  @override
  String get animalKinds => 'Animals';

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
  String get onboardingTitle => 'Welcome! What would you like to do?';

  @override
  String get createHouseholdTitle => 'Start a new household';

  @override
  String get createHouseholdSub => 'I\'m starting a new farm myself';

  @override
  String get joinHouseholdTitle => 'Join an existing household';

  @override
  String get joinHouseholdSub => 'I received an invite code';

  @override
  String get back => 'Back';

  @override
  String get infoTooltip => 'Explanation';

  @override
  String get placeInfo =>
      'A location is the physical place or address, for example the garden, the farm or grandpa\'s house.';

  @override
  String get hutchInfo =>
      'A specific location is the spot within a location where the animals live, for example the chicken coop, the barn or the meadow.';

  @override
  String get totalAnimals => 'Total number of animals';

  @override
  String get eggs => 'Eggs';

  @override
  String get eggsToday => 'Collected today';

  @override
  String get eggsThisWeek => 'This week';

  @override
  String get eggsThisMonth => 'This month';

  @override
  String get eggsThisYear => 'This year';

  @override
  String get eggsSameDayLastYear => 'Same day last year';

  @override
  String get eggsSameWeekLastYear => 'Same week last year';

  @override
  String get eggsSameMonthLastYear => 'Same month last year';

  @override
  String get eggsLastYear => 'Last year in total';

  @override
  String get eggsOverview => 'Overview';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String eggsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eggs',
      one: '1 egg',
    );
    return '$_temp0';
  }

  @override
  String weekLabel(int week) {
    return 'Week $week';
  }

  @override
  String get noEggsYet => 'No eggs recorded yet.';

  @override
  String get editEggs => 'Adjust number of eggs';

  @override
  String get addEgg => 'One more egg';

  @override
  String get removeEgg => 'One egg less';

  @override
  String get brooding => 'Brooding';

  @override
  String get addBrood => 'Add brooding period';

  @override
  String get editBrood => 'Edit brooding period';

  @override
  String get broodingNow => 'Brooding now';

  @override
  String get broodingPlanned => 'Planned';

  @override
  String get broodingFinished => 'Finished';

  @override
  String get noBroodsYet =>
      'No brooding periods yet. Add one to follow the days.';

  @override
  String get nobodyBrooding => 'Nobody is brooding now';

  @override
  String broodDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String broodDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'last day',
    );
    return '$_temp0';
  }

  @override
  String broodStartsIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Starts in $count days',
      one: 'Starts tomorrow',
    );
    return '$_temp0';
  }

  @override
  String broodPeriod(String start, String end) {
    return '$start – $end';
  }

  @override
  String broodDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get broodStart => 'Start date';

  @override
  String get broodEnd => 'End date';

  @override
  String get broodDays => 'Number of days';

  @override
  String get broodEggs => 'Number of eggs';

  @override
  String get broodWhere => 'Specific location (optional)';

  @override
  String get broodNoLocation => 'None';

  @override
  String get broodHint =>
      'Choose the number of days or the end date. The other one adjusts automatically.';

  @override
  String get createKindFirstShort => 'Create an animal first.';

  @override
  String get todayTasks => 'Tasks';

  @override
  String get todayEggs => 'Eggs';

  @override
  String get todayBrooding => 'Brooding';

  @override
  String get tasksNone => 'No tasks';

  @override
  String get openSettings => 'Settings';

  @override
  String get householdsTitle => 'Households';

  @override
  String householdOf(String name) {
    return '$name\'s household';
  }

  @override
  String get householdFallback => 'Household';

  @override
  String get activeHousehold => 'Active';

  @override
  String get joinAnotherHousehold => 'Join another household';

  @override
  String get leaveHousehold => 'Leave';

  @override
  String get leaveHouseholdTitle => 'Leave this household?';

  @override
  String get leaveHouseholdBody =>
      'You will no longer see this household\'s animals. You can join again later with the code.';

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

  @override
  String get settings => 'Settings';

  @override
  String get account => 'Account';

  @override
  String get householdSection => 'Household';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageNl => 'Nederlands';

  @override
  String get languageEn => 'English';

  @override
  String get invites => 'Invitations';

  @override
  String get greetingMorning => 'Good morning!';

  @override
  String get greetingAfternoon => 'Good afternoon!';

  @override
  String get greetingEvening => 'Good evening!';

  @override
  String progressDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get allDone => 'All done, great job! 🎉';

  @override
  String get whereLabel => 'Where';

  @override
  String get howManyLabel => 'How many animals';

  @override
  String get whenLabel => 'When';

  @override
  String get whatLabel => 'What and how much food';

  @override
  String get markDone => 'Mark as done';

  @override
  String get markUndone => 'Undo';

  @override
  String get feedingToday => 'Feeding today';

  @override
  String animalsCount(int count) {
    return '$count animals';
  }

  @override
  String get openKind => 'Everything about this animal';

  @override
  String get openLocation => 'View this specific location';

  @override
  String get description => 'Description';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get edit => 'Edit';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String photoCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String deleteConfirmTitle(String name) {
    return 'Delete \'$name\'?';
  }

  @override
  String get deletePlaceWarning =>
      'The location, all its specific locations and photos will be deleted.';

  @override
  String get deleteWarning => 'This cannot be undone.';

  @override
  String get addHutch => 'Add specific location';

  @override
  String get noHutchesYet => 'No specific locations in this location yet.';

  @override
  String get addPlace => 'Add location';

  @override
  String get addKind => 'Add animal';

  @override
  String get noPlacesYet =>
      'No locations yet. Add your garden or farm, for example.';

  @override
  String get noKindsYet =>
      'No animals yet. Add chickens or goats, for example.';

  @override
  String get household => 'Household';

  @override
  String get animals => 'Animals';

  @override
  String get history => 'History';

  @override
  String get appliesTo => 'Applies to';

  @override
  String get drinkAmountHint => 'e.g. a full bowl';

  @override
  String historyFeedDone(String what) {
    return '$what done';
  }

  @override
  String get historyCleaned => 'Cleaned';

  @override
  String get actionCleaned => 'Cleaned';

  @override
  String get actionCount => 'Count';

  @override
  String get pickAnimal => 'Which animal?';

  @override
  String get allLocations => 'All locations';

  @override
  String get lastCleaned => 'Last cleaned';

  @override
  String get notCleanedYet => 'Not recorded yet';

  @override
  String get cleanedNow => 'Cleaned just now';

  @override
  String get otherDate => 'Other date';

  @override
  String get changeAmount => 'Change amount';

  @override
  String cleanedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'Yesterday',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get noAnimalsYet => 'No animals at this specific location yet.';

  @override
  String get addAnimals => 'Add animals';

  @override
  String get animalKind => 'Animal';

  @override
  String get createKindFirst => 'First create an animal under \'Animals\'.';

  @override
  String get reasonInitial => 'Starting count';

  @override
  String get reasonBorn => 'Born';

  @override
  String get reasonDied => 'Died';

  @override
  String get reasonSold => 'Sold';

  @override
  String get reasonBought => 'Bought';

  @override
  String get reasonMoved => 'Moved';

  @override
  String get reasonOther => 'Other reason';

  @override
  String get noOtherHutches =>
      'There is no other specific location to move to.';

  @override
  String get moveTo => 'Move to';

  @override
  String get move => 'Move';

  @override
  String get removeFromHutch => 'Remove from this location';

  @override
  String currentCount(int count) {
    return 'Now: $count';
  }

  @override
  String newCount(int count) {
    return 'Becomes: $count';
  }

  @override
  String get whereAreThey => 'Where are they?';

  @override
  String get notInAnyHutch => 'This animal is not at any location.';

  @override
  String get noHistoryYet => 'No changes yet.';

  @override
  String get feedingPlan => 'Feeding plan';

  @override
  String get noFeedingPlan => 'No feeding plan yet.';

  @override
  String get feedFood => 'Food';

  @override
  String get feedAmount => 'Amount';

  @override
  String get feedAmountHint => 'e.g. 2 scoops';

  @override
  String get feedTimes => 'Times';

  @override
  String get drinkLabel => 'Drink';

  @override
  String get drinkHint => 'e.g. fresh water';

  @override
  String get feedNotesTitle => 'Notes';

  @override
  String get followsDefaultPlan => 'Follows the default plan';

  @override
  String get eatLabel => 'Food';

  @override
  String get drinkWhat => 'What';

  @override
  String get addTime => 'Add time';

  @override
  String get feedNotes => 'Water, medication, do not give...';

  @override
  String get feedingForThisHutch => 'Feeding plan for this specific location';

  @override
  String get nothingToFeed =>
      'Nothing to feed. Set a feeding plan with times on an animal.';

  @override
  String doneBy(String name) {
    return 'done by $name';
  }

  @override
  String get comments => 'Comments';

  @override
  String get noCommentsYet => 'No comments yet.';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get breeding => 'Breeding period';

  @override
  String get noBreedingPlan => 'No breeding period set.';

  @override
  String get breedingStart => 'Start';

  @override
  String get breedingEnd => 'End';

  @override
  String get pickDayMonth => 'Pick day and month';

  @override
  String checkEveryDays(int days) {
    return 'Check every $days days';
  }

  @override
  String breedingReminderBody(String kind) {
    return 'Time to check: $kind';
  }

  @override
  String get multiplePlacesQuestion => 'Where are your animals?';

  @override
  String get onePlaceAnswer => 'At 1 address';

  @override
  String get multiplePlacesAnswer => 'At multiple addresses';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get defaultPlaceName => 'Home';

  @override
  String get addOtherAddress => 'Add another address';

  @override
  String get checkEveryLabel => 'Check';

  @override
  String everyDays(int days) {
    return 'Every $days days';
  }

  @override
  String get incubator => 'Incubator';

  @override
  String get incubatorFilled => 'Add';

  @override
  String get incubatorTurned => 'Turned';

  @override
  String get incubatorWater => 'Water refilled';

  @override
  String get incubatorSettings => 'Temp. & humidity';

  @override
  String get incubatorHatched => 'Take out';

  @override
  String get incubatorNever => 'Not yet';

  @override
  String get incubatorWhen => 'When';

  @override
  String get incubatorEggs => 'Number of eggs';

  @override
  String get incubatorTemperature => 'Temperature (°C)';

  @override
  String get incubatorHumidity => 'Humidity (%)';

  @override
  String get logbook => 'Log';

  @override
  String get activity => 'Activity';

  @override
  String incubatorInside(int count) {
    return '$count eggs inside';
  }

  @override
  String incubatorHatchedTotal(int count) {
    return 'Total hatched: $count';
  }

  @override
  String incubatorHatchedCount(int count) {
    return '$count hatched';
  }
}
