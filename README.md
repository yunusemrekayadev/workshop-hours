# Workshop Hours

[![Workshop Hours CI](https://github.com/yunusemrekayadev/workshop-hours/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/workshop-hours/actions/workflows/ci.yml)

Workshop Hours lets members of a shared workshop reserve equipment, check availability, and cancel upcoming reservations. PostgreSQL prevents overlapping bookings for the same equipment, even when two members reserve concurrently. This is Project 08 of the Flutter portfolio.

## Screenshots

| Equipment availability | My bookings |
| --- | --- |
| <img src="docs/screenshots/availability.png" alt="Equipment selector, date, duration, and labeled start times" width="300"> | <img src="docs/screenshots/my-bookings.png" alt="A member’s upcoming laser cutter reservation and cancellation action" width="300"> |

## Features

- Browse the laser cutter, 3D printer, and assembly bench. Reserve 30, 60, or 90 minutes in the next 14 workshop dates, including today.
- See start times in Istanbul time, with busy slots labeled explicitly. The workshop is open from 09:00 to 18:00.
- Review and cancel your future reservations. Members see busy time ranges for shared equipment and the full details of their own bookings.
- After a conflicting write, the app refreshes availability and asks the member to select a new time. If a refresh fails, the current session can show the last loaded information with writes disabled.
- Switch between English and Turkish and between Light, Dark, and System themes.
- Try the complete workflow with fictional equipment and busy times. Demo reservations live in memory.

## Technology choices

| Technology | Reason |
| --- | --- |
| Flutter and Material 3 | Responsive booking controls, text status labels, and accessible time buttons across mobile widths. |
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
