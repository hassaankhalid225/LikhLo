// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LikhLo';

  @override
  String get tagline => 'Your simple money notebook';

  @override
  String get onbWelcomeTitle => 'Welcome';

  @override
  String get onbWelcomeBody =>
      'A simple place to write down money you lent or borrowed.';

  @override
  String get onbTrackTitle => 'Know who owes whom';

  @override
  String get onbTrackBody =>
      'Add a person, then write down every amount you gave or received. LikhLo works out the balance for you.';

  @override
  String get onbPrivacyTitle => 'Private and offline';

  @override
  String get onbPrivacyBody =>
      'Your records stay on this phone. There is no login, no internet and no ads. LikhLo only keeps records: it does not send, receive or lend money.';

  @override
  String get onbBackupNote =>
      'Make a backup now and then. If the phone is lost, records without a backup cannot be recovered.';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get getStarted => 'Get started';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get willGet => 'You will get';

  @override
  String get willGive => 'You will give';

  @override
  String get settled => 'Settled';

  @override
  String get netBalance => 'Net balance';

  @override
  String get people => 'People';

  @override
  String get searchPeople => 'Search by name or phone';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterAll => 'All';

  @override
  String get filterGet => 'Will get';

  @override
  String get filterGive => 'Will give';

  @override
  String get filterSettled => 'Settled';

  @override
  String get sort => 'Sort';

  @override
  String get sortRecent => 'Latest activity';

  @override
  String get sortName => 'Name';

  @override
  String get sortAmount => 'Largest amount';

  @override
  String get addPerson => 'Add person';

  @override
  String get editPerson => 'Edit person';

  @override
  String get deletePerson => 'Delete person';

  @override
  String get emptyPeopleTitle => 'No one here yet';

  @override
  String get emptyPeopleBody =>
      'Add the first person you gave money to or took money from.';

  @override
  String get noMatches => 'No one matches your search or filter.';

  @override
  String get showAll => 'Show all';

  @override
  String get name => 'Name';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get nameRequired => 'Please enter a name';

  @override
  String tooLong(int max) {
    return 'Too long. Use at most $max characters.';
  }

  @override
  String get duplicateName =>
      'You already have someone with this name. Saving will add another.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get ok => 'OK';

  @override
  String get share => 'Share';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String deletePersonTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deletePersonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This person and all $count entries will be deleted forever. This cannot be undone.',
      one: 'This person and 1 entry will be deleted forever. This cannot be undone.',
      zero: 'This person has no entries. This cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String personDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get personNotFound => 'This person no longer exists.';

  @override
  String get entryNotFound => 'This entry no longer exists.';

  @override
  String get iGave => 'I gave';

  @override
  String get iReceived => 'I received';

  @override
  String get iGaveHint => 'They owe you more';

  @override
  String get iReceivedHint => 'They owe you less, or you owe them';

  @override
  String get amount => 'Amount';

  @override
  String get date => 'Date';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get dueDate => 'Due date';

  @override
  String get noDueDate => 'No due date';

  @override
  String get clearDueDate => 'Remove due date';

  @override
  String get addEntry => 'Add entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get entryDeleted => 'Entry deleted';

  @override
  String get amountEmpty => 'Please enter an amount';

  @override
  String get amountInvalid => 'Enter a number, like 1500 or 1500.50';

  @override
  String get amountZero => 'Amount must be more than zero';

  @override
  String get amountDecimals => 'Use at most 2 digits after the point';

  @override
  String get amountTooLarge => 'This amount is too large';

  @override
  String get dueBeforeDate => 'Due date cannot be before the entry date';

  @override
  String get history => 'History';

  @override
  String get balance => 'Balance';

  @override
  String balanceAfter(String side, String amount) {
    return 'Balance: $side $amount';
  }

  @override
  String get balanceAfterSettled => 'Balance: settled';

  @override
  String get emptyEntriesTitle => 'No entries yet';

  @override
  String get emptyEntriesBody =>
      'Use the buttons below to write down what you gave or received.';

  @override
  String get settleUp => 'Settle up';

  @override
  String settleTitle(String name) {
    return 'Settle up with $name?';
  }

  @override
  String settleBodyGet(String amount) {
    return 'This adds an “I received” entry of $amount dated today, so the balance becomes zero. It only updates your record; no money is moved.';
  }

  @override
  String settleBodyGive(String amount) {
    return 'This adds an “I gave” entry of $amount dated today, so the balance becomes zero. It only updates your record; no money is moved.';
  }

  @override
  String get settledDone => 'Balance is now settled';

  @override
  String get settlementLabel => 'Settle up';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get dueDates => 'Due dates';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueSoon => 'Next 7 days';

  @override
  String get dueLater => 'Later';

  @override
  String get upcoming => 'Upcoming';

  @override
  String overdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String dueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get emptyDueTitle => 'Nothing is due';

  @override
  String get emptyDueBody => 'Unpaid entries with a due date will show here.';

  @override
  String get dueExplain =>
      'Repayments are counted against the earliest due entry first.';

  @override
  String partOf(String part, String total) {
    return '$part left of $total';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderTitle => 'Share a reminder';

  @override
  String get reminderHelp =>
      'Change the message if you like. Nothing is sent until you choose an app and send it yourself.';

  @override
  String get reminderMessage => 'Message';

  @override
  String get reminderEmpty => 'The message is empty';

  @override
  String reminderGet(String name, String amount) {
    return 'Hello $name,\n\nA friendly reminder: according to my record, $amount is still to be paid to me. Please pay when it is convenient for you. If your record is different, kindly let me know.\n\nThank you!';
  }

  @override
  String reminderGive(String name, String amount) {
    return 'Hello $name,\n\nAccording to my record, I still have to pay you $amount. If your record is different, kindly let me know.\n\nThank you!';
  }

  @override
  String get statement => 'PDF statement';

  @override
  String get period => 'Period';

  @override
  String get periodAll => 'All time';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodCustom => 'Choose dates';

  @override
  String get fromDate => 'From';

  @override
  String get toDate => 'To';

  @override
  String get rangeInvalid => 'The start date is after the end date.';

  @override
  String get createPdf => 'Create and share PDF';

  @override
  String get creatingPdf => 'Creating PDF…';

  @override
  String entriesInPeriod(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries in this period',
      one: '1 entry in this period',
      zero: 'No entries in this period',
    );
    return '$_temp0';
  }

  @override
  String get statementTitle => 'Account statement';

  @override
  String get stmtFor => 'For';

  @override
  String get stmtPhone => 'Phone';

  @override
  String get stmtPeriod => 'Period';

  @override
  String get stmtCreated => 'Created on';

  @override
  String stmtRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get stmtDetails => 'Details';

  @override
  String get stmtOpening => 'Opening balance';

  @override
  String get stmtClosing => 'Closing balance';

  @override
  String get stmtTotals => 'Total';

  @override
  String get stmtFooter =>
      'Personal record made with LikhLo. Not a bank or legal document.';

  @override
  String pageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get currencySymbol => 'Currency symbol';

  @override
  String get currencyHelp =>
      'Shown before every amount. Amounts are not converted.';

  @override
  String currencyInvalid(int max) {
    return 'Enter 1 to $max characters';
  }

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionSecurity => 'Security';

  @override
  String get sectionData => 'Your data';

  @override
  String get sectionInfo => 'Information';

  @override
  String get pinLock => 'PIN lock';

  @override
  String get pinOn => 'On';

  @override
  String get pinOff => 'Off';

  @override
  String get pinCreate => 'Create a PIN';

  @override
  String get pinChange => 'Change PIN';

  @override
  String get pinRemove => 'Turn off PIN';

  @override
  String get pinWarningTitle => 'A forgotten PIN cannot be recovered';

  @override
  String get pinWarning =>
      'There is no reset and no one can unlock the app for you. If you forget the PIN, the only way back in is to clear the app’s data, which deletes all your records. Write the PIN down somewhere safe and keep a backup.';

  @override
  String get pinUnderstand => 'I understand, continue';

  @override
  String pinEnterNew(int min, int max) {
    return 'Enter a new PIN ($min to $max digits)';
  }

  @override
  String get pinRepeat => 'Enter the new PIN again';

  @override
  String get pinMismatch => 'The PINs did not match. Start again.';

  @override
  String get pinEnterCurrent => 'Enter your current PIN';

  @override
  String get pinEnter => 'Enter your PIN';

  @override
  String get pinWrong => 'Wrong PIN. Try again.';

  @override
  String pinWait(String time) {
    return 'Too many wrong attempts. Try again in $time.';
  }

  @override
  String get pinSaved => 'PIN lock is on';

  @override
  String get pinRemoved => 'PIN lock is off';

  @override
  String get pinError =>
      'The PIN could not be checked. Close the app and try again.';

  @override
  String pinDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count digits entered',
      one: '1 digit entered',
      zero: 'No digits entered',
    );
    return '$_temp0';
  }

  @override
  String get pinBackspace => 'Delete last digit';

  @override
  String get unlock => 'Unlock';

  @override
  String get pinLockInfo =>
      'The app locks every time you leave it. Screenshots are also blocked while the PIN is on.';

  @override
  String get backupRestore => 'Backup and restore';

  @override
  String get backupExport => 'Save a backup';

  @override
  String get backupExportBody =>
      'Creates one file with all people, entries and your currency symbol. You choose where to save it.';

  @override
  String get backupUnencrypted =>
      'The backup file is not encrypted. Anyone who gets the file can read all your records, even if you use a PIN. Keep it somewhere private.';

  @override
  String get backupSaveFile => 'Save backup file';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupImport => 'Restore a backup';

  @override
  String get backupImportBody =>
      'Choose a LikhLo backup file. You will see what is inside before anything changes.';

  @override
  String get backupChooseFile => 'Choose backup file';

  @override
  String get restorePreviewTitle => 'Restore this backup?';

  @override
  String get restoreMade => 'Backup made';

  @override
  String get restorePeople => 'People';

  @override
  String get restoreEntries => 'Entries';

  @override
  String restoreReplaceWarning(int people, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries entries',
      one: '1 entry',
    );
    return 'Everything now in the app ($_temp0, $_temp1) will be replaced. This cannot be undone.';
  }

  @override
  String get restoreConfirm => 'Replace my data';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreFailed =>
      'Restore failed. Your existing records were not changed.';

  @override
  String get backupErrTooLarge =>
      'This file is too large to be a LikhLo backup.';

  @override
  String get backupErrNotJson => 'This file cannot be read as a backup.';

  @override
  String get backupErrNotLikhLo => 'This is not a LikhLo backup file.';

  @override
  String get backupErrNewer =>
      'This backup was made by a newer version of LikhLo. Update the app first.';

  @override
  String get backupErrDamaged =>
      'This backup file is damaged or was changed, so it was not restored.';

  @override
  String get deleteAll => 'Delete all data';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String get deleteAllBody =>
      'All people, entries, settings and the PIN will be deleted from this phone forever. Backup files you saved elsewhere are not deleted.';

  @override
  String get deleteAllCheck => 'I understand this cannot be undone';

  @override
  String get deleteAllConfirm => 'Delete everything';

  @override
  String get deleteAllDone => 'All data deleted';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get about => 'About';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'LikhLo is a simple notebook for money you lent or borrowed. It only keeps records. It is not a bank, wallet or lender, it does not move money or charge interest, and it does not give financial advice.';

  @override
  String get developer => 'Developer';

  @override
  String get contact => 'Contact';

  @override
  String get licenses => 'Open-source licences';

  @override
  String get copied => 'Copied';

  @override
  String get copy => 'Copy';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorLoad => 'Your records could not be loaded.';

  @override
  String get loading => 'Loading…';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'What you typed has not been saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get call => 'Phone';

  @override
  String get note => 'Note';

  @override
  String get moreActions => 'More actions';

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get stmtGet => 'I will get';

  @override
  String get stmtGive => 'I will give';
}
