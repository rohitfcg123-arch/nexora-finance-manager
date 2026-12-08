# Nexora Finance Manager

A browser-based starter app for importing bank statements, categorising transactions with IF/THEN rules, maintaining transaction notes, and exporting a CSV.

## Current features
- Import CSV and Excel (.xls/.xlsx) statements.
- Best-effort text extraction from digitally generated PDFs using PDF.js. Scanned PDFs and bank-specific layouts may not parse correctly.
- Categorise transactions with starter narration patterns or user-created rules.
- Rule conditions: amount threshold, narration contains, or debit/credit type; optional extra narration condition.
- Review/edit category, ledger/account and transaction notes.
- Basic inflow/outflow dashboard, category breakdown, duplicate skipping and CSV export.
- Browser localStorage persistence on the same browser/device.

## Run
Open `index.html` in a modern browser with an internet connection (third-party libraries load from CDNs), or enable GitHub Pages to publish it.

## Important limitations
- This is a prototype, not a production accounting system. Always verify extracted rows and rule assignments.
- No live bank connection, Account Aggregator integration, Firebase cloud sync, user login, or multi-device sync is implemented yet.
- Data currently stays in this browser's localStorage. Clearing browser data can erase it. Export CSV backups regularly.
- Do not upload real customer financial statements to a public website. If deploying for real use, make the repository and hosting access appropriate, implement authentication and strict per-user access rules, secure backend secrets, and review privacy/compliance requirements.
- Never provide a bank password, UPI PIN, or OTP to this app.


## Firebase Firestore security rules

- Rules source: [`firestore.rules`](./firestore.rules)
- Firebase CLI config: [`firebase.json`](./firebase.json)
- Rules allow authenticated users to access only `users/{theirAuthUid}` and its nested collections. Other paths are denied.
- Suggested layout: `users/{uid}/transactions/{id}`, `accounts/{id}`, `categories/{id}`, `rules/{id}`, and `imports/{id}`.
- These are starter owner-isolation rules, not full schema validation. Add field/type validation and test in the Firebase Emulator before production use.
- To deploy from a trusted development environment with Firebase CLI: `firebase deploy --only firestore:rules`.
- Never deploy permissive public rules such as `allow read, write: if true;`.


## Native Android app source

The Flutter Android app lives in [`android_app/`](./android_app/). It is separate from the browser-based website.

- [Flutter app entry point](./android_app/lib/main.dart)
- [Firebase options](./android_app/lib/firebase_options.dart)
- [Android app setup guide](./android_app/README.md)
- [Android APK build workflow](./.github/workflows/nexora-android-apk.yml)

The source includes Firebase email/password auth, user-scoped Firestore transactions, manual entry, and CSV/Excel plus best-effort text PDF import. Before production, register the Android app in Firebase and generate native FlutterFire configuration. Import formats vary by bank; inspect previews and verify every imported row. The Android app includes optional, permission-gated bank SMS tracking with an in-app disclosure before permission is requested; detection is best-effort and requires the app to be open for incoming-message listening. See the [Privacy Policy](./privacy-policy.html) before enabling SMS tracking. PDF password decryption is not implemented.

## Android AI statement categorisation

The Flutter Android app now offers Gemini-powered transaction categorisation during CSV, Excel, and PDF statement import.

- The statement is first parsed locally (PDF text extraction with OCR fallback for scanned PDFs).
- Before AI categorisation, Nexora asks for consent. Only extracted transaction date, debit/credit type, amount, and a partially redacted narration are sent to Google Gemini through Firebase AI Logic; the original statement file is not sent by this categorisation workflow.
- AI returns a category and confidence score. Low-confidence or invalid results are marked Review Required.
- Transaction amount, date, and debit/credit direction remain sourced from the local parser and are never overwritten by AI.
- Imports can proceed with basic local rules if the user declines AI or AI is unavailable.
- AI categories and confidence metadata are stored in the signed-in user's Firestore transaction record.

### Firebase AI Logic setup

1. In Firebase Console, open the Nexora project and enable Firebase AI Logic / Gemini Developer API.
2. Confirm the Android app is registered in Firebase and that Firebase AI Logic is available to it.
3. Configure Firebase App Check. The existing debug build uses the App Check debug provider; register the debug token for development. Release builds use Play Integrity and require its setup.
4. Verify Firebase AI Logic access and quota settings before testing.
5. Build and test with a small sample statement first. Check every parsed date, amount, debit/credit value, duplicate and AI category before relying on reports.

AI categorisation sends transaction details to Google's AI service after explicit consent. Do not upload statements containing information you are not comfortable processing with that service. Narration redaction is best-effort and is not a guarantee of anonymisation.
- If a PDF's normal parser cannot identify its transaction table, an optional AI fallback can extract rows from locally extracted PDF text. This fallback requires a separate explicit consent prompt and displays the extracted transactions for user review before import. It does not send the original PDF file.
