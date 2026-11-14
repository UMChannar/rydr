# Rydr
> Ride booking app (Uber-style). Rider + Driver in one codebase, role-based.

## MVP Scope
- Single city, single currency
- Payments: mock (Cash / Card selection, no gateway)
- Driver matching: nearest online driver; **demo mode** can simulate a driver (fake movement along route) so the full flow works on one device
- Platforms: Android + iOS

---

## 1. Onboarding & Auth
- [x] Splash → 3-slide onboarding (book, track, pay)
- [x] Phone OTP login (Firebase Auth); country code picker
- [x] First login: choose role **Rider** or **Driver**
- [x] Rider profile: name, photo, email (optional)
- [x] Driver profile: name, photo, CNIC/licence no. (text only), vehicle make/model/color/plate, ride type
- [x] Location permission screen with rationale + "open settings" fallback

## 2. Rider: Home & Booking
- [x] Full-screen map centred on current location (blue dot)
- [x] Nearby online drivers shown as car markers (live)
- [x] "Where to?" bottom sheet:
  - [x] Pickup (defaults to current location, editable)
  - [x] Drop-off search with place search autocomplete (Photon)
  - [x] Saved places: Home, Work + recent destinations
  - [x] Pick location by dragging map pin
- [x] Route preview: polyline, distance, duration
- [x] Ride type cards: **Bike / Economy / Comfort** with icon, ETA, fare estimate
- [x] Fare formula: `base + (perKm × km) + (perMin × min)`, min fare, rate per ride type (config doc in Firestore)
- [x] Payment method selector: Cash / Card (mock saved card)
- [ ] Optional: promo code field (flat / % discount)
- [x] "Confirm Ride" → creates ride request

## 3. Rider: Matching & Trip
- [x] Searching screen: pulsing radar animation, cancel button
- [x] Timeout after 60s → "No drivers found, try again"
- [x] Driver assigned card: photo, name, rating, vehicle, plate, ETA
- [x] Live driver marker moving to pickup + updated ETA
- [ ] Call (url_launcher `tel:`) and in-app chat buttons (Call is done; Message shows a "coming soon" snackbar until chat lands in Milestone 7)
- [x] Share trip (share sheet with ride summary text)
- [x] Cancel ride (with reason list; cancellation fee after driver arrives, shown only)
- [x] Status banner updates: Driver arriving → Driver arrived → Trip started → Trip completed
- [x] During trip: route to destination, live position, remaining ETA
- [x] SOS button (calls emergency number)

## 4. Rider: Post-Trip
- [ ] Trip summary: route snapshot, distance, time, fare breakdown
- [ ] Rate driver (1–5 stars) + quick tags (Clean car, Polite, Safe driving) + comment
- [ ] Tip (preset amounts)
- [ ] Ride history list → ride detail screen
- [ ] Receipt view

## 5. Driver App
- [x] Online / Offline toggle (publishes location every ~5s while online)
- [x] Incoming request bottom sheet: pickup, drop-off, distance, fare, 15s countdown
- [x] Accept / Decline (auto-decline on timeout)
- [x] Navigate to pickup (in-app route + "Open in Google Maps" button)
- [x] "Arrived" → "Start Trip" → "Complete Trip" actions
- [x] Collect cash confirmation screen
- [ ] Rate rider
- [ ] Earnings: today / this week, trip count, online hours, bar chart
- [ ] Trip history

## 6. Chat & Notifications
- [ ] Rider ↔ driver chat per ride (Firestore subcollection), quick replies ("I'm here", "On my way")
- [ ] FCM push: driver assigned, driver arrived, trip completed, new chat message
- [ ] Driver: high-priority push / sound for new request

## 7. Profile & Settings
- [ ] Edit profile, saved places, payment methods (mock)
- [ ] Language (EN), theme (light/dark)
- [ ] Help / FAQ static screen, logout, delete account

---

## Ride State Machine
```
requested → accepted → driver_arriving → driver_arrived → in_progress → completed
     ↘ cancelled_by_rider / cancelled_by_driver / no_driver_found
```
- Transitions only via service methods (single source of truth)
- UI listens to ride doc stream and renders by status

## Data Model (Firestore)
- `users/{uid}`: name, phone, photoUrl, role, rating, savedPlaces[]
- `drivers/{uid}`: vehicle{}, rideType, isOnline, location (GeoPoint + geohash), heading
- `rides/{rideId}`: riderId, driverId, pickup{}, dropoff{}, rideType, fare{}, status, paymentMethod, timestamps{}, polyline
- `rides/{rideId}/messages/{msgId}`: senderId, text, sentAt
- `config/fares`: per ride type rates

## Tech / Packages
- `flutter_bloc`, `bloc_concurrency`, `get_it`, `go_router` + core stack in `CLAUDE.md`
- `flutter_map` + `latlong2` (CARTO basemaps), `geolocator`, OSRM routing + Photon/Nominatim geocoding via `http`
- `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `flutter_local_notifications` (deferred: mock-first)
- `url_launcher`, `share_plus`, `fl_chart`

## Showcase Highlights
- Real-time location streaming + smooth marker animation
- Geo-queries for nearest drivers
- Clean ride state machine (domain) driving the whole UI via Bloc
- Two roles, one codebase

## Out of Scope (MVP)
- Real payment gateway, surge pricing, scheduled rides, ride pooling, multi-stop, admin panel

## Demo Script (Upwork video, ~60s)
1. Rider sets drop-off → sees fares → confirms
2. Driver (2nd device/simulator) accepts
3. Live tracking to pickup → trip → complete
4. Rating + receipt → driver earnings screen

## Notes
- 2026-11-14: The driver trip screens live in the `ride` feature at `/driver/trip/:rideId`, a child of the driver home so the home stays mounted (and keeps publishing the driver's position) underneath. Accepting a request pushes the page; the driver home adds `IncomingRequestTripEnded` when it returns, which clears the accepted ride and lets the next open request in, so no request appears while the trip page is open. The system back button does nothing while the trip runs and on the completion screen; the only ways out are Cash received or Done, or the rider cancelling before the trip starts (a snackbar, then the page closes). The old "Trip accepted" snackbar was removed; the status header still says Trip accepted underneath.
- 2026-11-14: `DriverTripBloc` moves `accepted` to `driver_arriving` by itself, once per trip (and again after a resubscribe or a failed attempt), so the driver only taps I've arrived, slides to start and taps Complete trip. A validation failure from that automatic step (another writer moved the ride first) is ignored. `DriverTrackingState` gained `toPickup` (time and distance to the pickup, along the approach road once it is known, a straight line before) for the to-pickup sheet.
- 2026-11-14: In demo mode the driver's car is static: `DemoLocationService` gives one fix, so the driver's marker does not move while they drive. The time and distance to the pickup, and the ETA and progress during the trip, stay near their starting values. This is accepted for the showcase; the rider-side simulation is unaffected.
- 2026-11-14: Dropped or deferred from the driver trip: turn-by-turn cards, the rider's name, rider call and message on the driver screens, "Rider didn't show up", driver cancel and "Report a payment issue". Open in Google Maps opens driving directions to the pickup in the maps app.
- 2026-11-14: The 15% Rydr commission on the completion screen is a demo figure for display only (`DriverPayoutCalculator`: 15% of the fare, rounded half up to a whole rupee; the driver keeps the rest). Nothing is charged or stored; recording earnings comes in Milestone 6. Card rides show Paid by card and Done instead of Cash received.
- 2026-11-14: Firebase rules for the swap: the assigned driver may write only `accepted -> driver_arriving -> driver_arrived -> in_progress -> completed`, with `arrivedAt`, `startedAt` and `completedAt` set by `serverTimestamp()`, and no other fields.
- 2026-11-14: Trip actions (Call, Share, SOS). Added `url_launcher` 6.3.3 and `share_plus` 13.3.1 (no dependency conflicts; the geolocator/dbus pin is unaffected). The plugins live behind `ExternalLauncher` and `ShareService` in `core/services`, and the trip screen reaches them through use cases and `TripActionsCubit`, so a failure to open the phone app, share sheet or maps shows a snackbar. SOS dials 15 (Pakistan police), `AppConstants.emergencyNumber`; it appears in the status banner during the trip only, and only dials (the phone app asks the rider to confirm the call). Message shows "Chat is coming in the next update" until chat exists (Milestone 7). Share sends a fixed text with the driver, car, plate and both ends, or the two ends alone when the driver card is unavailable; a dismissed share sheet counts as success, only a thrown error shows the failure snackbar. No iOS `LSApplicationQueriesSchemes`: we only call `launchUrl` and never `canLaunchUrl`. The Android `<queries>` entries for `tel` and `https` (both `VIEW`, as url_launcher launches with `ACTION_VIEW`) only matter for `canLaunchUrl` package visibility on Android 11+; `launchUrl` does not need them, they are kept for a future `canLaunchUrl` check. `dial` accepts only an optional `+` and 1 to 15 digits (spaces, dashes, dots and parentheses are stripped) and a blank driver phone counts as no phone. `DEMO_DRIVER_PHONE` is an optional env value given to every simulated driver; empty (the default) disables Call with a "Phone number unavailable" tooltip. Never commit a real-looking number there. `OpenDirections` (Google Maps driving link) backs the driver's "Open in Google Maps" button on the way to the pickup. At the Firebase swap, the driver's phone must be readable only by that ride's rider, and only while the ride is active.
- 2026-11-14: The simulated driver now waits 8 s at the pickup, then drives the trip route in 25 s with a position every second, so the full rider demo takes about 60 s from Confirm (a time-lapse; the ETA counts down along the route). It completes the ride and goes offline. There is no cancel during the trip because `RideStateMachine` has no move from `in_progress` to a cancelled status; back is blocked until the ride is completed. The completed sheet (fare, cash or card line, Done) is temporary: rating, tip and receipt in Milestone 6 replace it. If the live position is lost during the trip, the minutes, arrival time and progress bar are hidden (no stale estimate) and the car stays at its last position.
- 2026-11-14: Simulator timing in demo mode: accept 5 s after the request, set off 2 s after accepting, then the approach takes 15 s with a position published every 1 s (pickup wait and the trip itself come in the next slice). The ETA is a time-lapse: it is the approach route's real duration scaled by the share of the road left, so it counts down from a few minutes to 1 min in 15 s. The simulator stops on terminal statuses and checks after every await that it still owns the ride, so a rider cancel during the go-online wait or the approach writes nothing more and takes the driver offline.
- 2026-11-14: Free waiting time is 3 minutes, display only: the arrived sheet counts down from `arrivedAt` and then says it is over; no fee is charged for waiting. For Firebase, `arrivedAt` is written with `serverTimestamp()` when the driver sets `driver_arrived`, so riders and drivers share one clock.
- 2026-11-14: The rider computes its own approach route (driver's first position to the pickup) through `GetRoute`, one extra OSRM call per ride when DEMO_MODE is false. If it fails the map shows no approach and the ETA stays the straight-line estimate. The car marker jumps between updates; the tween between positions is deferred to Milestone 8.
- 2026-11-14: The assigned driver's position has one source of truth: the driver store `drivers/{id}`, read through `WatchDriverLocation(driverId)`. Nothing is added to the ride doc. For Firebase, a rule lets the ride's rider read the assigned driver's location document.
- 2026-11-14: The public driver card comes from a seeded directory (`DriverPublicProfile` via `GetDriverProfile`, six profiles for `sim-driver-1..6`); an unknown id or a failed lookup shows a "Your driver" fallback with no plate and Cancel still works. For Firebase: `users/{uid}` name/photoUrl/rating plus `drivers/{uid}` vehicle/rideType; the CNIC and licence number are never exposed to riders.
- 2026-11-14: The simulated trip driver writes status through the data source's compare-and-set, which now also rejects any step `RideStateMachine` forbids. It puts the dispatch-matched driver online at the position the matcher saw, and goes offline again if the ride is cancelled before it sets off. The rider-home fleet is a separate simulation and is not merged with the assigned car; the ride page only shows the assigned car.
- 2026-11-14: The pickup ETA is a straight-line estimate (`PickupEtaEstimator.etaFor`) until the approach route arrives in a later slice. The trip map draws the pickup-to-drop-off route and refits only on first location / first measurement and on the recenter button. `DriverTrackingStarted` has no route parameter yet for the same reason.
- 2026-11-14: The interim "Driver found" view was replaced by the trip map with the driver card. Cancellation is now reachable at accepted, driver arriving and driver arrived.
- 2026-11-14: Incoming requests are broadcast and the first accept wins. Declining is driver-local: declined ids are remembered for the bloc's lifetime only, so a declined request can reappear after reopening the driver home. The simulated feed makes up requests while a driver watches: the first after 4 s, then every 20 s, at most 3 generated open at once, and each expires to `no_driver_found` 60 s after its `requestedAt`. Generated rides bypass `createRide`, so the Slice 1 dispatch never auto-accepts them.
- 2026-11-14: Incoming request sheet deviates from `design/IncomingRequest`: no rider name/rating card (rides store no rider name), no fill-progress overlay on Accept, and the pickup line shows distance only (no ETA). After accept the driver stays online with "Trip accepted" and new requests pause until going offline (navigation to the pickup is Milestone 5). The open-requests query centre is the first fix when going online; it is not re-queried as the driver moves.
- 2026-11-14: For the Firebase swap: open requests become `rides where status == 'requested' && rideType == X && pickup.geohash in ranges` with composite index `(status, rideType, pickup.geohash)`, distance filtered on the device, and accept via `runTransaction`. Rules let a driver change only `requested -> accepted` with `driverId == request.auth.uid`. `RideRemoteDataSource` also gets a DEMO_MODE switch, so the simulated request generator only runs in demo mode.
- 2026-11-14: A failed status write is retried once. If the reread shows another writer moved the ride (for example the simulated accept winning against a rider cancel), `changeStatus` retries from the new status only when the transition is still allowed and `CancellationPolicy.feeFor` is equal for the old and new status, so a silent retry can never apply a fee the rider was not shown. A failed retry is mapped as before and never retried again.
- 2026-11-14: Searching now has a reduced-motion-aware radar, cancellation reasons and a 60-second deadline measured from requestedAt. Back opens cancellation. Status changes dismiss an open sheet and discard stale selections; successful cancellation returns home with feedback. Retry creates the same trip with a new ride ID.
- 2026-11-14: RideStateMachine validates repository transitions, and the simulated datasource uses compare-and-set writes. Failed updates reread status to distinguish races from transport failures. CancellationPolicy displays Rs 100 at driver_arrived only; nothing is charged. Cancellation is currently reachable during searching; the later driver/trip screens must expose it after assignment. The late-fee sheet is covered by widget tests.
- 2026-11-14: The No drivers screen's alternative ride-type card is deferred until refreshed fare quotes are available in the ride flow. Driver assignment and movement remain Milestones 4–5; simulated requests currently search until cancellation or timeout. Verification: 1,568 tests pass, analysis has zero issues, formatting is clean, and the iOS simulator builds and launches. Simulator launch was checked at onboarding; race and sheet behavior were verified by automated tests.
- 2026-11-01: Map stack is `flutter_map` + `latlong2` with keyless CARTO basemaps, OSRM routing and Photon/Nominatim geocoding (no Google Maps).
- 2026-11-01: Usage policies: CARTO free for non-commercial use with attribution; OSRM demo server is demo-only (~1 req/s); Nominatim max 1 req/s, identifying User-Agent, no autocomplete, cache results; Photon fair-use, debounce 300ms.
- 2026-11-01: Backend is mock-first behind the remote datasource interfaces; Firebase is deferred to a swap branch.
- 2026-11-01: Manrope is bundled as a variable TTF and styles set plain `fontWeight` only (Flutter maps it to the `wght` axis); do not set `fontVariations`.
- 2026-11-01: Theme preview page is the initial route at `/dev/theme-preview` until the onboarding branch makes splash the initial route and gates the dev route with `kDebugMode`. Resolved 2026-11-02: splash is the initial route and the dev route is debug-only.
- 2026-11-01: Error handlers and logger were deferred to core-infra. Done.
- 2026-11-01: Design source (canvas and screen mockups) lives in `design/`.
- 2026-11-01: Dark-mode tokens missing from the design (selected surface, accent/success/location containers) are derived low-alpha values, marked "derived: not in design" in `app_palette.dart`.
- 2026-11-01: Control radius 18 (`AppRadius.control`) was added from the screens; it is not in the original token list.
- 2026-11-01: DEMO_MODE: until the Firebase swap branch, all remote datasources are mocks regardless of the flag; afterwards DEMO_MODE=true keeps the simulated driver/mocks and false uses Firebase.
- 2026-11-01: Light-mode control borders and the switch track are below WCAG 3:1 non-text contrast; kept intentionally for design fidelity (revisit in polish).
- 2026-11-01: `guard`/`guardStream` live in `core/error/guard.dart`; added `UnexpectedFailure` for anything not mapped.
- 2026-11-01: No `ValidationException`; validation returns `ValidationFailure` directly.
- 2026-11-01: Failure messages are English defaults on the Failure classes until an l10n pass (a `failure.localized(l10n)` extension later).
- 2026-11-01: SQLite migration v1 is an empty baseline; each feature adds its own version.
- 2026-11-01: `SharedPreferences` uses the legacy API so reads stay synchronous.
- 2026-11-01: `AppBlocObserver` logs bloc and event types only (no state or event contents, to avoid PII).
- 2026-11-01: `android:allowBackup="false"` is set because `flutter_secure_storage` keys must not be restored from backup.
- 2026-11-01: Startup failures show a minimal fallback screen (`StartupErrorApp`) with a retry that resets DI and starts again.
- 2026-11-01: `onDowngrade` deletes and recreates the SQLite file; every table is a cache or local demo data, so this is safe when switching between branches with different migration versions.
- 2026-11-01: PII-safe logging rule: only `AppException` objects are logged in full (`logFailure`); other errors log type name and stack trace only.
- 2026-11-01: Android `dataExtractionRules` excludes all data from cloud backup and device transfer (API 31+), alongside `allowBackup=false` for older versions.
- 2026-11-01: Auth uses a simulated OTP backend (code `123456`, 800ms latency, session saved in secure storage); the Firebase swap only changes the DI registration.
- 2026-11-01: The country picker is a hardcoded list of 6 countries (PK, IN, AE, SA, GB, US) with emoji flags and no extra package.
- 2026-11-01: `/` (splash) and `/home` are TEMPORARY placeholder pages until the onboarding and home branches replace them.
- 2026-11-01: `AuthBloc` is used instead of `AuthCubit` (section 7 of the project conventions) because it consumes the auth stream; it is an app-scoped lazy singleton.
- 2026-11-01: `AuthFailure` messages for auth error codes are English strings in core, not ARB, matching the other failure messages.
- 2026-11-01: On a startup retry the router and `GoRouterRefreshStream` are not disposed. This is harmless because a retry only happens when startup failed before `runApp`, and `sl.reset()` closes `AuthBloc`.
- 2026-11-02: A minimal `profile` feature owns the user role for now (`UserProfile(uid, role)`, app-scoped `UserProfileBloc`); the rest of the profile (name, photo, vehicle) comes in the profile branches.
- 2026-11-02: The simulated `users/{uid}` document lives in secure storage and survives sign-out (like a server document). It is temporary and becomes Firestore `users/{uid}` in the Firebase swap; the write-once role rule must be enforced in `firestore.rules` then.
- 2026-11-02: Onboarding comes before auth: splash, then slides (only if not seen), then phone login, then role select (only if the profile has no role), then the role home. Skip and Get started both set `onboarding_seen`. There is no artificial minimum splash delay; a profile load failure shows a message with retry on the splash.
- 2026-11-02: `/home` is split into TEMPORARY `/rider` and `/driver` placeholders until the shells exist.
- 2026-11-02: The onboarding repository uses `PreferencesService` directly (it is already the storage abstraction), so there is no onboarding datasource.
- 2026-11-02: Onboarding slide previews are decorative: they use a fixed canvas scaled down to fit, ignore text scale and are hidden from screen readers.
- 2026-11-02: If saving the `onboarding_seen` flag fails, onboarding still continues to the phone screen (the cubit completes with the failure attached and `guard` has logged it). Worst case, the slides show again on the next launch.
- 2026-11-02: At the Firebase swap, `UserProfileBloc` should keep the last good profile on a transient stream error instead of turning the gate unknown, which would currently boot a signed-in user back to the splash.
- 2026-11-02: `RideType { bike, economy, comfort }` lives in the profile feature (`features/profile/domain/entities/ride_type.dart`) because the driver profile owns it first; the booking feature will reuse it through the profile domain.
- 2026-11-02: Driver setup is two steps inside one page and one bloc (Personal, then Vehicle) as in `design/DriverSetup` and `design/VehicleSetup`; the rider form is one screen (step 3 of 3 of sign-up). A role without a complete profile is routed to `/profile/setup` (`RoleGate.needsProfile`).
- 2026-11-02: Edit profile is deferred to section 7 (Profile & Settings) and will reuse `ProfileFormBloc`. Role stays write-once.
- 2026-11-02: The profile photo is copied into `<documents>/profile_photos/` and only the file name is stored; it becomes a `file://` URI when read, because the iOS app container path changes between installs and updates. The avatar outline is solid (the design shows a dashed one) because Flutter has no built-in dashed border and a custom painter was not worth it for the MVP.
- 2026-11-02: Added `image_picker` (camera and gallery, resizes to 1080px and compresses on pick) and `path_provider` (app documents folder). iOS camera and photo library usage descriptions were added to `Info.plist`; Android needs nothing.
- 2026-11-02: For the Firebase swap: `users/{uid}` holds name, email, photoUrl, role and the private `cnic` / `licenceNumber` (owner-only read); `drivers/{uid}` holds `vehicle{}` and `rideType` (readable by signed-in users). Rules: role immutable once set, owner-only writes, type and length checks matching `ProfileValidator`. Storage `users/{uid}/avatar.jpg`, owner write only.
- 2026-11-02: The profile setup page has no loading state of its own: the router guard opens it only after the profile has loaded. The placeholder homes show a temporary `ProfileSummaryCard` until the real home screens exist.
- 2026-11-03: There is no rider shell yet: `/rider` is a single full-screen `RiderHomePage` (the design has no bottom nav). A menu drawer holds the profile card, sign out and the debug theme preview. This deviates from the two-shell plan in the project conventions until the shells branch.
- 2026-11-03: The location permission screen is a state of the map page, not a route, so route guards are unchanged. Check on start never shows the OS dialog; "Allow while using app" does. "Not now" and "Enter pickup manually" dismiss the prompt in memory only (the map opens at the default city with a "Location off" chip that reopens it). Every app resume re-checks permission and the device location switch.
- 2026-11-03: `LocationBloc` is a Bloc (it consumes the position stream with `emit.forEach`). `Coordinates` lives in `core/services` (not named `GeoPoint`, which clashes with `cloud_firestore`); its `toString` hides the values because a location is PII. `latlong2` is only used in presentation through one `toLatLng()` extension.
- 2026-11-03: No timeout fallback for the first GPS fix: the map opens at the position or the default city (Islamabad, Blue Area) and shows "Finding your location..." until the first fix, then moves the camera once. It never follows afterwards; recenter is manual.
- 2026-11-03: Demo mode registers `DemoLocationService`, which keeps permission and settings real but always reports the default city as the position. The only demo switch is in `injection.dart`.
- 2026-11-03: Nearby drivers come from `SimulatedNearbyDriversRemoteDataSource` (six cars wandering within 1.5 km of the centre, updated every 2s); it is always registered for now. Marker tweening is deferred to Milestone 8 and map rotation is disabled so a bearing equals the screen angle. `DriverMatcher` is not part of this branch.
- 2026-11-03: The "Where to?" sheet is the entry form only (greeting, title, search row). Tapping it shows a "coming in the next update" snackbar; saved places, recents, place search and pick-on-map come in `feature/place-search`.
- 2026-11-03: `DayPeriod` was named `GreetingPeriod` because Flutter's Material library already exports `DayPeriod`.
- 2026-11-03: Android `checkPermission` never returns deniedForever, so after a relaunch the ask view shows again; tapping Allow then immediately shows the blocked view when the OS no longer prompts.
- 2026-11-03: iOS App Store submission will need `NSLocationAlwaysAndWhenInUseUsageDescription` (or geolocator's `BYPASS_PERMISSION_LOCATION_ALWAYS` build setting) because geolocator links the always-permission API; deferred. The merged `FOREGROUND_SERVICE_LOCATION` Android permission from geolocator is left unused.
- 2026-11-03: For the Firebase swap: nearby drivers become a geohash range query on `drivers` with `isOnline == true` (composite index needed), and rules must let signed-in riders read online drivers' location only.
- 2026-11-03: `geolocator` stays on `^14.0.1`: 14.1.x (from 14.0.3) needs `dbus ^0.7.3` through `geolocator_linux`, which conflicts with `connectivity_plus` 7.3.x (`nm` needs `dbus ^0.8.0`). Revisit when either package moves; `fake_async` was added as a dev dependency for the simulated drivers tests.
- 2026-11-03: A position stream error leaves the status at `failure` while the stream keeps running; recovery is via Retry or the next resume check. The Android re-check after a request keeps `deniedForever` because `checkPermission` can only report `denied`. Trade-off: if the rider switches the app to "Ask every time" in Android Settings, the blocked view stays until the page is rebuilt; "Allow" in Settings or "Enter pickup manually" gets them out.
- 2026-11-03: The `booking` feature owns place search, reverse geocoding, saved places, recents and the trip draft. Milestone 3 adds route, fare and confirm to its `BookingBloc`.
- 2026-11-03: Deviation from one bloc per screen: `BookingBloc` (trip draft), `PlaceShortcutsBloc` (Home, Work, recents) are scoped to the rider area, `PlaceSearchBloc` and `PickOnMapBloc` to their pages.
- 2026-11-03: The rider area is a go_router `ShellRoute` that only provides `BookingScope` (no bottom nav, so it is not the two-shell plan). `/rider/search/:target` and `/rider/pick-on-map/:target` are its children; `target` is pickup, dropoff, home or work and an unknown value redirects to `/rider`. A pick returns its `Place` through `context.pop`, never through `extra`.
- 2026-11-03: Saved places (Home, Work) and recents are local-only SQLite (`saved_places`, `recent_searches`, migration v2), which differs from `users/{uid}.savedPlaces[]` in the data model. These tables have no uid column, so `UserDataCleaner` clears them on sign out before the remote sign out; if that fails the sign out fails and the session stays.
- 2026-11-03: Demo mode (`DEMO_MODE=true`) searches and reverse-geocodes the bundled `assets/content/places.json` (about 20 Islamabad places, 250ms latency). Real mode uses Photon and Nominatim: set `DEMO_MODE` to false in `env/dev.json`.
- 2026-11-03: Photon is limited to Pakistan with `bbox=60.87,23.69,77.84,37.08`, `lang=en`, limit 8 and biased to the pickup (else the GPS fix, else the default centre). Results without a name or street are dropped. Queries wait 300ms after the last keystroke and need 2 characters; an in-flight request is not aborted, its answer is ignored.
- 2026-11-03: Nominatim follows its usage policy in the datasource: requests never overlap, start at least one second apart, send the identifying User-Agent, and the 50 most recently used answers are cached by coordinates rounded to 4 decimals.
- 2026-11-03: With location on, the pickup follows GPS and its address is looked up on the first fix and again only after moving 100 m. Picking a drop-off adds it to the 10 newest recents. Android back on the home screen with a drop-off set clears the trip.
- 2026-11-03: The pickup address has a status (`PickupAddressStatus`): the trip summary says "Finding address…" only while a lookup runs and "Address unavailable" after one fails; the next GPS fix retries. Only one pickup lookup runs at a time: fixes during it wait, and if the rider has moved 100 m or more by the time it ends, one lookup for the latest fix follows.
- 2026-11-03: The map pick screen does not coalesce requests: each time the map stops, a lookup is sent and only the newest answer is shown; the Nominatim datasource's one-at-a-time and one-second spacing keep this within policy.
- 2026-11-03: Deferred to section 7: the Saved places management screen, custom places (Gym, "Add a place") and "Save as a place" on the map pick screen. Route preview, fares and ride types are Milestone 3: the trip summary sheet only shows the two ends and says so.
- 2026-11-03: Choosing on the map confirms as soon as the map has stopped, even while the address is still loading (the name falls back to "Pinned location"); the pin position is always what is returned.
- 2026-11-08: Route preview and fares live in a separate `RideOptionsBloc`, provided in `BookingScope` next to `BookingBloc`, not inside `BookingBloc` as the Milestone 3 note and section 20 of the project conventions say. The map (polyline) and the trip sheet (cards) both read it, and the Milestone 4 confirm step will live there too. Resolved 2026-11-09: the confirm step lives in a separate `CheckoutBloc`, not `RideOptionsBloc`.
- 2026-11-08: A new quote is fetched only when the drop-off changes, the pickup source changes, a chosen pickup changes, or a GPS pickup moves 200 m or more from the last quoted pickup. The quote runs outside the event handler and reports back with a request id (like the pickup lookup), so small GPS fixes never cancel it and stale answers are dropped.
- 2026-11-08: OSRM requests (`/route/v1/driving/{lng},{lat};{lng},{lat}`, `overview=full&geometries=polyline6`) run one at a time and start at least a second apart, with no cache. An OSRM `NoRoute` answer is treated as "no route" and shows the empty message, but an HTTP 400 for unroutable coordinates is a server error and shows the error with a retry (accepted). Trips under 100 m (straight line) are not quoted; they show their own "too close" message (see the 2026-11-08 sheet note below). The queue is not cancelled when a request is superseded, so a slow request delays the ones behind it (accepted for the demo server).
- 2026-11-08: Demo mode (`DEMO_MODE=true`) uses `SimulatedRouteRemoteDataSource`: an L-shaped path (along the pickup's latitude, then the drop-off's longitude) with a point every ~50 m, driven at 30 km/h, after 400 ms. It is not a real road route; only the DI registration differs.
- 2026-11-08: `fare_config` (migration v3) is keyed by `ride_type` (natural key, one row per type) and is a cache of the config document, so it has no `is_deleted` / `sync_status` and is not cleared on sign out. It is cache-first: memory, then SQLite (refreshed in the background), then the remote; if nothing answers the default rates are used, so quotes never fail because of config. The remote is `SimulatedFareConfigRemoteDataSource` (defaults after 300 ms) in both modes until the Firebase swap.
- 2026-11-08: Default rates (paisa): Bike 6000 base / 2000 per km / 300 per min / 10000 minimum; Economy 12000 / 4500 / 600 / 20000; Comfort 19000 / 7000 / 800 / 30000. A 6.4 km, 18 min trip costs Rs 240 / 520 / 780, as in the design.
- 2026-11-08: Fare rounding and promos: distance and time charges round half up to whole paisa, the fare is raised to the minimum and then rounded half up to the nearest Rs 10, and the promo applies afterwards (flat is capped at the fare; percent 1-100 rounds the discount to whole rupees). `FareCalculator` supports promos, but the promo field and the payment selector are not in this branch: they come with `feature/checkout`.
- 2026-11-08: Pickup ETAs are a one-shot read of `WatchNearbyDrivers` (first answer, 3 s timeout; any error means no ETAs). The nearest driver of the type is measured in a straight line, stretched by 1.3 for roads, at 25 km/h for bikes and 20 km/h for cars (at least 1 minute). The simulated nearby-driver fleet is the same data the map shows, but a quote reads its own snapshot, so the ETA can differ from the cars on screen until the Firebase swap.
- 2026-11-08: "Confirm {type} - {fare}" is enabled once fares load and only shows a "coming in the next update" snackbar; creating the ride request is Milestone 4. The map distance pill from the design is deferred to Milestone 8 (polish); the route stats sit in the sheet instead. Resolved 2026-11-09: Confirm now creates the ride request (see the 2026-11-09 note).
- 2026-11-08: Ride type icons are Material icons (`two_wheeler`, `directions_car`, `airline_seat_recline_extra`), since the project has no custom icon set. The rider cards use their own taglines ("fastest", "newer cars"); the driver setup hint "2018+" is unchanged.
- 2026-11-08: For the Firebase swap: `config/fares` is `{bike|economy|comfort: {baseFare, perKm, perMinute, minimumFare}, updatedAt}` in paisa, with the rule `match /config/{doc} { allow read: if request.auth != null; allow write: if false; }`.
- 2026-11-08: The map is now full screen under the sheets. The Where to sheet is an overlay that is not draggable. The trip sheet is a draggable sheet: it rests collapsed (handle, route stats, the selected ride card and the confirm button, sized from their measured height, at most 60% of the map) and expands to at most 92%, leaving room for the top controls. Dragging, tapping the handle or tapping the card expands it; the handle is a button for screen readers and keyboards, and reduced motion jumps instead of animating. Back collapses an expanded sheet first and clears the trip when collapsed. A new drop-off or pickup collapses it again. Resolved 2026-11-09: see below.
- 2026-11-08: The camera fits the pins and the route into the band between the top controls and the collapsed sheet (8 dp below the controls, 12 dp above the sheet), never leaving the route less than 40% of the map height. It uses the collapsed height only and does not refit while the sheet is dragged. Recenter and the attribution sit on the sheet's top edge; recenter fades out when the expanded sheet leaves no room for it.
- 2026-11-08: Pickup and drop-off under 100 m apart show "Pickup and drop-off are too close for a ride. Choose a drop-off farther away." (no retry), through `TripLengthRule` and `RideOptionsEmptyReason`; "no route" keeps its own message. While a GPS pickup that drifted 200 m is requoted, the old cards and route stay on screen with a thin progress bar and the confirm button disabled; a new drop-off or chosen pickup shows the skeleton.
- 2026-11-09: Ride request and payment selection live in a separate `CheckoutBloc` (not `RideOptionsBloc` as the 2026-11-08 note said), because paying and confirming are a different concern from quoting fares and the quote blocs stay free of ride-creation state. Payment methods come from a simulated datasource (cash plus a mock Visa 4242, after 300 ms), with cash always first. Choosing a method applies at once and Done closes the sheet; the X button in the design is omitted. The promo code is the next slice. This work moved to `feature/checkout` for review.
- 2026-11-09: The collapsed trip sheet shows the selected ride, the payment row and Confirm. The route stats line moved to the expanded view, to keep the route visible on 640 dp screens now that the payment row makes the collapsed sheet taller.
- 2026-11-09: Checkout fixes. Back is blocked on the ride screen (system back and the arrow) while the ride is active, until Cancel exists with the searching screen in Milestone 4; a finished ride can leave again. The trip draft clears as soon as the ride is requested, so home returns to Where to and the same trip cannot be booked twice. The route is stored on the ride as one polyline6 string, because Firestore rejects nested arrays. Each ride records `riderId` (the signed-in uid, read through auth's `WatchAuthState` use case). Ride status is stored in snake_case (`driver_arriving`, `no_driver_found`, ...) through an explicit mapping.
- 2026-11-14: Driver acceptance (Milestone 4, slice 1). In the simulated backend a new ride is auto-accepted 5 s after it is created: `SimulatedDriverDispatch` reads the simulated fleet around the pickup (`WatchNearbyDrivers`, first answer, 3 s timeout) and `DriverMatcher` picks the nearest online driver of the ride type within 5 km (ties go to the smaller id); with no match, or any error, the ride stays `requested` and the 60 s search expiry applies. The no-driver screen is therefore mostly reachable only in tests while the fleet is simulated. Accepting uses the same compare-and-set as every other change (`requested` to `accepted`), so a rider cancel or the expiry winning the race makes the accept a no-op.
- 2026-11-14: Rides carry an optional `driverId`, set only by the move to `accepted`. `RideRepository.changeStatus` rejects `accepted` without a driver and a driver with any other status (`ValidationFailure`), and keeps the driver through later status changes. The Firebase transaction sets `driverId` in the same write.
- 2026-11-14: Until live tracking and the assigned-driver card (Milestone 5), the rider sees an interim `accepted` view, "Driver found", with the trip summary. Cancelling is still allowed (the system back and the arrow open the cancel sheet) and costs no fee, because `CancellationPolicy` only charges once the driver has arrived.
- 2026-11-14: Driver home (Milestone 4, slice 2). `DriverAvailabilityBloc` is a Bloc, not the Cubit named in CLAUDE.md section 20, because it consumes the position stream with `emit.forEach`; going online and offline share one `restartable()` handler, so going offline cancels the stream. The first fix is read from the same subscription that publishes later fixes, and the go online write counts as the last publish.
- 2026-11-14: Publish throttle (`LocationPublishThrottle`): a fix is written only when at least 5 s AND at least 20 m have passed since the last write. The demo location service gives one fix, so only the initial write happens in demo mode. A failed publish is logged by the repository and the driver stays online (the next fix retries); a position stream error keeps the last fix. Closing the bloc while online sends the driver offline.
- 2026-11-14: The `drivers` store (`SimulatedDriverRemoteDataSource`, in memory) is written but not yet read by riders; nearby drivers still come from the simulated fleet. The Firebase swap joins them: `drivers/{uid}` holds `{isOnline, rideType, location GeoPoint, geohash, heading, updatedAt}` with an owner-only write rule.
- 2026-11-14: Design deviations on the driver home: the today's-earnings pill and the Trips, Online and Rating tiles show a dash until Milestone 6; the subtitle is "Looking for trips nearby" (no reverse-geocoded area); the driver map is not re-queried as the driver moves and only centres once on the first fix. The offline veil uses the theme background colour (not the design's fixed dark) so it also works in light mode. Snackbars float above the status sheet.
- 2026-11-14: The account menu drawer and the avatar button moved from `rider_home` to the profile feature (`AccountMenuDrawer`, `ProfileAvatarButton`) so both homes share them. The TEMPORARY `HomePlaceholderPage` and its strings were removed; `/driver` now shows `DriverHomePage`.
- 2026-11-14: Going online waits at most 15 s (`DriverTimeouts.firstFix`) for the first location fix; on timeout the driver stays offline and sees "Couldn't get your location. Try again." The position subscription is released either way.
- 2026-11-14: Firebase swap, driver sign-out: signing out from the drawer while online sends GoOffline from the bloc's `close()` after `AuthBloc` has already signed out. The simulated store accepts it, but the owner-only `drivers/{uid}` rule would reject it and leave a ghost driver online. At the swap, go offline before signing out (e.g. the sign-out flow awaits a go-offline use case for drivers) and/or treat drivers with a stale `updatedAt` as offline in the nearby query.
- 2026-11-14: Accept and Decline on an incoming request are inactive for about 450 ms (`AppMotion.tapGuard`) after the request appears, also under reduced motion, and the actions carry the ride id, so a tap cannot accept a request the driver has not seen. The bloc still ignores an Accept or Decline whose id is not the request on screen.
- 2026-11-14: The 15% commission is taken from the amount the rider pays (`fare.total`, i.e. after any promo), so the driver absorbs promos in this demo.
- 2026-11-14: Ratings and tip (Milestone 6, slice 1, domain and data only). The rider's rating of the driver and the tip are fields on the ride (`Ride.driverReview`, `Ride.tip` in paisa, default 0), so history, receipt and driver rows need no join. `Ride.totalPaid` is `fare.total + tip`. The tip is shown in the rate screen, receipt and the driver's earnings, but nothing is charged, the driver's CollectCash screen is unchanged and the 15% commission is never taken from tips.
- 2026-11-14: The driver's rating of the rider is not on the ride document, because Firestore read rules apply to a whole document and a field there would be visible to the rider (the rating is anonymous). It goes to a separate store (`SimulatedRideRemoteDataSource._riderReviews`, standing in for `riderRatings/{rideId}`) that the app never reads back in this milestone.
- 2026-11-14: Ratings are one-shot, enforced by `ReviewPolicy` (domain): stars 1-5, comment at most 200 visible characters after trimming (grapheme clusters, so an emoji counts once), tip one of 0 / Rs 50 / Rs 100 / Rs 200, the ride must be `completed` and not already rated, for the driver rating `ride.riderId` must match the rater, and for the rider rating `ride.driverId` must match. The simulated datasource also rejects a second write with a typed `AlreadyRatedException`, which the repository returns as the ValidationFailure "This ride has already been rated." (also when two writes race: the first wins). Skipping writes nothing and there is no "rate later". Rider defaults decided: 5 stars, no tip and no tags pre-selected; "this week" is the last 7 local days including today, labelled "Last 7 days"; demo history is seeded only when DEMO_MODE=true.
- 2026-11-14: For the Firebase swap: the rider of a ride may set only `driverReview` and `tip`, once, when `status == 'completed'` (stars an int 1-5, tags from the allowed set, comment a string of at most 200, tip in the presets, `ratedAt == request.time`). `riderRatings/{rideId}` is create-only by the user whose uid equals `get(rides/rideId).driverId` on a completed ride, with no update and no client read; a future Cloud Function aggregates `users/{uid}.rating`.
- 2026-11-14: `characters` was added as a direct dependency (`^1.4.0`) because the domain `ReviewPolicy` counts grapheme clusters; the Flutter SDK already pins 1.4.1, so there is no new download. `ServerException` is no longer `final` so `AlreadyRatedException` can extend it. Malformed documents with a negative tip or stars outside 1-5 are rejected when parsed.
- 2026-11-14: Trip history data (Milestone 6, slice 2, no UI yet). History is the rides with status `completed`, `cancelled_by_rider` or `cancelled_by_driver` (`RideStatus.showsInHistory`); `no_driver_found` and active rides are left out. It is read newest `requestedAt` first, at most 100 rides. `rides_cache` (migration v4) is a cache like `fare_config` (no `is_deleted` / `sync_status`), but it is user-scoped, so it is in `DbTables.userScoped` and cleared on sign out.
- 2026-11-14: Ride history is cache-first (`RideHistoryRepositoryImpl`): the cached rows are emitted at once if there are any, the remote is fetched meanwhile, and that user's rows are replaced in one transaction (the cache mirrors the newest page), which re-emits. With an empty cache nothing is emitted until the remote answers, so the empty state never flashes. A remote failure with cached rows is only logged and the rows stay; with an empty cache it emits an `Err` (the error state with retry). A corrupt cached row becomes a `CacheFailure`. `watchTrip` upserts only history statuses; an active ride is emitted without being cached.
- 2026-11-14: Demo history seeding is a DI-only switch: `SimulatedHistorySeeder` is passed to `SimulatedRideRemoteDataSource` only when `DEMO_MODE=true` (`registerRideFeature(sl, demoMode:)`), and a user is seeded once per role on their first history query. A rider gets 8 rides over the last 10 days with `sim-driver-1..6` (mostly rated, some tipped, one cancelled, one unrated); a driver gets 4-7 trips a day inside the 09:00-13:00 and 17:00-21:00 local shifts over the last 7 days, plus one or two rider cancels, and trips that would end after now are left out. Without DEMO_MODE the history screens show their real empty states. Online-session seeding comes with slice 5.
- 2026-11-14: For the Firebase swap: add the composite indexes `rides (riderId ASC, status ASC, requestedAt DESC)` and `rides (driverId ASC, status ASC, requestedAt DESC)` for the queries `where riderId == X (or driverId == X) && status in ['completed', 'cancelled_by_rider', 'cancelled_by_driver'] order by requestedAt desc limit 100`.
