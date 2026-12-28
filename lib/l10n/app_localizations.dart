import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'LikhLo'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your simple money notebook'**
  String get tagline;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A simple place to write down money you lent or borrowed.'**
  String get onbWelcomeBody;

  /// No description provided for @onbTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Know who owes whom'**
  String get onbTrackTitle;

  /// No description provided for @onbTrackBody.
  ///
  /// In en, this message translates to:
  /// **'Add a person, then write down every amount you gave or received. LikhLo works out the balance for you.'**
  String get onbTrackBody;

  /// No description provided for @onbPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Private and offline'**
  String get onbPrivacyTitle;

  /// No description provided for @onbPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your records stay on this phone. There is no login, no internet and no ads. LikhLo only keeps records: it does not send, receive or lend money.'**
  String get onbPrivacyBody;

  /// No description provided for @onbBackupNote.
  ///
  /// In en, this message translates to:
  /// **'Make a backup now and then. If the phone is lost, records without a backup cannot be recovered.'**
  String get onbBackupNote;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @willGet.
  ///
  /// In en, this message translates to:
  /// **'You will get'**
  String get willGet;

  /// No description provided for @willGive.
  ///
  /// In en, this message translates to:
  /// **'You will give'**
  String get willGive;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @netBalance.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get netBalance;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get searchPeople;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterGet.
  ///
  /// In en, this message translates to:
  /// **'Will get'**
  String get filterGet;

  /// No description provided for @filterGive.
  ///
  /// In en, this message translates to:
  /// **'Will give'**
  String get filterGive;

  /// No description provided for @filterSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get filterSettled;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest activity'**
  String get sortRecent;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortAmount.
  ///
  /// In en, this message translates to:
  /// **'Largest amount'**
  String get sortAmount;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addPerson;

  /// No description provided for @editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get editPerson;

  /// No description provided for @deletePerson.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get deletePerson;

  /// No description provided for @emptyPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'No one here yet'**
  String get emptyPeopleTitle;

  /// No description provided for @emptyPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Add the first person you gave money to or took money from.'**
  String get emptyPeopleBody;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No one matches your search or filter.'**
  String get noMatches;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get nameRequired;

  /// No description provided for @tooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. Use at most {max} characters.'**
  String tooLong(int max);

  /// No description provided for @duplicateName.
  ///
  /// In en, this message translates to:
  /// **'You already have someone with this name. Saving will add another.'**
  String get duplicateName;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @deletePersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deletePersonTitle(String name);

  /// No description provided for @deletePersonBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{This person has no entries. This cannot be undone.} =1{This person and 1 entry will be deleted forever. This cannot be undone.} other{This person and all {count} entries will be deleted forever. This cannot be undone.}}'**
  String deletePersonBody(int count);

  /// No description provided for @personDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String personDeleted(String name);

  /// No description provided for @personNotFound.
  ///
  /// In en, this message translates to:
  /// **'This person no longer exists.'**
  String get personNotFound;

  /// No description provided for @entryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists.'**
  String get entryNotFound;

  /// No description provided for @iGave.
  ///
  /// In en, this message translates to:
  /// **'I gave'**
  String get iGave;

  /// No description provided for @iReceived.
  ///
  /// In en, this message translates to:
  /// **'I received'**
  String get iReceived;

  /// No description provided for @iGaveHint.
  ///
  /// In en, this message translates to:
  /// **'They owe you more'**
  String get iGaveHint;

  /// No description provided for @iReceivedHint.
  ///
  /// In en, this message translates to:
  /// **'They owe you less, or you owe them'**
  String get iReceivedHint;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @clearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Remove due date'**
  String get clearDueDate;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeleted;

  /// No description provided for @amountEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get amountEmpty;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, like 1500 or 1500.50'**
  String get amountInvalid;

  /// No description provided for @amountZero.
  ///
  /// In en, this message translates to:
  /// **'Amount must be more than zero'**
  String get amountZero;

  /// No description provided for @amountDecimals.
  ///
  /// In en, this message translates to:
  /// **'Use at most 2 digits after the point'**
  String get amountDecimals;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This amount is too large'**
  String get amountTooLarge;

  /// No description provided for @dueBeforeDate.
  ///
  /// In en, this message translates to:
  /// **'Due date cannot be before the entry date'**
  String get dueBeforeDate;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance: {side} {amount}'**
  String balanceAfter(String side, String amount);

  /// No description provided for @balanceAfterSettled.
  ///
  /// In en, this message translates to:
  /// **'Balance: settled'**
  String get balanceAfterSettled;

  /// No description provided for @emptyEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get emptyEntriesTitle;

  /// No description provided for @emptyEntriesBody.
  ///
  /// In en, this message translates to:
  /// **'Use the buttons below to write down what you gave or received.'**
  String get emptyEntriesBody;

  /// No description provided for @settleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get settleUp;

  /// No description provided for @settleTitle.
  ///
  /// In en, this message translates to:
  /// **'Settle up with {name}?'**
  String settleTitle(String name);

  /// No description provided for @settleBodyGet.
  ///
  /// In en, this message translates to:
  /// **'This adds an “I received” entry of {amount} dated today, so the balance becomes zero. It only updates your record; no money is moved.'**
  String settleBodyGet(String amount);

  /// No description provided for @settleBodyGive.
  ///
  /// In en, this message translates to:
  /// **'This adds an “I gave” entry of {amount} dated today, so the balance becomes zero. It only updates your record; no money is moved.'**
  String settleBodyGive(String amount);

  /// No description provided for @settledDone.
  ///
  /// In en, this message translates to:
  /// **'Balance is now settled'**
  String get settledDone;

  /// No description provided for @settlementLabel.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get settlementLabel;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @dueDates.
  ///
  /// In en, this message translates to:
  /// **'Due dates'**
  String get dueDates;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get dueSoon;

  /// No description provided for @dueLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get dueLater;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @overdueBy.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String overdueBy(int days);

  /// No description provided for @dueIn.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} =1{Due tomorrow} other{Due in {days} days}}'**
  String dueIn(int days);

  /// No description provided for @emptyDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due'**
  String get emptyDueTitle;

  /// No description provided for @emptyDueBody.
  ///
  /// In en, this message translates to:
  /// **'Unpaid entries with a due date will show here.'**
  String get emptyDueBody;

  /// No description provided for @dueExplain.
  ///
  /// In en, this message translates to:
  /// **'Repayments are counted against the earliest due entry first.'**
  String get dueExplain;

  /// No description provided for @partOf.
  ///
  /// In en, this message translates to:
  /// **'{part} left of {total}'**
  String partOf(String part, String total);

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a reminder'**
  String get reminderTitle;

  /// No description provided for @reminderHelp.
  ///
  /// In en, this message translates to:
  /// **'Change the message if you like. Nothing is sent until you choose an app and send it yourself.'**
  String get reminderHelp;

  /// No description provided for @reminderMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get reminderMessage;

  /// No description provided for @reminderEmpty.
  ///
  /// In en, this message translates to:
  /// **'The message is empty'**
  String get reminderEmpty;

  /// No description provided for @reminderGet.
  ///
  /// In en, this message translates to:
  /// **'Hello {name},\n\nA friendly reminder: according to my record, {amount} is still to be paid to me. Please pay when it is convenient for you. If your record is different, kindly let me know.\n\nThank you!'**
  String reminderGet(String name, String amount);

  /// No description provided for @reminderGive.
  ///
  /// In en, this message translates to:
  /// **'Hello {name},\n\nAccording to my record, I still have to pay you {amount}. If your record is different, kindly let me know.\n\nThank you!'**
  String reminderGive(String name, String amount);

  /// No description provided for @statement.
  ///
  /// In en, this message translates to:
  /// **'PDF statement'**
  String get statement;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodCustom.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get periodCustom;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toDate;

  /// No description provided for @rangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The start date is after the end date.'**
  String get rangeInvalid;

  /// No description provided for @createPdf.
  ///
  /// In en, this message translates to:
  /// **'Create and share PDF'**
  String get createPdf;

  /// No description provided for @creatingPdf.
  ///
  /// In en, this message translates to:
  /// **'Creating PDF…'**
  String get creatingPdf;

  /// No description provided for @entriesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries in this period} =1{1 entry in this period} other{{count} entries in this period}}'**
  String entriesInPeriod(int count);

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get statementTitle;

  /// No description provided for @stmtFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get stmtFor;

  /// No description provided for @stmtPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get stmtPhone;

  /// No description provided for @stmtPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get stmtPeriod;

  /// No description provided for @stmtCreated.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get stmtCreated;

  /// No description provided for @stmtRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String stmtRange(String from, String to);

  /// No description provided for @stmtDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stmtDetails;

  /// No description provided for @stmtOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get stmtOpening;

  /// No description provided for @stmtClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get stmtClosing;

  /// No description provided for @stmtTotals.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get stmtTotals;

  /// No description provided for @stmtFooter.
  ///
  /// In en, this message translates to:
  /// **'Personal record made with LikhLo. Not a bank or legal document.'**
  String get stmtFooter;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pageOf(int page, int total);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get currencySymbol;

  /// No description provided for @currencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown before every amount. Amounts are not converted.'**
  String get currencyHelp;

  /// No description provided for @currencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 to {max} characters'**
  String currencyInvalid(int max);

  /// No description provided for @sectionGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sectionGeneral;

  /// No description provided for @sectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get sectionSecurity;

  /// No description provided for @sectionData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get sectionData;

  /// No description provided for @sectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get sectionInfo;

  /// No description provided for @pinLock.
  ///
  /// In en, this message translates to:
  /// **'PIN lock'**
  String get pinLock;

  /// No description provided for @pinOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get pinOn;

  /// No description provided for @pinOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get pinOff;

  /// No description provided for @pinCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN'**
  String get pinCreate;

  /// No description provided for @pinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get pinChange;

  /// No description provided for @pinRemove.
  ///
  /// In en, this message translates to:
  /// **'Turn off PIN'**
  String get pinRemove;

  /// No description provided for @pinWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'A forgotten PIN cannot be recovered'**
  String get pinWarningTitle;

  /// No description provided for @pinWarning.
  ///
  /// In en, this message translates to:
  /// **'There is no reset and no one can unlock the app for you. If you forget the PIN, the only way back in is to clear the app’s data, which deletes all your records. Write the PIN down somewhere safe and keep a backup.'**
  String get pinWarning;

  /// No description provided for @pinUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand, continue'**
  String get pinUnderstand;

  /// No description provided for @pinEnterNew.
  ///
  /// In en, this message translates to:
  /// **'Enter a new PIN ({min} to {max} digits)'**
  String pinEnterNew(int min, int max);

  /// No description provided for @pinRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enter the new PIN again'**
  String get pinRepeat;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Start again.'**
  String get pinMismatch;

  /// No description provided for @pinEnterCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get pinEnterCurrent;

  /// No description provided for @pinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnter;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get pinWrong;

  /// No description provided for @pinWait.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Try again in {time}.'**
  String pinWait(String time);

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN lock is on'**
  String get pinSaved;

  /// No description provided for @pinRemoved.
  ///
  /// In en, this message translates to:
  /// **'PIN lock is off'**
  String get pinRemoved;

  /// No description provided for @pinError.
  ///
  /// In en, this message translates to:
  /// **'The PIN could not be checked. Close the app and try again.'**
  String get pinError;

  /// No description provided for @pinDigits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No digits entered} =1{1 digit entered} other{{count} digits entered}}'**
  String pinDigits(int count);

  /// No description provided for @pinBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pinBackspace;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @pinLockInfo.
  ///
  /// In en, this message translates to:
  /// **'The app locks every time you leave it. Screenshots are also blocked while the PIN is on.'**
  String get pinLockInfo;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupRestore;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupExport;

  /// No description provided for @backupExportBody.
  ///
  /// In en, this message translates to:
  /// **'Creates one file with all people, entries and your currency symbol. You choose where to save it.'**
  String get backupExportBody;

  /// No description provided for @backupUnencrypted.
  ///
  /// In en, this message translates to:
  /// **'The backup file is not encrypted. Anyone who gets the file can read all your records, even if you use a PIN. Keep it somewhere private.'**
  String get backupUnencrypted;

  /// No description provided for @backupSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get backupSaveFile;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupImport;

  /// No description provided for @backupImportBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a LikhLo backup file. You will see what is inside before anything changes.'**
  String get backupImportBody;

  /// No description provided for @backupChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose backup file'**
  String get backupChooseFile;

  /// No description provided for @restorePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restorePreviewTitle;

  /// No description provided for @restoreMade.
  ///
  /// In en, this message translates to:
  /// **'Backup made'**
  String get restoreMade;

  /// No description provided for @restorePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get restorePeople;

  /// No description provided for @restoreEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get restoreEntries;

  /// No description provided for @restoreReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Everything now in the app ({people, plural, =1{1 person} other{{people} people}}, {entries, plural, =1{1 entry} other{{entries} entries}}) will be replaced. This cannot be undone.'**
  String restoreReplaceWarning(int people, int entries);

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace my data'**
  String get restoreConfirm;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Your existing records were not changed.'**
  String get restoreFailed;

  /// No description provided for @backupErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to be a LikhLo backup.'**
  String get backupErrTooLarge;

  /// No description provided for @backupErrNotJson.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be read as a backup.'**
  String get backupErrNotJson;

  /// No description provided for @backupErrNotLikhLo.
  ///
  /// In en, this message translates to:
  /// **'This is not a LikhLo backup file.'**
  String get backupErrNotLikhLo;

  /// No description provided for @backupErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of LikhLo. Update the app first.'**
  String get backupErrNewer;

  /// No description provided for @backupErrDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged or was changed, so it was not restored.'**
  String get backupErrDamaged;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAll;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All people, entries, settings and the PIN will be deleted from this phone forever. Backup files you saved elsewhere are not deleted.'**
  String get deleteAllBody;

  /// No description provided for @deleteAllCheck.
  ///
  /// In en, this message translates to:
  /// **'I understand this cannot be undone'**
  String get deleteAllCheck;

  /// No description provided for @deleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteAllConfirm;

  /// No description provided for @deleteAllDone.
  ///
  /// In en, this message translates to:
  /// **'All data deleted'**
  String get deleteAllDone;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'LikhLo is a simple notebook for money you lent or borrowed. It only keeps records. It is not a bank, wallet or lender, it does not move money or charge interest, and it does not give financial advice.'**
  String get aboutBody;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licenses;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorLoad.
  ///
  /// In en, this message translates to:
  /// **'Your records could not be loaded.'**
  String get errorLoad;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you typed has not been saved.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get call;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String durationMinutes(int count);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String durationSeconds(int count);

  /// No description provided for @stmtGet.
  ///
  /// In en, this message translates to:
  /// **'I will get'**
  String get stmtGet;

  /// No description provided for @stmtGive.
  ///
  /// In en, this message translates to:
  /// **'I will give'**
  String get stmtGive;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
