<p align="center">
  <img src="assets/icon/app_icon.png" alt="Rydr app icon" width="96" height="96">
</p>

<h1 align="center">Rydr</h1>

<p align="center">A ride-booking app with a rider side and a driver side in one Flutter codebase.</p>

Rydr is a portfolio MVP. It books rides on a real map, matches a driver and follows the trip from request to completion. The rider and the driver apps live in the same project, and the signed-in user's role decides which one opens.

The backend is not built yet. Every remote data source is a mock behind the same interface a Firebase version will use, and **demo mode** simulates the driver, so the whole flow runs on one device.

## Demo

GitHub does not play committed MP4 files inline, so these are links. Click one to download or watch it.

- [Rider demo](docs/media/demo-rider.mp4): sign in, pick a destination, compare fares, book, and follow the driver through to the end of the trip.
- [Rider dashboard demo](docs/media/demo-rider-dashboard.mp4): the rider's spend and trips dashboard.
- [Driver dashboard demo](docs/media/demo-driver-dashboard.mp4): the driver's earnings dashboard and trip history.

## Screenshots

### Rider

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/13-rider-home.png" width="220"><br><sub>Rider home</sub></td>
    <td align="center"><img src="docs/screenshots/15-rider-route-preview.png" width="220"><br><sub>Route preview</sub></td>
    <td align="center"><img src="docs/screenshots/16-rider-choose-ride.png" width="220"><br><sub>Choose a ride</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/18-rider-driver-on-the-way.png" width="220"><br><sub>Driver on the way</sub></td>
    <td align="center"><img src="docs/screenshots/20-rider-trip-in-progress.png" width="220"><br><sub>Trip in progress</sub></td>
    <td align="center"><img src="docs/screenshots/21-rider-trip-completed.png" width="220"><br><sub>Trip completed</sub></td>
  </tr>
</table>

### Driver

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/07-driver-online.png" width="220"><br><sub>Driver online</sub></td>
    <td align="center"><img src="docs/screenshots/08-driver-incoming-request.png" width="220"><br><sub>Incoming request, 15 s countdown</sub></td>
    <td align="center"><img src="docs/screenshots/11-driver-on-trip.png" width="220"><br><sub>On trip</sub></td>
  </tr>
</table>

### Dashboards

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/25-rider-dashboard.png" width="220"><br><sub>Rider dashboard</sub></td>
    <td align="center"><img src="docs/screenshots/33-driver-earnings-week.png" width="220"><br><sub>Driver earnings, last 7 days</sub></td>
    <td align="center"><img src="docs/screenshots/35-driver-trip-history.png" width="220"><br><sub>Driver trip history</sub></td>
  </tr>
</table>

### Dark mode

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/22-dark-rider-home.png" width="220"><br><sub>Rider home</sub></td>
    <td align="center"><img src="docs/screenshots/24-dark-choose-ride.png" width="220"><br><sub>Choose a ride</sub></td>
    <td align="center"><img src="docs/screenshots/26-dark-rider-dashboard.png" width="220"><br><sub>Rider dashboard</sub></td>
  </tr>
</table>

## Features

**Both roles**
- Splash and three-slide onboarding, phone OTP login (demo code `123456`), role select, and a profile step for each role.
- Location permission screen with a rationale and an "open settings" fallback.
- Light and dark themes (Material 3).

**Rider**
- Full-screen map on the current location, with nearby online drivers.
- Place search (Photon), saved places and recent destinations, and a draggable map pin.
- Route preview from OSRM, decoded by our own tested polyline decoder.
- Fare estimates for Bike, Economy and Comfort, and a Cash or Card selector (mock).
- Booking, a searching screen with a radar and a 60 second timeout, nearest-driver matching, and live tracking through the whole trip: driver arriving, arrived, trip started, completed.
- Cancel with a reason, share trip, call the driver and an SOS button.
- Spend dashboard: last 30 days, a 7 day chart, most used ride type and top destinations.

**Driver**
- Online and offline toggle that publishes location.
- Incoming request sheet with pickup, drop-off, distance, fare and a 15 second countdown. Accept, decline, or auto-decline on timeout.
- Trip flow: navigate to pickup, arrived, start, complete, and collect cash.
- Earnings dashboard (Today and Last 7 days, with a chart), net of the 15% Rydr fee, and a trip history with filters.

## Architecture

Clean Architecture, organised by feature. Dependencies point inward: presentation and data both depend on domain, and domain depends on nothing.

```mermaid
flowchart LR
  P["Presentation<br/>pages, widgets, Bloc / Cubit"] --> D["Domain<br/>entities, use cases, services,<br/>repository interfaces"]
  R["Data<br/>repositories, models, datasources"] --> D
  R --> S[("SQLite cache")]
  R --> M["Remote datasources<br/>mock now, Firebase later"]
```

```
lib/
├── core/        theme, DI, router, database, error handling, shared widgets
└── features/
    └── <feature>/
        ├── data/           datasources, models, repository implementations
        ├── domain/         entities, repository interfaces, services, use cases
        └── presentation/   bloc, pages, widgets
```

Features: `auth`, `onboarding`, `profile`, `rider_home`, `booking`, `ride`, `driver`, `earnings`, `ride_history`.

- **State:** `flutter_bloc`. Blocs for event-driven flows, Cubits for simple state. `bloc_concurrency` sets the policy per event: `restartable()` with a debounce for search, `droppable()` for submit buttons.
- **Dependency injection:** `get_it`, registered by hand with no codegen. Repositories are registered against their interfaces. Demo mode swaps in the simulated data sources **only in the DI registration**. There is no `if (demoMode)` in the UI or in any bloc.
- **Navigation:** `go_router` with route guards for onboarding, auth and role. The rider and the driver each have their own shell.
- **Local data:** `sqflite` with versioned migrations and parameterised queries. Cached data is exposed as streams.
- **Errors:** datasources throw, repositories catch and return `Result<T>` (`Ok` or `Err`) with a typed `Failure`. The UI only shows `failure.message`.
- **Pure domain services, unit-tested:**
  - `RideStateMachine` decides which status changes are legal (`requested`, `accepted`, `driver_arriving`, `driver_arrived`, `in_progress`, `completed`, and the cancelled and no-driver states). The repository rejects an illegal move.
  - `FareCalculator` computes `base + per km × km + per minute × min`, with a minimum fare and a rate per ride type. All money is in integer minor units.
  - `DriverMatcher`, `DriverPayoutCalculator`, `CancellationPolicy` and the earnings and spend calculators follow the same pattern.

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Flutter, Dart 3 |
| State management | `flutter_bloc`, `bloc_concurrency` |
| Dependency injection | `get_it` |
| Navigation | `go_router` |
| Local database | `sqflite`, `path` |
| Secure storage and prefs | `flutter_secure_storage`, `shared_preferences` |
| Maps | `flutter_map`, `latlong2` with CARTO basemaps |
| Routing and geocoding | OSRM, Photon (search) and Nominatim (reverse), through `http` |
| Location | `geolocator` |
| Charts | `fl_chart` |
| Platform actions | `url_launcher`, `share_plus`, `image_picker` |
| Other | `equatable`, `uuid`, `logger`, `intl`, `connectivity_plus` |
| Font | Manrope (bundled) |
| Testing | `flutter_test`, `bloc_test`, `mocktail`, `sqflite_common_ffi`, `fake_async` |

## Testing

`flutter test` runs **2,493 tests**, all passing. They cover the domain services and use cases, the repositories (including how exceptions map to failures), the local datasources on an in-memory SQLite database, every Bloc and Cubit, and widget tests that check the main screens at 360dp width and 1.3 text scale.

```bash
flutter test
flutter analyze
```

## Getting started

Flutter 3.47.4 (stable, Dart 3.13).

```bash
flutter pub get
cp env/example.json env/dev.json
flutter run --dart-define-from-file=env/dev.json
```

`env/example.json` already sets `DEMO_MODE` to `true`. In demo mode a simulated driver accepts your request, drives to the pickup and completes the trip, so a full ride takes about a minute on one device. Choose Rider or Driver at the role select step after the first login.

Sign in with any valid phone number and the demo code **123456**.

## Roadmap

Not built yet:

- Rider post-trip screens: trip summary, rating, tip, ride history list, ride detail and receipt
- Driver rates the rider
- Rider and driver chat, and FCM push notifications
- Profile editing, a saved places screen, payment methods, settings and help
- Promo codes
- The Firebase backend (Auth, Firestore, Storage). The mock datasources are replaced behind the same interfaces.

## Credits

- Map data © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, © [CARTO](https://carto.com/attributions).
- Manrope font by Mikhail Sharanda, under the SIL Open Font License.

---

No license yet — all rights reserved.
