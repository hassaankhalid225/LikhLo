# Closed testing: 12 testers for 14 days

New personal developer accounts must run a closed test with **at least 12
testers who stay opted in for 14 days in a row** before they can apply for
production access. Check the current rule in Play Console first; Google has
changed the numbers before. Organisation accounts may be exempt.

## Before day 1

1. Ask 15 to 20 people, so that a few can drop out. They need an Android phone
   (7.0 or newer) and a Google account.
2. Collect the Gmail addresses they use in the Play Store.
3. Play Console > Test and release > Testing > Closed testing: create a track,
   add an email list, upload the `.aab`, and send it for review.
4. When it is approved, copy the opt-in link and send the message below.

> Hello! Please help me test LikhLo, a small offline app for writing down money
> you lent or borrowed. 1) Open this link with the Google account you gave me:
> LINK 2) Tap "Become a tester" 3) Install from the Play Store 4) Keep it
> installed and use it now and then for 14 days. Please use made-up names and
> amounts. Thank you!

## During the 14 days

| Days | Ask testers to try |
| --- | --- |
| 1-2 | Install, onboarding, add three people and some entries |
| 3-4 | Edit and delete entries, undo, search, filter, sort |
| 5-6 | Due dates (one in the past, one in the future), settle up |
| 7-8 | Share a reminder and a PDF statement |
| 9-10 | Save a backup, delete all data, restore the backup |
| 11-12 | PIN lock, dark theme, larger font size in phone settings |
| 13-14 | Normal use, then fill in the feedback form |

- Check the number of opted-in testers in Play Console every day or two. If it
  falls below 12, invite more people at once: the 14 days must be unbroken.
- Fix real problems and upload an update with a higher version code. An update
  does not restart the 14 days.
- Write down feedback and what you changed. The production application asks how
  you found testers, what they said and what you improved. Answer truthfully.

## Feedback form template

Copy into Google Forms:

1. Phone model and Android version (short text)
2. How often did you use the app? (daily / a few times / once)
3. Could you add a person and an entry without help? (yes / no, what was hard?)
4. Were "You will get" and "You will give" clear? (1 to 5)
5. Was any balance wrong? Please describe the steps. (long text)
6. Was any text hard to read or cut off? Which screen? (long text)
7. Did the reminder or PDF work in the app you shared it to? (yes / no / not tried)
8. Did backup and restore work? (yes / no / not tried)
9. Did the PIN lock work as you expected? (yes / no / not tried)
10. Did the app crash or freeze? What were you doing? (long text)
11. What would you change first? (long text)
12. Overall rating (1 to 5)

Do not ask for real names, amounts or screenshots of real records.
