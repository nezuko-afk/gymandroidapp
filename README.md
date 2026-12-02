# BulkUp — Android app (Flutter)

Lean-bulk nutrition for Indian hardgainers. Android first; the same code
builds for iOS later. Backend: the `bulkup_api` Catalyst function in
[`nezuko-afk/gymapp`](https://github.com/nezuko-afk/gymapp).

| Today | Food search | Portion | Small phone, large text |
|---|---|---|---|
| ![](docs/screenshots/4-today.png) | ![](docs/screenshots/6-search.png) | ![](docs/screenshots/7-portion.png) | ![](docs/screenshots/9-small-phone-large-text.png) |

## What's in v1

- **Sign-in** with Google or email one-time code through Catalyst Authentication (hosted login page).
- **Onboarding** in four short steps, then the calculated targets with the BMR → TDEE → surplus reasoning.
- **Today**:
  - A calorie ring and protein, carbs and fat bars.
  - A Mon–Sun strip of logged days.
  - Six meal slots, with the current one highlighted.
  - A low-appetite nudge suggesting how to close the calorie gap.
- **Food search** with Indian portions (katori, roti, plate…) or grams, and a calorie-dense filter.
- **Edit or delete** an entry by tapping it.
- **Offline-first**:
  - Every entry is saved to the phone first, then synced to `POST /sync` about 2 s later.
  - Sync also runs every 3 minutes and whenever the app is reopened.
  - Entries made on another phone are pulled in with `GET /day`.
  - Your unsynced local edits always win.
- **Train** and **Progress** tabs are placeholders for the next release.

## Design

The theme follows the Dribbble "Gym training app" reference by Shaka Studio:

- **Colours:** near-black canvas `#0B0B0C`, charcoal cards `#17171A`, neon-lime accent `#E6FF3D`, olive `#5E6220` for done states.
- **Shapes:** pill chips, rounded 20 dp cards, and a bottom nav with the active tab in lime.
- **Font:** Plus Jakarta Sans, bundled in `assets/fonts` (OFL licence) so it works offline.

Tokens are in `lib/core/theme.dart`, and shared widgets are in `lib/widgets/widgets.dart`.

### Responsive

- **Tested sizes:** 320×568 (small phone), 360×640, 390×844, 412×915, landscape 844×390 and tablet 800×1280.
- **Text size:** each size is tested at normal text and at the phone's largest font setting.
- **What the tests do:** `test/screens_test.dart` walks every screen at each size. Flutter fails the test on any layout overflow.
- **Text scaling:** the app follows the phone's font-size setting, capped at 1.35×.
- **Tablets and foldables:** content sits in a centred column up to 600 dp wide.
- **Narrow screens:** tiles wrap to two per row, and the calorie ring stacks above the text.
- **Short screens:** sheets scroll on short or landscape screens.

## Project layout

```
lib/
  core/       theme, IST clock, nutrition maths, config
  data/       Drift database (db.dart), API client, Catalyst auth, repository + sync, Riverpod providers
  features/   auth, onboarding, today (screen + add/edit food sheet), profile, shell (bottom nav)
  widgets/    cards, pills, ring gauge, macro bars, responsive helpers
test/         maths, repository/sync, all-screens-fit, screenshots
```

## One-time setup (Pritam)

1. **Deploy the backend.** This is not done yet. From `gymapp/` run:
   `catalyst deploy --only functions:bulkup_api -ni`
   Then set the function's Security Rule to `"authentication": "required"`.
2. **Turn on sign-in methods.** In the Catalyst console (gymapp, Development), go to Authentication:
   - enable **Google** under Social Logins;
   - enable **Email OTP** / public signup.
3. **Register the Android app.** In the Catalyst console, go to Settings → Developer Tools and add an Android (Flutter) app:
   - Package name: `com.bulkup.app`
   - Redirect URL: `bulkup://` (it must match `android/app/src/main/res/values/strings.xml`)
   - Download **`app_configuration_development.properties`** and put it in `android/app/src/main/assets/`.
   This file holds the client secret and is git-ignored. See the `.example` file next to it for its shape.
4. **Run it:**
   ```
   flutter pub get
   dart run build_runner build -d   # regenerates lib/data/db.g.dart (only after changing tables)
   flutter run
   ```
   For Production: `flutter run --dart-define=CATALYST_ENV=production --dart-define=API_BASE=https://<prod-url>/server/bulkup_api`
   You also need `app_configuration_production.properties`.

## Tests

```
flutter test                                   # unit, sync and all-screens-fit tests
SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens   # refresh docs/screenshots
```

## Notes and next steps

- **Food search cache:** results are saved on the phone so they work offline, but a fresh install needs to be online for its first searches. Bundling the catalogue is possible once Production ROWIDs are fixed.
- **Background sync:** sync currently runs while the app is open. Adding WorkManager would sync with the app closed.
- **Next release:** workout logging, Monday check-ins with auto-adjusted calories, and meal reminders.
