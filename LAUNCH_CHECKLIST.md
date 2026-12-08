# Diwenek: launch checklist

Status after the overnight session (2026-12-08). ✅ done · ⬜ needs you.

## Done
- ✅ Code rebuilt: Riverpod 3 / go_router 18 / current Firebase SDKs; `flutter analyze` clean; 19 tests pass.
- ✅ Gemini via **Firebase AI Logic + App Check**, so no API key ships in the APK.
- ✅ Video: gallery pick (≤ 90 s, Pro), Android share sheet (video/image/link), frame picker (free), TikTok/YouTube link via official oEmbed.
- ✅ Freemium quota (3/day), RevenueCat paywall, Pro fonts, watermark.
- ✅ Anonymous-first auth, Google/email linking, in-app account deletion.
- ✅ Brand book, logo, adaptive/themed icon, splash, light/dark theme.
- ✅ Android: app id `com.louaybarraq.diwenek`, AGP 9.3 / Gradle 9.5, R8, upload-key signing.
- ✅ Firebase: "Diwenek Play" Android app, debug and upload SHA-1/256 registered, `google-services.json` refreshed, **Firestore rules deployed**.
- ✅ Privacy policy, terms and deletion pages in `docs/` (GitHub Pages).
- ✅ Store listing (ar/en), data-safety answers, feature graphic, 512 icon in `store/`.

## Firebase console (≈ 20 min)
1. ⬜ **Upgrade to Blaze** (needed for Storage and for AI Logic at scale). Set a budget alert (e.g. $10).
2. ⬜ **Authentication → Sign-in method:** enable **Anonymous**, **Google** and **Email/Password**.
   If Anonymous stays off, the app falls back to the sign-in screen.
3. ⬜ **AI Logic** (Build → AI Logic): Get started → enable the **Gemini Developer API**.
   Also enable the **Vertex AI API** (used for videos > 15 MB uploaded to Storage).
4. ⬜ **Storage:** Get started (us-central1), then run:
   ```bash
   firebase deploy --only storage --project diwenek
   ```
   Add a lifecycle rule in Google Cloud Storage that deletes `users/*/uploads/*` after 1 day as a safety net.
5. ⬜ **App Check:** register the Android app with **Play Integrity**, using the SHA-256 of the *Play App Signing* key (step 10).
   In debug runs, register the debug token printed in logcat.
   After testing, **enforce** App Check for AI Logic, Firestore and Storage.
6. ⬜ (Optional) Delete the old "Diwenek" Android app (`com.diwenek.diwenek`) from project settings once nothing uses it.

## RevenueCat (≈ 20 min)
7. ⬜ Create the project and add a Play Store app with package `com.louaybarraq.diwenek`. Upload the Play service-account JSON (RevenueCat docs → "Google Play credentials").
8. ⬜ Products are created in Play first (step 11). Then in RevenueCat create:
   - entitlement **`pro`**;
   - offering **`default`** with `$rc_monthly` and `$rc_annual`.
9. ⬜ Copy the **public Android SDK key** (`goog_…`) into `config/env.json`:
   ```json
   {"REVENUECAT_ANDROID_KEY": "goog_…", "REVENUECAT_IOS_KEY": ""}
   ```
   Then rebuild with `./build_release.sh`. `env.json` is gitignored.

## Play Console
10. ⬜ Create the app (default language Arabic, App, Free with in-app purchases). Upload `build/app/outputs/bundle/prodRelease/app-prod-release.aab` to **Internal testing**. Keep Play App Signing on, then copy its SHA-1/SHA-256 and register them:
    ```bash
    firebase apps:android:sha:create 1:253563588410:android:74a888d723230e87fd8a03 <SHA> --project diwenek
    ```
    Run it once per fingerprint. Google Sign-In fails in Play-installed builds until you do.
11. ⬜ Monetize → Subscriptions:
    - product `diwenek_pro`;
    - base plans `monthly` and `yearly`;
    - optional 7-day trial on yearly.

    Prices are suggested in `store/LISTING.md`.
12. ⬜ Fill the store listing from `store/LISTING.md`:
    - icon and feature graphic from `store/graphics/`;
    - **phone screenshots: take 4–8 on a device** once AI Logic is enabled.
13. ⬜ App content:
    - privacy policy URL;
    - data safety (table in LISTING.md);
    - account deletion URL;
    - content rating questionnaire;
    - target audience 13+;
    - ads: No.
14. ⬜ **New personal developer accounts:** run a **closed test with ≥ 12 testers for 14 days** before you can apply for production.
15. ⬜ Turn on **GitHub Pages** if it isn't serving: repo Settings → Pages → `master` / `/docs`. Check https://louay-barraq.github.io/Diwenek/privacy.html.

## Before each release
- Bump `version:` in `pubspec.yaml` (`1.0.0+1` → `1.0.1+2` …).
- Run `flutter analyze && flutter test && ./build_release.sh`.

## Known limitations / next
- **TikTok links can't supply captions any more.** TikTok's oEmbed now returns only an embed player: no title, caption or thumbnail. The link screen detects this and sends users to the screenshot or frame-picker flows, which work well because creators often show the full poem on screen. YouTube links still return title and thumbnail.
- **App Check order:** AI calls no longer fail when an App Check token can't be fetched; they go out without one. Register Play Integrity (step 5) *before* you enforce App Check, or every extraction will be rejected.
- The free quota is enforced on the client and by Firestore rules. A user can still reset it by signing out, which creates a new anonymous user. For hard limits, move the extraction call behind a Cloud Function that checks the counter and Pro status (RevenueCat webhook → custom claim).
- iOS builds but isn't release-ready: bundle id is still `com.diwenek.diwenek`, there is no share extension, and RevenueCat has no iOS key.
- `package:flutter/material.dart` → `material_ui` migration is muted in `analysis_options.yaml`. Do it when the ecosystem settles.
- Consider Crashlytics (it would need a data-safety update).
