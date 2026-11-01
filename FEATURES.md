# Rydr
> Ride booking app (Uber-style). Rider + Driver in one codebase, role-based.

## MVP Scope
- Single city, single currency
- Payments: mock (Cash / Card selection, no gateway)
- Driver matching: nearest online driver; **demo mode** can simulate a driver (fake movement along route) so the full flow works on one device
- Platforms: Android + iOS

---

## 1. Onboarding & Auth
- [ ] Splash → 3-slide onboarding (book, track, pay)
- [ ] Phone OTP login (Firebase Auth); country code picker
- [ ] First login: choose role **Rider** or **Driver**
- [ ] Rider profile: name, photo, email (optional)
- [ ] Driver profile: name, photo, CNIC/licence no. (text only), vehicle make/model/color/plate, ride type
- [ ] Location permission screen with rationale + "open settings" fallback

## 2. Rider: Home & Booking
- [ ] Full-screen map centred on current location (blue dot)
- [ ] Nearby online drivers shown as car markers (live)
- [ ] "Where to?" bottom sheet:
  - [ ] Pickup (defaults to current location, editable)
  - [ ] Drop-off search with Places autocomplete
  - [ ] Saved places: Home, Work + recent destinations
  - [ ] Pick location by dragging map pin
- [ ] Route preview: polyline, distance, duration
- [ ] Ride type cards: **Bike / Economy / Comfort** with icon, ETA, fare estimate
- [ ] Fare formula: `base + (perKm × km) + (perMin × min)`, min fare, rate per ride type (config doc in Firestore)
- [ ] Payment method selector: Cash / Card (mock saved card)
- [ ] Optional: promo code field (flat / % discount)
- [ ] "Confirm Ride" → creates ride request

## 3. Rider: Matching & Trip
- [ ] Searching screen: pulsing radar animation, cancel button
- [ ] Timeout after 60s → "No drivers found, try again"
- [ ] Driver assigned card: photo, name, rating, vehicle, plate, ETA
- [ ] Live driver marker moving to pickup + updated ETA
- [ ] Call (url_launcher `tel:`) and in-app chat buttons
- [ ] Share trip (share sheet with ride summary text)
- [ ] Cancel ride (with reason list; cancellation fee after driver arrives, shown only)
- [ ] Status banner updates: Driver arriving → Driver arrived → Trip started → Trip completed
- [ ] During trip: route to destination, live position, remaining ETA
- [ ] SOS button (calls emergency number)

## 4. Rider: Post-Trip
- [ ] Trip summary: route snapshot, distance, time, fare breakdown
- [ ] Rate driver (1–5 stars) + quick tags (Clean car, Polite, Safe driving) + comment
- [ ] Tip (preset amounts)
- [ ] Ride history list → ride detail screen
- [ ] Receipt view

## 5. Driver App
- [ ] Online / Offline toggle (publishes location every ~5s while online)
- [ ] Incoming request bottom sheet: pickup, drop-off, distance, fare, 15s countdown
- [ ] Accept / Decline (auto-decline on timeout)
- [ ] Navigate to pickup (in-app route + "Open in Google Maps" button)
- [ ] "Arrived" → "Start Trip" → "Complete Trip" actions
- [ ] Collect cash confirmation screen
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
- `google_maps_flutter`, `geolocator`, `flutter_polyline_points`, Places / Directions API
- `geoflutterfire_plus` (nearby driver geo-queries)
- `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `flutter_local_notifications`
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
