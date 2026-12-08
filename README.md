# ديوانك · Diwenek

> «ديوانُك في جيبك»: your diwan, in your pocket.

Diwenek is an Arabic-poetry companion for Android (Flutter). Capture verses from a **photo**, a **video** (gallery, share sheet or hand-picked frames) or a **TikTok/YouTube link**. Gemini lays them out as proper hemistichs (صدر / عجز), and you design a card, keep it in collections and share it.

- Freemium: 3 extractions a day for free. **Diwenek Pro** (RevenueCat, monthly/yearly) unlocks unlimited extractions, direct video, all fonts and removes the watermark.
- Anonymous-first accounts. Link Google or email later without losing the library.
- No ads, no analytics. Account and data deletion are built in.

See [`brand/BRAND_BOOK.md`](brand/BRAND_BOOK.md) for the identity, [`store/LISTING.md`](store/LISTING.md) for the Play listing, and [`LAUNCH_CHECKLIST.md`](LAUNCH_CHECKLIST.md) for what's left before release.

## Stack
| Area | Choice |
|---|---|
| UI | Flutter 3.50, Material 3, bundled OFL Arabic fonts (Cairo, Amiri + 5 Pro faces) |
| State / routing | Riverpod 3, go_router 18 |
| Backend | Firebase Auth, Cloud Firestore (offline cache), Storage (temporary video uploads), App Check |
| AI | Firebase AI Logic → Gemini (schema-constrained JSON). No API key ships in the app |
| Payments | RevenueCat (`purchases_flutter`) |
| Video | `video_player`, `fc_native_video_thumbnail`, `receive_sharing_intent` |

```
lib/
  app.dart, main.dart
  config/      routes (go_router), theme (brand)
  core/        constants, env, errors, utils
  features/
    auth/          anonymous + Google/email linking, deletion
    extraction/    image / video / frames / link → Gemini → poem editor
    editor/        card designer + PoemCardPreview
    library/       cards & collections (Firestore)
    paywall/       RevenueCat service + paywall
    share_intent/  Android share-sheet handling
    home/, profile/, splash/
  shared/      common widgets, export (gallery/share), theme mode
```

## Run
```bash
flutter pub get
cp config/env.example.json config/env.json   # add RevenueCat public SDK keys
flutter run --flavor dev --dart-define-from-file=config/env.json    # Android needs a flavor
```
Debug builds use App Check debug providers, so register the debug token printed in the logs in the Firebase console. Add `"DEBUG_PRO": true` to `env.json` to preview Pro in un-flavored (iOS) debug runs.

## Android flavors
| Flavor | App id | Name | Pro |
|---|---|---|---|
| `dev` | `com.louaybarraq.diwenek.dev` | ديوانك Dev | always unlocked |
| `prod` | `com.louaybarraq.diwenek` | ديوانك | via subscription only |

Both install side by side.

## Personal test build
```bash
./build_dev.sh            # → build/app/outputs/flutter-apk/app-dev-release.apk
./build_dev.sh --install  # build and install on the phone over adb
```

## Release
```bash
./build_release.sh      # → build/app/outputs/bundle/prodRelease/app-prod-release.aab
```
Signing reads `android/key.properties` (gitignored) pointing at the upload keystore.

## Tests
```bash
flutter analyze && flutter test
```

## Firebase
`firestore.rules` and `storage.rules` are deployed with `firebase deploy --only firestore:rules,storage`. All data lives under `users/{uid}` and is owner-only.

## Legal
Privacy policy, terms and account-deletion pages are served by GitHub Pages from [`docs/`](docs/): https://louay-barraq.github.io/Diwenek/

---
© 2026 Louay Barraq · louaybarraq@gmail.com
