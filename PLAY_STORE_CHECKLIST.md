# Play Store checklist

Things only you can do, in order. Play Console menus may be named slightly
differently by the time you read this.

## 1. Protect the signing key (do this first)

- [ ] Save `android/upload-keystore.jks` and `android/key.properties` in two
      safe places, for example a password manager and an offline USB drive.
- [ ] Never put them in git, chat or email.

## 2. Try the app on a real phone

- [ ] Install `app-release.apk` and go through every screen once.
- [ ] Share a reminder and a PDF to WhatsApp and open the PDF.
- [ ] Save a backup, delete all data, restore it.
- [ ] Turn on the PIN, leave the app, come back, unlock.
- [ ] If you can, also try an Android 15 or 16 phone.

## 3. Publish the privacy policy

- [ ] Put `store/privacy-policy.html` on a public web page, for example GitHub
      Pages. It must open without a login.
- [ ] Keep the URL for step 5.

## 4. Developer account

- [ ] Create a Google Play developer account (one-time fee) and finish identity
      verification. Your developer name and contact details may be shown.

## 5. Create the app

- [ ] Create app: name from `store/listing/listing.md`, English (US), App, Free.
- [ ] Main store listing: copy the texts and upload the icon, feature graphic
      and screenshots from `store/`.
- [ ] App content: privacy policy URL, ads, app access, target audience, data
      safety, content rating, financial features. Suggested answers are in
      `store/data-safety-and-rating.md`.
- [ ] Category: Finance describes the app best. Productivity is also accurate
      and may lead to fewer questions about financial services.
- [ ] Turn on Play App Signing when you upload the first bundle.

## 6. Closed test

- [ ] Upload `app-release.aab` to a closed testing track.
- [ ] Follow `store/closed-testing-guide.md`: 12 testers, 14 days in a row.
- [ ] Read the pre-launch report and fix any crash.

## 7. Go live

- [ ] Apply for production access and answer the questions truthfully.
- [ ] Create a production release, countries: Pakistan first, then others.
- [ ] Start with a staged rollout, for example 20 percent.

## Every update

- [ ] Raise the version (see README), run the tests, build, upload.
- [ ] If the app's use of data changes, update the policy and Data safety form.
- [ ] Google raises the required target SDK every year; watch for the email.
