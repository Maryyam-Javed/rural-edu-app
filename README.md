# Rural Learn — Offline-First Rural Education App

A working implementation of the PRD's P0 scope: local profiles, downloadable
lesson packs, fully offline lesson viewing + quiz-taking with local grading,
and a silent background/foreground sync engine with a manual fallback button.

```
rural_edu_app/       -> Flutter mobile app
rural_edu_backend/    -> Node/Express backend (sync + content server)
```

## What's implemented (mapped to the PRD)

| PRD feature | Status |
|---|---|
| Local profile (name + class code, no email) | ✅ P0 |
| Multiple profiles per device (PIN switch) | ✅ P1 |
| Downloadable lesson packs | ✅ P0 |
| Download size estimator | ✅ P1 |
| Offline lesson viewer (Markdown) | ✅ P0 |
| Offline quiz engine (MCQ / true-false / fill-blank), local grading | ✅ P0 |
| Local progress tracking | ✅ P0 |
| Outbox pattern + background/foreground sync | ✅ P0 |
| Idempotent sync (UUID-based, resumable) | ✅ P0 |
| Connectivity-aware UI, non-blocking sync indicator | ✅ P0 |
| Manual "Sync now" fallback | ✅ P0 |
| Teacher dashboard | ⚠️ Backend API only (`GET /dashboard`); no web UI built — wire it into a simple Next.js/Supabase Studio view per PRD 7.6 when you have time |
| Audio narration, streaks/badges, delta pack updates | ❌ Not built (P2, explicitly out of scope for this pass) |
| True background scheduling via `workmanager` | ❌ Not wired in — the app currently syncs on connectivity-change and app-resume/foreground, which covers the PRD's "silent, no manual button required" requirement without fighting Android's OEM battery-optimization killers. Add `workmanager` later if you need sync while the app is fully closed. |

## Architecture (matches PRD section 7)

- **Local storage is the source of truth.** Every screen reads from Hive
  boxes; writes go to Hive first, then get queued as a `ProgressEvent` in
  an outbox box.
- **Hive**, not Isar — pure Dart, no native build step, works reliably on
  low-end/older Android and in Codespaces/CI. Manual `TypeAdapter`s are
  used instead of code generation (`build_runner`), so `flutter pub get`
  is the only setup step needed.
- **Sync is idempotent**: every `ProgressEvent` carries a client-generated
  UUID. The backend acks by ID and treats a repeat ID as a no-op, so a
  connection dropping mid-sync just resumes safely next time.
- **Content packs** are plain JSON documents (`{manifest + lessons + quizzes}`)
  fetched from `GET /content/pack/:id` and written to local storage only
  after the whole payload parses successfully — an all-or-nothing "unpack."
- If the backend is unreachable, the app **falls back to a bundled sample
  pack** (`assets/sample_pack.json`) so you can demo the entire offline
  flow before the backend is even running.

---

## 1. Prerequisites

Install these once on your machine:

1. **Flutter SDK** (includes Dart): https://docs.flutter.dev/get-started/install
   - After installing, run `flutter doctor` in a terminal and resolve any
     ❌ items (Android toolchain, Android licenses, etc.)
2. **Android Studio** (for the Android SDK + emulator, even if you write
   code in VS Code): https://developer.android.com/studio
   - During setup, install the **Android SDK**, **Android SDK Platform-Tools**,
     and at least one **system image** (e.g. Android 14 / API 34).
3. **VS Code** + these extensions: **Flutter** and **Dart** (search the
   Extensions panel for "Flutter" — it auto-installs the Dart extension too).
4. **Node.js 18+** (for the backend): https://nodejs.org

Verify everything:
```bash
flutter doctor
node -v
```

---

## 2. Create the Android emulator (Android Studio)

1. Open **Android Studio** → **More Actions** → **Virtual Device Manager**
   (or the phone icon in the toolbar of an open project).
2. Click **Create device**, pick a phone profile (e.g. Pixel 6), **Next**.
3. Pick a system image (e.g. **API 34**), download it if needed, **Next** → **Finish**.
4. Since the PRD targets **low-end devices**, also create a second AVD with
   lower specs to test on: in the AVD's config, set **RAM to 2048 MB** and
   pick an older API level (e.g. API 24) to catch low-end regressions early.
5. Click the ▶️ play button next to an AVD to boot the emulator. Leave it running.

---

## 3. Run the backend

```bash
cd rural_edu_backend
npm install
npm start
```

You should see:
```
Rural Edu backend running on http://localhost:3000
Android emulator reaches it at http://10.0.2.2:3000
```

Leave this running in its own terminal. It serves:
- `POST /sync/events` — batch progress ingest (idempotent)
- `GET /content/manifest` — list of available lesson packs
- `GET /content/pack/:id` — a specific pack's full content
- `GET /dashboard` — read-only per-student rollup (teacher view API)

**Note on IP addresses:**
- Android **emulator** → host machine: the app is already configured to use
  `http://10.0.2.2:3000` (Android's special alias for your computer's `localhost`).
  No change needed for emulator testing.
- A **physical Android phone** on the same Wi-Fi as your computer: find your
  computer's LAN IP (`ipconfig` on Windows / `ifconfig` or `ip a` on
  Mac/Linux) and change `backendBaseUrl` in
  `lib/services/content_service.dart` to `http://<your-ip>:3000`.

---

## 4. Run the Flutter app

### Option A — VS Code
1. Open the `rural_edu_app` folder in VS Code (`File → Open Folder`).
2. Make sure your Android emulator (step 2) is already running.
3. Open the Command Palette (`Ctrl/Cmd+Shift+P`) → **Flutter: Select Device**
   → choose your running emulator.
4. Open a terminal in VS Code and run:
   ```bash
   flutter pub get
   flutter run
   ```
   (Or press **F5** to run with the debugger attached.)

### Option B — plain terminal (works regardless of editor)
```bash
cd rural_edu_app
flutter pub get
flutter devices        # confirm the emulator shows up
flutter run
```

First launch will take a minute or two while Gradle builds the Android
project. Subsequent runs (`r` for hot reload, `R` for hot restart in the
terminal) are much faster.

---

## 5. Try the offline-first demo (matches PRD section 12)

1. On first launch, create a profile (name + any class code + a 4-digit PIN).
2. Tap **Browse courses** → **Download** the "Grade 6 Math: Fractions
   Basics" pack (this needs the backend or bundled asset — both work).
3. In the emulator's extended controls (`...` menu) or the status bar
   quick settings, **turn off the network** (emulator "Cellular"/"Wi-Fi"
   toggle, or physically disconnect your machine from the internet).
4. Open a lesson, read it, mark it complete, take the quiz — notice
   everything still works and the sync bar shows **"Offline"** with a
   pending-events count.
5. Turn the network back on. Within a few seconds the sync bar flips to
   **"Syncing…"** then **"Up to date"** automatically — no button press needed.
6. Confirm it landed server-side:
   ```bash
   curl http://localhost:3000/dashboard
   ```
   You should see the student's completed lessons and quiz score.

---

## 6. Project structure

```
lib/
  main.dart                        # Hive init, connectivity start, app root
  models/
    student.dart                   # Local profile (Hive)
    progress_event.dart            # Outbox record (Hive)
    lesson_pack.dart                # Pack/Lesson/Quiz/Question (plain JSON)
  services/
    local_db_service.dart          # All Hive box access — single source of truth
    connectivity_service.dart      # online/offline stream (singleton)
    content_service.dart           # download/load packs, manifest checks
    sync_service.dart              # push outbox, idempotent ack handling
  screens/
    splash_screen.dart
    profile_select_screen.dart     # PIN-based profile switcher
    new_profile_screen.dart
    home_screen.dart               # downloaded courses + progress
    course_download_screen.dart    # browse/download packs, size shown
    lesson_list_screen.dart        # sequential unlock, done/locked states
    lesson_view_screen.dart        # markdown viewer, logs events
    quiz_screen.dart               # MCQ/true-false/fill-blank, local grading
  widgets/
    sync_status_bar.dart           # non-blocking status + manual sync button
assets/
  sample_pack.json                 # bundled fallback content pack
```

---

## 7. Next steps to reach full PRD scope

- **Images/audio in lessons**: the `Lesson` model has room for `assetPaths`
  in the PRD's data model; wire that up with images bundled per-pack and
  cached to the app's document directory (per PRD 7.2) — currently the demo
  pack is text-only to keep the walkthrough simple.
- **`workmanager`** for true background sync when the app is closed.
- **Delta pack updates** (only re-download changed lessons) — currently a
  version bump triggers a full pack re-download, which is explicitly
  acceptable for P0/P1 per PRD 7.3.
- **Teacher dashboard UI** — the API (`GET /dashboard`) is ready; build a
  small Next.js page or point Supabase Studio at real Postgres tables once
  you migrate off the JSON-file backend.
- **Swap the JSON-file backend for Supabase** (Postgres + Storage) as
  described in PRD 7.5/7.6 — the API surface (`/sync/events`,
  `/content/manifest`, `/content/pack/:id`) is designed to map directly
  onto Supabase Edge Functions + Storage without changing the app.
