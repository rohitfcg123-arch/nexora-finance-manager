# Nexora Finance Manager — Flutter Android app

Native Flutter app source. The existing website is unchanged.

## Features in source
- Firebase email/password registration, sign-in and password reset.
- Firestore user-scoped cloud transaction sync.
- Manual income/expense add, edit, delete, date, category, ledger and note.
- CSV, XLS/XLSX import with preview; best-effort text PDF extraction with preview.
- Automatic starter categories, dashboard, transaction list, reports and settings.
- Premium emerald/white theme.

## Setup before production
1. Register Android app package `com.nexora.finance_manager` in Firebase Console.
2. Run FlutterFire CLI in this folder: `flutterfire configure --project=nexora-finance-manager`, then replace `lib/firebase_options.dart` with the generated configuration.
3. Confirm Email/Password provider is enabled and publish the root Firestore rules.
4. Run `flutter pub get`, `flutter analyze`, and test with two separate user accounts.

The current Firebase options are based on the supplied web config as a development bridge; they are not a substitute for registering the Android app and generating native options.

## Import limitations
CSV/XLS/XLSX expects recognizable Date, Narration/Description/Particulars and Debit/Credit or Amount columns. PDF extraction depends on the bank layout and may not parse all statements. Scanned PDFs need OCR. Password-protected PDFs are not decrypted in this version; unlock a copy in a trusted PDF viewer first. Always verify dates, amounts, debit/credit direction, duplicates and categories before using imported data.

SMS tracking is not implemented. Do not upload raw SMS or OTP content to Firebase.

## Gemini AI statement categorisation

- Statement imports (CSV, XLS/XLSX, text PDF and OCR-extracted scanned PDF) offer an explicit AI consent prompt.
- If accepted, Nexora sends batches of up to 20 extracted transaction records to Gemini through Firebase AI Logic. It sends date, fixed debit/credit type, amount and a partially redacted narration, not the original statement file.
- AI selects from Nexora's category list and returns a confidence score. Scores below 70%, missing classifications, or invalid categories become Review Required.
- AI is not permitted to alter amount, date, or debit/credit direction. Basic local rules remain available when AI is declined or unavailable.
- The transaction record stores category source, AI confidence and review status.

### Firebase AI Logic setup

Enable Firebase AI Logic / Gemini Developer API in the Firebase project, confirm the Android app registration, configure App Check (debug token for debug builds and Play Integrity for release builds), and verify quota/access before testing. AI categorisation requires internet access. The consent prompt explains which extracted fields are sent to Google Gemini. Redaction is best-effort; do not assume transaction narrations are anonymous.
- If the regular PDF parser cannot read a bank-specific layout, an optional Gemini fallback can extract transaction rows from locally extracted PDF/OCR text. This requires a separate consent prompt; the original PDF bytes are not uploaded by this fallback. Review the extracted dates, amounts and debit/credit direction carefully before import.
