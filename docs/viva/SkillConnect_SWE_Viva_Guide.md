# SkillConnect — Software Engineering Viva Guide

This guide summarizes the **current implementation** of SkillConnect for a software engineering viva. It is intended for spoken revision: understand the ideas, then answer in your own words. Repository evidence is cited by path so you can open the relevant code during a demonstration.

> **Accuracy note:** This guide was prepared from the working tree on 7 December 2026. The repository contains other planning and viva documents; treat dates, test totals, team history, stakeholder approval, and release status in those documents as claims to verify before repeating. Do not claim a live integration or user study just because its code or plan exists.

## 1. Project at a glance

**SkillConnect** is a local services marketplace. Customers discover professionals by service, area, rating and availability; request quotations; book and reschedule appointments; exchange messages; and review completed work. Professionals manage their business profile, service areas, availability, bookings and promotions. Staff use a separate browser administration console to manage users, reference data, verification and moderation.

| Item | Current project evidence |
| --- | --- |
| Client | Flutter and Dart application in `mobile/`; Android and iOS projects plus a web preview |
| API | Node.js 22+ and Express 5 REST API in `backend/` |
| Data | Relational schema; SQLite is the local default and PostgreSQL is supported for deployment/CI |
| Staff console | Static browser app under `backend/public/`, backed by staff-only API routes |
| API format | JSON over HTTP; portfolio image uploads use multipart form data |
| Authentication | Bearer JWT access and refresh tokens; refresh sessions are stored server-side |
| Offline demo | Separate on-device demo store; it is not the live server/database |
| Version evidence | Flutter package currently declares `2.1.6+16` in `mobile/pubspec.yaml` |

### 30-second project introduction

> “SkillConnect is a Flutter marketplace app backed by a Node.js and Express API. It connects customers with local service professionals. Customers can search profiles, request a quote, book a time, message the provider and review completed work. Professionals manage their profile and availability, while staff use an admin console for verification and moderation. We use a relational database, with SQLite for local development and PostgreSQL as a deployment option. The backend enforces permissions and booking rules so those rules do not depend only on the mobile interface.”

## 2. Problem, users, and value

### Problem statement

Customers may have difficulty finding and comparing nearby service providers and arranging a service. Independent professionals may lack a simple digital profile and targeted way to reach potential customers. SkillConnect brings provider discovery and the service-request workflow into one system.

### Main actors

- **Guest:** browses public categories, areas and professional listings/details.
- **Customer:** registers/signs in, requests quotations, books, messages, reschedules, reports and reviews.
- **Professional:** manages a business profile, portfolio, service categories/areas, availability, quote responses, bookings and promotions.
- **Staff/admin:** moderates records and manages administrative functions through `/admin/` and staff-only endpoints.
- **External services:** SMTP, SSLCommerz and Firebase Cloud Messaging can be configured; their presence in source does not prove live credentials or successful production delivery.

### Business model versus development model

The **business model** is a two-sided marketplace with paid, time-limited promotions as a monetization path. The **development approach** is the way the team plans and builds software (planning material describes Agile/Scrum). Keep these answers separate. Repository artifacts support a Scrum-style plan, but do not by themselves prove every ceremony took place.

## 3. Requirements and software process

### What is an SRS?

An SRS (Software Requirements Specification) records the system scope, functional requirements, quality requirements, interfaces, constraints, and acceptance conditions. The repository has a project proposal and a requirements baseline in `docs/sprint-1/REQUIREMENTS.md`; do not describe it as formally signed unless you have that approval evidence.

### Example requirements grounded in the implementation

**Functional:** A customer can request a service booking from an active professional who offers the selected category and area. The API checks the request and stores it as `pending`.

**Quality/security:** Only the customer and professional involved in a booking may read its private details or messages. The API uses authentication and participant checks for this.

**Validation:** A review must belong to the signed-in customer’s completed booking, have a rating from 1 to 5, and be unique per booking.

### Functional and non-functional requirements

- A **functional requirement** says what the system must do, such as letting a professional accept or reject a pending booking.
- A **non-functional requirement** says how well or under what constraint it operates, such as private data access, response time, availability or accessibility.
- A requirement should be clear, feasible, necessary, testable and traceable. “The app should be user-friendly” is too vague unless turned into observable criteria.

### Verification versus validation

- **Verification:** did we build the system according to its specification? Example: test that a professional cannot complete a pending booking.
- **Validation:** does the delivered system solve the users’ actual problem? Example: observe customers using provider search and ask whether the results support their decision.
- Automated tests provide verification evidence; they do not alone prove stakeholder acceptance or market usefulness.

### Agile/Scrum answer

Planning material labels the project Agile/Scrum and organizes work into four two-week sprint phases. Scrum can help because the marketplace has distinct journeys that can be delivered incrementally and reviewed. A careful answer is: “That is our documented approach. I can show the WBS and sprint plan; I would only claim ceremonies actually held if we have meeting records.”

**Useful terms:** product backlog = ordered product work; sprint backlog = work selected for a sprint plus the plan; increment = usable, integrated product outcome; retrospective = inspect how the team worked and choose an improvement. Agile does not mean “no planning” or “no documentation.”

### Traceability example

Requirement: only a customer can review their completed booking.

`Requirement → API rule in backend/src/marketplace.js → UNIQUE booking_id and rating CHECK in backend/src/schema.js → “customer booking lifecycle and exactly one completed-booking review” in backend/test/api.test.js`

This is a small traceability chain from requirement to implementation and validation.

## 4. Architecture and design

### High-level architecture

```mermaid
flowchart LR
  C[Customer / Professional] --> F[Flutter app]
  F -->|HTTPS/JSON, Bearer JWT| A[Express REST API]
  S[Staff] --> W[Browser admin console]
  W -->|HTTPS/JSON, Bearer JWT| A
  A --> D[(SQLite local / PostgreSQL deployment)]
  A --> M[Media files]
  A -. optional .-> E[SMTP email]
  A -. optional .-> P[SSLCommerz]
  A -. optional .-> Q[Firebase push worker]
```

The Flutter app is the presentation/client layer. The Express backend provides API endpoints, validation, authorization and business rules. The database persists marketplace data. Media files are stored outside the relational database. Optional providers handle email, checkout and push delivery.

### Why use a client–server architecture?

It centralizes business rules and shared data. Different clients can use the same API, and a user cannot bypass a rule simply by changing the UI. It also means the client needs network access for live mode and the server/database need deployment and operational care.

### Backend module responsibilities

| File | Responsibility |
| --- | --- |
| `backend/src/server.js` | Load configuration, open/migrate DB, initialize catalogue, start HTTP service and reminder timer, graceful shutdown |
| `backend/src/app.js` | Express app, headers, CORS, request limits, route mounting, health endpoint, static media/admin, error response handling |
| `backend/src/auth.js` | Registration/login, password hashing, JWT/session lifecycle, email challenges and role middleware |
| `backend/src/marketplace.js` | Discovery, profiles, slots, quotes, bookings, rescheduling, messaging, reviews and notifications |
| `backend/src/db.js` | SQLite/PostgreSQL adapter, query placeholder translation, transactions and migrations |
| `backend/src/schema.js` | Relational schema, foreign keys, unique/check constraints and indexes |
| `backend/src/uploads.js` | Portfolio image upload validation and ownership rules |
| `backend/src/payments.js` | Promotion payment initiation/verification and callback handling |
| `backend/src/admin.js` | Staff management API and role-guarded operations |
| `mobile/lib/api.dart` | Flutter HTTP client, session storage, refresh handling, API URL, offline-demo routing |
| `mobile/lib/main.dart` | Flutter app startup, theme, navigation shell and role-based tabs |

### Why separate modules?

Each module groups a related responsibility and limits how much of the system must be understood to change one area. The route module `marketplace.js` is still large, so further extraction into feature services/controllers would improve maintainability.

### API design

The API is REST-like: resources use paths such as `/api/professionals/`, `/api/bookings/` and `/api/quotes/`; HTTP methods express reads and updates; JSON carries ordinary request/response data. Protected routes expect `Authorization: Bearer <access-token>`. Errors return a status and JSON `detail` field. Lists are paginated; image uploads use multipart form data.

### Relational database and key entities

The schema is in `backend/src/schema.js`. Main entities include `users`, `professionals`, `categories`, `areas`, `professional_categories`, `professional_areas`, `portfolio`, `slots`, `quotes`, `bookings`, `booking_reschedule_requests`, `reviews`, `promotions`, `payments`, `messages`, `notifications`, `devices`, `refresh_sessions` and `reports`.

Useful relationships:

- A user may have one professional profile; `professionals.user_id` is unique and references `users`.
- Professionals offer many categories and areas; join tables represent these many-to-many relationships.
- A booking references a customer, professional, category and area.
- A quote can result in at most one booking because `bookings.quote_id` is unique.
- A booking can have at most one review because `reviews.booking_id` is unique.
- Foreign keys protect references; check constraints restrict valid roles, states, ratings and durations.

### Why relational storage?

The data has clear relationships and integrity rules. Foreign keys and unique constraints help prevent orphaned or duplicate records. SQLite supports easy local setup; PostgreSQL supports hosted deployments and concurrent server use. An adapter translates common `?` placeholders to PostgreSQL placeholders. Avoid saying the two engines have identical operational behavior.

### Transactions and booking overlap

Creating or changing a booking must validate availability and write state as one logical operation. The database transaction in `db.js` wraps this work. PostgreSQL uses an advisory transaction lock for marketplace writes; SQLite writes are queued and use `BEGIN IMMEDIATE`. This helps avoid two simultaneous requests both passing an overlap check before either commits. The global lock is a simplicity tradeoff that can limit write concurrency as load grows.

### SOLID and design concepts (with honest examples)

- **Single Responsibility:** `schema.js` defines schema while `auth.js` handles authentication concerns.
- **Encapsulation:** API callers interact through endpoints rather than directly modifying tables.
- **Dependency/configuration:** DB and configuration are passed into app creation, which makes app construction easier to isolate in tests.
- **Separation of concerns:** Flutter UI, API client and backend logic live in separate layers.
- **Tradeoff:** Some modules, particularly `marketplace.js`, combine several related workflows and could be split further.

Do not claim a formal design pattern was deliberately applied unless you can point to its use and explain the benefit.

## 5. Core workflows and business rules

### Discovery

Public search supports category, area, text, minimum rating, availability, coordinates, distance limit and sort. A provider must have active service categories and areas to appear. Sponsored ranking is scoped to matching category **and** area and the result is labeled promoted. Distance is based on stored coordinates; it is not route-based travel distance or live GPS tracking.

### Booking lifecycle

```text
Customer creates request: pending
Professional: pending → accepted or rejected
Customer: pending/accepted → cancelled
Professional: accepted → completed
```

Rejected, completed and cancelled are terminal for the implemented status endpoint. Only an upcoming accepted booking can be rescheduled. The other participant must accept or decline the suggested time; the proposed new time does not reserve the slot until accepted. Pending and accepted bookings count as time conflicts. When a professional enables the calendar schedule, a booking must fit a published slot.

**Why validate state transitions?** Without an allowed-transition table, an account could submit invalid status changes, such as completing a booking before acceptance or changing a completed booking back to pending.

### Quote workflow

1. Customer sends a quote request to a professional for a category and area.
2. Professional replies with an amount and included-work description; the quote revision increments.
3. Customer accepts the current revision and supplies appointment details.
4. The API creates a linked booking and snapshots the accepted amount and terms.

The revision check prevents accepting an older response after the quote has changed. The unique `quote_id` prevents multiple bookings for one quote; repeated acceptance returns the existing booking.

### Review workflow

The API verifies ownership and `completed` state, validates rating 1–5 and limits comment length. A unique booking reference prevents duplicate reviews. Hidden reviews are excluded from public results and rating calculations.

### Messaging and notifications

Messages belong either to a quote or a booking (a schema CHECK prevents both/neither), and participants are checked before reading or sending. Messaging currently relies on API fetch/polling rather than a WebSocket realtime channel. Notifications are in-app; FCM delivery requires device registration, Firebase setup and a running push worker.

### Promotions and payment

Professionals can buy a time-bounded promotion scoped to category and area. SSLCommerz checkout code includes server-side validation; manual payment administration and development demo payments also exist. A browser redirect alone is not trusted as proof of payment. Only claim “live payment” if current credentials and a real sandbox/production transaction were demonstrated.

## 6. Security and reliability

### Authentication versus authorization

- **Authentication** establishes who the user is. SkillConnect checks a signed JWT and loads an active account.
- **Authorization** determines what that user may do. Route rules check role, ownership, participant membership, booking state or staff role.

### Current protections to explain

- Passwords are hashed with Node `scrypt` and random salt; timing-safe comparison is used. PBKDF2 verification remains for imported legacy hashes.
- Access JWTs last 30 minutes; refresh JWTs last 7 days and their IDs are stored in `refresh_sessions` for rotation/revocation.
- Password reset codes are hashed, expire, are single use and have an attempt limit.
- The API validates request fields, constrains JSON body size, applies rate limits, sets security headers and can require HTTPS in production.
- Database constraints reinforce important integrity rules.
- Private booking/quote access is participant-only; staff endpoints require staff authorization.
- Mobile tokens use `flutter_secure_storage`.

**Do not say “the app is completely secure.”** Security is layered and needs ongoing review, deployment configuration, secret management, dependency updates and operational monitoring.

### Failure handling

The API maps validation/authorization failures to suitable client status codes and returns a JSON error. The Flutter client decodes server errors and translates connection/time-out failures into user-facing messages. A network failure should not be represented as a successful booking. The local offline demo is a separate explicit mode, not an implicit write queue/synchronization feature.

### Availability and deployment constraints

Local media storage needs durable volumes or object storage in a hosted deployment. Email, payment, push and mobile signing require provider/account configuration. A background process that is stopped or sleeping can delay reminders or push delivery. Production readiness also needs backups, monitoring, restore practice, load tests and real-device acceptance testing.

## 7. Testing and quality assurance

Test files are present in `backend/test/` and `mobile/test/`. Backend tests use Node’s built-in test runner; Flutter tests use `flutter_test`. CI configuration is in `.github/workflows/ci.yml` and includes backend/database and Android build jobs (inspect the current workflow before describing exact job details). For example, `backend/test/api.test.js` includes tests named “booking privacy and role enforcement,” “concurrent overlapping bookings cannot both succeed,” and “customer booking lifecycle and exactly one completed-booking review.”

Testing levels to explain:

- **Unit test:** checks an isolated function/rule, such as validation or token behavior.
- **Integration test:** checks cooperating components, such as an HTTP endpoint with a temporary database.
- **Widget test:** checks Flutter UI behavior in a simulated widget environment.
- **System/end-to-end test:** checks a larger user journey across app, API and database.
- **Acceptance/UAT:** a user/stakeholder judges whether the software meets their needs.

High-value cases for this project:

1. Valid and invalid sign-in; refresh rotation and logout/revocation.
2. Unauthenticated access is rejected; one user cannot read another user’s booking or message.
3. Valid booking creation; unsupported category/area/provider is rejected.
4. A conflicting time is rejected, including simultaneous requests.
5. Each booking transition is accepted only for the proper actor and current state.
6. Quote acceptance uses the current revision and creates only one booking.
7. Review requires own completed booking and cannot be duplicated.
8. Image type/size and ownership are checked.
9. UI shows loading, empty, API error and connection failure states.

No test command was run while preparing this guide. Before the viva, run the documented checks if appropriate and report the actual result, environment, skipped tests and date. Do not reuse an old test count as a fresh result.

## 8. Limitations and future work

Be ready to name limits as engineering tradeoffs, not hide them:

- Discovery currently loads profile data and computes/filter/sorts in application code; larger catalogues should move filtering/pagination into optimized SQL and use measured indexes.
- A broad PostgreSQL advisory lock favors simple correctness over high write concurrency.
- Media files are local to the server unless deployment config supplies durable storage.
- Messaging uses polling rather than push/WebSocket real-time transport.
- Coordinates support approximate straight-line proximity; there is no live GPS route distance.
- Live SMTP, SSLCommerz and FCM depend on real provider configuration and validation.
- Offline demo data is isolated; it does not sync with a live account/database.
- More real-device, accessibility, weak-network and user-acceptance evaluation is needed for release confidence.
- Escrow/service settlement, refunds and automated identity-document verification are not established features.

Possible next steps: durable media/backups; fully validated provider integrations; device/UAT testing; query optimization and ordered migrations; split large modules; typed API models; real-time messaging; localization and accessibility improvements.

## 9. Common viva questions with short answers

### What is the main objective of the system?

To help customers find local professionals and manage a request through quote, booking, communication and review, while giving professionals tools to present and manage their services.

### Why did you choose Flutter?

Flutter lets the team build a shared Dart UI for mobile platforms and a web preview. It provides a consistent widget system. Platform-specific capabilities such as secure storage, image selection and push still need platform configuration.

### Why Node.js and Express?

Node.js provides the JavaScript runtime and Express provides HTTP routing and middleware. This project uses modules for authentication, marketplace behavior, uploads, payments and administration. It is a technology choice, not proof that it is best for every workload.

### Why have both SQLite and PostgreSQL?

SQLite makes local setup lightweight; PostgreSQL is supported for hosted and CI environments. An adapter hides some query differences, while schema and transaction behavior still need testing on both engines.

### What is REST?

A way to expose resources through HTTP. SkillConnect has resource paths for professionals, bookings and quotes, with JSON representations and methods for reading or changing them.

### What is middleware in Express?

A function in the request/response pipeline that can inspect or modify a request, enforce a rule, or pass control onward. SkillConnect uses middleware patterns for authentication, role checks, CORS and request handling.

### What is a database transaction?

A group of database operations treated as one unit: commit all on success or roll back on failure. Booking checks and writes belong together to avoid partial updates and race conditions.

### What is normalization?

Structuring relational data to reduce duplication and update anomalies. SkillConnect stores categories and areas separately and uses join tables for professional relationships. Some presentation fields are deliberately assembled from related rows.

### What is a primary key / foreign key / unique constraint?

A primary key identifies a row; a foreign key requires a related row to exist; a unique constraint prevents duplicate values. Examples are `users.id`, `bookings.customer_id → users.id`, and unique `reviews.booking_id`.

### What is pagination and why use it?

Returning a subset of a list per request. It reduces response size and client work as data grows. The API uses paginated list responses; query-side pagination is an area to optimize for larger catalogues.

### What is a race condition in booking?

Two concurrent requests can both observe a free time and try to reserve it. The backend performs overlap checks within transactions and serializes marketplace writes to reduce this risk.

### What is JWT and how does this project use it?

JWT is a signed token format carrying claims. SkillConnect uses short-lived access tokens for API calls and longer-lived refresh tokens with server-side session records for rotation and revocation.

### What is role-based access control?

Permissions are granted based on user role. SkillConnect distinguishes customer/professional actions and has staff roles for administrative responsibilities. Ownership and booking participation are additional checks; role alone is not enough.

### What is hashing, and why hash passwords?

Hashing turns a password into a value used for verification without storing the plaintext. SkillConnect uses salted scrypt hashes and compares derived values safely. Password hashing should be intentionally expensive to slow guessing attacks.

### What is the difference between a quote and a booking?

A quote is a request/estimate negotiation. A booking is the scheduled service request. Accepting the current quote revision creates a booking and snapshots the agreed price and terms.

### Why does the backend validate if the Flutter UI already validates?

Client validation improves usability, but clients can be modified or bypassed. The server is the authority for data integrity, permissions and business rules.

### What happens if a user accepts an old quote?

The request must include the current quote revision. If it does not match, the API asks the customer to refresh, preventing acceptance of stale terms.

### Why is a review tied to a booking?

It provides evidence that the customer participated in a completed service. The relation supports ownership checks and a database uniqueness rule prevents repeated reviews for the same booking.

### How do you handle errors?

The API validates input and returns meaningful HTTP status codes and JSON details. The client converts server and connectivity failures into readable messages. Sensitive internal errors should not be exposed to users.

### What would you improve first?

I would establish durable media storage and backups, then validate real external integrations and test real user journeys on devices. Those steps reduce deployment risk before adding more marketplace features.

## 10. Demo walkthrough (about 5 minutes)

1. **Explain the boundary:** Flutter client → API → relational DB; point out the admin browser client.
2. **Discover:** filter professionals by category/area and open a profile. Explain that public discovery is separate from private account data.
3. **Quote:** create or open a quote as a customer, show a professional response and point out the revision number/current terms.
4. **Book:** accept the quote or create a booking. Explain the `pending` state and server-side validation.
5. **Professional action:** accept/reject a pending booking, or show the accepted-to-completed transition in seeded/demo data.
6. **Trust rules:** show participant-only messages and a review flow for a completed booking.
7. **Admin:** if a staff account is available, show verification/moderation. Avoid showing credentials in slides/recording.
8. **Close with scope:** mention the offline demo if applicable and identify which integrations are configured versus simulated.

If the live backend is unavailable, use the isolated demo deliberately and say it uses local demo data. Do not imply that a demo action was persisted to the production database.

## 11. Final preparation checklist

- Learn the 30-second introduction and booking lifecycle.
- Open the files named in this guide and be able to locate the relevant logic.
- Know which account and environment will be used in the demonstration.
- Distinguish implemented, configured, tested, deployed and proposed features.
- Confirm current test results before quoting them; mention skipped checks.
- Prepare one design tradeoff and one realistic future improvement.
- Use your actual team roles, contributions and project dates; the source tree cannot establish personal contribution or meeting history.

## Repository references

- Setup and overview: `README.md`
- Architecture/file map: `docs/PROJECT_STRUCTURE.md`
- API contract: `docs/API.md`
- Requirements and planning: `docs/sprint-1/REQUIREMENTS.md`, `docs/sprint-1/PLAN.md`, `docs/sprint-1/DESIGN.md`, `WBS.png`
- Proposal coverage: `docs/PROPOSAL_COVERAGE.md`
- Flutter client: `mobile/lib/main.dart`, `mobile/lib/api.dart`, `mobile/lib/demo.dart`
- Backend: `backend/src/app.js`, `backend/src/auth.js`, `backend/src/marketplace.js`, `backend/src/db.js`, `backend/src/schema.js`
- Tests: `backend/test/`, `mobile/test/`
- CI: `.github/workflows/ci.yml`
