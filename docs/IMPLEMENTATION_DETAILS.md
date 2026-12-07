# SkillConnect Implementation Details

This page explains the main technologies and where the code lives. You do not need to know every library to understand the system: the Flutter app shows the screens, the Node.js server handles requests, and the database saves the records.

## Current stack

| Component | Current implementation |
| --- | --- |
| Client | Flutter/Dart; Android/iOS project scaffolding and a Flutter web preview. |
| Backend | Node.js 22+ with Express 5, written as JavaScript ES modules. |
| Storage | SQLite by default for local development; PostgreSQL supported for hosted use and CI. |
| API | REST-style endpoints rooted at `/api/`, JSON bodies/responses, bearer access tokens; multipart for portfolio images. |
| Staff web | Static JavaScript/CSS/HTML console under `backend/public/`, served at `/admin/`. |
| Maps | Flutter map presentation and OpenStreetMap; application coordinates support approximate distance sorting. |
| Optional providers | SMTP email, SSLCommerz promotion payments, Firebase Cloud Messaging. Provider credentials and production validation are separate requirements. |

The submitted lab SRS lists Python with Django/FastAPI as the planned backend. The implemented system later moved to Node.js/Express. Keep the lab report as a historical academic artifact; use this page and active source for the current stack.

## Backend request lifecycle

`backend/src/server.js` loads environment configuration, opens the database, applies schema initialization/migrations, initializes catalogue reference data, starts the Express app, and schedules booking reminder generation. `backend/src/app.js` configures request middleware and mounts authentication, marketplace, payment, upload, and admin routes. Errors are converted into JSON responses without returning raw internal exception details for server failures.

The database adapter exposes `query`, `all`, `one`, `insert`, `update`, `read`, and `transaction` operations. It adapts placeholder syntax for PostgreSQL and uses Node's SQLite module locally. Writes that need coordinated checks are wrapped in transactions.

## Mobile client lifecycle

`mobile/lib/main.dart` creates the `Api` service and starts app initialization. `mobile/lib/api.dart` chooses the configured API URL, restores theme/server preferences, checks the API when configured, restores stored credentials/session, refreshes tokens as needed, and directs requests to either the live API or the isolated demo store. Token storage uses Flutter secure storage. `mobile/lib/demo.dart` implements local demo data and does not synchronize with the backend.

## Authentication and access control

- Roles for marketplace accounts are customer and professional; staff uses a separate staff flag/role hierarchy.
- Password hashes are generated with salted `scrypt`; existing PBKDF2 hashes can still be verified for legacy imports.
- JWT access tokens expire after 30 minutes. Refresh tokens expire after 7 days and are stored by token ID in `refresh_sessions` for rotation/revocation.
- API authorization combines authenticated identity with role, resource ownership, booking/quote participation, and workflow state.
- The browser admin console uses API staff routes; public registration cannot grant staff status.

## Marketplace logic

Main workflows are implemented in `backend/src/marketplace.js`: public discovery and profiles; professional profile and slot management; quotes; bookings and status transitions; rescheduling; participant messages; reviews; promotions; notifications; reports; analytics; and device registration. `backend/src/auth.js`, `uploads.js`, `payments.js`, and `admin.js` isolate adjacent service responsibilities.

Discovery applies category/area/text/rating/availability/distance criteria, ranking, and pagination. A current performance limitation is that it loads profiles and related information before application-side filtering/sorting; SQL-side filtering and batched relationship reads are future scalability improvements.

## API and configuration

The full endpoint contract is in [`API.md`](API.md). Local setup is in [`README.md`](../README.md), including Node/Flutter commands, database initialization, web preview, Android connection details, optional demo seed, and admin creation. Environment variable names/defaults are documented in [`.env.example`](../.env.example) and backend configuration code.

An **endpoint** is one API address for an action, such as `/api/bookings/`. **Configuration** is a setting that changes how the program runs, such as the database address. Use the README examples instead of guessing setting names.

Never commit production secrets. A production deployment requires HTTPS, PostgreSQL, persistent media, database/media backups, restricted CORS/host configuration, a strong JWT secret, configured provider credentials where needed, and a release signing key.

## External integrations and status language

Use precise terms when describing integration status:

- **Implemented:** code path exists.
- **Configured:** valid provider settings/credentials are present in the target environment.
- **Tested:** a specific test or provider environment was exercised with recorded evidence.
- **Deployed:** the target version is running at an identified endpoint/build.
- **Accepted:** intended users/stakeholders reviewed it against agreed criteria.

SMTP, SSLCommerz, and Firebase code is present. This alone does not establish that live email, payments, or push delivery are configured and working. In-app notifications and manual promotion payment confirmation are available without all provider credentials.
