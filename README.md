# PayVerify Ethiopia (Flutter)

Native Android application for **PayVerify Ethiopia**.

> Know Every Payment Is Real.

## Overview

PayVerify helps Ethiopian businesses verify incoming digital payment confirmations, prevent fake screenshot fraud, and manage daily sales records.

- Platform: Android (Flutter)
- Currency: ETB
- Primary market: Ethiopia
- Backend (Phase B): Supabase (not connected in Phase A)

## Current Status

**Module 0 completed (foundation):**
- Flutter project initialized (Android)
- Clean feature-based architecture
- PayVerify design system (colors, typography, theme, light/dark)
- Reusable core widgets (buttons, inputs, cards, badges, states, brand mark)
- GoRouter navigation infrastructure
- Riverpod state management setup
- Mock-data-ready repository structure (Phase A)

## Project Structure

```text
lib/
  app/            # App bootstrap, router, theme
  core/           # Constants, formatters, utils, reusable widgets
  data/           # Mock data, repository implementations, services
  domain/         # Models and repository interfaces
  features/       # Feature modules (splash, auth, dashboard, etc.)
  shared/         # Shared providers/widgets
```

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Notes

- Phase A uses local mock data only.
- No Supabase credentials or live backend are configured.
- Frontend role visibility is prototype-only; real authorization will be enforced in Phase B with Supabase RLS.
flutter run -d chrome