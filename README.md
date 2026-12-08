# Nexora Finance Manager

Nexora has two separate clients: a responsive browser website at the repository root (index.html) and a native Flutter Android app in android_app/.

## Website features

- Responsive desktop and mobile dashboard with income, expenses, net cash flow and review counts.
- Manual income/expense transaction entry.
- CSV, XLS and XLSX statement import.
- Text-based PDF import with a password prompt for encrypted PDFs (password is not stored).
- Duplicate transaction skipping, editable categories/accounts/notes and CSV export.
- User-defined categorisation rules and starter narration-based suggestions.
- Date-filtered cash-flow reports, category breakdown and JSON backup/restore.
- Browser localStorage persistence.

## Publish the website

Enable GitHub Pages for this repository and select Deploy from a branch → main → / (root). The site entry point is index.html. PDF.js and SheetJS are loaded from public CDNs, so those import features require an internet connection.

## Website limitations — read before using real financial data

- The website is currently a **single-browser local workspace**. It has no web login, Firebase web authentication, Firestore sync, cross-device sync, or live bank/Account Aggregator connection.
- Website rule-based categorisation is deterministic narration matching; it is not Gemini AI. The Android AI workflow is separate.
- PDF extraction is best-effort for text-based statements with recognisable tabular layouts. Scanned PDFs require OCR (not included in the website); unsupported bank layouts should be exported as CSV/XLSX.
- Never enter bank login passwords, UPI PINs or OTPs. Do not use a shared/public device for sensitive statements. Export backups regularly.
- This is a personal finance utility, not a production accounting or tax filing system. Verify every imported transaction, amount, date, debit/credit direction and category.

## Run locally

Open index.html in a modern browser with internet access. No build step is required.

## Firebase Firestore security rules

- Rules source: firestore.rules
- Firebase CLI config: firebase.json
- Rules restrict authenticated users to their own users/{uid} document and nested collections.
- The rules are starter owner-isolation rules, not complete schema validation. Test with the Firebase Emulator before production.
- Deploy from a trusted development environment with firebase deploy --only firestore:rules.
- Never use permissive public rules such as allow read, write: if true.

## Native Android app

The Flutter Android app lives in android_app/.

- Flutter app entry point: android_app/lib/main.dart
- Firebase options: android_app/lib/firebase_options.dart
- Android setup guide: android_app/README.md
- Android APK build workflow: .github/workflows/nexora-android-apk.yml

The Android client has Firebase email/password authentication and user-scoped Firestore transactions. It has CSV/Excel import, best-effort PDF extraction and optional AI categorisation through Firebase AI Logic. The Android app's password-protected PDF decryption is not implemented in the current source. The website password prompt does not fix the Android parser.

## Android AI statement categorisation

The Flutter app offers Gemini-powered categorisation during supported statement imports after explicit consent. It sends extracted transaction fields and a partially redacted narration to Google's AI service, not the original statement file in the categorisation workflow. Amount, date and debit/credit direction remain sourced from the local parser. Review low-confidence results and verify all imported data.

See Android setup and AI configuration in android_app/README.md for Firebase AI Logic and App Check setup.

## Privacy policy

See privacy-policy.html.