# Diwenek — Pre-release Audit (2026-12-08)

Scope: full read of `lib/`, Android config, Firebase setup, `flutter analyze`, `flutter pub outdated`, release AAB build.
Target: Google Play Store release.

---

## 1. Overview

**What the app is:** Arabic-only (RTL) poetry companion. User signs in (email or Google) → picks an image → Gemini extracts verses (sadr/ajuz) → user edits verses → designs a card (font, colors, size, aspect ratio, smart layout) → saves to gallery + Firestore → organizes cards into collections → shares as PNG.

**Stack:** Flutter 3.50 · Riverpod 2 (StateNotifier) · go_router 13 · Firebase Auth + Firestore · Hive (local cache) · `google_generative_ai` (Gemini, called from the device) · google_fonts (runtime-downloaded) · screenshot/gal/share_plus.

**Size:** ~7,000 lines of Dart, 0 tests.

**Feature status**

| Feature | Status |
|---|---|
| Email / Google sign-in | Works (no password reset, no email verification) |
| Image → verses (Gemini) | **Not working in this checkout**: `api_keys.dart` is an empty stub |
| Video / TikTok extraction | **Fake.** Paste button inserts a hardcoded URL, preview page is a static mockup, "extract" goes to an empty editor |
| Poem editor | Works |
| Card customization + save/share | Works |
| Collections (CRUD, add/remove cards) | Works |
| Profile: dark mode | Works but not persisted (resets on restart) |
| Profile: "Share app" | Empty `onTap: () {}` |
| Home: notifications bell | Empty `onPressed: () {}` |
| Account deletion | **Missing** (Play policy requirement) |
| Privacy policy | **Missing** (Play policy requirement) |

---

## 2. Play Store blockers (must fix before submission)

0. **The release build doesn't build on this machine.** `flutter build appbundle --release` fails because JDK 25 is incompatible with Gradle 8.14. Fix by bumping `android/gradle/wrapper/gradle-wrapper.properties` to Gradle ≥ 9.1, with a matching AGP version, or by pointing Flutter at JDK 17/21 (`flutter config --jdk-dir=...`).
1. **Release is signed with the debug key** — `android/app/build.gradle.kts:36`. Play rejects debug-signed bundles. Need an upload keystore + `key.properties` (gitignored) + `signingConfigs.release`.
2. **Account deletion.** Any app that lets users create an account must offer in-app account deletion *and* a web URL for deletion requests. Needs: delete Firestore `users/{uid}/**`, delete the Auth user (handle `requires-recent-login`), clear Hive.
3. **Privacy policy + Data Safety form.** You collect email, name, photo URL, user content (poems), and send user images to Google (Gemini). That must be disclosed, with a hosted privacy policy URL linked in the app and in the listing.
4. **Gemini API key on the device.** The design puts the key in `lib/core/constants/api_keys.dart`, which gets compiled into the APK. Anyone can pull it out in minutes and run up your bill. Fix: move to **Firebase AI Logic** (`firebase_ai`) with **App Check**, or a Cloud Function proxy. This also replaces `google_generative_ai`, which Google has deprecated.
5. **Fake video/TikTok feature.** Shipping a non-functional feature that the README and UI advertise risks rejection under the "misleading / broken functionality" policy, and it will get 1-star reviews. Either hide it for v1 or build it for real (see §5).
6. **`READ_MEDIA_IMAGES` permission** — `AndroidManifest.xml`. Since 2024 Play only lets apps whose core purpose is a gallery/photo editor request this, and you have to declare it. You don't need it: `image_picker` uses the system Photo Picker, and `gal` writes without it on API 29+. Remove it.
7. **Google Sign-In will break in production** unless you register the **Play App Signing SHA-1/SHA-256** and your upload-key SHA in Firebase Console, then re-download `google-services.json`.
8. **App label** is `diwenek` (lowercase Latin) in the manifest. It should be `ديوانك`. The launcher icon is also the default Flutter icon, so you need real icons, a splash screen, and adaptive icons.
9. **Firestore security rules are not in the repo.** I can't verify them. If the project is still on test-mode rules, every user's data can be read and written by anyone. They should be `allow read, write: if request.auth.uid == uid` under `users/{uid}/{document=**}`, version-controlled in `firestore.rules` and deployed via `firebase.json`.

---

## 3. Correctness bugs

| # | Where | Bug |
|---|---|---|
| B1 | `config/routes/app_router.dart:31` | `routerProvider` `ref.watch`es auth state, so it **builds a new GoRouter on every login/logout**. That resets the stack to `/splash` and replays the 3s splash. Fix: one GoRouter with `refreshListenable` driven by auth. |
| B2 | `splash_page.dart:40` | Fixed 3s delay, then reads auth. If auth is still loading (slow network or cold start), it sends signed-in users to `/auth`. |
| B3 | `poem_card_repository.dart`, `collection_repository.dart` | **Hive cache isn't scoped to a user.** If user A signs out and user B signs in on the same device, B sees A's cards until Firestore responds. That's a privacy leak. Also, `_box.clear()` and `put` run unawaited inside a stream `map`. |
| B4 | same | `saveCard` awaits the Firestore write first. Firestore write futures **only complete when the server acks**, so offline the save spinner hangs forever and Hive is never written. |
| B5 | `my_cards_page.dart:193`, `card_detail_page.dart:106` | Deleting a card leaves its id in every collection's `cardIds` (dangling references, wrong counts). |
| B6 | `card_customization_page.dart:331` | "Save" always writes to the device gallery as well. Editing an existing card adds another duplicate image each time. Gallery export should be its own action. |
| B7 | `theme_provider.dart` | Theme isn't persisted. Also the switch reads `Theme.brightness`, so in "system" mode the toggle state is derived, and there's no way back to "system". |
| B8 | `gemini_extraction_repository.dart:62` | Every image is sent as `image/jpeg` (PNG/HEIC are mislabeled), at full resolution with no downscale (slow, costly). Raw exception text is shown to users in English. |
| B9 | `firebase_auth_repository.dart` | Raw `FirebaseAuthException.toString()` is shown to Arabic users. Map the error codes to Arabic messages. There's no "forgot password". |
| B10 | `app_router.dart:192,234,248` | `state.extra as PoemEntity` hard-casts. Any deep link, or a restored route after process death, crashes. |

---

## 4. Code health

- **Dead parallel architecture.** `lib/data/**`, `lib/domain/**`, `lib/shared/providers/data_providers.dart`, `repository_providers.dart`, and `lib/features/profile/{data,domain}` (a second `FirebaseAuthRepository` and `UserEntity`) are imported by nothing. That's about 900 lines of mock code. Delete them.
- Three different `UserEntity` and two `PoemEntity` / `CollectionEntity` types exist across folders.
- Clean-architecture is applied unevenly: `extraction` and `auth` have domain interfaces plus `dartz Either`, while `library` repos are concrete classes that throw. Pick one level of ceremony (see §5, D3).
- `flutter analyze`: 0 errors, 9 warnings (unused imports and variables), ~120 deprecation infos (`withOpacity`, `Color.value`, and the new `material.dart` → `material_ui` split in Flutter 3.47+).
- **0 tests.** At minimum: unit tests for entity (de)serialization and the smart-layout logic, plus a widget test for the editor.
- `debugPrint` dumps full Gemini responses (user content) to logs.
- `card_customization_page.dart` is 715 lines. Split the controls panel from the preview.
- Dependencies are 1–5 majors behind (firebase_* v3/5 → v5/7, riverpod 2 → 3, go_router 13 → 18, google_sign_in 6 → 7 with a breaking API change). Upgrade **before** launch, not after.
- `pubspec.yaml`: `intl: any`. Pin it.
- Uncommitted iOS/Firebase changes in the working tree (`firebase_options.dart` only has iOS; Android relies on `google-services.json`). Fine, but run `flutterfire configure` for Android too so both are consistent.

---

## 5. Decisions to discuss

**D1. Is sign-in mandatory?** Right now nothing works without an account. A login wall before the first "wow" moment hurts installs → retention. Option: **Anonymous auth** on first launch, then `linkWithCredential` when the user wants sync. This keeps the Firestore model unchanged.

**D2. Do we need Hive at all?** Firestore already has an offline cache (on by default on mobile) that solves B3 and B4 for free. Hive here duplicates it with worse semantics, and `hive` is effectively unmaintained. My recommendation: **drop Hive** and rely on Firestore persistence. If we later want a local-first, no-account mode, use `drift`/`sqflite` instead.

**D3. Architecture ceremony.** `dartz` + domain interfaces + use cases is heavy for a ~7k LOC solo app, and it's only half-applied. My recommendation: feature-first folders, a repository class per feature, Riverpod `Notifier`/`AsyncNotifier` (Riverpod 3), and plain exceptions mapped to Arabic messages in one place. Drop `dartz` and `equatable` unless we need them.

**D4. Where does AI run?** Options: (a) Firebase AI Logic + App Check (least code, keys stay server-side, has per-user rate limiting); (b) a Cloud Function proxy (most control, needs the Blaze plan either way); (c) on-device ML Kit OCR + client-side sadr/ajuz heuristics (free, but much worse on Arabic calligraphy). My recommendation: **(a)**. Also pin a GA model, not `gemini-3-flash-preview`, since preview models get pulled.

**D5. Video / TikTok.** Doing this for real means downloading TikTok media (against TikTok's ToS, and fragile), then transcribing the audio. A legitimate path is: the user shares or picks a **video file from their gallery** → Gemini handles video/audio input → verses. My recommendation: **cut it from v1**, ship image-only, and add "video from gallery" in v1.1.

**D6. Fonts.** `google_fonts` downloads fonts at runtime, so with no network on first use cards render in a fallback font. Exported images may silently differ. My recommendation: bundle the 4–6 Arabic fonts you offer as assets and disable runtime fetching.

**D7. Monetization and cost control.** Every extraction costs money. Decide before launch: a free quota per user per day (enforced server-side, which is easy with option D4a/b), ads, or a premium tier.

**D8. Arabic-only.** Hardcoded Arabic strings and a forced locale are fine for v1, but move the strings to ARB/`gen_l10n` now. That's cheap while the app is small, and it lets you list the store page in other markets later.

**D9. Card storage model.** Cards store style plus text, not the image, so they re-render on demand. That's a good choice: keep it. But `createdAt` is stored as an ISO string, so Firestore ordering works lexically. Switching to `Timestamp` is better for queries.

---

## 6. Suggested path to v1.0

1. **Cleanup:** delete dead code, fix analyzer warnings, upgrade dependencies (firebase, riverpod 3, go_router, google_sign_in 7).
2. **Core fixes:** router (B1/B2), drop Hive (B3/B4), cascade delete (B5), separate gallery export (B6), persist theme (B7), Arabic error messages (B8/B9).
3. **AI backend:** Firebase AI Logic + App Check + image downscale + daily quota.
4. **Compliance:** account deletion, privacy policy, Firestore rules in repo, remove `READ_MEDIA_IMAGES`, hide video.
5. **Release plumbing:** upload keystore, SHA fingerprints in Firebase, app name/icon/splash, versioning, R8/obfuscation + uploaded symbols, Crashlytics.
6. **Tests:** serialization, smart layout, editor widget test. Then internal testing track → closed testing. New personal developer accounts need **12 testers for 14 days** before production access.
7. **Store listing:** Arabic title and description, screenshots, feature graphic, Data Safety form, content rating, target audience.
