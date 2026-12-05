# NeuroBloom Flutter 🌸

NeuroBloom is an eight-month AI and machine learning workspace for two friends, converted into a native iOS & Android Flutter application. The curriculum covers Python libraries, mathematics, machine learning, deep learning, generative AI, and NLP with 17 individually tracked Coursera courses.

## Features

- **Guest Preview & Supabase Sync**: Explore immediately with local `SharedPreferences` persistence, or connect to your existing NeuroBloom Supabase project (`learning_catalog`, `learning_snapshot`, `study_partner_summaries`, Realtime private broadcasts).
- **Sakura Bento Dashboard**: Welcome hero with an animated interactive Sakura Garden, daily missions with XP, AI Study Coach tips, 28-day Sakura Blossom study heatmap, 8-month roadmap timeline, and study-partner progress card.
- **Interactive Sakura Garden**: Pinch to zoom, drag to tilt, switch atmospheres (Morning Blossom, Golden Sunset, Yozakura Night) and breeze intensity (Calm, Breezy, Petal Storm), preview growth 0–100%, and jump to any course milestone.
- **Focus Timer & Study Journal**: Persistent countdown timer (25m / 50m / custom) and manual session logger (`Learning`, `Coding`, `Revision`, `Project`).
- **All 11 Workspace Sections**: Dashboard, My Learning Roadmap, Coursera Courses & Module Checklists, Weekly Planner, Revision Centre, Project Portfolio & Internship Readiness, Study Together (invite codes & kudos blossoms), Analytics (5 charts via `fl_chart`), Achievements, Private Notes, and Profile Settings.

## Run Locally

Requires Flutter 3.41+ (Dart 3.11+).

### Guest Preview Mode (No backend required)

```bash
flutter pub get
flutter run
```

### Connected to Supabase

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_your_key_here \
  --dart-define=SITE_URL=https://your-domain.com
```

## Verify

```bash
flutter analyze
flutter test
```
