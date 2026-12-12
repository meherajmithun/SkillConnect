# App updates · version 2.2.4

Version 2.2.4, build 24, shows customer search results on a fitted map with
company pins and a distinct marker for the selected service area centre. Dotted
lines and distance badges show straight-line estimates between the area centre
and each company; tapping a company pin opens its profile. The map also works
without an area selection. The production APK is
`dist/SkillConnect-v2.2.4-production.apk`.

## Earlier app updates

Version 2.2.3, build 23, removes numeric location details from the provider
setup and map picker. Companies choose a pin on the map and add a street address
or landmark for customers. Staff set area centres with a map in the admin board;
area lists no longer display latitude or longitude columns. Coordinates remain
internal for maps and distance calculations. The production APK is
`dist/SkillConnect-v2.2.3-production.apk`.

Version 2.2.2, build 22, improves customer discovery with live service-name
search, a visible service-area selector, compact service choices, and a focused
panel for rating, distance and sorting. Company cards avoid empty descriptions
and label comparison clearly. The provider dashboard shows availability and
location status beside the business name and moves activity totals higher.
The administrator board uses compact, expandable record cards on phones.
The production APK is `dist/SkillConnect-v2.2.2-production.apk`.

Version 2.2.1, build 21, lets companies add a public street address and choose
their actual business location on a map. Customers can view the address and map
pin on the company profile and open the pin in Maps. Invalid old coordinates
are hidden until the company updates its pin; distance is shown only when both
the company pin and selected area's center are valid. The production APK is
`dist/SkillConnect-v2.2.1-production.apk`.

Version 2.2.0, build 20, adds company names during provider registration,
individual service prices, descriptions and durations, service-tagged projects,
service-specific and weekly availability, a provider setup checklist, saved
account switching, booking progress, and clearer provider trust details. The
production APK is `dist/SkillConnect-v2.2.0-production.apk`.

The new service, availability, and location features require the matching backend update.
An APK installed before that deployment can still show existing data, but the
new settings will not save to the older API.

Version 2.1.9, build 19, refreshes the app colors in light and dark mode and
improves the discovery filters, professional cards, activity tabs, and business
dashboard on compact screens. The production APK is
`dist/SkillConnect-v2.1.9-production.apk`.

The staff admin page also gains matching colors, a system dark mode, and
mobile-friendly forms. These admin changes are served by the backend and are
not contained in the Android APK.

Version 2.1.8, build 18, adapts the app navigation to screen width: phones use
the bottom bar and wider screens use a side rail. The welcome layout scales to
smaller phones. The offline professional dashboard now loads commission
information and clearly labels demo-only behaviour. The production APK is
`dist/SkillConnect-v2.1.8-production.apk`.

The browser-based admin console now has a responsive dashboard and labelled
record cards on narrow screens. Staff can open `/admin/` on the hosted API from
a phone without installing the APK.

Version 2.1.6, build 16, connects the installed APK directly to the team's
Railway API. Release builds ignore old saved server URLs and hide server
settings. Startup checks the API and offers a retry if it is unavailable;
requests time out with a clear message. The release APK is
`dist/SkillConnect-v2.1.6-production.apk`.

Version 2.1.4, build 14, uses the supplied glossy handshake and shop artwork
for the Android, iOS, and web app icons and the in-app brand image. The live
Android APK is `dist/SkillConnect-v2.1.4.apk`; this is a historical build.
For a new deployment, build an APK with your own API URL.

Version 2.1.0, build 10, audits and fixes both account roles. Install
`dist/SkillConnect-v2.1.0.apk` over the previous live APK.

- Sign in by email or username. **Save email and password** offers encrypted,
  per-server account suggestions for customers and providers, plus platform
  password-manager autofill. Saving is opt-in; failed logins are never saved.
- Providers open My business and get an explicit service/area setup action.
  Selected services and areas are visible in the dashboard; unfinished profiles
  stay out of customer search. Empty catalogue tables receive reference data at
  server startup, without sample accounts or marketplace activity.
- Tap a portfolio project to edit its title, description or photo.
- Quotes show their service area. Bookings offer participant contact buttons,
  and role-specific estimate/review labels describe the correct party.
- Estimates for removed services/areas show guidance instead of crashing.
- Notifications, public reviews and promotions load all pages. Temporary
  server outages preserve session tokens and offer **Retry saved session**.

See [the role audit](ROLE_AUDIT_2_1_0.md) for validation and integration limits.

## Hosted API connection in version 2.0.1

Version 2.0.1, build 9, was made for a former hosted Node.js API. It is retained
only as release history. A new build should point to a backend controlled by the
project team. Demo mode and cleartext HTTP were disabled in that release.

## Earlier releases

Version 1.2.1, build 7, removes the confusing role-switch buttons from the top
bar. Use **Account → Switch demo account** to choose **Customer** or
**Professional**. The header only indicates that offline demo mode is active.

## Interactive offline demonstration

Version 1.2.0, build 6, adds a separate offline demo store. Install
`dist/SkillConnect-demo-v1.2.1.apk` for faculty review: it starts as a demo
customer, with six professionals, sample reviews, requests and appointments.
Use **Account → Switch demo account** to explore both sides of a request.
Search, comparison, quotations, bookings, messages, reviews, profiles, portfolio
photos, calendars, reports, local accounts and simulated promotions save changes
on the device. Local demo data and live credentials are stored separately.

Email uses displayed demo code `12345678`. Demo contact buttons do not dial;
promotions charge no money, and notifications remain local. The offline map
shows interactive sample pins on a grid without requesting online tiles.
These simulations do not activate live payments, email or push.

The link icon provides **Start offline demo**, **Reset demo data**, and
**Exit demo and use live server**. A successful live server connection also
exits demo mode. Regular builds retain live mode by default; the demo APK uses
`--dart-define=DEMO_MODE=true`. See the [faculty walkthrough](FACULTY_DEMO.md).

## View the layout without a server

Version 1.1.2, build 5, keeps the Discover banner, search layout and navigation
visible while connecting or when the server is unavailable. A connection card
explains that services, areas and professionals need a server. Data-dependent
filters are disabled until connection succeeds. **Try again** restores live
discovery when the backend becomes reachable. This does not add offline accounts,
bookings or sample professional listings.

Install `dist/SkillConnect-friends-v1.1.2.apk` over the previous friends build.
Flutter analysis and all 11 widget tests passed, including a 360 px offline
layout and successful reconnection test. Physical-device verification remains
pending.

These updates run with the existing local backend. No hosting is provisioned.

## Update a local installation

Install the JavaScript backend dependencies, then:

```sh
npm ci
npm run migrate
npm run dev
```

Allow your Wi-Fi IP in `ALLOWED_HOSTS`, as described in `ANDROID_SHARING.md`.
Install `dist/SkillConnect-friends-v1.1.2.apk` over the previous friends build.
Existing accounts and data are preserved. The icon update was introduced in version 1.1.1, build 4; see `BRANDING.md`.

## Account recovery and email verification

- Sign in → **Forgot password?** → enter your email → enter the emailed code
  and a new password.
- Account → **Verify your email** → send a code → enter it.
- Codes expire after 15 minutes, are stored as password hashes, work once,
  and lock after five incorrect attempts. Resending invalidates the earlier code.
- Password reset invalidates existing access and refresh sessions. Changing
  email clears email verification and invalidates old email challenges.
- Email verification confirms email ownership. The public professional badge
  remains administrator-controlled.

Local development prints email messages, including the code, in the backend
terminal. The API never returns codes. To send real email, export the email
variables from `.env.example`, choose
`EMAIL_MODE=smtp`, and supply your SMTP service's
host, credentials and authorized sender. Node commands automatically load the optional root `.env`; exported variables take precedence. Docker Compose
passes the configured variables through.

## Quotation bookings

Customers can use **Accept estimate and book** from Activity → Quotes. The
service, area, description, price and included work carry into the booking.
Choose an appointment and provide the service address. The booking still
requires professional acceptance.

The backend rejects stale quotation revisions. Accepted prices and terms are
snapshots, and accepted quotations cannot be edited. Repeating acceptance
returns the same booking. A cancelled quotation booking remains linked to its
original estimate; request a new estimate to start a separate booking.

## Availability calendar

My business → **Manage availability calendar** → publish appointments within
the next 90 days, each lasting 30–480 minutes. Enable **Require a published
appointment** to restrict new bookings to these slots.

Customers select a slot during booking. When calendar restrictions are off,
they can also request another time and duration. Pending and accepted bookings
reserve the entire appointment; overlapping requests are rejected. Cancellation
or rejection releases the time. Slots with booking history cannot be deleted.
Appointment times are displayed in the device's local time and stored as
time-zone-aware timestamps.

## Messaging

Activity → a booking or quotation → **Messages**. Both participants can send
messages of up to 2,000 characters and see read receipts. Conversations are
private to the request participants. New messages generate in-app notifications
and, when enabled, queued push notifications.

The screen checks for updates every 15 seconds while open and active. Refresh
and older-message pagination are available. It pauses polling when the app is
in the background. Messages on a quotation remain in that quotation's
conversation after acceptance; the resulting booking has its own conversation.

## Native push notifications

1. Register `com.skillconnect.mobile` in your Firebase project for the target
   platform. Follow [Firebase's setup guide](https://firebase.google.com/docs/flutter/setup).
2. Copy `.firebase-build.example.json` to `.firebase-build.json`. Set
   `FIREBASE_ENABLED` to `true` and fill the API key, project ID, sender ID and
   platform app ID from your Firebase app settings. These values initialize
   Firebase explicitly; the backend service-account key must never go into the
   APK. Without these settings, builds retain working in-app notifications.
3. Build from `mobile/` with
   `--dart-define-from-file=../.firebase-build.json` in addition to the API URL
   and local HTTP flags. For iOS, enable Push Notifications and Remote
   Notifications capabilities in Xcode, use an appropriate provisioning profile,
   and upload your APNs authentication key to Firebase.
4. Set `FIREBASE_CREDENTIALS` to your backend service-account JSON path and run:

   ```sh
   npm run push-worker -w backend -- --interval 30
   ```

5. Sign in and tap Account → **Enable device notifications**. Registration
   restores on subsequent sign-ins after opt-in. Foreground messages display
   an app banner; tapping background notifications opens Notifications.

Run one worker. It tracks delivery per device, backs off failed sends and
removes unregistered tokens. Delivery remains at least once: a process failure
between provider acknowledgement and database update can cause a duplicate.
For Docker, put the key in ignored `backend/credentials/`, set the container
path in `.env`, and run `docker compose --profile push up --build -d`. The
worker waits for the API health check before starting.

Real-device Android/iOS delivery requires your Firebase/APNs configuration and
cannot be verified using empty template credentials. The local friends APK
does not enable Firebase until rebuilt with your configuration.

## Promotion payments

The integration uses [SSLCommerz hosted checkout](https://developer.sslcommerz.com/doc/v4/).
Merchant credentials stay on the backend. Configure `SSLCOMMERZ_STORE_ID`,
`SSLCOMMERZ_STORE_PASSWORD`, `SSLCOMMERZ_SANDBOX` and
`PAYMENT_CALLBACK_BASE_URL` (the backend origin without `/api/`). Leave
credentials empty to retain manual administrator payment confirmation.

When configured, Promotions offers checkout and **Refresh payment status**.
Sandbox checkout is explicitly labeled. The app opens the provider's hosted
page; it does not collect card information. Only independently validated
transaction IDs, validation IDs, BDT amounts and successful provider statuses
can activate a promotion. Risky payments require administrator review.
Unresolved checkout attempts must be reconciled before another attempt;
reopening pending checkout reuses the same payment session.

The IPN endpoint is `/api/payments/ipn/`; browser return is
`/api/payments/return/`. Browser redirects alone do not mark payments paid.
The owner can refresh a payment from the app, which queries and validates the
provider even if an IPN was missed. Live operation needs merchant credentials
and reachable HTTPS callbacks. This work supplies the integration without
setting up hosting or claiming that live payments are activated. Sandbox
validation and callbacks must be tested with your own merchant account before
switching to live mode. Refunds and service-booking payments are outside this
promotion-payment integration.

## Validation

```sh
npm test
make check-backend
make check-mobile test-mobile
```

Automated tests use mocked email, Firebase and payment transports; they cover
expiry/replay/session revocation, scheduling, quotation price snapshots,
messaging isolation and receipts, payment tampering/reconciliation, and push
retry behavior. Provider credentials and real delivery require separate checks.
