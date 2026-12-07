# SkillConnect System Design and Implementation

## 1. Purpose and scope

SkillConnect helps customers discover local professionals and manage a service request from quotation through booking, communication, completion, and review. Professionals maintain business profiles and availability. Staff manage reference data, verification, moderation, promotions, and reports.

The current system includes a Flutter customer/professional app, an HTTP API, relational persistence, a separate browser-based staff console, and optional provider integrations. The WBS describes four two-week Agile/Scrum sprints. This is the documented development approach; the WBS alone does not prove every planned ceremony or user acceptance activity was completed.

### In plain language

Think of SkillConnect as three parts working together: the **app** shows screens, the **server** checks requests and applies the rules, and the **database** saves information. The server is the referee: for example, it checks that a customer is allowed to review a booking and that the booking is complete. The app cannot grant itself permission just by changing a screen.

## 2. User roles and system boundaries

| Role | Main capabilities |
| --- | --- |
| Guest | Browse service categories, areas, professionals, public profiles, and visible reviews. |
| Customer | Manage own account; search/compare; request estimates; create, cancel, and reschedule bookings; message participants; review completed work; submit reports. |
| Professional | Manage own profile, categories, areas, portfolio, slots and availability; respond to quotes; manage bookings; purchase scoped promotions; view own business metrics. |
| Staff | Use role-guarded admin functions for accounts, catalogue, professional verification, reviews, promotions, reports, and metrics. |
| External services | SMTP, SSLCommerz, Firebase Cloud Messaging. Their code is present, but live delivery/transactions require provider setup and separate verification. |

Out of scope or not established as implemented: service-payment escrow/refunds, route-based travel distance, live GPS tracking, automatic identity-document verification, and a native staff app.

## 3. Architecture

The diagram below shows which parts talk to each other. Arrows mean “sends a request to.” Dotted arrows are optional services that need extra setup.

```mermaid
flowchart LR
  U[Customer / Professional] --> F[Flutter app<br/>Dart]
  S[Staff] --> W[Browser admin console]
  F -->|HTTP JSON + Bearer JWT| A[Express REST API<br/>Node.js]
  W -->|HTTP JSON + Bearer JWT| A
  A --> DB[(SQLite local<br/>PostgreSQL deployment)]
  A --> FS[Portfolio media files]
  A -. optional .-> SMTP[SMTP email]
  A -. optional .-> PAY[SSLCommerz]
  A -. optional .-> PUSH[Firebase push worker]
  DEMO[Offline demo mode] --> LOCAL[On-device demo store]
```

The mobile client handles screens, navigation, local preferences, secure token storage, API requests, and an explicitly separate offline demo. The API is authoritative for authentication, input validation, permissions, marketplace rules, and data persistence. The relational database stores application records; portfolio image bytes are stored as media files. The admin console is a separate browser client of the same API.

**Quick definitions:** HTTP is the common way browsers/apps communicate with servers. JSON is a text format for sending data. A token is a short digital proof that a user has signed in. A transaction groups database changes so they either all succeed or none do.

### Request path

1. Flutter sends an HTTP request, usually JSON, to the `/api/` base path.
2. Express applies host/HTTPS policy, headers, CORS, body limits, and rate limiting.
3. Authentication middleware verifies the access token and loads the active account where required.
4. Route logic validates the role, record ownership/participation, input, and allowed business-state transition.
5. Database reads or transactional writes run through the SQLite/PostgreSQL adapter.
6. The API returns JSON or a status-only response; the Flutter client decodes errors and updates the screen.

## 4. Main workflows

### Discovery and comparison

Guests and signed-in users can query professionals by category, area, text, rating, availability, distance, or sort. Profiles expose business information, service coverage, portfolio, verification status, and public reviews. Profiles can be compared in the app. Paid promotion can affect matching category-and-area searches and is labeled. Coordinates provide approximate straight-line proximity, not routing distance.

### Quote and booking

Customers create private quote requests. The requested professional may provide an amount and terms; each reply increments the quote revision. The customer can accept the current revision to create a linked booking with a snapshot of agreed price and terms.

Booking states are `pending`, `accepted`, `rejected`, `completed`, and `cancelled`. Professionals can accept/reject pending requests and complete accepted work. Customers can cancel pending or accepted bookings. Terminal states cannot be reopened through the status endpoint. Only upcoming accepted bookings can be rescheduled, and the other participant must accept a suggestion before the booking time changes.

Pending and accepted bookings reserve time. Time overlap checks and the write occur in a transaction. When calendar scheduling is enabled, a new booking must match an available published slot. The professional can also pause new work.

### Reviews, messaging, and notifications

Only the customer on a completed booking can post one review, rated 1–5. Messages are private to quote/booking participants. Notifications are stored in-app; push delivery is optional and needs Firebase configuration plus a running worker. Messaging currently polls rather than using WebSockets.

### Promotion and administration

A professional purchases a time-bounded promotion scoped to a service category and area. The backend validates payment before marking a promotion paid. Manual staff confirmation remains available. Staff moderation can hide reviews, which then do not contribute to public ratings.

## 5. Implementation technologies

| Layer | Technology and purpose |
| --- | --- |
| Mobile/web client | Flutter and Dart; shared app code, with Android/iOS project scaffolding and web preview. |
| HTTP API | Node.js 22+ and Express 5; JavaScript ES modules and REST-style JSON endpoints. |
| Database | SQLite local development; PostgreSQL support for deployed/CI environments. |
| Authentication | `jsonwebtoken` JWTs; Node crypto `scrypt` password hashing; `flutter_secure_storage` for client tokens. |
| Media | Multer upload handling and Sharp image processing/validation; media stored outside SQL tables. |
| Email | Nodemailer SMTP integration; local console mode can expose codes during development. |
| Payments | SSLCommerz promotion checkout and server-side validation; demo mode is not a live transaction. |
| Push | Firebase Admin worker and mobile Firebase Messaging integration, requiring native/provider configuration. |
| Maps | Flutter map widgets with OpenStreetMap tiles/attribution; distance ranking uses stored coordinates. |
| CI | GitHub Actions; backend checks/tests on SQLite and PostgreSQL, Flutter format/analyze/tests, and Android APK builds. |

The lab SRS lists Python/Django or FastAPI and PostgreSQL as planned technologies. The implemented backend is Node.js/Express. This is a documented implementation change; PostgreSQL remains supported, and SQLite is used by default locally.

## 6. Code structure

| Area | Important files |
| --- | --- |
| Flutter entry and API client | `mobile/lib/main.dart`, `mobile/lib/api.dart` |
| Flutter screens | `mobile/lib/screens/` |
| Offline demo | `mobile/lib/demo.dart` |
| Express app and server | `backend/src/app.js`, `backend/src/server.js` |
| Auth/security | `backend/src/auth.js`, `backend/src/validation.js`, `backend/src/config.js` |
| Marketplace rules | `backend/src/marketplace.js` |
| Database adapter/schema | `backend/src/db.js`, `backend/src/schema.js` |
| Upload/payment/admin | `backend/src/uploads.js`, `backend/src/payments.js`, `backend/src/admin.js` |
| Staff web console | `backend/public/` |
| Automated checks | `backend/test/`, `mobile/test/`, `.github/workflows/ci.yml` |

## 7. Design decisions and tradeoffs

- Server-side enforcement prevents a modified client from bypassing data ownership or state rules.
- A relational schema matches the entities and integrity constraints; SQLite simplifies local setup while PostgreSQL is available for deployment.
- The database adapter translates parameter placeholders, but both database engines still require test coverage because their operational behavior differs.
- PostgreSQL marketplace writes currently use one advisory transaction lock, favoring straightforward conflict/idempotency checks over write concurrency. Benchmark and narrow the lock if contention becomes material.
- `marketplace.js` contains several workflows and discovery performs related application-side filtering; splitting modules and moving scalable search/pagination into SQL are future maintainability/performance work.
- Media files are separate from relational data, so deployments need persistent media storage and coordinated backups.

## 8. Configuration and local startup

Use the current [README](../README.md) as the executable setup guide. At a high level, install Node.js and Flutter dependencies, initialize the backend schema, run the API, then start Flutter separately. The API health check is `/api/health/`; the staff console is `/admin/`.

If a step fails, first check that both the API and app are running, that the app points to the right API address, and that `/api/health/` responds. The README has a troubleshooting table for common setup errors.

Secrets and optional provider configuration belong in environment variables or an ignored `.env`; never commit real credentials. Local development uses SQLite by default. Hosted deployment should use PostgreSQL, HTTPS, strong secrets, restricted origins, persistent media, backups, and an explicit release signing key.
