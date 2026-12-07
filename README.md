# Workshop Hours

[![Workshop Hours CI](https://github.com/yunusemrekayadev/workshop-hours/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/workshop-hours/actions/workflows/ci.yml)

Workshop Hours lets members of a shared workshop reserve equipment, check availability, and cancel upcoming reservations. PostgreSQL prevents overlapping bookings for the same equipment, even when two members reserve concurrently. This is Project 08 of the Flutter portfolio.

## Screenshots

Light theme, English:

| Equipment availability | Start times | Confirm reservation |
| --- | --- | --- |
| <img src="docs/screenshots/availability.png" alt="Equipment selector with tiles, date, and booking length" width="230"> | <img src="docs/screenshots/start-times.png" alt="Start time grid with available and busy slots" width="230"> | <img src="docs/screenshots/confirm.png" alt="Reservation confirmation dialog" width="230"> |

| My bookings | Settings | Sign in |
| --- | --- | --- |
| <img src="docs/screenshots/my-bookings.png" alt="Two upcoming reservations with cancel actions" width="230"> | <img src="docs/screenshots/settings.png" alt="Settings with an appearance segmented control, language list, and About card" width="230"> | <img src="docs/screenshots/sign-in.png" alt="Demo sign-in screen with the app mark" width="230"> |

Dark theme, English:

| Equipment availability | Start times | Confirm reservation |
| --- | --- | --- |
| <img src="docs/screenshots/availability-dark.png" alt="Equipment selector with tiles, date, and booking length in the dark theme" width="230"> | <img src="docs/screenshots/start-times-dark.png" alt="Start time grid with available and busy slots in the dark theme" width="230"> | <img src="docs/screenshots/confirm-dark.png" alt="Reservation confirmation dialog in the dark theme" width="230"> |

| My bookings | Settings | Sign in |
| --- | --- | --- |
| <img src="docs/screenshots/my-bookings-dark.png" alt="Two upcoming reservations with cancel actions in the dark theme" width="230"> | <img src="docs/screenshots/settings-dark.png" alt="Settings with an appearance segmented control, language list, and About card in the dark theme" width="230"> | <img src="docs/screenshots/sign-in-dark.png" alt="Demo sign-in screen with the app mark in the dark theme" width="230"> |

Açık tema, Türkçe:

| Ekipman müsaitliği | Başlangıç saatleri | Rezervasyonu onayla |
| --- | --- | --- |
| <img src="docs/screenshots/availability-tr.png" alt="Equipment selector with tiles, date, and booking length in Turkish with the light theme" width="230"> | <img src="docs/screenshots/start-times-tr.png" alt="Start time grid with available and busy slots in Turkish with the light theme" width="230"> | <img src="docs/screenshots/confirm-tr.png" alt="Reservation confirmation dialog in Turkish with the light theme" width="230"> |

| Rezervasyonlarım | Ayarlar | Giriş |
| --- | --- | --- |
| <img src="docs/screenshots/my-bookings-tr.png" alt="Two upcoming reservations with cancel actions in Turkish with the light theme" width="230"> | <img src="docs/screenshots/settings-tr.png" alt="Settings with an appearance segmented control, language list, and About card in Turkish with the light theme" width="230"> | <img src="docs/screenshots/sign-in-tr.png" alt="Demo sign-in screen with the app mark in Turkish with the light theme" width="230"> |

Koyu tema, Türkçe:

| Ekipman müsaitliği | Başlangıç saatleri | Rezervasyonu onayla |
| --- | --- | --- |
| <img src="docs/screenshots/availability-tr-dark.png" alt="Equipment selector with tiles, date, and booking length in Turkish with the dark theme" width="230"> | <img src="docs/screenshots/start-times-tr-dark.png" alt="Start time grid with available and busy slots in Turkish with the dark theme" width="230"> | <img src="docs/screenshots/confirm-tr-dark.png" alt="Reservation confirmation dialog in Turkish with the dark theme" width="230"> |

| Rezervasyonlarım | Ayarlar | Giriş |
| --- | --- | --- |
| <img src="docs/screenshots/my-bookings-tr-dark.png" alt="Two upcoming reservations with cancel actions in Turkish with the dark theme" width="230"> | <img src="docs/screenshots/settings-tr-dark.png" alt="Settings with an appearance segmented control, language list, and About card in Turkish with the dark theme" width="230"> | <img src="docs/screenshots/sign-in-tr-dark.png" alt="Demo sign-in screen with the app mark in Turkish with the dark theme" width="230"> |

## Features

- Browse the laser cutter, 3D printer, and assembly bench. Reserve 30, 60, or 90 minutes in the next 14 workshop dates, including today.
- See start times in Istanbul time, with busy slots labeled explicitly. The workshop is open from 09:00 to 18:00.
- Review and cancel your future reservations. Members see busy time ranges for shared equipment and the full details of their own bookings.
- After a conflicting write, the app refreshes availability and asks the member to select a new time. If a refresh fails, the current session can show the last loaded information with writes disabled.
- Switch between English and Turkish and between Light, Dark, and System themes.
- Pick equipment from color-coded tiles, scan a start-time grid where busy slots are struck through and locked, and confirm with a summary of equipment, date, time, and venue hours.
- Try the complete workflow with fictional equipment and busy times. Demo reservations live in memory.

## Design and theming

The interface uses Material 3 with a warm workshop palette: a safety-orange primary on stone-tinted neutral surfaces. It is defined in `lib/core/theme.dart`. One `workshopTheme(Brightness)` function builds both the light and dark themes, so the app bar, cards, chips, buttons, segmented controls, inputs, dialogs, navigation bar, and snack bars share the same shapes and colors.

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| Primary | `#C2410C` | `#FDBA74` | Primary actions, selection, focus |
| Hero gradient | `#EA580C` → `#B45309` | `#9A3412` → `#57260B` | App mark and page headers |
| Surface | `#FBF8F5` | `#141110` | Page background |
| Available | `#047857` on `#D1FAE5` | `#34D399` on `#064E3B` | Bookable start times |
| Busy | `#9F1239` on `#FFE4E6` | `#FDA4AF` on `#4C0519` | Taken start times |
| Laser cutter | `#E11D48` | `#FB7185` | Equipment tile, avatar, and reservation stripe |
| 3D printer | `#7C3AED` | `#A78BFA` | Equipment tile, avatar, and reservation stripe |
| Assembly bench | `#0284C7` | `#38BDF8` | Equipment tile, avatar, and reservation stripe |

Slot and equipment colors live in the `WorkshopPalette` theme extension. Shared building blocks such as `WorkshopLogo`, `HeroBanner`, `HeroStat`, `SectionLabel`, `EquipmentAvatar`, `StatusPill`, `Notice`, and `EmptyState` are in `lib/features/booking/presentation/workshop_widgets.dart`. Status never depends on color alone: every slot also shows an icon and the words Available or Busy, and busy times are struck through.

The screenshots above are rendered at 390 × 844 logical pixels from the demo repository with Roboto and Material Icons.

## Localization

The app ships with English and Turkish. Strings live in ARB files under `lib/l10n/`, with `app_en.arb` as the template, and `flutter gen-l10n` generates `AppLocalizations` (the generated Dart files are not committed). Dates and times use the active locale through `flutter_localizations`. The language defaults to English and can be changed in Settings, which stores the choice.

To add a language, for example German:

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_de.arb`, set `"@@locale": "de"`, and translate the values. Keep placeholders such as `{minutes}`, `{count}`, `{start}`, and `{end}`.
2. Run `flutter gen-l10n`.
3. Accept the new code in `Preferences.load` and `PreferencesCubit.setLanguage` in `lib/core/preferences.dart`, and add an entry to the language list in `lib/features/booking/presentation/settings_page.dart`.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Responsive booking controls with a themed light and dark design, text status labels, and accessible time buttons across mobile widths. |
| Flutter Bloc and Cubit | Model availability, submissions, conflicts, and cancellation as explicit, testable state transitions. Request revisions discard late results after a filter change. |
| Supabase and PostgreSQL | Auth identifies members, row-level security limits access, and a GiST exclusion constraint enforces non-overlap in the database. |
| get_it and go_router | Inject the configured repository and define the equipment, reservations, and settings routes. |
| timezone and Flutter localization | Compute slots in the venue's IANA time zone, independent of the phone's time zone, and localize labels and dates. |
| Flutter Secure Storage and SharedPreferencesAsync | Keep the Auth session in platform secure storage and store theme and language separately. |

## Architecture

```mermaid
flowchart TD
    UI["Equipment, reservations, and session views"] --> C["Booking and Session Cubits"]
    C --> R["BookingRepository and typed results"]
    D["In-memory demo"] -. implements .-> R
    S["Supabase adapter"] -. implements .-> R
    S --> A["Supabase Auth"]
    S --> P["PostgREST"]
    P --> DB[("PostgreSQL ranges, permissions, and RLS")]
```

```text
.
├── .github/workflows/ci.yml
├── android/
├── backend/
│   ├── concurrent-booking.test.mjs
│   ├── local-api.mjs
│   └── seed-local.mjs
├── docs/screenshots/
├── integration_test/workshop_flow_test.dart
├── ios/
├── lib/
│   ├── core/
│   ├── features/booking/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   ├── main.dart
│   └── workshop_app.dart
├── supabase/
│   ├── config.toml
│   ├── migrations/
│   ├── seed.sql
│   └── tests/reservations.test.sql
├── test/
├── tool/check_coverage.dart
├── pubspec.lock
└── pubspec.yaml
```

## Database schema

| Table | Fields | Access |
| --- | --- | --- |
| `equipment` | `id` (text PK), `kind` (text), `active` (boolean) | Members can read the catalogue. A trusted administrator manages equipment. |
| `reservations` | `id` (UUID PK), `equipment_id` (FK), `member_id` (FK), `starts_at` and `ends_at` (`timestamptz`) | Members create and read their own reservations and may delete their own future reservations. The database supplies the member ID. |

The exclusion constraint uses `[start, end)`, so 09:00–10:00 and 10:00–11:00 can both be booked. A short row lock on the equipment serializes concurrent inserts before the exclusion check. The database validates venue hours, 30-minute start alignment, booking horizon, and allowed durations. The authenticated `equipment_busy` function returns start and end times only. [PostgreSQL range constraints](https://www.postgresql.org/docs/current/rangetypes.html#RANGETYPES-CONSTRAINT) · [Supabase row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security)

## Run the demo

Use Flutter **3.47.7** and Dart **3.13.5**. Android was verified with an API 36 emulator. iOS builds require macOS and Xcode.

```bash
git clone https://github.com/yunusemrekayadev/workshop-hours.git
cd workshop-hours
flutter pub get --enforce-lockfile
flutter run -d emulator-5554
```

Pick an available time and confirm it. Open **My bookings** to see and manage the reservation.

## Run with local Supabase

Start Docker and install Node.js **24**. The commands below use Supabase CLI **3.5.0**.

```bash
npx --yes supabase@3.5.0 start
node backend/seed-local.mjs
```

The CLI applies the migrations and seeds the equipment. Sign in with `member@example.test` and `workshop-local-only`. The fixture also provisions `second-member@example.test` for the concurrent request test.

Copy `.env.example` to `.env` and set `SUPABASE_PUBLISHABLE_KEY` to the local **Publishable** key shown by `npx --yes supabase@3.5.0 status`. The sample URL routes the Android emulator to the host. An iOS simulator uses `http://127.0.0.1:54321`. Local HTTP is allowed only in debug mode.

```bash
flutter run --dart-define-from-file=.env -d emulator-5554
```

### Connect a hosted Supabase project

Link the Supabase CLI to your project and apply the migrations with `supabase db push`. Insert the catalogue from `supabase/seed.sql` and provision members through Supabase Auth. Keep self-signup disabled for a private workshop. In `.env`, use the hosted HTTPS URL and the project's publishable key. Keep the service-role or secret key in a trusted administrative environment. [Supabase local development guide](https://supabase.com/docs/guides/local-development) · [Supabase API keys](https://supabase.com/docs/guides/api/api-keys)

## Tests and CI

```bash
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart
flutter test integration_test -d emulator-5554
```

With the local stack running and the accounts seeded, run the PostgreSQL permission tests, two-member API race, and native Supabase flow.

```bash
npx --yes supabase@3.5.0 test db
node --test backend/concurrent-booking.test.mjs
flutter test integration_test -d emulator-5554 --dart-define-from-file=.env
```

GitHub Actions runs analysis, formatting, a **60%** application line coverage gate, PostgreSQL and API checks, and both Android integration modes. The workflow builds a demo APK and records successful previews in the matching `main`, `dev`, or `test` environment. Commits follow Conventional Commits.

## Engineering skills demonstrated

Concurrency control with exclusion constraints, least-privilege access through PostgreSQL grants and RLS, venue-aware date handling, encrypted session storage, and end-to-end booking and cancellation tests.

## Roadmap

- Add equipment shutdown and maintenance windows.
- Add an administrator interface for managing equipment and workshop opening hours.

## License

[MIT](LICENSE)
