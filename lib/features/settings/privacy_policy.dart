import '../../core/app_info.dart';

/// The policy text, readable offline. store/privacy-policy.html is generated
/// from this list by tool/privacy_html.dart, so both always match.
const List<(String, String)> privacyPolicy = [
  (
    'In short',
    'LikhLo works fully offline. The developer does not collect, receive, '
        'sell or share any of your data. Effective date: 28 December 2026.',
  ),
  (
    'What the app stores',
    'The names, phone numbers, notes, amounts and dates that you type, and '
        'your app settings. Phone numbers are typed by you; the app cannot '
        'read your contacts. All of this is kept in the app’s private '
        'storage on your phone.',
  ),
  (
    'What the app does not do',
    'LikhLo has no login, ads, analytics, crash reporting or server. It does '
        'not have permission to use the internet, contacts, SMS, phone '
        'calls, location, camera or your files.',
  ),
  (
    'When information leaves the app',
    'Only when you choose it. You can share a reminder message or a PDF '
        'statement with an app you pick, and you can save a backup file to a '
        'place you pick. If you pick another app or a cloud folder, that '
        'service’s own privacy policy applies. Names and amounts in a '
        'message, statement or backup may be about other people, so share '
        'them with care.',
  ),
  (
    'Backup files are not encrypted',
    'Anyone who gets a backup file can read it. Android’s automatic cloud '
        'backup and device transfer are turned off for this app, so your '
        'records are only copied if you save a backup yourself.',
  ),
  (
    'PIN lock',
    'If you turn on the PIN, only a salted hash of it is kept, in encrypted '
        'storage on your phone. The PIN itself is never stored. A forgotten '
        'PIN cannot be recovered. The records inside the app are not '
        'separately encrypted; the PIN controls opening the app.',
  ),
  (
    'Deleting your data',
    'You can delete an entry, a person, or everything (Settings, Delete all '
        'data). Uninstalling the app also removes its data from the phone. '
        'Files you shared or saved elsewhere must be deleted there.',
  ),
  (
    'Children',
    'LikhLo is made for adults who keep their own money records. It is not '
        'directed at children.',
  ),
  (
    'Changes and contact',
    'If this policy changes, the new text will come with an app update. '
        'Developer: $developerName. Questions: $contactEmail',
  ),
];
