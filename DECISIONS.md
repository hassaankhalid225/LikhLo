# Decisions

| Topic | Decision | Reason |
| --- | --- | --- |
| Language | **English only.** The original plan had English and Urdu; the owner asked during development to remove all Urdu. Language choice, Urdu reminder, policy and store text were removed. Text still goes through Flutter's official localization (`lib/l10n/app_en.arb`), so a language can be added later. | Owner's request |
| Names and notes in other scripts | People can still type names and notes in any script. Noto Sans Arabic stays bundled so they display correctly in the app and PDF. | Otherwise such names could show as empty boxes |
| Balance sign | "I gave" is positive, "I received" is negative. Defined only in `lib/domain/ledger.dart`; the SQL version is tested against it. | One source of truth |
| Money | Integer paisa. A single entry can be up to 999,999,999,999.99. Input such as `12,50` is rejected and not guessed. | No rounding errors or silent misreading |
| Number grouping | 1,234,567 for display; 12,34,567 is accepted when typing. | Used by Pakistani banks and wallets |
| Entry dates | Whole days, not timestamps. New entries cannot be dated in the future. | Days never shift with the time zone; settle up is always last |
| Due amounts | Repayments count against the earliest due entry first. Only the unpaid part of an entry is shown as due. | A partly repaid debt should not show as fully overdue |
| Settle up | Adds a normal entry marked as a settlement, with undo. | History stays complete |
| Entry colours | Green and red are used only for balances; entries use neutral icons with labels. | "I gave" in red next to "will get" in green confuses people |
| PDF | Pages are drawn with Flutter's text engine at 200 dpi and placed in a small PDF written by the app. | Correct output for any script and no PDF package. Trade-off: text in the PDF cannot be selected or searched |
| PDF wording | First person ("I will get"). | The reader is usually the other person |
| PIN | 4 to 8 digits, PBKDF2-HMAC-SHA256, random salt, 60,000 rounds, kept in Keystore-backed storage. Wrong attempts 5, 6, 7 and 8+ wait 30 s, 1 min, 5 min and 15 min. | A short PIN is limited by nature; the delay and Keystore do most of the work |
| PIN read errors | The app stays locked. | Failing open would defeat the PIN |
| Lock moment | Every time the app leaves the screen, including for the file picker. Screenshots and the recent-apps preview are blocked while the PIN is on. | As specified |
| Database encryption | None; the file is in private app storage. The privacy policy says so. | Extra native code for little gain on a locked phone |
| Backup | Plain JSON with people, entries and currency symbol. The PIN and theme are not included. | A restore must never lock someone out |
| Delete all data | Also removes settings and the PIN and returns to the first screen. | "All" should mean all |
| Permissions | None. Risky ones are also listed with `tools:node="remove"`, so a plugin update cannot add them. | Privacy rule |
| Missing signing key | The release build is unsigned; it never falls back to the debug key. | A debug-signed upload would fail later and less clearly |
| Packages | Riverpod, Drift, go_router, path_provider, flutter_secure_storage, share_plus, file_picker, crypto, intl, path. Icons and splash are plain Android resources. | As few as possible |
| minSdk | 24 (Android 7), Flutter's current minimum. | |
