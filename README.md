<div align="center">

# Echoes of India

**Stories hidden in the place you stand.**

A location-based heritage storytelling app for Delhi's streets, markets, and monuments, built with **Flutter** and **Serverpod**.

[![Flutter](https://img.shields.io/badge/Flutter-%5E3.44.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.12.2-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Serverpod](https://img.shields.io/badge/Serverpod-4.2.0-6C4DF6)](https://serverpod.dev)
[![Platforms](https://img.shields.io/badge/platforms-web%20%7C%20android%20%7C%20ios-4B5563)](#getting-started)

</div>

---

## The idea

Most heritage apps are guides: you search for a monument, then read about it. **Echoes of India** turns that around. Stories are attached to places, and you discover them by being there. Walk within **50 metres** of a place and the map reveals that a story is hidden here.

But a story about a place is only worth reading if you know **where it came from**, **what kind of account it is**, and **whether anyone allowed it to be published**. Every story in the app carries that context with it: a source, an editorial status, and a permission basis, shown as three separate things, never collapsed into a single "verified" badge.

The app is deliberately small: four features, one data model, no feeds, no gamification, no audio.

A demo instance runs entirely on your machine, with a curated set of seed stories for Delhi and a review desk where you can approve or reject submissions yourself.

---

## The four features

### 1. Discover on the ground

- An OpenStreetMap map (via `flutter_map`) showing places that have at least one published story.
- Device position via `geolocator`; a story triggers when the visitor is inside the discovery radius, **50 m by default** (the radius can be widened in the UI for dense areas: 50 / 100 / 250 / 500 / 1000 m).
- **Simulate Walk** for desktops, emulators, and reviewers without a GPS fix: it animates a walk from outside the radius toward the place, and the story reveals itself at the ring, exactly as a real walk would.
- Search and filter by place category and story type (historical, folklore, community memory).
- The map is **not** an offline map: it always needs a network connection to load and draw map tiles. The app only caches the story list and story photos it has already loaded.

### 2. A story you can question

Opening a story shows the narrative, photo (if any), era, and place, followed by a **provenance card** with three visually separate sections:

| Section | What it answers |
| --- | --- |
| **Source & attribution** | Where did this account come from, and who told it? |
| **Editorial review** | Has an editor looked at it, and what did they decide? |
| **Permission to publish** | On what basis is this allowed to be public? |

The story's **content type** is always visible next to the title:

- *Historical reference* — drawn from a named historical or archival source. Even a documented account can be incomplete or debated.
- *Folklore* — an attributed traditional tale told about this place. Cultural memory, not a verified historical record.
- *Community memory* — an attributed personal or neighbourhood memory. Lived experience, not official history.

Folklore and community memory are always presented as **attributed accounts**, never as established fact.

### 3. Share a story

- Signed-in visitors can submit a story for an existing or new place: place name, neighbourhood, city, coordinates, category, story title, summary, narrative, era, content type, source details, attribution, and permission basis.
- An optional photo can be attached (JPEG, PNG, or WebP, up to 5 MB).
- **Every submission starts as `Pending`**, regardless of what the contributor reports about permission. Nothing a visitor submits is published automatically.
- **Offline outbox:** if the device is offline, the finished submission (including its photo) is saved on the device and sent automatically when connectivity returns. Items the server rejects are kept in the outbox with the reason so the contributor can fix them.
- The **You** tab lists the visitor's own submissions and live moderation status, including for stories that are not public yet.

### 4. Review desk (moderation)

- A dedicated desk lists stories waiting for a decision, oldest first, with full provenance detail.
- **Authorization is enforced on the server.** Every moderation call requires a signed-in user *and* the moderator passcode configured on the server. The passcode is never stored in, or bundled with, the Flutter client; the reviewer types it into the desk, and it is sent only with the call.
- Reviewers can **approve** or **reject** with an optional note. A rejected story can be reconsidered later.
- Approval is **blocked when permission to publish is not established**. The story stays off the public map until it is.
- Incorrect passcodes are rate-limited and lock the account out of the desk temporarily; the passcode check runs in constant time.

---

## Provenance is the product

Approval is a **publishing decision**, not a finding that a story is factually accurate. The data model keeps those ideas apart on purpose.

```
Source (where it came from)      Review (who let it out)         Permission (why it may be public)
──────────────────────────       ────────────────────────        ─────────────────────────────────
sourceKind                       moderationStatus                permissionBasis
sourceTitle / sourceUrl          submittedAt                     permissionGranted
sourceAttribution                reviewedAt                      permissionGrantedAt
sourceNote                       reviewerNotes                   permissionStatementVersion
```

### Rules the server enforces

- **Public visibility** is one condition, used by every public read path (list, search, nearby, single story, photo URLs):
  `moderationStatus == approved && permissionGranted == true`.
  Pending, rejected, or unpermitted stories can never leak through a filter.
- A single story is readable only if it is public **or** the signed-in user submitted it.
- Submissions always enter the queue as `pending`, whatever the contributor claims.
- A story whose permission basis is `unclear` can never be approved.
- Content written for the demo (`illustrativeDemo`) can only exist as curated seed data; it cannot be submitted by contributors and cannot be approved for a non-curated story.
- Source, review, and permission are stored and displayed as separate fields. There is no combined "verified" flag.

### The permission model

| `PermissionBasis` | Meaning |
| --- | --- |
| `contributorGranted` | The contributor, who holds the story, allows publication. |
| `rightsHolderGranted` | A named rights holder (author, archive, family, trust) has granted permission. |
| `publicDomain` | The account is genuinely in the public domain. |
| `unclear` | Permission is not established. The story is kept, but it cannot be published. |

### The content model

| `StoryContentType` | Presentation |
| --- | --- |
| `historicalReference` | Attributed historical or archival account, with its limits stated. |
| `folklore` | Attributed traditional tale, explicitly not a verified record. |
| `communityMemory` | Attributed lived memory, explicitly not official history. |

### Demo data is labelled demo data

`echoes_of_india_server/lib/src/seed/` contains **22 curated stories for Delhi** written for this project. Eighteen are approved and public; four are pending or rejected samples so the review desk has something to work with on first boot. They carry `isCuratedDemo` and, where appropriate, the `illustrativeDemo` source kind.

They are a **demonstration set**, not a vetted heritage archive, and they should not be cited as a source about any real place.

---

## Architecture

```
┌──────────────────────────────────────────────┐
│  echoes_of_india_flutter                     │
│  Flutter web / Android / iOS                 │
│  Riverpod state · flutter_map · geolocator   │
│  SharedPreferences cache + offline outbox    │
└───────────────┬──────────────────────────────┘
                │ generated Serverpod client
                ▼
┌──────────────────────────────────────────────┐
│  echoes_of_india_server  (Serverpod 4.2)     │
│                                              │
│  StoryEndpoint        public reads, photos   │
│  ContributionEndpoint signed-in submissions  │
│  ModerationEndpoint   server-authorized desk │
│  Email IDP + JWT      Serverpod auth         │
│  RateLimiter          in-process limits      │
│  Seed                 curated demo data      │
└───────────────┬──────────────────────────────┘
                │ ORM
                ▼
┌──────────────────────────────────────────────┐
│  PostgreSQL                                  │
│  embedded in development · managed in prod   │
└──────────────────────────────────────────────┘
```

The server also serves the built Flutter web app from `echoes_of_india_server/web/app`, so the whole demo is one origin in production and two ports in development (API 8085, web 8087).

### Repository layout

```
echoes_of_india/
├── echoes_of_india_server/          # Serverpod backend
│   ├── config/                      # per-environment YAML; passwords.yaml is git-ignored
│   │   └── passwords.example.yaml   # template for the git-ignored secrets file
│   ├── lib/
│   │   ├── server.dart              # server bootstrap: auth, routes, storage, seeding
│   │   └── src/
│   │       ├── models/              # *.spy.yaml models and enums
│   │       ├── story/               # public reads, submissions, distance maths
│   │       ├── moderation/          # review desk + server-side authorization
│   │       ├── common/              # rate limiter
│   │       ├── seed/                # curated Delhi demo data
│   │       ├── web/                 # web routes (app config, cache busting)
│   │       └── generated/           # generated — never edit by hand
│   ├── migrations/                  # database migrations
│   └── test/                        # server integration tests (embedded PostgreSQL)
├── echoes_of_india_client/          # generated client package — never edit by hand
├── echoes_of_india_flutter/         # Flutter app (Dart package name: echoes_of_india)
│   ├── lib/
│   │   ├── core/                    # theme, human-readable provenance labels
│   │   ├── data/                    # Riverpod providers, discovery state, cache/outbox,
│   │   │                            # submissions, moderation, auth
│   │   ├── screens/                 # explore, story detail, contribute, review, account, sign-in
│   │   ├── widgets/                 # provenance card, story card, shared pieces
│   │   ├── client.dart              # Serverpod client factory
│   │   └── main.dart                # entry point + local cache bootstrap
│   ├── test/                        # label, cache/outbox, and widget tests
│   └── assets/                      # config.json, Cormorant Garamond + Outfit fonts
├── .github/workflows/               # analyze, format, tests, optional Serverpod Cloud deploy
├── AGENTS.md                        # notes for AI coding agents working in this repo
└── pubspec.yaml                     # Dart pub workspace
```

### Data model

| Model | Purpose |
| --- | --- |
| `Place` | A real-world location: title, neighbourhood, city, description, latitude, longitude, category. |
| `Story` | A story attached to a `Place`, with narrative, content type, source fields, permission fields, moderation fields, and an optional photo storage key. |
| `StorySubmission` | The payload a contributor sends; the server validates it, finds or creates the matching place, and files the story as pending. |
| `ModerationStatus` | `pending` · `approved` · `rejected` |
| `ContentType` | `historicalReference` · `folklore` · `communityMemory` |
| `StorySourceKind` | `historicalRecord` · `publication` · `oralTradition` · `personalMemory` · `illustrativeDemo` (seed-only) |
| `PermissionBasis` | `contributorGranted` · `rightsHolderGranted` · `publicDomain` · `unclear` |
| `PlaceCategory` | `heritage` · `markets` · `food` · `crafts` · `streets` · `community` |
| `StoryValidationException` | Raised for invalid submissions and refused moderation actions, with a message safe to show the user. |

### API surface (Serverpod endpoints)

| Endpoint | Method | Auth | What it does |
| --- | --- | --- | --- |
| `story` | `listPublicStories` | public | Approved + permitted stories, newest first; optional text/category/type filters. |
| `story` | `getStory` | optional | One public story, or the caller's own non-public story. |
| `story` | `nearbyStories` | public | Public stories within a radius of a point, closest first. |
| `story` | `photoUrls` | public | Resolves stored photo keys to public download URLs. |
| `contribution` | `submitStory` | signed in | Validates and files a submission as `pending`; optional photo. |
| `contribution` | `mySubmissions` | signed in | The caller's own stories with their moderation status. |
| `moderation` | `listQueue` | signed in + passcode | Stories awaiting a decision. |
| `moderation` | `approveStory` | signed in + passcode | Publishes a story, if permission is established. |
| `moderation` | `rejectStory` | signed in + passcode | Keeps a story off the map, with an optional note. |
| `emailIdp` / `jwtRefresh` | — | — | Serverpod built-in email one-time-code sign-in and JWT refresh. |

---

## Tech stack

| Layer | Choice |
| --- | --- |
| App | Flutter `^3.44.4`, Dart `^3.12.2` |
| State | `flutter_riverpod` `^2.6.1` |
| Map | `flutter_map` `^8.4.0` + OpenStreetMap tiles, `latlong2` |
| Location | `geolocator` `^14.2.0` |
| Backend | Serverpod `4.2.0` (server, client, Flutter integration, auth IDP) |
| Auth | Serverpod email one-time-code IDP + JWT refresh (`serverpod_auth_idp_server`, `serverpod_auth_idp_flutter`) |
| Database | PostgreSQL (embedded in development and tests; bring your own in production) |
| Photos | Serverpod storage (`DatabaseCloudStorage` fallback locally, Serverpod Cloud storage when deployed) |
| Offline | `shared_preferences` for cached stories and the outbox; `connectivity_plus` for reconnect detection |
| Other | `image_picker`, `cached_network_image`, `url_launcher` |
| Fonts | Cormorant Garamond (display) + Outfit (UI), SIL Open Font License |

---

## Getting started

### Prerequisites

- **Flutter** `^3.44.4` (which bundles a compatible Dart SDK). `flutter doctor` should be happy for the targets you care about (Chrome or an Android/iOS device).
- **Serverpod CLI 4.2.0**:
  ```bash
  dart pub global activate serverpod_cli 4.2.0
  ```
  or `dart install serverpod_cli@4.2.0`; either way make sure `serverpod` is on your `PATH`. `serverpod doctor` checks the toolchain.
- **No Docker is required.** In development and tests, Serverpod starts and manages an **embedded PostgreSQL** itself (binaries are downloaded and cached on first run).

### 1. Clone and install dependencies

```bash
git clone https://github.com/GitGuru-sudo/echoes-of-india.git
cd echoes-of-india
```

The repo root is a Dart pub workspace containing the server, client, and app.

```bash
flutter pub get          # from the workspace root
```

### 2. Create your local secrets file

`config/passwords.yaml` is **git-ignored** and is never committed. Copy the template and fill in your own values:

```bash
cp echoes_of_india_server/config/passwords.example.yaml echoes_of_india_server/config/passwords.yaml
```

At minimum, set under `development:`:

| Key | Used for |
| --- | --- |
| `database` | Password for the local embedded PostgreSQL user. |
| `moderatorPasscode` | The passcode the review desk asks for. Choose your own. |
| `serviceSecret`, `redis`, `emailSecretHashPepper`, `jwtHmacSha512PrivateKey`, `jwtRefreshTokenHashPepper` | Serverpod internals (service-to-service calls, token signing). Use random values; see the template for generation hints. |

You can supply values through environment variables instead, using Serverpod's `SERVERPOD_PASSWORD_<key>` convention (for example `SERVERPOD_PASSWORD_moderatorPasscode`).

### 3. Start the stack

```bash
cd echoes_of_india_server
serverpod start
```

On first boot this will:

1. run code generation if needed,
2. start the embedded PostgreSQL and apply the migration in `migrations/`,
3. start the API and web servers on the ports below,
4. seed the 22 curated demo stories (only when the database has no places yet),
5. launch the companion Flutter app.

Open **<http://localhost:8087>** in a browser.

> **Ports in development** (set in `echoes_of_india_server/config/development.yaml`; change them there if something else holds them):
>
> | Service | Port |
> | --- | --- |
> | API | `8085` |
> | Insights | `8086` |
> | Web app | `8087` |
> | Embedded PostgreSQL data dir | `.serverpod/development/pgdata` |
>
> The Flutter web app reads its API URL at runtime from `/assets/assets/config.json`, which the server generates from its own API config. The checked-in `echoes_of_india_flutter/assets/config.json` is only used when running the app outside the server's web host.

### 4. Build the web bundle the server serves

During development `serverpod start` runs the Flutter app in its own dev server. To serve the production web bundle from the Serverpod web port (8087), build it into `echoes_of_india_server/web/app`:

```bash
cd echoes_of_india_server
serverpod run flutter_build
```

Restart the server if it was already running without a `web/app` directory. Without a built bundle, the web port shows a short "build the Flutter app" page instead of the app.

### Running on Android or iOS

The Flutter app is written for mobile as well as web, and the platform manifests are configured:

- **Android** (`echoes_of_india_flutter/android/app/src/main/AndroidManifest.xml`): `INTERNET`, `ACCESS_FINE_LOCATION`, and `ACCESS_COARSE_LOCATION` permissions; app label "Echoes of India". Debug and profile builds also allow cleartext HTTP so they can reach a local Serverpod API; release builds keep Android's default and require HTTPS.
- **iOS** (`echoes_of_india_flutter/ios/Runner/Info.plist`): `NSLocationWhenInUseUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription`.

Building a signed mobile release needs your own platform toolchain and signing setup, which is not included in this repository.

#### Run on an Android phone over USB (recommended, e.g. a Pixel)

This reaches the API on your laptop through the USB cable, so you do not need to edit the API URL or open firewall ports.

**One-time laptop prerequisites (Android toolchain):**

1. Install [Android Studio](https://developer.android.com/studio) (it provides the Android SDK and the JDK Gradle uses).
2. In Android Studio open **Settings → Languages & Frameworks → Android SDK → SDK Tools** and install **Android SDK Command-line Tools (latest)**, **Android SDK Platform-Tools**, and a recent **Android SDK Platform** (API 36).
3. Accept the licences and check the toolchain:
   ```bash
   flutter doctor --android-licenses
   flutter doctor
   ```
   The **Android toolchain** line should now be green. On Windows, if the phone is not detected in the next step, install the **Google USB Driver** from the same SDK Tools page.

**One-time phone prerequisites:**

1. On the phone open **Settings → About phone** and tap **Build number** seven times to unlock Developer options.
2. In **Settings → System → Developer options**, turn on **USB debugging**.
3. Connect the phone with a USB **data** cable and tap **Allow** on the "Allow USB debugging?" prompt (tick "Always allow from this computer").
4. Confirm the laptop sees it as `device` (not `unauthorized` or `offline`):
   ```bash
   adb devices
   ```
   If `adb` is not on your `PATH`, use the copy in your Android SDK, for example `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe` on Windows or `~/Android/Sdk/platform-tools/adb` on Linux.

**Run it:**

Terminal 1 — start the backend from the repo root and keep it open:

```bash
cd echoes_of_india_server
serverpod start
```

Terminal 2 — forward the API port over USB and launch the app on the phone:

```bash
adb reverse tcp:8085 tcp:8085
cd echoes_of_india_flutter
flutter devices                    # copy the phone's device id
flutter run -d <device-id>
```

How it connects: the Android app reads the bundled `assets/config.json` (`http://localhost:8085`), and `adb reverse` forwards the phone's `localhost:8085` to your laptop's API. Run `adb reverse tcp:8085 tcp:8085` again after reconnecting the phone.

- Use a normal debug `flutter run` as shown. The sign-in one-time code is printed in Terminal 1 (the server terminal).
- On first launch, allow location access when prompted. The demo stories are in Delhi, so if you are elsewhere open the story list (Discover → list view) and use **Simulate Walk** to trigger a story.
- API calls travel over USB; the phone still uses its own mobile data or Wi-Fi for OpenStreetMap tiles and story photos.

#### Pixel emulator instead of a physical phone

Create a Pixel virtual device in Android Studio's **Device Manager** and start it, then in Terminal 2:

```bash
adb reverse tcp:8085 tcp:8085
cd echoes_of_india_flutter
flutter run -d emulator-5554    # or the id shown by `flutter devices`
```

`adb reverse` works on emulators too, so the bundled `localhost:8085` config needs no change. Without it, pass `--dart-define=SERVER_URL=http://10.0.2.2:8085` (the emulator's address for the host machine).

#### Same Wi-Fi instead of USB (optional)

If the phone and laptop are on the same network, pass `--dart-define=SERVER_URL=http://<laptop-lan-ip>:8085` to `flutter run`, allow port 8085 through the laptop firewall (private networks), and, for story photos to load, temporarily set `apiServer.publicHost` in `echoes_of_india_server/config/development.yaml` to the laptop's LAN IP. USB with `adb reverse` avoids all of this.

#### iOS

Point `echoes_of_india_flutter/assets/config.json` at your Mac's API URL (for example `http://localhost:8085`, or a LAN IP for a physical iPhone) and run with `flutter run` from a Mac with Xcode installed.

---

## Demo walkthrough (5 minutes)

1. **Open <http://localhost:8087>.** The Discover tab shows the map and the seeded Delhi stories.
2. **Sign in.** Choose You → Sign in, enter any email address, and use the one-time code. In development Serverpod prints the code to the server console/runner logs instead of emailing it.
3. **Trigger the first feature.** Pick a story from the list or a marker on the map, then press **Simulate Walk**. The visitor moves from outside the 50 m ring toward the place; when the ring is crossed, the story is revealed. On a real device with location, just walk into range.
4. **Open the story** and read the provenance card: source, editorial review, and permission are three separate sections. Look at the content-type badge and its explanation.
5. **Share a story.** Go to **Share a story**, fill in the form (coordinates can be taken from your current simulated position), choose a permission basis, optionally attach a photo, and submit. The confirmation makes clear that the story is **pending**, not live.
6. **Work the review desk.** Open **You** first — the new story appears among your submissions as Pending. Then open **Review desk**, enter the `moderatorPasscode` from your local `passwords.yaml`, and approve or reject the submission. Try a story submitted with "Permission is unclear": the server refuses to approve it.
7. **See it on the map.** Approve a story, return to **Discover**, and refresh — the newly published story is now eligible to appear on the map and trigger. Rejected or unpermitted stories never do.

---

## Security notes

- **Server-side moderation authorization.** `ModerationEndpoint` has `requireLogin => true` and every method verifies a passcode read from server config (`getPassword('moderatorPasscode')`). The passcode is compared in constant time, is never logged, and is never stored in or shipped with the client. An unconfigured passcode refuses every call rather than allowing access.
- **One visibility rule.** Public reads funnel through `moderationStatus == approved && permissionGranted == true`. A pending, rejected, or unpermitted story cannot surface through search, filters, radius queries, or photo URL lookups. Non-public stories are returned by `getStory` only to their submitter.
- **Rate limiting (in-process).** Submissions are limited to 8 per user per 10 minutes. Wrong moderator passcodes are limited to 5 per user per 10 minutes (then the desk pauses that user for the remainder of the window); desk calls are limited to 120 per user per minute. This is a single-process in-memory limiter suitable for a single server instance; a multi-instance deployment should move these counters to Redis or an edge gateway.
- **Input validation.** Server-side length caps, coordinate range checks, URL validation (http/https only), source-kind requirements (a publication or record must be named), rejection of `illustrativeDemo` submissions, and photo type/size checks (JPEG, PNG, WebP up to 5 MB; request body capped at 9 MB in `development.yaml`).
- **Secrets.** `config/passwords.yaml`, `.serverpod/`, build outputs, generated web bundles, and the outbox/cache are git-ignored. `config/passwords.example.yaml` contains placeholders only. CI reads optional repository secrets and otherwise uses throwaway values for the ephemeral embedded test database.
- **Photos are stored publicly** under `public` storage so approved stories can display them; only people who have the unguessable generated key (returned for public stories) can fetch them. A story photo is uploaded before moderation, so do not upload anything sensitive to a shared deployment.
- **Offline cache and outbox.** Cached story lists and undelivered submissions live in local app storage on the device (`SharedPreferences`). Each queued submission records the account that wrote it and is only ever sent, and only ever shown in the You tab, while that same account is signed in, so a second account on a shared device cannot see or submit someone else's draft. There is no automatic expiry; clearing app data removes cached stories and queued drafts.

### Before a real public deployment

This repository is a complete, working MVP, not a hardened production service. For real use you would want: HTTPS and Serverpod's httpOnly cookie auth for the web client, a real email provider for sign-in codes, a managed PostgreSQL instance and backups, object storage/CDN for photos, a distributed rate limiter, content-abuse reporting, and a privacy/retention policy for contributor names and photos.

---

## Tests

```bash
# Server: 9 integration tests against a real (embedded) PostgreSQL
cd echoes_of_india_server
dart test

# Flutter: 17 unit and widget tests
cd ../echoes_of_india_flutter
flutter test
```

The server tests sign in to the review desk with the test-only passcode `test-review`, so the `test:` section of your local `config/passwords.yaml` should set `moderatorPasscode: "test-review"` (as `passwords.example.yaml` does) or you can run them with `SERVERPOD_PASSWORD_moderatorPasscode=test-review`. The moderation passcode used in development is separate and can be anything you like.

- **Server tests** cover the public visibility rules, validation of submissions, the pending-on-submit guarantee, moderation authorization (login and passcode, wrong passcode rejection), and the rule that unpermitted stories cannot be approved. They use the embedded PostgreSQL configured in `config/test.yaml`; no Docker is needed.
- **Flutter tests** cover the provenance and content-type labels, the local cache and offline outbox (including its per-account ownership), and the key screens/widgets.

Static checks:

```bash
cd echoes_of_india_server   && dart analyze && dart format --output=none --set-exit-if-changed .
cd ../echoes_of_india_flutter && flutter analyze && dart format --output=none --set-exit-if-changed .
```

GitHub Actions runs analyze, format, and tests on pushes and pull requests to `main`. `deploy.yml` is an optional Serverpod Cloud deployment workflow; it does nothing until you add a `SERVERPOD_CLOUD_TOKEN` repository secret and enable it.

---

## Design notes

- **Palette:** ink and charcoal for structure, warm ivory and paper for reading surfaces, and restrained gold, rust, and sage accents for provenance states. It is meant to feel like a printed guide, not a dashboard.
- **Type:** Cormorant Garamond for story titles and narrative, Outfit for interface and labels, both bundled in `echoes_of_india_flutter/assets/fonts` with their OFL licences.
- **Responsive:** phones get a bottom navigation bar with four destinations (Discover, Share a story, Review desk, You); wider screens get a persistent charcoal sidebar.
- **Accessibility:** semantic labels on map markers and key actions, tappable targets sized for touch, and text alternatives for status colours (labels, not colour alone).

---

## Status and scope

**Working today:** all four MVP features, email one-time-code sign-in, embedded-PostgreSQL development, seeded demo data, web build served by the server, server and Flutter test suites, and CI workflows.

**Deliberately out of scope:** audio or narration, feeds, likes or gamification, offline map tiles, and any automatic publication of visitor submissions.

**Natural next steps:** push notifications when a visitor nears a hidden story, multilingual stories, richer rights-holder verification, Serverpod Cloud deployment with managed PostgreSQL, and shared (Redis) rate limiting for horizontal scaling.

---

## Acknowledgements

- Built with [Flutter](https://flutter.dev) and [Serverpod](https://serverpod.dev), an open-source Dart backend framework.
- Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, rendered with `flutter_map`.
- Cormorant Garamond by Christian Thalmann and Outfit by Rodrigo Fuenzalida, under the SIL Open Font License (licence texts are included alongside the font files).
